"""The rules about the files of a change: the scope of the issue, triage lines, content, binary files, special modes and
names that clash on a case-insensitive disk. Pure functions, exercised by --self-test."""
import json, re

from .lean_rules import forbidden_lean

BINARY_EXT = (".so", ".dylib", ".dll", ".a", ".o", ".olean", ".ilean", ".c", ".h")   # compiled or loadable, never in a PR
SPECIAL_MODES = {"120000": "a symlink", "160000": "a submodule"}
TRIAGE_CODES = {"open-textured", "organisational", "reference-only", "superseded", "data-gap"}  # tools/FORMALIZING.md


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
