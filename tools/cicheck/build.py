"""The Lean build of the changed modules (--build, --build-all): lake build, the compile time of the Law/Acts modules and
the new compiler warnings of each changed module (those of its base version are old and do not fail)."""
import contextlib, functools, os, subprocess, sys, tarfile, tempfile, time

from .lean_warnings import new_warnings, read_messages
from .sources import sh

say = functools.partial(print, flush=True)       # before a subprocess writes, so the log keeps its order
BASE_PATHS = ("Law", "PtLaw", "Gen", "Law.lean", "PtLaw.lean", "lakefile.toml", "lake-manifest.json", "lean-toolchain")
SLOW = 60


def acts_modules():
    out = []
    for root, _, files in os.walk("Law/Acts"):
        out += [os.path.join(root, f) for f in files if f.lower().endswith(".lean")]
    return sorted(out)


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


def compile_module(path, cwd=None):
    """(exit status, stdout, seconds) of lean --json on a module, with the environment of the lake workspace of cwd."""
    start = time.time()
    r = subprocess.run(["lake", "env", "lean", "--json", path], cwd=cwd, capture_output=True, text=True,
                       encoding="utf-8", errors="replace")
    return r.returncode, r.stdout, time.time() - start


def compile_modules(paths, timed):
    """{path: (exit status, stdout, seconds)}. The time of a Law/Acts module is printed, and the slow ones are listed."""
    results, slow = {}, []
    for path in paths:
        results[path] = compile_module(path)
        if path in timed:
            took = results[path][2]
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
            return {p: (open(os.path.join(tree, p), encoding="utf-8").read(),
                        readable_warnings(compile_module(p, cwd=tree)[1], p)) for p in wanted}
    except (OSError, subprocess.SubprocessError, tarfile.TarError, UnicodeDecodeError) as e:
        say(f"base: could not build the tree of the base ({e}); no warning counts as old")
        return {}


def read_head(path, results):
    """The warnings of the module, or None after a FAIL line when lean failed or its output cannot be read."""
    status, stdout, _ = results[path]
    if status:
        say(f"FAIL {path}: lean exited with status {status}")
        return None
    try:
        return read_messages(stdout)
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
        fresh = new_warnings(base_src, base, open(path, encoding="utf-8").read(), warnings)
        for line, text in fresh:
            say(f"FAIL {path}:{line + 1}: new compiler warning: {' '.join(text.split())}")
        if len(warnings) > len(fresh):
            say(f"{path}: {len(warnings) - len(fresh)} old compiler warnings, not counted")
        ok &= not fresh
    return ok


def build(args):
    targets, changed, timed = lean_targets(args)
    if not targets:
        say("no Lean module changed")
        return 0
    say(f"lake build: {len(targets)} targets")
    r = subprocess.run(["lake", "build", *targets])
    if r.returncode:
        return r.returncode
    results, slow = compile_modules(sorted(set(changed) | set(timed)), set(timed))
    ok = True
    if changed:
        ref = sh("git", "merge-base", args.base, "HEAD").strip()
        ok = check_warnings(ref, changed, results)
    for s in slow:
        say("WARN", s)
    return 0 if ok else 1
