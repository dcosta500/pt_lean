"""The style rules of a Lean module (.claude/rules/lean.md, "Estilo e legibilidade"), applied to the lines and the
declarations that a change adds or changes. Pure functions: the text of the module in the base (None when the file is
new) and in the head go in, the failures and the warnings come out, exercised by --self-test."""
import bisect, collections, difflib, re
from dataclasses import dataclass

from .lean_rules import HEAD, command_heads
from .lean_warnings import declaration_heads, shape_of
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
FINDINGS = re.compile(r"\bfindings?\b", re.I)
SECTIONS = (("formalized", r"formali[sz]ed"), ("modelling choices or readings", r"model+ing|readings?\b"),
            ("findings", None), ("left out", r"left out"))
READ_TITLE = re.compile(r"#+\s*Findings", re.I)            # the title of the section that tools/findings_acts.py reads
PLAIN_TITLE = re.compile(r"(?:Findings?|FINDINGS?)\s*(?:\([^)]*\))?\s*(?::|$)")
NONE_FOUND = re.compile(r"\s*(?:none|no findings?|nenhum)\b", re.I)
SOURCE_END = re.compile(r"\n\s*\n|Source:")
BY_WORD = re.compile(r"by(?![\w'!?])")


@dataclass
class Module:
    """What the rules read: the texts, the lines that changed and the comments of the head."""
    path: str
    base: object
    head: str
    clean: str
    changed: set            # the lines that are not in the base, for the rules of a line
    inside: set             # the lines that make the declaration around them count as changed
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
    top: int                # the first line of the attributes, modifiers and `in` heads that belong to it
    key: tuple              # the key of lean_warnings.declaration_heads
    raw_name: object        # the name as declaration_heads gives it


@dataclass
class Parsed:
    """A text read: without comments, its comments, its declarations and the offsets of its lines."""
    clean: str
    notes: list
    decls: list
    starts: list


@dataclass
class Unit:
    """A command head or a line of attributes or modifiers, at column 0 (kind: decl, head or attr)."""
    pos: int
    line: int
    kind: str
    at: int = 0             # the end of the attributes of an attr, the start of the word of the others
    word: str = ""
    name: object = None
    key: tuple = ()


@dataclass
class Block:
    """A declaration with the comments above it, or a comment alone: the lines that the changed lines pair as one."""
    key: tuple
    first: int
    last: int
    lines: tuple
    decl: object = None


def head_pieces(head):
    """[(index of the line of head, piece)]: read_base turns \\r\\n and a lone \\r into \\n, so the head is cut the same way."""
    raw, pieces = head.split("\n"), []
    for n, line in enumerate(raw):
        line = line[:-1] if n < len(raw) - 1 and line.endswith("\r") else line
        pieces += [(n, p) for p in line.split("\r")]
    return pieces


def base_pieces(base):
    return re.sub(r"\r\n?", "\n", base).split("\n")


def tokens(lines):
    """What the diff compares: the line, and for an empty line the last line that is not empty before it and how many
    empty ones follow it, so that thousands of blank lines are not all the same."""
    out, last, run = [], "", 0
    for line in lines:
        if line:
            out.append(line)
            last, run = line, 0
        else:
            run += 1
            out.append(("", last, run))
    return out


def diff_rows(a, b, rows_a, rows_b):
    """(changed, kept_a, kept_b) of the diff of the tokens a and b, whose lines are rows_a and rows_b: the rows of b that it
    replaces or inserts, and the rows of a and of b that it pairs. The token of a blank line carries the line before it, so a
    blank line counts only if b has more blank lines than a: the lines deleted before it would otherwise make it, and the
    declaration around it, look changed."""
    kept_a, kept_b = set(), set()
    for i, j, size in difflib.SequenceMatcher(None, a, b, autojunk=False).get_matching_blocks():
        kept_a.update(rows_a[i:i + size])
        kept_b.update(rows_b[j:j + size])
    more = sum(isinstance(t, tuple) for t in b) > sum(isinstance(t, tuple) for t in a)
    changed = {r for t, r in zip(b, rows_b) if r not in kept_b and (more or not isinstance(t, tuple))}
    return changed, kept_a, kept_b


def comment_rows(notes):
    """The lines that a comment other than the module header covers."""
    return {r + k for r, t in notes if not t.startswith("/-!") for k in range(t.count("\n") + 1)}


def blocks_of(lines, parsed):
    """The blocks of a text, by line: each declaration from the comments right above it to its last line, and each
    comment that is alone in its lines and outside those; the first /-! is the header."""
    clean, com, found, taken = parsed.clean.split("\n"), comment_rows(parsed.notes), [], bytearray(len(lines))
    for d in parsed.decls:
        start = d.top
        while start > 0 and not clean[start - 1].strip() and start - 1 in com:
            start -= 1
        taken[start:d.last + 1] = b"\1" * (d.last + 1 - start)
        found.append(Block(d.key, start, d.last, tuple(lines[start:d.last + 1]), d))
    header = False
    for r, t in parsed.notes:
        rows = range(r, r + t.count("\n") + 1)
        if not any(taken[i] or clean[i].strip() for i in rows):
            block = tuple(lines[r:rows[-1] + 1])
            key = ("header",) if t.startswith("/-!") and not header else comment_key(block)
            header = header or t.startswith("/-!")
            found.append(Block(key, r, rows[-1], block))
    return sorted(found, key=lambda b: b.first)


