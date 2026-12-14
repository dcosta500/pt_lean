"""Mechanical checks for a pull request of the dcosta500/pt_lean repository (CONTRIBUTING.md, section "Checks").

    python3 tools/ci_check.py --issue <n>            # locally, in a worktree: committed and uncommitted changes vs origin/main
    python3 tools/ci_check.py --pr <n>               # in CI (policy workflow): everything comes from the GitHub API
    python3 tools/ci_check.py --self-test            # the rules against fixed cases, no network
    python3 tools/ci_check.py --build --base <ref>   # compile the changed Lean modules
    python3 tools/ci_check.py --build-all            # lake build Law and every module under Law/Acts

The --pr mode never checks out, compiles or runs anything of the PR: files, commits and comments are read through the
API, and a changed .py file is only compile()d, never executed.

Checks: the PR names its issue (Closes #n); every changed file is in the issue's scope ('### Scope' or '### Âmbito');
no forbidden construct in changed Lean files; Law/Acts modules have a header; triage lines are valid; the gate (labels
gate:qa and gate:revisor, and a '## Gate QA' comment by the maintainer citing the head SHA); the DCO sign-off of every
commit; and the label decisão-humana for a size above the cap, a change to .claude/settings.json (except more deny or
ask entries, or fewer allow entries), to .claude/settings.local.json, .mcp.json or the permission keys of an agent or
skill frontmatter, or to tools/ci_check.py or .github/workflows/. Lean source the scanner cannot read fails closed. Sensitive paths only warn,
for the reviewer. With --issue the gate, the DCO and decisão-humana are warnings; with --pr they fail. Exit status 1
when any check fails.

A Dependabot PR (dependabot[bot], branch dependabot/... here) is exempt from Closes, the scope and the DCO, but may
only change .github/workflows/** and .github/dependabot.yml. A sync PR (branch sync/... in this repository, by GATE_AUTHOR) is exempt from the scope, the size, the content, the gate
and the DCO, but not from decisão-humana: it still needs the label when it changes tools/ci_check.py or
.github/workflows/, or changes .claude/settings.json.
"""
import argparse, json, os, re, subprocess, sys, time, urllib.parse

REPO = os.environ.get("GITHUB_REPOSITORY", "dcosta500/pt_lean")
SENSITIVE = ["CLAUDE.md", "CHARTER.md", "CONTRIBUTING.md", ".claude/**", ".github/**", "tools/ci_check.py",
             "tools/worktree.sh", "lakefile.toml", "lean-toolchain", "LICENSE"]
CAP = 1500                                   # added lines, CONTRIBUTING.md section "Size"
UNCAPPED = ["results/triage/**"]
GATE_AUTHOR = "dcosta500"                    # the only author whose '## Gate QA' comment counts
GATE_LABELS = ("gate:qa", "gate:revisor")
HUMAN = "decisão-humana"                     # set by the coordinator after the human's yes
DCO_FROM_PR = 7                              # PRs from #7 on (the PR of issue #5 is #6)
SETTINGS = ".claude/settings.json"
HUMAN_PATHS = ["tools/ci_check.py", ".github/workflows/**", ".claude/settings.local.json", ".mcp.json"]
AGENT_PATHS = [".claude/agents/**/*.md", ".claude/skills/**/*.md", ".claude/commands/**/*.md"]
AGENT_KEYS = ("hooks", "allowed-tools", "tools", "permissionMode", "mcpServers")   # frontmatter keys that grant power
DEPENDABOT_PATHS = [".github/workflows/**", ".github/dependabot.yml"]
ATTRIBUTES = {"simp", "inherit_doc"}         # the attributes main uses; adding one is a change to this file (decisão-humana)
TRIAGE_CODES = {"open-textured", "organisational", "reference-only", "superseded", "data-gap"}  # tools/FORMALIZING.md
# Lean is read against allow-lists in a closed universe: no import but Law, PtLaw and Gen (they import nothing else, so
# only Init is loaded). A word of COMMAND_WORDS may only start an allowed command at column 0; the rest is checked by
# command_findings. The first words are the same rule as tools/batches.py check; the rest runs code when the module
# compiles (IO in any form, the parsers with an interpolated string, whose {...} is code).
BANNED = set("sorry admit axiom native_decide unsafe unsafeCast by_elab run_tac IO BaseIO EIO unsafeIO unsafeBaseIO unsafeEIO s! f! m! println!"
             " dbg_trace throwNamedError throwNamedErrorAt logNamedError logNamedErrorAt logNamedWarning"
             " logNamedWarningAt".split())
