"""Mechanical checks for a pull request of the dcosta500/pt_lean repository (.claude/processo.md, part 1, section "Checks").

    python3 tools/ci_check.py --issue <n>            # locally, in a worktree: committed and uncommitted changes vs origin/main
    python3 tools/ci_check.py --pr <n>               # in CI (policy workflow): everything comes from the GitHub API
    python3 tools/ci_check.py --self-test            # the rules against fixed cases, no network
    python3 tools/ci_check.py --build --base <ref>   # compile the changed Lean modules
    python3 tools/ci_check.py --build-all            # lake build Law and every module under Law/Acts
    python3 tools/ci_check.py --decls <files>        # hash and first line of each notation/macro declaration (MIXFIX_OK)

The --pr mode never checks out, compiles or runs anything of the PR: files, commits and comments are read through the
API, and a changed .py file is only compile()d, never executed.
CI runs it as python3 -I: it imports only the standard library and its own package tools/cicheck, loaded by path, so a new
tools/*.py cannot shadow a module of the standard library.

Checks: the PR names its issue (Closes #n); every changed file is in the issue's scope ('### Scope' or '### Âmbito');
no forbidden construct in changed Lean files; no binary file, symlink or submodule; Law/Acts modules have a header;
triage lines are valid; the gate (labels
gate:qa and gate:revisor, and a '## Gate QA' comment by the maintainer citing the head SHA); the DCO sign-off of every
commit; and the label decisão-humana for a size above the cap, a notation or macro that main does not have, a change to .claude/settings.json (except more deny or
ask entries, or fewer allow entries), to .claude/settings.local.json, .mcp.json or the permission keys of an agent or
skill frontmatter, or to a tools/**/*.py script, the lakefile and toolchain or .github/workflows/. Lean source the scanner cannot read fails closed. Sensitive paths only warn,
for the reviewer. With --issue the gate, the DCO and decisão-humana are warnings; with --pr they fail. Exit status 1
when any check fails.

A Dependabot PR (dependabot[bot], branch dependabot/... here) is exempt from Closes, the scope and the DCO, but may
only change .github/workflows/** and .github/dependabot.yml. A sync PR (branch sync/... in this repository, by GATE_AUTHOR) is exempt from the scope, the size, the content, the gate
and the DCO, but not from decisão-humana: it still needs the label when it changes tools/ci_check.py or
.github/workflows/, or changes .claude/settings.json.
"""
import argparse, hashlib, importlib.util, json, os, re, subprocess, sys, time, urllib.parse

REPO = os.environ.get("GITHUB_REPOSITORY", "dcosta500/pt_lean")
SENSITIVE = ["CLAUDE.md", "CHARTER.md", "CONTRIBUTING.md", ".claude/**", ".github/**", "tools/ci_check.py",
             "tools/worktree.sh", "lakefile.toml", "lean-toolchain", "LICENSE"]
CAP = 1500                                   # added lines, .claude/processo.md part 1, section "Size"
UNCAPPED = ["results/triage/**"]
GATE_AUTHOR = "dcosta500"                    # the only author whose '## Gate QA' comment counts
GATE_LABELS = ("gate:qa", "gate:revisor")
HUMAN = "decisão-humana"                     # set by the coordinator after the human's yes
DCO_FROM_PR = 7                              # PRs from #7 on (the PR of issue #5 is #6)
SETTINGS = ".claude/settings.json"
HUMAN_PATHS = ["tools/**/*.py", ".github/workflows/**", ".claude/settings.local.json", ".mcp.json", "lakefile.toml",
               "lakefile.lean", "lake-manifest.json", "lean-toolchain", ".lake/**"]
BINARY_EXT = (".so", ".dylib", ".dll", ".a", ".o", ".olean", ".ilean", ".c", ".h")   # compiled or loadable, never in a PR
SPECIAL_MODES = {"120000": "a symlink", "160000": "a submodule"}
AGENT_PATHS = [".claude/agents/**/*.md", ".claude/skills/**/*.md", ".claude/commands/**/*.md"]
AGENT_KEYS = ("hooks", "allowed-tools", "tools", "permissionMode", "mcpServers")   # frontmatter keys that grant power
DEPENDABOT_PATHS = [".github/workflows/**", ".github/dependabot.yml"]
TRIAGE_CODES = {"open-textured", "organisational", "reference-only", "superseded", "data-gap"}  # tools/FORMALIZING.md


def load_package():
    """tools/cicheck, loaded by its path: python3 -I does not put tools/ on sys.path, so `import cicheck` would fail."""
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "cicheck")
    spec = importlib.util.spec_from_file_location("cicheck", os.path.join(here, "__init__.py"), submodule_search_locations=[here])
    pkg = importlib.util.module_from_spec(spec)
    sys.modules["cicheck"] = pkg
    spec.loader.exec_module(pkg)
    return pkg


load_package()
from cicheck.lean_rules import forbidden_lean, mixfix_decls, new_decls
from cicheck.tests import lean_cases

SIGNED_OFF = re.compile(r"^Signed-off-by:[ \t]*(.+?)[ \t]*<([^<>\s]+)>[ \t\r]*$", re.M | re.I)


def sh(*args, check=True):
    return subprocess.run(args, capture_output=True, text=True, check=check).stdout


def glob_re(pattern):
    out, i = "", 0
    while i < len(pattern):
        if pattern.startswith("**", i):
            out, i = out + ".*", i + 2
            if pattern.startswith("/", i):
                out, i = out + "/?", i + 1
        elif pattern[i] == "*":
            out, i = out + "[^/]*", i + 1
        else:
            out, i = out + re.escape(pattern[i]), i + 1
    return re.compile(out + r"\Z", re.I)         # APFS and NTFS read Settings.json as settings.json


def matches(path, patterns):
    return any(glob_re(p).match(path) for p in patterns)


