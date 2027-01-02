"""The Lean build of the changed modules (--build, --build-all): lake build, the compile time of the Law/Acts modules and
the new compiler warnings of each changed module (those of its base version are old and do not fail). Then lake build of the
modules that import a changed one, where only an error fails."""
import contextlib, functools, json, os, re, subprocess, sys, tarfile, tempfile, time
from typing import NamedTuple

from .axioms import check_axioms
from .lean_warnings import is_sorry, new_warnings, read_messages, read_source
from .pr_rules import is_sync
from .sources import sh

say = functools.partial(print, flush=True)       # before a subprocess writes, so the log keeps its order
BASE_PATHS = ("Law", "PtLaw", "Gen", "Law.lean", "PtLaw.lean", "lakefile.toml", "lake-manifest.json", "lean-toolchain")
SLOW = 60
IMPORT = re.compile(r"\bimport\s+(?:all\s+)?(\S+)")


def lean_files(folder):
    out = []
    for root, _, files in os.walk(folder):
        out += [os.path.join(root, f) for f in files if f.lower().endswith(".lean")]
    return sorted(out)


def acts_modules():
    return lean_files("Law/Acts")


def module(path):
    return path[:-5].replace("/", ".")


def is_lean_module(path):
    low = path.lower()
    return low.endswith(".lean") and low.startswith(("law/", "ptlaw/", "gen/")) or low in ("law.lean", "ptlaw.lean")


def changed_paths(base):
    """The paths the PR adds or changes (a renamed file by its new name), as the checkout has them. With -z: without it git
    writes a path with an accent between quotes and in octal, which is no path and is_lean_module would not recognise."""
    out = sh("git", "diff", "--name-only", "-z", "--diff-filter=d", "-M", f"{base}...HEAD")
    return [p for p in out.split("\0") if p]


def touched_modules(base):
    """The Lean modules the PR adds, changes or deletes; a renamed one by both names, because the old one is gone."""
    out = sh("git", "diff", "--name-only", "-z", "--no-renames", f"{base}...HEAD")
    return sorted(p for p in out.split("\0") if is_lean_module(p))


def dependents(paths):
    """The modules of this checkout that import one of the paths, directly or through others, without the paths themselves.
    The word import in a comment counts too: at most, it adds a module to compile."""
    importers = {}
    roots = [p for p in ("Law.lean", "PtLaw.lean") if os.path.isfile(p)]
    for path in roots + lean_files("Law") + lean_files("PtLaw") + lean_files("Gen"):
        with open(path, encoding="utf-8", errors="replace") as f:
            text = f.read()
        for name in IMPORT.findall(text.replace("«", "").replace("»", "")):
            importers.setdefault(name, []).append(path)
    found, queue = set(), [module(p) for p in paths]
    while queue:
        fresh = set(importers.get(queue.pop(), ())) - found
        found |= fresh
        queue += map(module, fresh)
    return sorted(found - set(paths))


def lean_targets(args):
    """(lake targets, Lean modules the PR changed, Law/Acts modules to time). The lakefile and the toolchain change the
    build of everything: Law and every Act are built and timed, but only the changed modules are checked for warnings."""
    everything = ["Law"] + [module(p) for p in acts_modules()]
    if args.build_all:
        return everything, [], []
    paths = changed_paths(args.base)
    changed = [p for p in sorted(paths) if is_lean_module(p)]
    if {"lakefile.toml", "lean-toolchain"} & {p.lower() for p in paths}:
        return everything, changed, acts_modules()
    return [module(p) for p in changed], changed, [p for p in changed if p.lower().startswith("law/acts/")]


def upstream_modules(args, paths):
    """The paths that are, in HEAD, as in the commit args.upstream (the main of the original project, which ci.yml fetches
    for a sync PR and for the push of its merge). None in a PR (args.pr_head) that is not a sync PR."""
    if not args.upstream or args.pr_head and not is_sync(*args.pr_head):
        return set()
    other = set(sh("git", "diff-tree", "-r", "-z", "--name-only", "--no-renames", args.upstream, "HEAD").split("\0"))
    return set(paths) - other