def comment_key(block):
    """The key of a comment alone: its first line, and the first line with text after it when that one is only the opener
    (/-!, /- or /--), so that different comments do not share it."""
    first = block[0]
    if first.strip() in ("/-!", "/-", "/--"):
        first = (first, next((x for x in block[1:] if x.strip()), ""))
    return ("comment", first)


def match_by(old, new, free, keyfn, pairs, same):
    """Pairs the free blocks of new with the free blocks of old that have the same key, in order, once each."""
    queues = collections.defaultdict(collections.deque)
    for i in sorted(free[0]):
        if (key := keyfn(old[i])) is not None:
            queues[key].append(i)
    for j in sorted(free[1]):
        key = keyfn(new[j])
        if key is not None and queues[key]:
            i = queues[key].popleft()
            pairs.append((old[i], new[j], same))
            free[0].discard(i)
            free[1].discard(j)


def pair_blocks(old, new):
    """[(old block, new block, same text)]: the same key and text, then the same text, then (declarations) the same code
    under other comments, then the same key when it is the only one left on each side, then (declarations) the same word
    and the same lines without the name; each block once."""
    free, pairs = (set(range(len(old))), set(range(len(new)))), []
    match_by(old, new, free, lambda b: (b.key, b.lines), pairs, True)
    match_by(old, new, free, lambda b: b.lines, pairs, True)
    match_by(old, new, free, lambda b: b.decl and b.lines[b.decl.top - b.first:], pairs, False)
    left = [collections.Counter(blocks[i].key for i in ids) for blocks, ids in ((old, free[0]), (new, free[1]))]
    match_by(old, new, free, lambda b: b.key if left[0][b.key] == 1 and left[1][b.key] == 1 else None, pairs, False)
    match_by(old, new, free, lambda b: b.decl and (b.decl.word, tuple(shape_of(x, b.decl.raw_name) for x in b.lines)),
             pairs, False)
    return pairs


def changed_rows(old, new, before, after):
    """(lines, inside) of new. inside, for the rules of a declaration: each pair of blocks is compared by itself, and what
    is in no pair in one sequence. lines, for the rules of a line: the lines that those comparisons leave on the two sides,
    blank ones apart, are compared again, and then by their text alone, so a line counts only if new has more copies of it
    than old, wherever they are."""
    ta, tb, inside, kept_a, kept_b = tokens(old), tokens(new), set(), set(), set()
    rest_a, rest_b = set(range(len(old))), set(range(len(new)))
    couples = [(range(o.first, o.last + 1), range(n.first, n.last + 1), same) for o, n, same in pair_blocks(before, after)]
    for a, b, _ in couples:
        rest_a.difference_update(a)
        rest_b.difference_update(b)
    for a, b, same in couples + [(sorted(rest_a), sorted(rest_b), False)]:
        found = (set(), a, b) if same else diff_rows([ta[i] for i in a], [tb[j] for j in b], a, b)
        inside |= found[0]
        kept_a.update(found[1])
        kept_b.update(found[2])
    a, b = ([r for r, x in enumerate(rows) if x and r not in kept] for rows, kept in ((old, kept_a), (new, kept_b)))
    left, kept_a, _ = diff_rows([old[i] for i in a], [new[j] for j in b], a, b)
    spare, lines = collections.Counter(old[i] for i in a if i not in kept_a), set()
    for j in sorted(left):
        if spare[new[j]]:
            spare[new[j]] -= 1
        else:
            lines.add(j)
    return lines, inside


def changed_lines(base, head, parsed=None):
    """(lines, inside) of head, from 0, as they are in head: the lines that are not in base, and the lines that make the
    declaration around them count as changed. Both texts are read with the \\r converted; their blocks are paired before the
    diff, so that a new declaration is not aligned with an old one that is still there. If one of them cannot be read
    there are no blocks. parsed is head read, when it has no \\r."""
    pieces = head_pieces(head)
    if base is None:
        return ({n for n, _ in pieces},) * 2
    old, new = base_pieces(base), [p for _, p in pieces]
    try:
        before = blocks_of(old, parse("\n".join(old)))
        after = blocks_of(new, parsed if parsed and "\r" not in head else parse("\n".join(new)))
    except Unreadable:
        before = after = []
    return tuple({pieces[j][0] for j in rows} for rows in changed_rows(old, new, before, after))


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