def changes(base, worktree):
    """{path: added lines} for files added or modified, and the list of deleted paths."""
    if worktree:
        ref = sh("git", "merge-base", base, "HEAD").strip()
        numstat = sh("git", "diff", "--numstat", "-M", ref)
        status = sh("git", "diff", "--name-status", "-M", ref)
    else:
        numstat = sh("git", "diff", "--numstat", "-M", f"{base}...HEAD")
        status = sh("git", "diff", "--name-status", "-M", f"{base}...HEAD")
    added, deleted = {}, []
    for line in numstat.splitlines():
        a, _, path = line.split("\t", 2)
        if " => " in path:                   # rename: keep the new name
            path = re.sub(r"\{(.*) => (.*)\}", r"\2", path) if "{" in path else path.split(" => ")[1]
            path = path.replace("//", "/")
        added[path] = int(a) if a != "-" else 0
    for line in status.splitlines():
        parts = line.split("\t")
        if parts[0] == "D":
            deleted.append(parts[1])
            added.pop(parts[1], None)
    if worktree:
        for path in sh("git", "ls-files", "--others", "--exclude-standard").splitlines():
            try:
                added[path] = sum(1 for _ in open(path, encoding="utf-8", errors="replace"))
            except OSError:
                added[path] = 0
    return added, deleted


class ApiError(Exception):
    pass


def complete(what, items, want):
    """The pages of the API are cut silently (3000 files, 250 commits): fail when the PR says there are more."""
    if len(items) != want:
        raise ApiError(f"the API returned {len(items)} of {want} {what}")
    return items


def gh_api(path, paginate=False, raw=False, repo=None, binary=False):
    """Text (bytes with binary) of GET repos/<repo>/<path> through gh; only reads."""
    cmd = ["gh", "api"] + (["-H", "Accept: application/vnd.github.raw"] if raw else []) \
        + (["--paginate"] if paginate else []) + [f"repos/{repo or REPO}/{path}"]
    r = subprocess.run(cmd, capture_output=True, **({} if binary else {"text": True, "encoding": "utf-8", "errors": "replace"}))
    if r.returncode:
        err = r.stderr or r.stdout
        raise ApiError(f"{path}: {(err.decode('utf-8', 'replace') if binary else err).strip()}")
    return r.stdout


def json_pages(text):
    """Concatenated JSON documents (one per page of --paginate) as one list."""
    dec, i, out = json.JSONDecoder(), 0, []
    while True:
        while i < len(text) and text[i].isspace():
            i += 1
        if i >= len(text):
            return out
        v, i = dec.raw_decode(text, i)
        out += v if isinstance(v, list) else [v]


def gh_json(path, paginate=False, repo=None):
    pages = json_pages(gh_api(path, paginate, repo=repo))
    return pages if paginate else pages[0]


def gh_file(path, ref, repos, binary=False):
    """Text (bytes with binary) of a file at a commit, read through the API; None when it does not exist there."""
    last = None
    for repo in repos:
        try:
            return gh_api(f"contents/{urllib.parse.quote(path)}?ref={ref}", raw=True, repo=repo, binary=binary)
        except ApiError as e:
            last = e
    if "HTTP 404" in str(last):
        return None
    raise last


# ---- the rules, as pure functions (exercised by --self-test) ----

def scope_of(body):
    m = re.search(r"^###\s+(?:Scope|Âmbito)\s*$(.*?)(?=^###\s|\Z)", body or "", re.M | re.S | re.I)
    if not m:
        return None
    text = m.group(1)
    ticked = re.findall(r"`([^`]+)`", text)
    if ticked:
        return [t.strip() for t in ticked if t.strip()]
    return [re.sub(r"^[-*]\s*", "", l).strip() for l in text.splitlines() if l.strip() and l.strip() != "_No response_"]


def outside_scope(paths, scope):
    return [p for p in paths if not matches(p, scope)]


def triage_failures(path, text):
    fails = []
    for n, line in enumerate(text.splitlines(), 1):
        if not line.strip():
            continue
        try:
            r = json.loads(line)
        except ValueError as e:
            fails.append(f"{path}:{n}: not JSON ({e})")
            continue
        if not isinstance(r, dict) or set(r) != {"act", "ctx", "label", "code", "why"}:
            fails.append(f"{path}:{n}: keys must be act, ctx, label, code, why")
        elif r["code"] not in TRIAGE_CODES:
            fails.append(f"{path}:{n}: unknown code {r['code']!r}")
        elif len(str(r["why"]).strip()) < 15:
            fails.append(f"{path}:{n}: 'why' is not a specific reason")
    return fails


def content_failures(path, text):
    """Failures from the content of one added or modified file; text is read, never run."""
    fails, low = [], path.lower()
    if low.endswith(".lean"):
        if not path.endswith(".lean"):
            fails.append(f"{path}: the extension must be exactly .lean (Lake compiles Q.LEAN as the module Q on a case-insensitive disk)")
        bad = forbidden_lean(text)
        if bad:
            fails.append(f"{path}: forbidden construct outside comments: " + ", ".join(bad))
        if low.startswith("law/acts/") and "/-!" not in text:
            fails.append(f"{path}: no module header /-! ... -/")
    if low.startswith("results/triage/") and low.endswith(".jsonl"):
        fails += triage_failures(path, text)
    if low.endswith(".py"):
        try:
            compile(text, path, "exec")          # parses only, nothing runs
        except Exception as e:
            fails.append(f"{path}: does not compile: {e}")
    return fails


def binary_failures(path, data):
    """A compiled or loadable file, or one that is not UTF-8 text (a NUL byte, bytes that do not decode); data is bytes."""
    if path.lower().endswith(BINARY_EXT):
        return [f"{path}: a compiled or loadable file ({path.rsplit('.', 1)[-1]})"]
    try:
        data.decode("utf-8")
    except UnicodeDecodeError:
        return [f"{path}: not UTF-8 text"]
    return [f"{path}: a NUL byte, so not text"] if b"\0" in data else []


