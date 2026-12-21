"""The rules about a PR as a whole: size, the gate, the DCO, decisão-humana, .claude/settings.json and the permissions of
agents and skills, Dependabot. Pure functions, exercised by --self-test."""
import json, os, re

from .files import matches

REPO = os.environ.get("GITHUB_REPOSITORY", "dcosta500/pt_lean")
UPSTREAM = "luistodobom/pt_lean"             # the original project, whose main a sync PR brings in
SENSITIVE = ["CLAUDE.md", "CHARTER.md", "CONTRIBUTING.md", ".claude/**", ".github/**", "tools/ci_check.py",
             "tools/cicheck/**", "tools/worktree.sh", "lakefile.toml", "lean-toolchain", "LICENSE"]
CAP = 1500                                   # added lines, .claude/processo.md part 1, section "Size"
UNCAPPED = ["results/triage/**"]
GATE_AUTHOR = "dcosta500"                    # the only author whose '## Gate QA' comment counts
GATE_LABELS = ("gate:qa", "gate:revisor")
HUMAN = "decisão-humana"                     # set by the coordinator after the human's yes
DCO_FROM_PR = 7                              # PRs from #7 on (the PR of issue #5 is #6)
SETTINGS = ".claude/settings.json"
HUMAN_PATHS = ["tools/**/*.py", ".github/workflows/**", ".claude/settings.local.json", ".mcp.json", "lakefile.toml",
               "lakefile.lean", "lake-manifest.json", "lean-toolchain", ".lake/**"]
AGENT_PATHS = [".claude/agents/**/*.md", ".claude/skills/**/*.md", ".claude/commands/**/*.md"]
AGENT_KEYS = ("hooks", "allowed-tools", "tools", "permissionMode", "mcpServers")   # frontmatter keys that grant power
DEPENDABOT_PATHS = [".github/workflows/**", ".github/dependabot.yml"]
SIGNED_OFF = re.compile(r"^Signed-off-by:[ \t]*(.+?)[ \t]*<([^<>\s]+)>[ \t\r]*$", re.M | re.I)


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


def split_settings(cfg):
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


def rest_reasons(brest, hrest):
    """The keys other than the three permission lists: any difference needs the human."""
    reasons = []
    for key in sorted(set(brest) | set(hrest)):
        if key == "permissions" and isinstance(brest.get(key), dict) and isinstance(hrest.get(key), dict):
            bp, hp = brest[key], hrest[key]
            reasons += [f"permissions.{k} changed" for k in sorted(set(bp) | set(hp)) if bp.get(k) != hp.get(k)]
        elif brest.get(key) != hrest.get(key):
            reasons.append(f"{key} changed")
    return reasons


def list_reasons(blists, hlists):
    """The three permission lists: more allow entries, or fewer deny or ask entries (as sets), need the human."""
    reasons = []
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

    (brest, blists), (hrest, hlists) = split_settings(b), split_settings(h)
    return rest_reasons(brest, hrest) + list_reasons(blists, hlists)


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


def human_reasons(paths, settings, agents=(), decls=()):
    """R6 and R7: what needs the label decisão-humana (decls: the notations and macros that main does not have)."""
    reasons = [f"{s} in {SETTINGS}" for s in settings] + list(agents) + list(decls)
    changed = [p for p in paths if matches(p, HUMAN_PATHS)]
    if changed:
        reasons.append("changes the verification: " + ", ".join(changed))
    return reasons


def size_failures(size):
    """The cap on the added lines: a failure that the label does not lift, the PR is split."""
    return [] if size <= CAP else [f"{size} added lines, above the cap of {CAP}: split the PR (the label {HUMAN} does not lift it)"]


def is_dependabot(login, branch, head_repo):
    return login == "dependabot[bot]" and branch.startswith("dependabot/") and head_repo == REPO


def is_sync(login, branch, head_repo):
    """A sync PR: a fork cannot claim the exemption just by naming its branch sync/..."""
    return login == GATE_AUTHOR and branch.startswith("sync/") and head_repo == REPO


def human_needed(reasons, labels):
    return [] if HUMAN in labels else reasons