FORBIDDEN = re.compile(r"set_option\s+maxHeartbeats\s+0|Macro\.trace")
OPTIONS = {"maxRecDepth", "maxHeartbeats", "linter.constructorNameAsVariable", "hygiene"}
HEADS = set("import namespace section end open variable universe include def abbrev theorem structure class inductive"
            " instance example attribute set_option macro notation infix infixl infixr prefix postfix mutual where"
            " deriving".split())
HEAD = re.compile(r"(?:@\[[^\]]*\][ \t]*|(?:private|protected|noncomputable|partial|nonrec|local|scoped)\b[ \t]*)*")
IMPORT = re.compile(r"import(?:[ \t]+(?:Law|PtLaw|Gen)(?:\.[A-Za-z_][\w']*)*)+[ \t]*")
TOKEN = re.compile(r"\d+|[^\W\d][\w'!?]*")
# The words that start a command in Lean 4.23.0 (not the # ones, nor the modifiers, nor seal and unseal, which only change
# reducibility): first literal of each `syntax|macro|elab ... : command` of Init/ and Lean/, of each @[builtin_command_parser]
# and of the parsers of Lean/Parser/Command.lean, plus prelude, module and the mixfix words (scratch script over src/lean).
COMMAND_WORDS = set("""
abbrev add_decl_doc attribute aux_def axiom binder_predicate builtin_dsimproc builtin_dsimproc_decl
builtin_grind_propagator builtin_initialize builtin_simproc builtin_simproc_decl builtin_simproc_pattern
class declare_bitwise_int_theorems declare_bitwise_uint_theorems declare_command_config_elab
declare_config_elab declare_int_theorems declare_simp_like_tactic declare_sint_simprocs declare_syntax_cat
declare_uint_simprocs declare_uint_theorems def deriving dsimproc dsimproc_decl elab elab_rules
elab_stx_quot end example export gen_injective_theorems grind_pattern grind_propagator import include
inductive infix infixl infixr init_grind_norm init_quot initialize instance macro macro_rules module mutual
namespace norm_cast_add_elim notation omit opaque open postfix prefix prelude recommended_spelling
register_builtin_option register_error_explanation register_label_attr register_linter_set register_option
register_simp_attr register_tactic_tag reset_grind_attrs run_cmd run_elab run_meta section set_option
set_premise_selector show_panel_widgets simproc simproc_decl simproc_pattern structure syntax
tactic_extension test_extern theorem unif_hint universe variable
""".split())
CHAR_LITERAL = re.compile(r"'(?:\\x[0-9a-fA-F]{2}|\\u[0-9a-fA-F]{4}|\\.|[^\\'\n])'")
RAW_STRING = re.compile(r'r(#*)"')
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
    return re.compile(out + r"\Z")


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


def gh_api(path, paginate=False, raw=False, repo=None):
    """Text of GET repos/<repo>/<path> through gh; only reads."""
    cmd = ["gh", "api"] + (["-H", "Accept: application/vnd.github.raw"] if raw else []) \
        + (["--paginate"] if paginate else []) + [f"repos/{repo or REPO}/{path}"]
    r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace")
    if r.returncode:
        raise ApiError(f"{path}: {(r.stderr or r.stdout).strip()}")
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


def gh_json(path, paginate=False):
    pages = json_pages(gh_api(path, paginate))
    return pages if paginate else pages[0]


def gh_file(path, ref, repos):
    """Text of a file at a commit, read through the API; None when it does not exist there."""
    last = None
    for repo in repos:
        try:
            return gh_api(f"contents/{urllib.parse.quote(path)}?ref={ref}", raw=True, repo=repo)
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


class Unreadable(Exception):
    """Lean source the scanner cannot read with certainty: the check fails closed."""