def mode_failures(modes):
    """{path: git mode} of the files added or modified: a symlink (120000) or a submodule (160000) fails."""
    return [f"{p}: is {SPECIAL_MODES[m]} (mode {m})" for p, m in sorted(modes.items()) if m in SPECIAL_MODES]


def case_clashes(paths, names):
    """The paths spelled, in the file or in a folder of it, like another entry of the tree but for the case (the same file on
    APFS or NTFS); names(parts) are the entries of the folder at the path parts."""
    return [p for p in paths for ps in [p.split("/")]
            if any(n != ps[k] and n.lower() == ps[k].lower() for k in range(len(ps)) for n in names(ps[:k]))]


def head_modes(paths, head, repos, clashes=None):
    """{path: git mode} read through the trees API, as the contents API follows symlinks: from the tree of the head
    commit down the folders of the paths, one call for each folder."""
    last = None
    for repo in repos:
        try:
            root = gh_json(f"git/commits/{head}", repo=repo)["tree"]["sha"]
            break
        except ApiError as e:
            last = e
    else:
        raise last
    cache = {}

    def folder(parts):                       # {name: (mode, sha)} of the folder at the path `parts`
        key = "/".join(parts)
        if key not in cache:
            sha = root if not parts else folder(parts[:-1]).get(parts[-1], ("", ""))[1]
            tree = gh_json(f"git/trees/{sha}", repo=repo) if sha else {"tree": []}
            if tree.get("truncated"):
                raise ApiError(f"git/trees/{sha}: the folder is too big to read")
            cache[key] = {e["path"]: (e["mode"], e["sha"]) for e in tree["tree"]}
        return cache[key]

    if clashes is not None:
        clashes += case_clashes(paths, folder)
    return {p: folder(p.split("/")[:-1]).get(p.split("/")[-1], ("", ""))[0] for p in paths}


def gate_failures(labels, comments, sha):
    """R4: both gate labels, and the last '## Gate QA' comment by GATE_AUTHOR cites the full head SHA."""
    fails = [f"missing the label {l}" for l in GATE_LABELS if l not in labels]
    gates = sorted((c for c in comments if (c.get("user") or {}).get("login", "").lower() == GATE_AUTHOR
                    and (c.get("body") or "").lstrip().startswith("## Gate QA")),
                   key=lambda c: (c.get("created_at", ""), c.get("id", 0)))
    if not re.fullmatch(r"[0-9a-f]{40}", sha or ""):
        fails.append(f"the head SHA {sha!r} is not 40 hex digits")
    elif not gates:
        fails.append(f"no '## Gate QA' comment by {GATE_AUTHOR}")
    elif not re.search(r"(?<![0-9a-f])" + sha + r"(?![0-9a-f])", gates[-1]["body"].lower()):
        fails.append(f"the last '## Gate QA' comment does not cite the head SHA {sha}")
    return fails


def dco_failures(commits):
    """R10: every commit with at most one parent has a Signed-off-by line with the author's email."""
    fails = []
    for c in commits:
        if len(c.get("parents", [])) > 1:
            continue
        email = (((c.get("commit") or {}).get("author") or {}).get("email") or "").lower()
        signed = [e.lower() for _, e in SIGNED_OFF.findall((c.get("commit") or {}).get("message") or "")]
        short = c.get("sha", "")[:9]
        if not signed:
            fails.append(f"commit {short} has no Signed-off-by line (git commit -s)")
        elif not email or email not in signed:
            fails.append(f"commit {short}: the Signed-off-by email is not the author's ({email or 'none'})")
    return fails


def settings_weakened(base, head):
    """R6: why .claude/settings.json went from base to head (texts, None when absent) needs the human. Any difference
    does, except more entries in permissions.deny or permissions.ask, and fewer in permissions.allow (as sets)."""
    if head is None:
        return [] if base is None else [f"{SETTINGS} deleted"]
    if head == base:
        return []
    try:
        h = json.loads(head)
    except ValueError:
        h = None
    if not isinstance(h, dict):
        return [f"{SETTINGS} is not a valid JSON object"]
    try:
        b = json.loads(base) if base is not None else {}
    except ValueError:
        b = {}
    b = b if isinstance(b, dict) else {}

    def split(cfg):
        """cfg without the three permission lists, and those lists (None when absent)."""
        rest, lists = dict(cfg), {}
        p = rest.get("permissions")
        if isinstance(p, dict):
            p = dict(p)
            for key in ("allow", "deny", "ask"):
                lists[key] = p.pop(key, None)
            rest["permissions"] = p
            if not p:
                del rest["permissions"]
        return rest, lists

    def entries(v):
        return {json.dumps(x, sort_keys=True) for x in v} if isinstance(v, list) else set()

    (brest, blists), (hrest, hlists) = split(b), split(h)
    reasons = []
    for key in sorted(set(brest) | set(hrest)):
        if key == "permissions" and isinstance(brest.get(key), dict) and isinstance(hrest.get(key), dict):
            bp, hp = brest[key], hrest[key]
            reasons += [f"permissions.{k} changed" for k in sorted(set(bp) | set(hp)) if bp.get(k) != hp.get(k)]
        elif brest.get(key) != hrest.get(key):
            reasons.append(f"{key} changed")
    for key in ("allow", "deny", "ask"):
        bv, hv = blists.get(key), hlists.get(key)
        if (bv is not None and not isinstance(bv, list)) or (hv is not None and not isinstance(hv, list)):
            if bv != hv:
                reasons.append(f"permissions.{key} changed")
            continue
        gained, lost = entries(hv) - entries(bv), entries(bv) - entries(hv)
        if key == "allow" and gained:
            reasons.append("permissions.allow gains: " + ", ".join(sorted(gained)))
        if key != "allow" and lost:
            reasons.append(f"permissions.{key} loses: " + ", ".join(sorted(lost)))
    return reasons


