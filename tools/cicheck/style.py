"""The style rules of a Lean module (.claude/rules/lean.md, "Estilo e legibilidade"), applied to the lines and the
declarations that a change adds or changes. Pure functions: the text of the module in the base (None when the file is
new) and in the head go in, the failures and the warnings come out, exercised by --self-test."""
import bisect, difflib, re
from dataclasses import dataclass

from .lean_rules import command_heads
from .lean_warnings import declaration_heads
from .lexer import (ID_REST, OPEN_OK, RAW_STRING, Unreadable, block_comment, guillemets, line_comment, quote, raw_string,
                    string, strip_comments)

LINE_CAP, SOURCE_CAP, PROOF_CAP, DEF_CAP, MODULE_CAP = 100, 400, 30, 40, 1500
TYPE_WORDS = ("structure", "class", "inductive")
DECL_WORDS = {"def", "abbrev", "theorem", "example", "instance", *TYPE_WORDS}
OPENERS, CLOSERS = "([{⟨⦃", ")]}⟩⦄"
SIGNATURE_TOKEN = re.compile(r"[(\[{⟨⦃]|[)\]}⟩⦄]|:=|:|(?<!\S)\|(?!\|)|(?<![\w.'!?])(?:let|have|match|where)(?![\w'!?])")
SIMPLE_QUOTED = re.compile(r"«[A-Za-z_][\w']*»")
ID_RUN = re.compile(f"(?:{ID_REST.pattern})+")
SHORT_NAME = re.compile(r"[^\W\d_]{1,3}[\d_]*'*")
C4_TEXT = re.compile(r"\b(?:TODO|FIXME)\b|#(?:eval|check)\b")
C4_CODE = re.compile(r"(?:def|theorem|have|simp|rw|exact|intro)\b")
SECTIONS = (("formalized", r"formali[sz]ed"), ("modelling choices or readings", r"model+ing|readings?\b"),
            ("findings", r"^(?!.*\b(?:not|no)\b.*findings?\b).*findings?\b"), ("left out", r"left out"))
BY_WORD = re.compile(r"by(?![\w'!?])")


@dataclass
class Module:
    """What the rules read: the texts, the lines that changed and the comments of the head."""
    path: str
    base: object
    head: str
    clean: str
    decl_text: str
    changed: set
    notes: list
    decls: list
    starts: list            # the offsets of the lines of clean

    @property
    def new(self):
        return self.base is None

    @property
    def acts(self):
        return self.path.lower().startswith("law/acts/")


@dataclass
class Decl:
    word: str
    name: object            # the last component of the declared name, None if there is none
    first: int              # lines from 0: the head ...
    last: int               # ... and the last line with code
    word_line: int
    body: str               # the text after the word, up to the end of the last line


def head_pieces(head):
    """[(index of the line of head, piece)]: read_base turns \\r\\n and a lone \\r into \\n, so the head is cut the same way."""
    raw, pieces = head.split("\n"), []
    for n, line in enumerate(raw):
        line = line[:-1] if n < len(raw) - 1 and line.endswith("\r") else line
        pieces += [(n, p) for p in line.split("\r")]
    return pieces


def base_pieces(base):
    return re.sub(r"\r\n?", "\n", base).split("\n")


def changed_lines(base, head):
    """The lines of head (from 0, as they are in head) that are not in base: those of the replace and insert of the diff."""
    pieces = head_pieces(head)
    if base is None:
        return {n for n, _ in pieces}
    matcher = difflib.SequenceMatcher(None, base_pieces(base), [p for _, p in pieces], autojunk=False)
    return {pieces[j][0] for tag, _, _, j1, j2 in matcher.get_opcodes() if tag in ("replace", "insert")
            for j in range(j1, j2)}


def comments(src):
    """[(line from 0, text)] of each comment of src (/- -/ and --), in order. Call it after strip_comments passed."""
    found, i, n, row, seen = [], 0, len(src), 0, 0
    while i < n:
        two, c, prev = src[i:i + 2], src[i], src[i - 1] if i else " "
        if two in ("/-", "--"):
            j = block_comment(src, i, [])[0] if two == "/-" else line_comment(src, i)[0]
            row += src.count("\n", seen, i)
            seen = i
            found.append((row, src[i:j].rstrip(" \t") if two == "/-" else src[i:j]))
        elif c == "«":
            j = guillemets(src, i, [])[0]
        elif c == '"':
            j = string(src, i, prev)[0]
        elif c == "r" and RAW_STRING.match(src, i) and prev in OPEN_OK:
            j = raw_string(src, i)[0]
        elif c == "'":
            j = quote(src, i, prev)[0]
        else:
            j = i + 1
        i = j
    return found


