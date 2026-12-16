"""The compiler warnings of a Lean module, and which of them are new: read from lean --json and matched with those of the
base version of the module by declaration, because the line numbers move and the declarations do not. Nothing here runs a
program or writes; only read_source reads from the disk."""
import difflib, json, re
from collections import Counter
from dataclasses import dataclass, field

from .lean_rules import command_heads
from .lexer import Unreadable, strip_comments

NOTES = ("\n\nHint:", "\n\nNote:")        # lean appends them to a message; they are not what the message says
NAME = re.compile(r"[^\s:({\[]+")         # the name a head declares: foo in `theorem foo (x : Nat)`
ERASED = "\0"                             # what stays of a declared name when two declarations are compared without it
NAMED = ("theorem", "def", "abbrev", "structure", "class", "inductive")      # the heads that always declare a name
GAP = r"(?:[^\S\n]*\n)*[^\S\n]+"            # blanks to the name: it may be in a later line, if that is indented
SORRY = re.compile(r"declaration uses\W+sorry\b")


def read_source(path):
    r"""The text of a Lean file as it is. Lean ends a line only at \n (a \r\n counts once; a lone \r, \x0b, \x0c, \x1c,
    U+0085, U+2028 and U+2029 do not), and open() would turn a lone \r into a line end: so newline="", and everything
    that cuts this text into lines does it at \n only."""
    with open(path, encoding="utf-8", newline="") as f:
        return f.read()


def is_sorry(text):
    """Whether the message is the one of a declaration that uses sorry (in any quote: 'sorry', ‘sorry’)."""
    return bool(SORRY.search(text))


def message_text(data):
    """The message without the Hint: and Note: that lean appends to it."""
    cuts = [data.index(note) for note in NOTES if note in data]
    return data[:min(cuts)] if cuts else data


def read_message(line):
    """(severity, line from 0, text) of a line of lean --json. Raises ValueError for anything else."""
    try:
        message = json.loads(line)
        severity, row, data = message["severity"], message["pos"]["line"], message["data"]
    except (ValueError, KeyError, TypeError) as e:
        raise ValueError(f"not a message of lean --json: {line[:60]!r}") from e
    if not (isinstance(severity, str) and isinstance(row, int) and isinstance(data, str)):
        raise ValueError(f"not a message of lean --json: {line[:60]!r}")
    return severity, row - 1, message_text(data)


def read_messages(stdout):
    """[(line from 0, text)] of the warnings in the output of lean --json (one JSON object per line), in order. A line
    that is not a message raises ValueError: an output that cannot be read must not count as an output without warnings."""
    warnings = []
    for line in stdout.split("\n"):         # not splitlines(): it splits at U+2028 too, which lean writes raw
        if line.strip():
            severity, row, text = read_message(line)
            if severity == "warning":
                warnings.append((row, text))
    return warnings


def head_name(word, rest):
    """The name that a command head declares (`foo` in `theorem foo (x : Nat)`), or None: `instance : C` has none."""
    found = NAME.match(rest) if word[:1].isalpha() else None
    return found.group() if found else None


def declared_name(word, after, rest):
    """The name a head declares. After theorem, def, abbrev, structure, class and inductive it comes next, in this line or
    in an indented later one (`class inductive Foo` declares Foo); `after` is the text that follows the word. Any other head
    (`example`, `instance`, `end`, ...) has the first word of `rest`, the rest of its line."""
    if word not in NAMED:
        return head_name(word, rest)
    skipped = rf"(?:{GAP}(?:inductive|abbrev)\b)?" if word == "class" else ""
    found = re.match(skipped + GAP + "(" + NAME.pattern + ")", after)
    return found.group(1) if found else None


def scope_after(scopes, word, rest):
    """Opens or closes a scope for the head: namespace pushes its name; section and mutual push nothing (`noncomputable
    section` arrives as the head section, the modifiers are skipped); end pops."""
    if word == "namespace":
        scopes.append(head_name(word, rest) or "")
    elif word in ("section", "mutual"):
        scopes.append("")
    elif word == "end" and scopes:
        scopes.pop()


def declaration_heads(text):
    """[(line from 0, key, declared name or None)] of each command head of text, which is without comments. The key is the
    namespaces and the word and name of the head (`theorem foo`); a head without a name (`example`, `instance :`) is told
    apart by the text of its line."""
    lines, scopes, heads = text.split("\n"), [], []
    for start, word_at, word in command_heads(text):
        line = text.count("\n", 0, start)
        after = text[word_at + len(word):]
        rest = after.split("\n", 1)[0].strip()
        scope_after(scopes, word, rest)
        name = declared_name(word, after, rest)
        label = f"{word} {name}" if name else lines[line].strip()
        heads.append((line, (tuple(s for s in scopes if s), label), name))
    return heads