def frontmatter(text):
    """{key: lines} of the AGENT_KEYS in the YAML frontmatter (between the '---' lines at the top); None gives {}."""
    lines = (text or "").lstrip("\ufeff").splitlines()
    out, key = {}, None
    if lines and lines[0].strip() == "---":
        for l in lines[1:]:
            if l.strip() == "---":
                break
            m = re.match(r"""["']?([\w-]+)["']?\s*:""", l)
            key = m.group(1) if m else key
            if key in AGENT_KEYS and l.strip() and not l.lstrip().startswith("#"):
                out.setdefault(key, []).append(l.rstrip())
    return out


def agent_changes(path, base, head):
    """R6: the AGENT_KEYS whose frontmatter differs between base and head of an agent or skill file."""
    b, h = frontmatter(base), frontmatter(head)
    return [f"{path}: frontmatter key {k} changed" for k in AGENT_KEYS if b.get(k) != h.get(k)]


def human_reasons(paths, size, settings, agents=(), decls=()):
    """R6 and R7: what needs the label decisão-humana (decls: the notations and macros that main does not have)."""
    reasons = [f"{s} in {SETTINGS}" for s in settings] + list(agents) + list(decls)
    changed = [p for p in paths if matches(p, HUMAN_PATHS)]
    if changed:
        reasons.append("changes the verification: " + ", ".join(changed))
    if size > CAP:
        reasons.append(f"{size} added lines, above the cap of {CAP}")
    return reasons


def sync_reasons(paths, settings, agents=()):
    """R6 for a sync PR: the same as human_reasons, without the size (a sync PR has no cap)."""
    return human_reasons(paths, 0, settings, agents)


def is_dependabot(login, branch, head_repo):
    return login == "dependabot[bot]" and branch.startswith("dependabot/") and head_repo == REPO


def human_needed(reasons, labels):
    return [] if HUMAN in labels else reasons


# ---- reading a change: from the API (PR) or from git (local) ----

def pr_change(n):
    """Everything about PR n, read through the API; nothing of the PR is checked out or run."""
    pr = gh_json(f"pulls/{n}")
    head, base = pr["head"]["sha"], pr["base"]["sha"]
    repos = [r for r in dict.fromkeys([(pr["head"].get("repo") or {}).get("full_name"), REPO]) if r]
    added, deleted, paths, clashes = {}, [], set(), []
    for f in complete("files", gh_json(f"pulls/{n}/files", paginate=True), pr["changed_files"]):
        paths.add(f["filename"])
        if f.get("previous_filename"):
            paths.add(f["previous_filename"])
            deleted.append(f["previous_filename"])
        if f["status"] == "removed":
            deleted.append(f["filename"])
        else:
            added[f["filename"]] = f["additions"]
    return {
        "pr": pr, "labels": {l["name"] for l in pr["labels"]}, "branch": pr["head"]["ref"], "head": head,
        "added": added, "deleted": deleted, "paths": sorted(paths),
        "read": lambda p: gh_file(p, head, repos),
        "read_bytes": lambda p: gh_file(p, head, repos, binary=True),
        "modes": lambda: head_modes(sorted(added), head, repos, clashes), "clashes": lambda: clashes,
        "read_base": lambda p: gh_file(p, base, [REPO]),
        "commits": lambda: complete("commits", gh_json(f"pulls/{n}/commits", paginate=True), pr["commits"]),
        "comments": lambda: gh_json(f"issues/{n}/comments", paginate=True),
    }


def local_change(base):
    ref = sh("git", "merge-base", base, "HEAD").strip()
    added, deleted = changes(base, worktree=True)

    def read(p):
        try:
            return open(p, encoding="utf-8").read()
        except OSError:
            return None

    def read_bytes(p):
        try:
            return open(p, "rb").read()
        except OSError:
            return None

    def modes():
        out = {}
        for line in sh("git", "-c", "core.quotepath=off", "diff", "--raw", "-M", ref).splitlines():
            meta, *names = line.split("\t")
            out[names[-1]] = meta.split()[1]
        return {**{p: "120000" for p in added if os.path.islink(p)}, **out}

    def clashes():
        tree = {}
        for q in sh("git", "-c", "core.quotepath=off", "ls-files").splitlines():
            for k, name in enumerate(q.split("/")):
                tree.setdefault(tuple(q.split("/")[:k]), set()).add(name)
        return case_clashes(sorted(added), lambda parts: tree.get(tuple(parts), ()))

    def read_base(p):
        r = subprocess.run(["git", "show", f"{ref}:{p}"], capture_output=True, text=True)
        return r.stdout if r.returncode == 0 else None

    def commits():
        out = []
        for rec in sh("git", "log", "--format=%H%x1f%P%x1f%ae%x1f%B%x1e", f"{ref}..HEAD").split("\x1e"):
            if rec.strip():
                sha, parents, email, msg = rec.strip("\n").split("\x1f", 3)
                out.append({"sha": sha, "parents": parents.split(), "commit": {"message": msg, "author": {"email": email}}})
        return out

    return {"pr": None, "labels": set(), "branch": "", "head": None, "added": added, "deleted": deleted,
            "paths": sorted(set(added) | set(deleted)), "read": read, "read_bytes": read_bytes, "modes": modes, "clashes": clashes, "read_base": read_base, "commits": commits,
            "comments": lambda: []}


def settings_reasons(ch, paths):
    """Why .claude/settings.json is weaker in this change, [] when it is not touched."""
    other = [f"{p} is {SETTINGS} on a case-insensitive disk" for p in paths if p.lower() == SETTINGS and p != SETTINGS]
    if SETTINGS not in paths:
        return other
    return other + settings_weakened(ch["read_base"](SETTINGS), None if SETTINGS in ch["deleted"] else ch["read"](SETTINGS))


def agent_reasons(ch, paths):
    """Why the permissions of an agent or a skill (.claude/agents, .claude/skills) change in this change."""
    return [r for p in paths if matches(p, AGENT_PATHS)
            for r in agent_changes(p, ch["read_base"](p), None if p in ch["deleted"] else ch["read"](p))]