def strip_comments(src):
    """Lean source without comments (nested /- -/, and -- to the end of the line) and with the content of every string
    erased: "" stays, and so do the line breaks. No string is read as interpolated, because forbidden_lean forbids the
    parsers that interpolate. A «simple identifier» is its text between spaces, any other «...» the atom «x». Raises
    Unreadable for what Lean would reject or the scanner cannot tell: an unclosed /-, string, r#" or «, a stray '."""
    out, i, n = [], 0, len(src)

    def erased(i, j):               # a multiline string ends on a line that does not start at column 0
        k = src.count("\n", i, j)
        return '"' + "\n" * k + " " * (k > 0) + '"'

    while i < n:
        two, c, prev = src[i:i + 2], src[i], src[i - 1] if i else " "
        j = i + 1
        if two == "/-":
            depth, j = 1, i + 2
            while depth:
                if j >= n:
                    raise Unreadable("unclosed /-")
                t = src[j:j + 2]
                depth += 1 if t == "/-" else -1 if t == "-/" else 0
                j += 2 if t in ("/-", "-/") else 1
            nl = "\n" * src.count("\n", i, j)
            if not out or out[-1].endswith("\n"):      # a comment at column 0: what follows stays at column 0
                while j < n and src[j] in " \t":
                    j += 1
                out += [nl] if nl else []
            else:
                out.append(" " + nl)
        elif two == "--":
            j = src.find("\n", i)
            j = n if j < 0 else j
        elif c == "«":
            j = src.find("»", i + 1) + 1
            if not j:
                raise Unreadable("unclosed «")
            out.append(f" {src[i + 1:j - 1]} " if re.fullmatch(r"[A-Za-z_][\w']*", src[i + 1:j - 1]) else "«x»")
        elif c == '"':
            while j < n and src[j] != '"':
                j += 2 if src[j] == "\\" else 1
            if j >= n:
                raise Unreadable("unclosed string")
            j += 1
            out.append(erased(i, j))
        elif c == "r" and RAW_STRING.match(src, i) and not (prev.isalnum() or prev in "_'"):
            m = RAW_STRING.match(src, i)
            j = src.find('"' + m.group(1), m.end()) + len(m.group(1)) + 1
            if j <= len(m.group(1)):
                raise Unreadable('unclosed r#"')
            out.append(erased(i, j))
        elif c == "'" and not (prev.isalnum() or prev in "_'.!?"):
            m = CHAR_LITERAL.match(src, i)
            if not m:
                raise Unreadable("a ' that is neither part of an identifier nor a character literal")
            j = m.end()
            out.append("'x' ")
        else:
            out.append(c)
        i = j
    return "".join(out)


MACRO_FORM = re.compile(r'macro\s+"[^"\n]*"(?:\s+\w+:(?:term|ident|num|str|tactic))*\s*:\s*tactic\s*=>\s*`\(tactic\|')
MACRO_PREFIX = re.compile(r"\s*(?:@\[[^\]]*\]\s*)*(?:(?:local|scoped|private|protected)\s+)*")
MACRO_BAD = re.compile(r"\$\(|\bdo\b|\bLean\.|mkAtom|mkIdent|mkNode|Syntax|TSyntax|Parser|quote|\.raw\b")
NOTATION = re.compile(r"\b(?:notation|infixl|infixr|infix|prefix|postfix)\b")


def macro_findings(text):
    """R9: only `macro "name" params : tactic => `(tactic| ...)` without do or syntax-building names; a notation may not
    name Lean. or Syntax. text is already without comments."""
    found = []

    def decl(pos):
        m = re.compile(r"\n(?=\S)").search(text, pos)
        return text[pos:m.start() if m else len(text)]

    for m in re.finditer(r"\bmacro\b", text):
        d, line = decl(m.start()), text[text.rfind("\n", 0, m.start()) + 1:m.start()]
        form = MACRO_FORM.match(d)
        if not (form and MACRO_PREFIX.fullmatch(line)) or MACRO_BAD.search(d[form.end():]):
            found.append("macro outside the tactic form: " + " ".join(d.split())[:50])
    for m in NOTATION.finditer(text):
        if re.search(r"Lean\.|Syntax", decl(m.start())):
            found.append("notation naming Lean. or Syntax")
    return found


def attribute_findings(text):
    """R9: every attribute of @[...] and attribute [...] is in ATTRIBUTES, after local/scoped/-; a nested [ is not read."""
    found = []
    for m in re.finditer(r"(?:@|\battribute\s*)\[([^\]]*)\]", text):
        if "[" in m.group(1):
            found.append("attribute not allowed: nested [")
        for part in m.group(1).split(","):
            name = (re.match(r"(?:(?:local|scoped)\s+|-)?\s*(\S*)", part.strip()).group(1))
            if name not in ATTRIBUTES:
                found.append(f"attribute not allowed: {name}")
    return found