def last_name(name):
    """The last component of a declared name: `A.b_c` gives b_c, `f.` (of `f.{u}`) gives f, «x» gives None."""
    parts = [p for p in (name or "").split(".") if p]
    found = ID_RUN.match(parts[-1]) if parts else None
    return found.group() if found else None


def signature(body):
    """(type, value) of the text after the word of a declaration, or None without the start of a value. The value starts at
    the first `:=` or `where` (after it) or `|` at depth 0 that counts, the type at the first `:`; a `:=` of a let or a have
    is not the start, nor is a `|` after a match."""
    depth, colon, lets, matched = 0, None, 0, False
    for m in SIGNATURE_TOKEN.finditer(body):
        t = m.group()
        if t in OPENERS and len(t) == 1:
            depth += 1
        elif t in CLOSERS and len(t) == 1:
            depth = max(0, depth - 1)
        elif depth:
            continue
        elif t in ("let", "have"):
            lets += 1
        elif t == "match":
            matched = True
        elif t == ":":
            colon = m.end() if colon is None else colon
        elif t == ":=" and lets:
            lets -= 1
        elif t != "|" or not matched:
            return (None if colon is None else body[colon:m.start()]), body[m.start() if t == "|" else m.end():]
    return None


def line_starts(text):
    """The offsets at which the lines of text start."""
    return [0] + [m.end() for m in re.finditer("\n", text)]


def row_of(starts, pos):
    """The line, from 0, of the offset pos."""
    return bisect.bisect_right(starts, pos) - 1


def declarations_of(text):
    """The declarations of text (without comments): from the head to the last line with code before the next head. A
    `where`, or a `deriving` that is not `deriving instance`, at column 0 goes on with the declaration before."""
    lines, offsets, opened = text.split("\n"), line_starts(text), []
    for (_, at, word), (line, _, name) in zip(command_heads(text), declaration_heads(text)):
        if word == "where" or word == "deriving" and not re.match(r"\s+instance\b", text[at + len(word):]):
            continue
        if opened and opened[-1][-1] is None:
            opened[-1][-1] = line
        if word in DECL_WORDS:
            opened.append([word, last_name(name), line, row_of(offsets, at), at + len(word), None])
    found = []
    for word, name, first, word_line, after, stop in opened:
        end = len(lines) if stop is None else stop
        while end - 1 > first and not lines[end - 1].strip():
            end -= 1
        found.append(Decl(word, name, first, end - 1, word_line, text[after:offsets[end - 1] + len(lines[end - 1])]))
    return found


def load(path, base, head):
    """The Module of a change; raises Unreadable."""
    clean = strip_comments(head)
    decl_text = strip_comments(SIMPLE_QUOTED.sub("«x x»", head))
    return Module(path, base, head, clean, decl_text, changed_lines(base, head), comments(head), declarations_of(decl_text),
                  line_starts(clean))


def line_findings(mod):
    """F1, F2, F3 and N4 on the lines that changed: (rule, message, line from 0)."""
    raw, clean, found = mod.head.split("\n"), mod.clean.split("\n"), []
    for n in sorted(mod.changed):
        line = raw[n][:-1] if n < len(raw) - 1 and raw[n].endswith("\r") else raw[n]     # the \r of a \r\n is no character
        if len(line) > LINE_CAP:
            found.append(("F1", f"line above {LINE_CAP} characters", n))
        if "\t" in line or line != line.rstrip():
            found.append(("F2", "tab or trailing space", n))
        code = clean[n]
        if code.count("<;>") > 1 or ";" in code.replace("<;>", ""):
            found.append(("F3", "more than one tactic in a line (; or several <;>)", n))
        found += [("N4", f"identifier with a non-ASCII character: {m.group()}", n)
                  for m in ID_RUN.finditer(code) if not m.group().isascii()]
    return found


def source_findings(mod, row, text):
    """C1 (cap): every `Source:` of a comment, up to the end of the comment or the first blank line."""
    found, body = [], text[:-2] if text.startswith("/-") and text.endswith("-/") else text
    for m in re.finditer("Source:", body):
        seg = body[m.start():]
        cut = re.search(r"\n\s*\n", seg)
        seg = seg[:cut.start()] if cut else seg
        first = row + body.count("\n", 0, m.start())
        touched = any(k in mod.changed for k in range(first, first + seg.count("\n") + 1))
        if touched and len(" ".join(seg.split())) > SOURCE_CAP:
            found.append(("C1", f"Source: above {SOURCE_CAP} characters", first))
    return found