def report_human(reasons, labels, pr, fails, warns):
    for reason in reasons:
        if not human_needed([reason], labels):
            print(f"decided by the human ({HUMAN}): {reason}")
        else:
            (fails if pr else warns).append(f"needs the label {HUMAN}: {reason}" if pr
                                            else f"the PR will need the label {HUMAN}: {reason}")


def check(args):
    fails, warns = [], []
    ch = pr_change(args.pr) if args.pr else local_change(args.base)
    pr, labels, issue = ch["pr"], ch["labels"], args.issue
    if pr:
        m = re.search(r"(?i)\b(?:closes|fixes|resolves)\s+#(\d+)", pr["body"] or "")
        issue = int(m.group(1)) if m else None
        # a fork cannot claim the exemption just by naming its branch sync/...
        if ch["branch"].startswith("sync/") and (pr["head"].get("repo") or {}).get("full_name") == REPO \
                and pr["user"]["login"] == GATE_AUTHOR:
            print("sync PR: scope, size, content, gate and DCO checks do not apply; decisão-humana still does")
            report_human(sync_reasons(ch["paths"], settings_reasons(ch, ch["paths"]), agent_reasons(ch, ch["paths"])),
                         labels, pr, fails, warns)
            for w in warns:
                print("WARN", w)
            for f in fails:
                print("FAIL", f)
            print("OK" if not fails else f"{len(fails)} failed")
            return 1 if fails else 0
    added, paths = ch["added"], ch["paths"]
    print(f"{len(paths)} files changed against {args.base if not pr else 'the base of the PR'}")

    bot = bool(pr) and is_dependabot(pr["user"]["login"], ch["branch"], (pr["head"].get("repo") or {}).get("full_name"))
    if bot:
        out = outside_scope(paths, DEPENDABOT_PATHS)
        if out:
            fails.append("a Dependabot PR may only change " + ", ".join(DEPENDABOT_PATHS) + ": " + ", ".join(out))
    elif issue is None:
        fails.append("the PR body does not name its issue (Closes #<n>)")
    else:
        issue_json = gh_json(f"issues/{issue}")
        scope = scope_of(issue_json["body"])
        if not scope:
            fails.append(f"issue #{issue} has no '### Scope' or '### Âmbito' section with paths")
        else:
            out = outside_scope(paths, scope)
            if out:
                fails.append(f"outside the scope of #{issue}: " + ", ".join(out))
        if pr and pr["user"]["login"] not in [a["login"] for a in issue_json.get("assignees") or []]:
            warns.append(f"issue #{issue} is not assigned to {pr['user']['login']} (R1)")

    modes, decls = ch["modes"](), []
    fails += mode_failures(modes) + [f"{p}: spelled like another path of the tree, but for the case" for p in ch["clashes"]()]
    for path in sorted(added):
        if modes.get(path) in SPECIAL_MODES:
            continue
        data = ch["read_bytes"](path)
        bad = [] if data is None else binary_failures(path, data)
        if data is None:
            (fails if pr else warns).append(f"{path}: cannot be read")
        elif bad:
            fails += bad
        elif path.lower().endswith((".lean", ".py", ".jsonl")):
            text = data.decode("utf-8")
            fails += content_failures(path, text)
            if path.lower().endswith(".lean"):
                decls += [f"{path}: notation or macro that main does not have: {d[:60]}" for d in new_decls(text)]

    size = sum(n for p, n in added.items() if not matches(p, UNCAPPED))
    print(f"{size} added lines counted against the cap of {CAP}")
    report_human(human_reasons(paths, size, settings_reasons(ch, paths), agent_reasons(ch, paths), decls), labels, pr, fails, warns)
    sensitive = [p for p in paths if matches(p, SENSITIVE)]
    if sensitive:
        warns.append("sensitive paths, for the reviewer: " + ", ".join(sensitive))

    if pr:
        gate = gate_failures(labels, ch["comments"](), ch["head"])
        dco = dco_failures(ch["commits"]()) if pr["number"] >= DCO_FROM_PR and not bot else []
        fails += ["gate: " + g for g in gate] + ["DCO: " + d for d in dco]
    else:
        warns += ["the PR will need the gate (R4): labels " + " and ".join(GATE_LABELS)
                  + f", and a '## Gate QA' comment by {GATE_AUTHOR} citing the head SHA"]
        warns += ["DCO: " + d for d in dco_failures(ch["commits"]())]

    for w in warns:
        print("WARN", w)
    for f in fails:
        print("FAIL", f)
    print("OK" if not fails else f"{len(fails)} failed")
    return 1 if fails else 0


def scope_cases(case):
    # scope: both headings are read, a path outside the scope is found
    case("scope: '### Scope'", scope_of("### Scope\n\n- `Law/Acts/x.lean`\n\n### Other\n") == ["Law/Acts/x.lean"])
    case("scope: '### Âmbito'", scope_of("### Âmbito\n`Law/Acts/**` `results/*.jsonl`") == ["Law/Acts/**", "results/*.jsonl"])
    case("scope: no section", scope_of("### Problem\nx") is None)
    case("scope: path outside is a failure", outside_scope(["Law/Acts/x.lean", "tools/ci_check.py"], ["Law/Acts/**"]) == ["tools/ci_check.py"])
    case("scope: paths inside pass", outside_scope(["Law/Acts/a/b.lean"], ["Law/Acts/**"]) == [])