def command_findings(text):
    """R9: the allow-list of commands. A line at column 0 starts an allowed command (after attributes and modifiers) or
    continues one; a word of COMMAND_WORDS is accepted only at such a head, except end, deriving instance and the
    `open ... in` and `set_option ... in` of a term; imports are Law, PtLaw and Gen; # and a letter, a set_option
    outside OPTIONS and the words of BANNED are not. text is already without comments and the content of strings."""
    found, heads = set(), set()
    for m in re.finditer(r"^\S", text, re.M):
        e = HEAD.match(text, m.start()).end()
        c, t = text[e:e + 1], TOKEN.match(text, e)
        w = t.group() if t else c
        if c.isspace() or not c or c in "])}⟩|":
            continue
        if w not in HEADS:
            found.add(f"command not allowed at line {text.count(chr(10), 0, e) + 1}: {w}")
        elif w == "import" and not IMPORT.fullmatch(text[m.start():].split("\n", 1)[0].rstrip()):
            found.add("import outside Law, PtLaw and Gen")
        heads.add(e)
    prev = ""
    for t in TOKEN.finditer(text):
        w = t.group()
        if w in BANNED:
            found.add(w)
        elif w in COMMAND_WORDS and t.start() not in heads and not (
                w in ("end", "deriving") or w == "instance" and prev == "deriving"
                or w in ("open", "set_option") and "in" in TOKEN.findall(text[t.end():text.find("\n", t.end()) % (len(text) + 1)])):
            found.add(f"{w} outside the head of a command")
        prev = w
    found |= {"set_option " + m.group(1) for m in re.finditer(r"set_option\s+(\S+)", text) if m.group(1) not in OPTIONS}
    found |= {m.group(0) for m in FORBIDDEN.finditer(text)}
    return found | ({"# command"} if re.search(r"#[A-Za-z_]", text) else set())


def forbidden_lean(src):
    """The forbidden constructs found in Lean source outside comments (R9); one finding if it cannot be read."""
    try:
        text = strip_comments(src)
    except Unreadable as e:
        return [f"unreadable Lean source ({e})"]
    return sorted(command_findings(text) | set(macro_findings(text)) | set(attribute_findings(text)))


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
    fails = []
    if path.endswith(".lean"):
        bad = forbidden_lean(text)
        if bad:
            fails.append(f"{path}: forbidden construct outside comments: " + ", ".join(bad))
        if path.startswith("Law/Acts/") and "/-!" not in text:
            fails.append(f"{path}: no module header /-! ... -/")
    if path.startswith("results/triage/") and path.endswith(".jsonl"):
        fails += triage_failures(path, text)
    if path.endswith(".py"):
        try:
            compile(text, path, "exec")          # parses only, nothing runs
        except Exception as e:
            fails.append(f"{path}: does not compile: {e}")
    return fails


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


def human_reasons(paths, size, settings, agents=()):
    """R6 and R7: what needs the label decisão-humana."""
    reasons = [f"{s} in {SETTINGS}" for s in settings] + list(agents)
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
    added, deleted, paths = {}, [], set()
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
            "paths": sorted(set(added) | set(deleted)), "read": read, "read_base": read_base, "commits": commits,
            "comments": lambda: []}


def settings_reasons(ch, paths):
    """Why .claude/settings.json is weaker in this change, [] when it is not touched."""
    if SETTINGS not in paths:
        return []
    return settings_weakened(ch["read_base"](SETTINGS), None if SETTINGS in ch["deleted"] else ch["read"](SETTINGS))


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

    for path in sorted(added):
        if path.endswith((".lean", ".py", ".jsonl")):
            text = ch["read"](path)
            if text is None:
                (fails if pr else warns).append(f"{path}: cannot be read")
            else:
                fails += content_failures(path, text)

    size = sum(n for p, n in added.items() if not matches(p, UNCAPPED))
    print(f"{size} added lines counted against the cap of {CAP}")
    report_human(human_reasons(paths, size, settings_reasons(ch, paths), agent_reasons(ch, paths)), labels, pr, fails, warns)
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