def unit_list(text, offsets):
    """The Units of text by position: the command heads (not a `where` or a `deriving` that goes on with the declaration
    before) and the lines at column 0 that hold only attributes or modifiers, which can take several lines."""
    units = []
    for (start, at, word), (line, key, name) in zip(command_heads(text), declaration_heads(text)):
        if word != "where" and not (word == "deriving" and not re.match(r"\s+instance\b", text[at + len(word):])):
            units.append(Unit(start, line, "decl" if word in DECL_WORDS else "head", at, word, name, key))
    for m in re.finditer(r"^\S", text, re.M):
        end = HEAD.match(text, m.start()).end()
        eol = text.find("\n", end) % (len(text) + 1)
        if end > m.start() and not text[end:eol].strip():
            units.append(Unit(m.start(), row_of(offsets, m.start()), "attr", end))
    return sorted(units, key=lambda u: u.pos)


def belongs_to_next(text, unit, stop):
    """Whether the unit, up to the offset stop, belongs to the declaration after it: attributes or modifiers alone, or a
    head (`open X in`, `set_option ... in`) whose text ends in the word `in`."""
    if unit.kind == "attr":
        return not text[unit.at:stop].strip()
    return unit.kind == "head" and bool(re.search(r"(?<![\w'!?.])in$", text[unit.pos:stop].rstrip()))


def declarations_of(text):
    """The declarations of text (without comments): from the head (`top`: from the attributes, modifiers and `in` heads
    above it) to the last line with code before the next unit. A `where`, or a `deriving` that is not `deriving
    instance`, at column 0 goes on with the declaration before."""
    lines, offsets, found = text.split("\n"), line_starts(text), []
    units = unit_list(text, offsets)
    for k, u in enumerate(units):
        if u.kind != "decl":
            continue
        top, j = u.line, k - 1
        while j >= 0 and belongs_to_next(text, units[j], units[j + 1].pos):
            top, j = units[j].line, j - 1
        end = units[k + 1].line if k + 1 < len(units) else len(lines)
        while end - 1 > u.line and not lines[end - 1].strip():
            end -= 1
        body = text[u.at + len(u.word):offsets[end - 1] + len(lines[end - 1])]
        found.append(Decl(u.word, last_name(u.name), u.line, end - 1, row_of(offsets, u.at), body, top, u.key, u.name))
    return found


def parse(text):
    """The Parsed text; raises Unreadable. The names in «...» are all «x» for the declarations."""
    decl_text = strip_comments(SIMPLE_QUOTED.sub("«x x»", text))
    clean = strip_comments(text)
    return Parsed(clean, comments(text), declarations_of(decl_text), line_starts(clean))


def load(path, base, head):
    """The Module of a change; raises Unreadable."""
    parsed = parse(head)
    return Module(path, base, head, parsed.clean, *changed_lines(base, head, parsed), parsed.notes, parsed.decls, parsed.starts)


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
    """C1 (cap): every `Source:` of a comment, up to the next one, the end of the comment or the first blank line."""
    found, body = [], text[:-2] if text.startswith("/-") and text.endswith("-/") else text
    for m in re.finditer("Source:", body):
        seg = body[m.start():]
        cut = SOURCE_END.search(seg, len("Source:"))
        seg = (seg[:cut.start()] if cut else seg).rstrip()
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
        if any(k in mod.inside for k in range(d.top, d.last + 1)):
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


def is_section(pattern, title):
    """Whether the title is of the section: the pattern is in it, and for the findings the word finding(s) is there
    with no `not` before its first occurrence."""
    if pattern:
        return bool(re.search(pattern, title, re.I))
    found = FINDINGS.search(title)
    return bool(found) and not re.search(r"\bnot\b", title[:found.start()], re.I)


def header_sections(header):
    """The names of the sections that the titles of the header (lines that start with # or **) lack."""
    titles = [line.lstrip() for line in re.sub(r"\r\n?", "\n", header or "").split("\n")]
    titles = [t for t in titles if t.startswith(("#", "**"))]
    return [name for name, pattern in SECTIONS if not any(is_section(pattern, t) for t in titles)]


def stray_findings(header):
    """[(line from 0, title)] of the lines of the header that look like the title of a section of findings and that
    tools/findings_acts.py does not read. A title that denies it, as in `Notes (not findings)`, is not one, and neither is a
    line that says at once that there are none, as in `Findings: none.`"""
    found = []
    for row, line in enumerate(re.sub(r"\r\n?", "\n", header or "").split("\n")):
        title = line.strip()
        plain, word = PLAIN_TITLE.match(title), FINDINGS.search(title)
        marked = title.startswith(("#", "**")) and word and not re.search(r"\bnot?\b", title[:word.start()], re.I)
        none = plain and NONE_FOUND.match(title[plain.end():])
        if (marked or plain) and not none and not READ_TITLE.match(line):
            found.append((row, title))
    return found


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
        found += [("C5", f"the title of the findings must be '## Findings', not '{title[:60]}'", header[0] + row)
                  for row, title in stray_findings(header[1] if header else None)]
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