def built_failures(path, build=".lake/build"):
    """Why the module that lake built is not accepted, read from what lake wrote of it, without compiling it again: a sorry
    in the messages of lean, or an .olean from before this compilation (lean writes it only at the end of the module; lake
    writes the setup file right before lean starts). A record that is missing or cannot be read fails."""
    stem = path[:-len(".lean")]
    try:
        with open(f"{build}/lib/lean/{stem}.trace", encoding="utf-8") as f:
            trace = json.load(f)
        messages = [entry["message"] for entry in trace["log"]]
        recorded = bool(messages) and trace["synthetic"] is False
        sorries = sum(map(is_sorry, messages))
        olean, setup = os.stat(f"{build}/lib/lean/{stem}.olean"), os.stat(f"{build}/ir/{stem}.setup.json")
    except (OSError, ValueError, KeyError, TypeError) as e:
        return [f"{path}: cannot read what lake recorded of its build ({type(e).__name__}: {e})"]
    if not recorded:
        return [f"{path}: lake recorded no messages of its build"]
    finished = olean.st_size > 0 and olean.st_mtime_ns >= setup.st_mtime_ns
    return [f"{path}: {sorries} declarations use sorry"] * bool(sorries) \
        + [f"{path}: lean exited before the end of the module"] * (not finished)


def check_built(paths):
    """Prints the failures of the modules that only lake compiled. True if there are none."""
    fails = [f for p in paths for f in built_failures(p)]
    for f in fails:
        say("FAIL", f)
    return not fails


class Compiled(NamedTuple):
    status: int          # exit status of lean
    stdout: str          # its lean --json output
    seconds: float
    finished: bool       # lean wrote the .olean: it got to the end of the module (an #eval can exit 0 half way)


def compile_module(path, cwd=None):
    """lean --json on a module, with the environment of the lake workspace of cwd. The .olean goes to a temporary folder
    of this checkout (absolute, because cwd may be another tree): lean writes it only at the end of the module."""
    start = time.time()
    with tempfile.TemporaryDirectory(dir=os.path.abspath(".lake")) as out:
        olean = os.path.join(out, "module.olean")
        r = subprocess.run(["lake", "env", "lean", "--json", "-o", olean, path], cwd=cwd, capture_output=True,
                           text=True, encoding="utf-8", errors="replace")
        finished = os.path.isfile(olean) and os.path.getsize(olean) > 0
    return Compiled(r.returncode, r.stdout, time.time() - start, finished)


def compile_modules(paths, timed):
    """{path: Compiled}. The time of a Law/Acts module is printed, and the slow ones are listed."""
    results, slow = {}, []
    for path in paths:
        results[path] = compile_module(path)
        if path in timed:
            took = results[path].seconds
            say(f"{path}: {took:.0f} s")
            if took > SLOW:
                slow.append(f"{path} took {took:.0f} s (target under {SLOW} s, .claude/rules/lean.md)")
    return results, slow


def copy_build(tree):
    """A copy of .lake/build in the tree with the same mtimes, so that lake rebuilds only what differs from this checkout.
    A clone where the file system has one (APFS, btrfs); never hard links, because lake writes into the files."""
    os.makedirs(os.path.join(tree, ".lake"))
    clone = ["-cRp"] if sys.platform == "darwin" else ["--reflink=auto", "-Rp"]
    target = os.path.join(tree, ".lake", "build")
    for flags in (clone, ["-Rp"]):
        if subprocess.run(["cp", *flags, ".lake/build", target], capture_output=True).returncode == 0:
            return
    raise OSError("could not copy .lake/build")


def extract_sources(ref, tree):
    """The Lean and lake paths of the commit ref, extracted into the tree (git archive fails for a path the commit lacks)."""
    wanted = [p for p in sh("git", "ls-tree", "--name-only", "-z", ref, "--", *BASE_PATHS).split("\0") if p]
    archive = subprocess.Popen(["git", "archive", "--format=tar", ref, "--", *wanted], stdout=subprocess.PIPE)
    with tarfile.open(fileobj=archive.stdout, mode="r|") as tar:
        tar.extractall(tree, **({"filter": "data"} if hasattr(tarfile, "data_filter") else {}))
    if archive.wait():
        raise OSError("git archive failed")


@contextlib.contextmanager
def base_tree(ref):
    """A folder in .lake/ with the sources of the commit ref and a copy of the build of this checkout; removed on exit."""
    with tempfile.TemporaryDirectory(dir=".lake") as tree:
        extract_sources(ref, tree)
        copy_build(tree)
        yield tree


def readable_warnings(stdout, path):
    """The warnings of the lines of lean --json that can be read, for the base: a line that cannot is told and skipped."""
    found, bad = [], 0
    for line in stdout.split("\n"):
        try:
            found += read_messages(line)
        except ValueError:
            bad += 1
    if bad:
        say(f"{path}: {bad} unreadable lines in the output of lean for the base; counting the warnings that were read")
    return found