def option_findings(mod):
    """F5: a set_option of maxHeartbeats or maxRecDepth that changed and has no comment of the author in its lines or before."""
    found = []
    for m in re.finditer(r"set_option\s+(?:maxHeartbeats|maxRecDepth)", mod.clean):
        first, last = row_of(mod.starts, m.start()), row_of(mod.starts, m.end())
        said = any(t.startswith("--") and t.lstrip("-").strip() and first - 1 <= row <= last for row, t in mod.notes)
        if any(k in mod.changed for k in range(first, last + 1)) and not said:
            found.append(("F5", "set_option maxHeartbeats or maxRecDepth without a comment that justifies it", first))
    return found


def comment_findings(mod):
    """C1 (cap), C4 and F5."""
    found = option_findings(mod)
    for row, text in mod.notes:
        found += source_findings(mod, row, text)
        if text.startswith("--") and row in mod.changed:
            if C4_TEXT.search(text) or C4_CODE.match(re.sub(r"^[-\s]+", "", text)):
                found.append(("C4", "comment with TODO, a debugging command or code", row))
    return found


def is_type(d):
    """Whether a def or abbrev declares a type (a Prop, a Type, a Sort, or an abbreviation of one)."""
    sig = signature(d.body)
    typ, value = sig if sig else (None, "")
    if typ is not None:
        return bool(re.match(r"(?:Prop|Type|Sort)(?![\w'!?])", re.split(r"→|->", typ)[-1].lstrip()))
    value = value.lstrip()
    return bool(value) and (value[0].isupper() or value[0] in "({∀")


def case_ok(d):
    """N1: whether the name of the declaration has the case of its kind."""
    name = d.name
    if d.word in TYPE_WORDS:
        return name[0].isupper() and "_" not in name
    if d.word == "theorem":
        return "_" in name or not any(c.isupper() for c in name)
    if name[0].islower() and "_" not in name:
        return True
    return name[0].isupper() and "_" not in name and is_type(d)


def name_findings(d):
    """N1 and N2 of a changed declaration."""
    if d.name is None or d.word == "example":
        return []
    found = []
    if d.word != "instance" and not case_ok(d):
        kind = "UpperCamelCase" if d.word in TYPE_WORDS else "snake_case" if d.word == "theorem" else "lowerCamelCase"
        found.append(("N1", f"{d.word} {d.name} is not in {kind}", d.first))
    if SHORT_NAME.fullmatch(d.name):
        found.append(("N2", f"{d.word} {d.name}: the name does not say what it is", d.first))
    return found


def code_after_by(value):
    """The value of a proof from its first code on, after a `by` that comes right after the `:=`."""
    value = value.lstrip()
    by = BY_WORD.match(value)
    return value[by.end():].lstrip() if by else value


def size_findings(d):
    """P1 of a changed declaration: the proof of a theorem or example, the whole of the others."""
    if d.word == "instance":
        return []
    proof = d.word in ("theorem", "example")
    cap = PROOF_CAP if proof else DEF_CAP
    start, sig = d.first, signature(d.body) if proof else None
    if sig:
        start = d.word_line + d.body.count("\n", 0, len(d.body) - len(code_after_by(sig[1])))
    count = max(d.last - start + 1, 1)
    what = f"proof of {d.word} {d.name or ''}".strip() if proof else f"{d.word} {d.name or ''}".strip()
    return [("P1", f"{what} has {count} lines, above the cap of {cap}", d.first)] if count > cap else []


def declaration_findings(mod):
    found = []
    for d in mod.decls:
        if any(k in mod.changed for k in range(d.first, d.last + 1)):
            found += name_findings(d) + size_findings(d)
    return found


def module_size(base, head):
    """P1 of the module: more than MODULE_CAP lines as Lean counts them, and new or longer than the base (the two counted
    after the same conversion of the \\r)."""
    def count(lines):
        return len(lines) - (lines[-1] == "")
    now = count(head.split("\n"))
    if now > MODULE_CAP and (base is None or count([p for _, p in head_pieces(head)]) > count(base_pieces(base))):
        return [("P1", f"module has {now} lines, above the cap of {MODULE_CAP}", None)]
    return []


def header_of(notes):
    """(line, text without /-! and -/) of the first /-! comment, None if there is none."""
    for row, text in notes:
        if text.startswith("/-!"):
            return row, text[3:-2] if text.endswith("-/") else text[3:]
    return None