def shape_of(line, name):
    """A line as the diff compares it: spaces normalized, and every whole occurrence of the declared name erased, so that
    a renamed declaration (also a recursive one) looks the same, and a line that is only reindented does too."""
    if name:
        line = re.sub(rf"(?<![\w'!?]){re.escape(name)}(?![\w'!?])", ERASED, line)
    return " ".join(line.split())


def read_lines(src):
    """[(key, shape)] for each line of src. The key is that of the declaration the line belongs to (those before the
    first head have the empty key); the shape is the line as shape_of gives it. The lines at the end of a declaration that
    are blank without the comments (blank lines, the docstring of the next one) belong to no declaration: what changes
    there is not a change of it. Raises Unreadable."""
    text = strip_comments(src)
    raw, clean, heads = src.split("\n"), text.split("\n"), declaration_heads(text)
    lines = [(((), ""), shape_of(line, None)) for line in raw]
    for k, (first, key, name) in enumerate(heads):
        end = heads[k + 1][0] if k + 1 < len(heads) else len(raw)
        while end > first + 1 and not clean[end - 1].strip():
            end -= 1
        for i in range(first, end):
            lines[i] = (key, shape_of(raw[i], name))
    return lines


def declarations(src):
    """The key of the declaration each line of src belongs to."""
    return [key for key, _ in read_lines(src)]


@dataclass
class Group:
    """What a module has in a declaration (several declarations with the same key, such as two `example`, are one)."""
    lines: list = field(default_factory=list)       # (line, shape) in the order of the file
    warnings: list = field(default_factory=list)    # (line, text) in the order of the file

    def shape(self):
        return tuple(shape for _, shape in self.lines)


def groups(src, warnings):
    """{key: Group} of a module and its warnings. Raises Unreadable."""
    keys_and_shapes = read_lines(src)
    found = {}
    for number, (key, shape) in enumerate(keys_and_shapes):
        found.setdefault(key, Group()).lines.append((number, shape))
    for number, text in warnings:
        number = min(number, len(keys_and_shapes) - 1)       # a position past the end of the file belongs to the last line
        found[keys_and_shapes[number][0]].warnings.append((number, text))
    return found


def renamed(base_groups, head_groups):
    """{head key: base key} of the declarations that changed their name or namespace: the head key is not in the base,
    the base key is not in head, and their lines are the same as shape_of gives them. Each base declaration serves once."""
    free = {}
    for key, group in base_groups.items():
        if key not in head_groups:
            free.setdefault(group.shape(), []).append(key)
    pairs = {}
    for key, group in head_groups.items():
        candidates = free.get(group.shape()) if group.warnings and key not in base_groups else None
        if candidates:
            pairs[key] = candidates.pop(0)
    return pairs


def places(ops, base_lines, head_lines):
    """({base line: place}, {head line: place}), where a place is the number of the block of the diff and, in a block of
    equal lines, the offset in it. Two lines of a replaced block share the place: editing a line does not make its warning
    new."""
    base, head = {}, {}
    for n, (op, i1, i2, j1, j2) in enumerate(ops):
        for k in range(i2 - i1):
            base[base_lines[i1 + k][0]] = (n, k if op == "equal" else None)
        for k in range(j2 - j1):
            head[head_lines[j1 + k][0]] = (n, k if op == "equal" else None)
    return base, head


def unpaired(before, after):
    """The warnings of the declaration `after` that have no pair in `before` (None, or without warnings: all). A pair has
    the same text and the same place in the diff of the lines of the two declarations; each warning of before serves once."""
    if before is None or not before.warnings:
        return list(after.warnings)
    diff = difflib.SequenceMatcher(None, before.shape(), after.shape(), autojunk=False)
    base_place, head_place = places(diff.get_opcodes(), before.lines, after.lines)
    old = Counter((base_place[line], text) for line, text in before.warnings)
    fresh = []
    for line, text in after.warnings:
        pair = (head_place[line], text)
        if old[pair]:
            old[pair] -= 1
        else:
            fresh.append((line, text))
    return fresh


def new_warnings(base_src, base, head_src, head):
    """The warnings of head ([(line from 0, text)]) with no pair among those of base, the same module in the base commit
    (base_src is its source, None if the module is not in the base: then all are new, and so when a source is unreadable).
    A pair is in the same declaration, with the same text and in the same place of the diff of the declaration; the
    declaration may have another name or namespace. A sorry never pairs: it is always returned, because a sorry that is
    there before can hide another one in the same place."""
    if base_src is None:
        return list(head)
    sorries = [w for w in head if is_sorry(w[1])]
    try:
        base_groups = groups(base_src, [w for w in base if not is_sorry(w[1])])
        head_groups = groups(head_src, [w for w in head if not is_sorry(w[1])])
    except Unreadable:
        return list(head)
    moved = renamed(base_groups, head_groups)
    fresh = []
    for key, group in head_groups.items():
        fresh += unpaired(base_groups.get(moved.get(key, key)), group) if group.warnings else []
    return sorted(fresh + sorries)