def base_warnings(path, tree):
    """The warnings of the module in the tree of the base that can be read, and a line when lean did not get to the end."""
    compiled = compile_module(path, cwd=tree)
    if not compiled.finished:
        say(f"{path}: lean did not get to the end of the module in the base; counting the warnings that were read")
    return readable_warnings(compiled.stdout, path)


def base_versions(ref, paths):
    """{path: (source, warnings)} of the paths that exist in the base commit ref. The tree of the base is made once, and
    only for these. Whatever fails here leaves fewer old warnings, never more: the caller counts the rest as new."""
    exist = set(sh("git", "ls-tree", "--name-only", "-z", ref, "--", *paths).split("\0"))
    wanted = [p for p in paths if p in exist]
    if not wanted:
        return {}
    say(f"base {ref[:12]}: building {len(wanted)} modules to tell old warnings from new")
    try:
        with base_tree(ref) as tree:
            r = subprocess.run(["lake", "build", "-q", *map(module, wanted)], cwd=tree)
            if r.returncode:
                say(f"base: lake build exited with status {r.returncode}; counting the warnings that can be read")
            return {p: (read_source(os.path.join(tree, p)), base_warnings(p, tree)) for p in wanted}
    except (OSError, subprocess.SubprocessError, tarfile.TarError, UnicodeDecodeError) as e:
        say(f"base: could not build the tree of the base ({e}); no warning counts as old")
        return {}


def read_head(path, results):
    """The warnings of the module, or None after a FAIL line when lean failed or its output cannot be read."""
    compiled = results[path]
    if compiled.status:
        say(f"FAIL {path}: lean exited with status {compiled.status}")
        return None
    if not compiled.finished:
        say(f"FAIL {path}: lean exited before the end of the module")
        return None
    try:
        return read_messages(compiled.stdout)
    except ValueError as e:
        say(f"FAIL {path}: {e}")
        return None


def check_warnings(ref, changed, results):
    """Prints the new warnings of the changed modules as FAIL lines and the count of the old ones. True if all passed."""
    ok, warned = True, {}
    for path in changed:
        warnings = read_head(path, results)
        ok &= warnings is not None
        if warnings:
            warned[path] = warnings
    bases = base_versions(ref, list(warned)) if warned else {}
    for path, warnings in warned.items():
        base_src, base = bases.get(path, (None, []))
        fresh = new_warnings(base_src, base, read_source(path), warnings)
        for line, text in fresh:
            say(f"FAIL {path}:{line + 1}: {'' if is_sorry(text) else 'new '}compiler warning: {' '.join(text.split())}")
        if len(warnings) > len(fresh):
            say(f"{path}: {len(warnings) - len(fresh)} old compiler warnings, not counted")
        ok &= not fresh
    return ok


def build_changed(args, targets, changed, timed):
    """Exit status of the build of the modules the PR changed, with their new warnings and the slow ones."""
    theirs = upstream_modules(args, {*changed, *timed})
    changed, timed = [p for p in changed if p not in theirs], set(timed) - theirs
    say(f"lake build: {len(targets)} targets, {len(theirs)} modules as in the main of the original")
    r = subprocess.run(["lake", "build", *targets])
    if r.returncode:
        return r.returncode
    ok = check_built(sorted(theirs))
    ok &= check_axioms(targets)
    results, slow = compile_modules(sorted(timed.union(changed)), timed)
    if changed:
        ref = sh("git", "merge-base", args.base, "HEAD").strip()
        ok &= check_warnings(ref, changed, results)
    for s in slow:
        say("WARN", s)
    return 0 if ok else 1


def build_dependents(paths):
    """Exit status of lake build of the modules that import a changed one. Only an error fails: lake does not print their
    warnings, which are not of the PR."""
    say(f"lake build: {len(paths)} modules that import a changed one; only an error fails")
    start = time.time()
    r = subprocess.run(["lake", "build", "--log-level=error", *map(module, paths)])
    say(f"modules that import a changed one: {time.time() - start:.0f} s")
    if r.returncode:
        say("FAIL a module that imports a changed one does not compile: see the errors above")
    return r.returncode


def build(args):
    targets, changed, timed = lean_targets(args)
    touched = [] if args.build_all else touched_modules(args.base)
    if not targets and not touched:
        say("no Lean module changed")
        return 0
    importers = [p for p in dependents(touched) if module(p) not in targets]
    status = build_changed(args, targets, changed, timed) if targets else 0
    if status and importers:
        say(f"{len(importers)} modules that import a changed one were not built: the failures above come first")
    if status or not importers:
        return status
    return build_dependents(importers)