def header_sections(header):
    """The names of the sections that the titles of the header (lines that start with # or **) lack."""
    titles = [line.lstrip() for line in re.sub(r"\r\n?", "\n", header or "").split("\n")]
    titles = [t for t in titles if t.startswith(("#", "**"))]
    return [name for name, pattern in SECTIONS if not any(re.search(pattern, t, re.I) for t in titles)]


def import_lines(text):
    """[normalized line] of the import and namespace heads of text (without comments)."""
    lines, starts = text.split("\n"), line_starts(text)
    return [" ".join(lines[row_of(starts, s)].split()) for s, _, w in command_heads(text) if w in ("import", "namespace")]


def base_header(base):
    """(header text, import and namespace lines) of the base, (None, None) if it cannot be read."""
    try:
        text = re.sub(r"\r\n?", "\n", base)
        header = header_of(comments(text))
        return (header[1] if header else None), import_lines(strip_comments(text))
    except Unreadable:
        return None, None


def acts_findings(mod):
    """The rules of the modules of Law/Acts: C1 (presence), C5, P2 and P3."""
    found = []
    if not any("Source:" in t for _, t in mod.notes):
        found.append(("C1", "no comment with Source: in the module", None))
    base_head, base_lines = (None, None) if mod.new else base_header(mod.base)
    header = header_of(mod.notes)
    if mod.new or base_head != (re.sub(r"\r\n?", "\n", header[1]) if header else None):
        missing = header_sections(header[1] if header else None)
        if missing:
            found.append(("C5", "header lacks the sections: " + ", ".join(missing), None))
    if mod.new or base_lines != import_lines(mod.clean):
        found += order_findings(mod, header) + import_findings(mod)
    return found


def order_findings(mod, header):
    """P2: namespace, the imports before the header, the header before the namespace, no declaration before it, end last."""
    heads = [(row_of(mod.starts, s), w) for s, _, w in command_heads(mod.clean)]
    spaces = [n for n, w in heads if w == "namespace"]
    end = header[0] + header[1].count("\n") if header else None
    found = []
    if not spaces:
        found.append(("P2", "no namespace", None))
    if end is not None:
        found += [("P2", "import after the header", n) for n, w in heads if w == "import" and n > end]
    if end is not None and spaces and end > spaces[0]:
        found.append(("P2", "header after the first namespace", header[0]))
    if spaces:
        found += [("P2", "declaration before the first namespace", d.first) for d in mod.decls if d.first < spaces[0]]
    if not heads or heads[-1][1] != "end":
        found.append(("P2", "the last command of the module is not end", None))
    return found


def import_findings(mod):
    """P3: an import of Law.Acts or of a module under it."""
    found, lines = [], mod.clean.split("\n")
    for s, _, w in command_heads(mod.clean):
        n = row_of(mod.starts, s)
        if w == "import" and any(t.lower() == "law.acts" or t.lower().startswith("law.acts.") for t in lines[n].split()[1:]):
            found.append(("P3", "import of another module of Law/Acts", n))
    return found


def find(path, base, head):
    """[(rule, message, line from 0 or None)] of the module, or None when it cannot be read."""
    try:
        mod = load(path, base, head)
    except Unreadable:
        return None
    found = line_findings(mod) + comment_findings(mod) + declaration_findings(mod) + module_size(base, head)
    return found + (acts_findings(mod) if mod.acts else [])


def render(path, found):
    """One line per (rule, message), with its lines from 1 (at most 20), in the order of the first line."""
    groups = {}
    for rule, message, line in found:
        groups.setdefault((rule, message), set())
        if line is not None:
            groups[(rule, message)].add(line + 1)
    out = []
    for (rule, message), lines in sorted(groups.items(), key=lambda kv: min(kv[1]) if kv[1] else 0):
        shown = ", ".join(str(n) for n in sorted(lines)[:20]) + (f" and {len(lines) - 20} more" if len(lines) > 20 else "")
        out.append((rule, f"{path}: {rule} {message}" + (f" ({'lines' if len(lines) > 1 else 'line'} {shown})" if lines else "")))
    return out


def style_findings(path, base, head):
    """(fails, warns) of the style rules for a .lean file: base is its text in the base (None if the file is new)."""
    found = find(path, base, head)
    rendered = render(path, found or [])
    return [t for r, t in rendered if r != "F3"], [t for r, t in rendered if r == "F3"]