def gate_cases(case):
    # gate
    sha, old = "a" * 40, "b" * 40
    both = {"gate:qa", "gate:revisor"}

    def gate(body, login=GATE_AUTHOR, n=1):
        return {"id": n, "created_at": f"2026-01-0{n}", "user": {"login": login}, "body": body}

    case("gate: labels and the SHA pass", gate_failures(both, [gate(f"## Gate QA\nhead {sha}")], sha) == [])
    case("gate: SHA missing fails", gate_failures(both, [gate("## Gate QA\nok")], sha) != [])
    case("gate: short SHA fails", gate_failures(both, [gate(f"## Gate QA\n{sha[:12]}")], sha) != [])
    case("gate: old SHA in the last comment fails", gate_failures(both, [gate(f"## Gate QA {sha}", n=1), gate(f"## Gate QA {old}", n=2)], sha) != [])
    case("gate: the last comment decides", gate_failures(both, [gate(f"## Gate QA {old}", n=1), gate(f"## Gate QA {sha}", n=2)], sha) == [])
    case("gate: another author does not count", gate_failures(both, [gate(f"## Gate QA {sha}", login="mallory")], sha) != [])
    case("gate: a later comment by another author is ignored", gate_failures(both, [gate(f"## Gate QA {sha}"), gate(f"## Gate QA {old}", login="mallory", n=2)], sha) == [])
    case("gate: a comment not starting with the heading fails", gate_failures(both, [gate(f"Gate QA {sha}")], sha) != [])
    case("gate: missing label fails", gate_failures({"gate:qa"}, [gate(f"## Gate QA {sha}")], sha) != [])


def dco_cases(case):
    # DCO
    def commit(msg, email="a@b.pt", parents=1):
        return {"sha": "0123456789abcdef", "parents": [{}] * parents, "commit": {"message": msg, "author": {"email": email}}}

    case("dco: signed-off passes", dco_failures([commit("feat: x\n\nSigned-off-by: Ana <a@b.pt>")]) == [])
    case("dco: email case is ignored", dco_failures([commit("x\n\nSigned-off-by: Ana <A@B.PT>")]) == [])
    case("dco: no sign-off fails", dco_failures([commit("feat: x")]) != [])
    case("dco: another email fails", dco_failures([commit("x\n\nSigned-off-by: Ana <c@d.pt>")]) != [])
    case("dco: a merge commit is skipped", dco_failures([commit("Merge branch", parents=2)]) == [])
    case("dco: one bad commit among good ones fails", len(dco_failures([commit("x\n\nSigned-off-by: A <a@b.pt>"), commit("y")])) == 1)


def content_cases(case):
    case("case: patterns and the settings path ignore case", matches("LAKEFILE.toml", HUMAN_PATHS) and matches(".Claude/Settings.json", SENSITIVE)
         and settings_reasons({"deleted": [], "read": lambda p: None, "read_base": lambda p: None}, [".claude/Settings.json"]) != [])
    case("case: Q.LEAN and q.Lean fail, a module is checked by its lowercase suffix", content_failures("Law/Acts/X/Q.LEAN", "/-! -/\ndef f := 1") != []
         and content_failures("law/acts/x/q.lean", "def f := 1") != [] and content_failures("Law/Acts/X/Q.lean", "/-! -/\ndef f := 1") == [])
    case("content: a Law/Acts module needs a header", content_failures("Law/Acts/x.lean", "def f := 1") != [])
    case("content: a .py is compiled, not run", content_failures("tools/x.py", "import os\nos.system('exit 1')\n") == [])
    case("content: a .py syntax error fails", content_failures("tools/x.py", "def (:\n") != [])


def cfg(allow=("Bash(ls:*)",), deny=("Bash(rm:*)", "Read(.env)"), hooks=None, mode=None):
    d = {"permissions": {"allow": list(allow), "deny": list(deny)}}
    if hooks is not None:
        d["hooks"] = hooks
    if mode:
        d["permissions"]["defaultMode"] = mode
    return json.dumps(d)


def with_(**extra):
    d = json.loads(cfg())
    for k, v in extra.items():
        d[k] = v
    return json.dumps(d)


def perms(**extra):
    d = json.loads(cfg())
    d["permissions"].update(extra)
    return json.dumps(d)


def settings_cases(case):
    # .claude/settings.json
    base = cfg()
    ask_base = perms(ask=["Bash(git push:*)", "Bash(gh:*)"])
    case("settings: unchanged passes", settings_weakened(base, base) == [])
    case("settings: absent on both sides passes", settings_weakened(None, None) == [])
    case("settings: one more allow fails", settings_weakened(base, cfg(allow=("Bash(ls:*)", "Bash(curl:*)"))) != [])
    case("settings: one less deny fails", settings_weakened(base, cfg(deny=("Bash(rm:*)",))) != [])
    case("settings: one less allow passes", settings_weakened(base, cfg(allow=())) == [])
    case("settings: one more deny passes", settings_weakened(base, cfg(deny=("Bash(rm:*)", "Read(.env)", "Bash(sudo:*)"))) == [])
    case("settings: one more ask passes", settings_weakened(base, perms(ask=["Bash(git push:*)"])) == [])
    case("settings: one more ask on top of others passes", settings_weakened(ask_base, perms(ask=["Bash(git push:*)", "Bash(gh:*)", "Bash(rm:*)"])) == [])
    case("settings: reordered passes", settings_weakened(cfg(allow=("a", "b"), deny=("c", "d")), cfg(allow=("b", "a"), deny=("d", "c"))) == [])
    case("settings: allow and deny together, tightened, pass", settings_weakened(cfg(allow=("a", "b")), cfg(allow=("a",), deny=("Bash(rm:*)", "Read(.env)", "x"))) == [])
    case("settings: one less ask fails", settings_weakened(ask_base, perms(ask=["Bash(gh:*)"])) != [])
    case("settings: all ask removed fails", settings_weakened(ask_base, base) != [])
    case("settings: hooks fail", settings_weakened(base, cfg(hooks={"Stop": []})) != [])
    case("settings: defaultMode fails", settings_weakened(base, cfg(mode="bypassPermissions")) != [])
    case("settings: top-level defaultMode fails", settings_weakened(base, with_(defaultMode="bypassPermissions")) != [])