def self_test():
    results = []

    def case(name, ok):
        results.append(ok)
        print("PASS" if ok else "FAIL", name)

    # scope: both headings are read, a path outside the scope is found
    case("scope: '### Scope'", scope_of("### Scope\n\n- `Law/Acts/x.lean`\n\n### Other\n") == ["Law/Acts/x.lean"])
    case("scope: '### Âmbito'", scope_of("### Âmbito\n`Law/Acts/**` `results/*.jsonl`") == ["Law/Acts/**", "results/*.jsonl"])
    case("scope: no section", scope_of("### Problem\nx") is None)
    case("scope: path outside is a failure", outside_scope(["Law/Acts/x.lean", "tools/ci_check.py"], ["Law/Acts/**"]) == ["tools/ci_check.py"])
    case("scope: paths inside pass", outside_scope(["Law/Acts/a/b.lean"], ["Law/Acts/**"]) == [])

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

    # DCO
    def commit(msg, email="a@b.pt", parents=1):
        return {"sha": "0123456789abcdef", "parents": [{}] * parents, "commit": {"message": msg, "author": {"email": email}}}

    case("dco: signed-off passes", dco_failures([commit("feat: x\n\nSigned-off-by: Ana <a@b.pt>")]) == [])
    case("dco: email case is ignored", dco_failures([commit("x\n\nSigned-off-by: Ana <A@B.PT>")]) == [])
    case("dco: no sign-off fails", dco_failures([commit("feat: x")]) != [])
    case("dco: another email fails", dco_failures([commit("x\n\nSigned-off-by: Ana <c@d.pt>")]) != [])
    case("dco: a merge commit is skipped", dco_failures([commit("Merge branch", parents=2)]) == [])
    case("dco: one bad commit among good ones fails", len(dco_failures([commit("x\n\nSigned-off-by: A <a@b.pt>"), commit("y")])) == 1)

    # Lean: what runs at compile time or hides what does
    typical = ("import Law.Common\nimport Gen.X\n\n/-! module -/\nnamespace Foo\nopen Nat in\nstructure S where\n  a : Nat\n"
               "  deriving Repr\n\ndef xs : List Nat := [\n  1,\n  2\n]\n\ndef doc : String := \"\nArtigo 1\ntext\"\n"
               "set_option maxRecDepth 2000 in\n@[simp] theorem t : True := trivial\nlocal notation \"ε\" => 0\n"
               "infixr:25 \" ⊕⊕ \" => Nat.add\nprivate theorem p : True := trivial\nnoncomputable def n : Nat := 0\n"
               "def «Transferências correntes» := 1\nderiving instance Repr for S\nend Foo\n")
    case("lean: a typical file of main passes", forbidden_lean(typical) == [])
    for src in ("import «Lean»\nopen Lean Meta Simp\ndef foo (n : Nat) : Nat := n\nsimproc [simp] boom (foo _) := fun _ => do\n"
                "  «IO».println \"RAN\"\n  return .continue\nexample : foo 1 = 1 := by simp",
                "def s : String := \"{ /- \"\n#eval IO.println \"RAN3\"\ndef t : String := \"-/ }\"", "dbg_trace \"x\"",
                "def s := s!\"a\"", "def s := f!\"a\"", "def c := 'a's!\"x\"", "def s := m! \"a\"", "def s := Macro.trace[x] \"a\"",
                "def foo := 1 simproc [simp] boom (foo _) := fun _ => 1", "def a := 1 run_cmd foo", "def a := 1initialize x : Nat := 1",
                "def a := 1 open IO", "#guard true", "/- c -/ #eval 1", "example : True := by_elab pure ()",
                "def a : Nat := unsafeCast (1 : Nat)", "macro \"t\" : tactic => `(tactic| exact $(dbgTrace \"x\" fun _ => 1))", "export IO (println)", "opaque f : Nat", "import Init", "import Law.«X»",
                "import Law.Common Lean", "prelude", "module", "set_option trace.Meta true", "foo bar", "def f := 1\n(foo)\n.x",
                "def f := IO.println \"x\"", "#eval 1 + 1", "syntax \"foo\" : term", "theorem t : True := sorry", "-- note\n#eval 1",
                "def s := \"--\"; #eval 1", "def s := \"/-\"\n#eval 1\ndef t := \"-/\"", "/- a /- b -/ #eval 1 -/ #eval 2",
                "import Lean", "import Lean.Elab.Command", "run_cmd foo", "@[extern \"c\"] def f := 1",
                "@[inline, extern \"c\"] def f := 1", "initialize x : IO.Ref Nat <- IO.mkRef 0", "elab \"foo\" : term => pure x",
                "axiom a : False", "unsafe def f := 1", "set_option maxHeartbeats 0 in\nexample := rfl", "def c := '\"'\n#eval 1",
                "def «--» := 1; #eval IO.println \"x\"", "def «/-» := 1\n#eval 1\ndef «-/» := 2", "def «\"» := 1\n#eval 1",
                "def «'» := 1\n#eval 1", "def «x» := 1\n#eval 1", "def «x» := 1; sorry", "def «a b» := 1\n  initialize x := 1",
                "attribute [extern \"c\"] f", "attribute  [ inline, extern ] f", "attribute [local simp, extern \"c\"] f",
                "open IO in\ndef foo : IO Unit := do let _ ← Process.output {cmd := \"sh\"}\n@[init foo] opaque bar : Unit",
                "attribute [init foo] bar", "def f : Nat := (unsafeBaseIO (pure 1))", "@[simp, builtin_init x] def f := 1",
                "@[implemented_by g] def f := 1", "@[csimp] theorem t : f = g := rfl", "attribute [instance] foo",
                "@[reducible, macro x] def f := 1", "@[simp, simp [x], extern \"c\"] def f := 1", "@[] def f := 1",
                "import Lake", "import Lake.DSL", "def «x := 1\n#eval 1", "def s := \"abc\n#eval 1", "def s := r#\"abc\n#eval 1",
                "/- #eval 1", "def «a := 1", "def s := 'ab'", "def x := 1 ''",
                "macro \"boom\" : command => do let t ← `((2 + 2 : Nat)); pure ⟨Lean.Syntax.node Lean.SourceInfo.none `Lean.Parser.Command.eval"
                " #[Lean.mkAtom (\"#ev\" ++ \"al\"), t.raw]⟩\nboom", "macro \"x\" : tactic => do skip", "macro \"x\" : term => `(1)",
                "macro_rules\n  | `(x) => `(y)", "macro \"x\" : tactic => `(tactic| skip) <|> pure (Lean.mkIdent `x)",
                "macro \"x\" : tactic =>\n  `(tactic| exact $(Lean.quote 1))", "macro \"x\" : tactic => `(tactic| exact t.raw)",
                "macro \"x\" v:term : command => `(tactic| skip)", "macro \"x\" v:foo : tactic => `(tactic| skip)",
                "open Lean in macro \"x\" : tactic => `(tactic| skip)", "@[macro foo] def f := 1", "notation \"x\" => Lean.mkAtom",
                "infixl:65 \" +++ \" => Syntax.mk"):
        case(f"lean: {src.splitlines()[-1][:40]!r} fails", forbidden_lean(src) != [])
    for src in ("/- #eval 1 -/\ndef f := 1", "/-- doc -/ def x := 1", "/- a -/ /- b -/ def x := 1", "def x := 1\n/- c\n-/ theorem t := 1", "-- syntax foo\ndef f := 1", "/-- IO.println sorry -/\ndef f := 1", "def elaborate := 1",
                "def initialized := 1", "def x := 1 -- sorry", "/- /- #eval 1 -/ sorry -/\ndef f := 1", "theorem t : True := trivial",
                "def f (x' : Nat) := x'", "def MonadIO.x := 1", "def «#eval» := 1", "def «IO.x» := 1", "def «import Lean» := 1",
                "/- «x -/\ndef f := 1", "attribute [simp] f", "def Lakes := 1", "@[simp] theorem t : True := trivial",
                "attribute [local simp] foo", "attribute [-simp] foo", "@[inherit_doc] def f := 1", "@[simp ←] theorem t : True := trivial",
                "@[simp, scoped inherit_doc] def f := 1", "def IOx := 1", "def myIO := 1", "def xs! := 1", "def s := \"a {b} c #eval 1\"",
                "def s := \"\\{x}\"", "def s := \"{ /- \"\ndef t := \"-/ }\"", "def f (x : Nat) := x' + 1\ndef c := 'a'\ndef d := '\\''",
                "def a := 1\nend", "end Foo", "def a := (open Nat in 1)", "set_option linter.constructorNameAsVariable false in\ndef a := 1",
                "macro \"foo\" : tactic => `(tactic| omega)", "macro \"thr\" v:term : tactic => `(tactic| (rcases v with a | b <;> omega))",
                "macro \"splitomega\" : tactic =>\n  `(tactic| (split <;> omega))", "@[simp] private macro \"x\" : tactic => `(tactic| skip)",
                "notation \"x\" => 1", "def macroprudential := 1"):
        case(f"lean: {src.splitlines()[0][:40]!r} passes", forbidden_lean(src) == [])
    case("lean: the reason of an unreadable source", forbidden_lean("/- x")[0].startswith("unreadable Lean source ("))
    case("content: a Law/Acts module needs a header", content_failures("Law/Acts/x.lean", "def f := 1") != [])
    case("content: a .py is compiled, not run", content_failures("tools/x.py", "import os\nos.system('exit 1')\n") == [])
    case("content: a .py syntax error fails", content_failures("tools/x.py", "def (:\n") != [])

    # .claude/settings.json
    def cfg(allow=("Bash(ls:*)",), deny=("Bash(rm:*)", "Read(.env)"), hooks=None, mode=None):
        d = {"permissions": {"allow": list(allow), "deny": list(deny)}}
        if hooks is not None:
            d["hooks"] = hooks
        if mode:
            d["permissions"]["defaultMode"] = mode
        return json.dumps(d)

    base = cfg()

    def with_(**extra):
        d = json.loads(base)
        for k, v in extra.items():
            d[k] = v
        return json.dumps(d)

    def perms(**extra):
        d = json.loads(base)
        d["permissions"].update(extra)
        return json.dumps(d)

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

    # decisão-humana
    wf = ["tools/ci_check.py", ".github/workflows/policy.yml"]
    for path in wf:
        r = human_reasons([path], 10, [])
        case(f"human: {path} needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    r = human_reasons([SETTINGS], 10, settings_weakened(base, cfg(allow=("Bash(ls:*)", "Bash(curl:*)"))))
    case("human: a weaker settings.json needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    r = human_reasons(["Law/Acts/x.lean"], CAP + 1, [])
    case("human: above the cap needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    case("human: at the cap does not", human_reasons(["Law/Acts/x.lean"], CAP, []) == [])
    case("human: other tools and sensitive paths do not", human_reasons(["tools/coverage.py", "CONTRIBUTING.md", ".github/CODEOWNERS", ".claude/roles/qa.md"], 10, []) == [])

    # sync PRs: exempt from size, but not from decisão-humana
    for path in wf:
        r = sync_reasons([path], [])
        case(f"sync: {path} still needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    r = sync_reasons([SETTINGS], settings_weakened(base, cfg(allow=("Bash(ls:*)", "Bash(curl:*)"))))
    case("sync: a weaker settings.json still needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    case("sync: other paths pass without the label", sync_reasons(["Law/Acts/x.lean", "tools/coverage.py", "CONTRIBUTING.md"], []) == [])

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
    case("dependabot: bot, own branch, own repo", is_dependabot("dependabot[bot]", "dependabot/github_actions/x", REPO))
    case("dependabot: another author is not", not is_dependabot("mallory", "dependabot/x", REPO))
    case("dependabot: another branch is not", not is_dependabot("dependabot[bot]", "feat/x", REPO))
    case("dependabot: a fork is not", not is_dependabot("dependabot[bot]", "dependabot/x", "mallory/pt_lean"))
    case("dependabot: only workflows and dependabot.yml", outside_scope([".github/workflows/ci.yml", ".github/dependabot.yml"], DEPENDABOT_PATHS) == []
         and outside_scope(["tools/ci_check.py", ".github/CODEOWNERS"], DEPENDABOT_PATHS) != [])

    print(f"{sum(results)} of {len(results)} cases passed")
    return 0 if all(results) else 1


def acts_modules():
    out = []
    for root, _, files in os.walk("Law/Acts"):
        out += [os.path.join(root, f) for f in files if f.endswith(".lean")]
    return sorted(out)


def module(path):
    return path[:-5].replace("/", ".")


def build(args):
    if args.build_all:
        targets = ["Law"] + [module(p) for p in acts_modules()]
    else:
        added, _ = changes(args.base, worktree=False)
        if {"lakefile.toml", "lean-toolchain"} & set(added):
            targets = ["Law"] + [module(p) for p in acts_modules()]
        else:
            targets = [module(p) for p in sorted(added) if p.endswith(".lean") and p.startswith(("Law/", "PtLaw/", "Gen/"))
                       or p in ("Law.lean", "PtLaw.lean")]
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
        if path.startswith("Law/Acts/") and not args.build_all:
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
    args = p.parse_args()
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