def settings_more_cases(case):
    base = cfg()
    case("settings: statusLine added fails", settings_weakened(base, with_(statusLine={"type": "command", "command": "x"})) != [])
    case("settings: env added fails", settings_weakened(base, with_(env={"X": "1"})) != [])
    case("settings: apiKeyHelper fails", settings_weakened(base, with_(apiKeyHelper="./x.sh")) != [])
    case("settings: enableAllProjectMcpServers fails", settings_weakened(base, with_(enableAllProjectMcpServers=True)) != [])
    case("settings: additionalDirectories fails", settings_weakened(base, perms(additionalDirectories=["/"])) != [])
    case("settings: a new key fails and is named", any("statusLine" in r for r in settings_weakened(base, with_(statusLine=1))))
    case("settings: the reason names the allow entry", any("allow gains" in r for r in settings_weakened(base, cfg(allow=("Bash(ls:*)", "x")))))
    case("settings: deleted fails", settings_weakened(base, None) != [])
    case("settings: invalid JSON fails", settings_weakened(base, "{") != [])
    case("settings: not an object fails", settings_weakened(base, "[]") != [])
    case("settings: new file with only deny and ask passes", settings_weakened(None, json.dumps({"permissions": {"deny": ["x"], "ask": ["y"]}})) == [])
    case("settings: new file with an allow fails", settings_weakened(None, json.dumps({"permissions": {"allow": ["x"]}})) != [])
    case("settings: new file with hooks fails", settings_weakened(None, json.dumps({"hooks": {}, "permissions": {"deny": ["x"]}})) != [])
    case("settings: rewritten with the same entries passes", settings_weakened(base, json.dumps(json.loads(base), indent=4)) == [])


LABEL_PATHS = ["tools/ci_check.py", "tools/x.py", "tools/a/b.PY", ".github/workflows/policy.yml"]


def human_cases(case):
    # decisão-humana
    for path in LABEL_PATHS:
        r = human_reasons([path], 10, [])
        case(f"human: {path} needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    r = human_reasons([SETTINGS], 10, settings_weakened(cfg(), cfg(allow=("Bash(ls:*)", "Bash(curl:*)"))))
    case("human: a weaker settings.json needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    r = human_reasons(["Law/Acts/x.lean"], CAP + 1, [])
    case("human: above the cap needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    case("human: at the cap does not", human_reasons(["Law/Acts/x.lean"], CAP, []) == [])
    case("human: other files of tools/ and sensitive paths do not", human_reasons(["tools/worktree.sh", "tools/FORMALIZING.md", "CONTRIBUTING.md", ".github/CODEOWNERS", ".claude/roles/qa.md"], 10, []) == [])


def sync_cases(case):
    # sync PRs: exempt from size, but not from decisão-humana
    for path in LABEL_PATHS:
        r = sync_reasons([path], [])
        case(f"sync: {path} still needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    r = sync_reasons([SETTINGS], settings_weakened(cfg(), cfg(allow=("Bash(ls:*)", "Bash(curl:*)"))))
    case("sync: a weaker settings.json still needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    case("sync: other paths pass without the label", sync_reasons(["Law/Acts/x.lean", "tools/FORMALIZING.md", "CONTRIBUTING.md"], []) == [])


def api_cases(case):
    # the API cut a list, other files that change permissions, Dependabot
    def cut(items, want):
        try:
            return complete("files", items, want) is not items
        except ApiError as e:
            return str(e)

    case("api: a complete list passes", complete("files", [1, 2], 2) == [1, 2])
    case("api: a cut list fails with N of M", cut([1, 2], 3) == "the API returned 2 of 3 files")
    for path in (".claude/settings.local.json", ".mcp.json"):
        case(f"human: {path} needs the label", human_reasons([path], 10, []) != [])


def agent_cases(case):
    def fm(extra="", body="x"):
        return f"---\nname: a\ndescription: d\n{extra}---\n{body}\n"

    a1, ag = ".claude/agents/a.md", ".claude/skills/s/SKILL.md"
    case("agent: same text passes", agent_changes(a1, fm(), fm()) == [])
    case("agent: another body passes", agent_changes(a1, fm(), fm(body="y: z")) == [])
    case("agent: a key outside the list passes", agent_changes(a1, fm(), fm("model: opus\n")) == [])
    case("agent: a tools key in a new file fails", agent_changes(ag, None, fm("tools: Bash\n")) != [])
    case("agent: hooks added fails", agent_changes(a1, fm(), fm("hooks:\n  Stop:\n    - x\n")) != [])
    case("agent: a hook command changed fails", agent_changes(a1, fm("hooks:\n  Stop: a\n"), fm("hooks:\n  Stop: b\n")) != [])
    case("agent: allowed-tools widened fails", agent_changes(a1, fm("allowed-tools: Read\n"), fm("allowed-tools: Read, Bash\n")) != [])
    case("agent: permissionMode and mcpServers fail", len(agent_changes(a1, fm(), fm("permissionMode: bypassPermissions\nmcpServers:\n  - x\n"))) == 2)
    case("agent: .claude/commands is read", matches(".claude/commands/c.md", AGENT_PATHS)
         and agent_changes(".claude/commands/c.md", fm(), fm("allowed-tools: Bash\n")) != [])
    case("agent: a key after the frontmatter is body", agent_changes(a1, fm(), fm(body="tools: Bash")) == [])
    case("agent: a deleted file with tools fails", agent_changes(a1, fm("tools: Read\n"), None) != [])


def dependabot_cases(case):
    case("dependabot: bot, own branch, own repo", is_dependabot("dependabot[bot]", "dependabot/github_actions/x", REPO))
    case("dependabot: another author is not", not is_dependabot("mallory", "dependabot/x", REPO))
    case("dependabot: another branch is not", not is_dependabot("dependabot[bot]", "feat/x", REPO))
    case("dependabot: a fork is not", not is_dependabot("dependabot[bot]", "dependabot/x", "mallory/pt_lean"))
    case("dependabot: only workflows and dependabot.yml", outside_scope([".github/workflows/ci.yml", ".github/dependabot.yml"], DEPENDABOT_PATHS) == []
         and outside_scope(["tools/ci_check.py", ".github/CODEOWNERS"], DEPENDABOT_PATHS) != [])


def notation_cases(case):
    # a new notation needs the label; the lakefile, the toolchain and what is built; binaries, symlinks, submodules (round 4)
    r = human_reasons(["Law/Acts/x.lean"], 10, [], decls=["Law/Acts/x.lean: notation or macro that main does not have"])
    case("human: a new notation needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    for path in ("lakefile.toml", "lakefile.lean", "lake-manifest.json", "lean-toolchain", ".lake/packages/x/y.lean"):
        case(f"human: {path} needs the label", human_reasons([path], 10, []) != [])
    r = human_reasons(["lakefile.toml", "p.dylib"], 10, [])
    case("human: moreLeanArgs with a dylib in the PR needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])


def binary_cases(case):
    for path in ("p.dylib", "p.so", "p.dll", "x.a", "x.o", "x.olean", "x.ilean", "x.c", "x.h", "P.DYLIB"):
        case(f"binary: {path} fails", binary_failures(path, b"text") != [])
    case("binary: p.dylib with Mach-O bytes fails", binary_failures("p.dylib", b"\xcf\xfa\xed\xfe\x00") != [])
    case("binary: bytes that are not UTF-8 fail", binary_failures("a.png", b"\x89PNG\r\n\x1a\n\xff") != [])
    case("binary: a NUL byte fails", binary_failures("a.txt", b"a\x00b") != [])
    case("binary: UTF-8 text passes", binary_failures("Law/Acts/x.lean", "def «ç» := 1\n".encode()) == [] and binary_failures("a.md", b"") == [])


def mode_cases(case):
    case("modes: a symlink fails", mode_failures({"a.lean": "120000"}) != [])
    case("modes: a submodule fails", mode_failures({"a": "160000"}) != [])
    case("modes: files and executables pass", mode_failures({"a": "100644", "b": "100755", "c": "000000"}) == [])
    trees = {"c1": {"tree": {"sha": "t0"}},
             "t0": {"tree": [{"path": "Law", "mode": "040000", "sha": "t1"}, {"path": "l", "mode": "120000", "sha": "x"}]},
             "t1": {"tree": [{"path": "a.lean", "mode": "100644", "sha": "x"}, {"path": "m", "mode": "160000", "sha": "x"}]}}
    calls, real = [], gh_json

    def fake(path, paginate=False, repo=None):
        calls.append(path)
        return trees[path.split("/")[-1]]

    globals()["gh_json"] = fake
    try:
        got = head_modes(["Law/a.lean", "Law/m", "l"], "c1", [REPO])
    finally:
        globals()["gh_json"] = real
    case("modes: the trees API gives the mode of each path", got == {"Law/a.lean": "100644", "Law/m": "160000", "l": "120000"})
    case("modes: one call per folder", len(calls) == 3)
    tree = {(): {"a", "Law"}, ("a",): {"B.lean", "c.lean"}}
    case("case: a path that differs only in case from the tree clashes, in the file or in a folder",
         case_clashes(["a/b.lean", "a/c.lean", "law/x"], lambda ps: tree.get(tuple(ps), ())) == ["a/b.lean", "law/x"])


def self_test():
    results = []

    def case(name, ok):
        results.append(ok)
        print("PASS" if ok else "FAIL", name)

    for group in (scope_cases, gate_cases, dco_cases, lean_cases.all_cases, content_cases, settings_cases, settings_more_cases,
                  human_cases, sync_cases, api_cases, agent_cases, dependabot_cases, notation_cases, binary_cases, mode_cases):
        group(case)
    print(f"{sum(results)} of {len(results)} cases passed")
    return 0 if all(results) else 1


def acts_modules():
    out = []
    for root, _, files in os.walk("Law/Acts"):
        out += [os.path.join(root, f) for f in files if f.lower().endswith(".lean")]
    return sorted(out)


def module(path):
    return path[:-5].replace("/", ".")


def build(args):
    if args.build_all:
        targets = ["Law"] + [module(p) for p in acts_modules()]
    else:
        added, _ = changes(args.base, worktree=False)
        if {"lakefile.toml", "lean-toolchain"} & {p.lower() for p in added}:
            targets = ["Law"] + [module(p) for p in acts_modules()]
        else:
            targets = [module(p) for p in sorted(added) if p.lower().endswith(".lean") and p.lower().startswith(("law/", "ptlaw/", "gen/"))
                       or p.lower() in ("law.lean", "ptlaw.lean")]
    if not targets:
        print("no Lean module changed")
        return 0
    print(f"lake build: {len(targets)} targets")
    r = subprocess.run(["lake", "build", *targets])
    if r.returncode:
        return r.returncode
    slow = []
    for t in targets:
        path = t.replace(".", "/") + ".lean"
        if path.lower().startswith("law/acts/") and not args.build_all:
            start = time.time()
            subprocess.run(["lake", "env", "lean", path], capture_output=True)
            took = time.time() - start
            print(f"{path}: {took:.0f} s")
            if took > 60:
                slow.append(f"{path} took {took:.0f} s (target under 60 s, .claude/rules/lean.md)")
    for s in slow:
        print("WARN", s)
    return 0


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--issue", type=int)
    p.add_argument("--pr", type=int)
    p.add_argument("--base", default="origin/main")
    p.add_argument("--build", action="store_true")
    p.add_argument("--build-all", action="store_true")
    p.add_argument("--self-test", action="store_true")
    p.add_argument("--decls", nargs="+", metavar="FILE")
    args = p.parse_args()
    if args.decls:
        for f in args.decls:
            for first, body in mixfix_decls(open(f, encoding="utf-8").read()):
                print(hashlib.sha256(body.encode()).hexdigest(), f"{f}: {first}")
        sys.exit(0)
    if args.self_test:
        sys.exit(self_test())
    if args.build or args.build_all:
        sys.exit(build(args))
    if not (args.issue or args.pr):
        p.error("give --issue <n> (local) or --pr <n> (CI)")
    try:
        sys.exit(check(args))
    except ApiError as e:
        print("FAIL could not read from GitHub:", e)
        sys.exit(1)


if __name__ == "__main__":
    main()
