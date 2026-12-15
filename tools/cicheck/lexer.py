"""The Lean lexer of the checker: Lean source without comments and with the content of strings erased."""
import re

# letter-like characters of Lean's isLetterLike (Init/Meta.lean): Greek but lambda, Pi and Sigma, Coptic, Latin-1 and Extended-A, ...
LETTERLIKE = "\u03b1-\u03ba\u03bc-\u03c9\u0391-\u039f\u03a1\u03a2\u03a4-\u03a9\u03ca-\u03fb\u1f00-\u1ffe\u2100-\u214f\U0001d49c-\U0001d59f\u00c0-\u00d6\u00d8-\u00f6\u00f8-\u017f"

CHAR_LITERAL = re.compile(r"""'(?:\\x[0-9a-fA-F]{2}|\\u[0-9a-fA-F]{4}|\\[\\"'rnt]|[^\\'\n])'""")
STRING_ESCAPE = re.compile(r"""\\(?:[\\"'rnt\n]|x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4})""")      # with the gap: a \ before a line break
RAW_STRING = re.compile(r'r(#*)"')
# Where the scanner may open something. A comment, string or character begins only at the start of a Lean token (the longest
# match in its token table), so the scanner opens them only after the characters measured in main, and anything else is
# Unreadable. No token of Init, the builtin parsers or the notations of main has "--" or "/-" after them (but <-, \/ and
# /\ have), a " (no token has one), a ' (but ]' ×' ⊕' have), nor letters after them (but #check, #eval): so only BLANK
# before -- and /-, OPEN_OK before " r" and a character, and IDENT_AFTER before the first letter of an identifier x'.
# Lean's isIdFirst and isIdRest (Init/Meta.lean): ASCII, the letter-like ranges and the subscripts; nothing else continues one.
ID_FIRST = re.compile(f"[A-Za-z_{LETTERLIKE}]")
ID_REST = re.compile(f"[A-Za-z0-9_'!?{LETTERLIKE}\u2080-\u2089\u2090-\u209c\u1d62-\u1d6a\u2c7c]")
BLANK = " \r\n"
OPEN_OK = BLANK + "⟨(,["
IDENT_AFTER = BLANK + "([⟨.|"
# A word of the rules is a run of characters that both Python's \w (with ' ! ?) and Lean's isIdFirst/isIdRest accept: a
# character that Lean does not take in an identifier (λ, Σ, 中, ², ₀ first...) ends the word, as in Lean; one that \w does not
# take (℀, ᾽...) ends it too, as before. So a word is never longer than Lean's identifier nor than the old \w word.
WORD_FIRST = f"(?:(?=[^\\W\\d]){ID_FIRST.pattern})"
WORD_REST = f"(?:(?=[\\w'!?]){ID_REST.pattern})"


class Unreadable(Exception):
    """Lean source the scanner cannot read with certainty: the check fails closed."""


def erased(src, i, j):              # a multiline string ends on a line that does not start at column 0
    k = src.count("\n", i, j)
    return '"' + "\n" * k + " " * (k > 0) + '"'


def block_comment(src, i, out):
    """The nested /- -/ that starts at i: (end, pieces to append to out)."""
    n = len(src)
    depth, j = 1, i + 3                   # Lean skips the character after /- (/-- and /-! are doc tokens): /-/ is not closed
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
        return j, [nl] if nl else []
    return j, [" " + nl]


def line_comment(src, i):
    """The -- that starts at i, up to the end of the line: (end, no pieces)."""
    j = src.find("\n", i)
    return (len(src) if j < 0 else j), []


def guillemets(src, i, out):
    """The «...» that starts at i: (end, pieces to append to out)."""
    j = src.find("»", i + 1) + 1
    if not j:
        raise Unreadable("unclosed «")
    # a simple «name» is its text between spaces (so BANNED sees «IO».println; IDENT reads `a. b ` as a.b), except `have`
    # (it must not pass as the tactic) and after a + (SIGN_PLUS needs the item glued to the sign, a space would hide it)
    name, last = src[i + 1:j - 1], next((x.strip()[-1] for x in reversed(out) if x.strip()), "")
    return j, [f" {name} " if re.fullmatch(r"[A-Za-z_][\w']*", name) and name != "have" and last != "+" else "«x»"]


def string(src, i, prev):
    """The string that starts at i: (end, its erased form)."""
    n, j = len(src), i + 1
    if prev not in OPEN_OK:
        raise Unreadable(f"a \" after {prev!r}")
    while j < n and src[j] != '"':
        m = STRING_ESCAPE.match(src, j) if src[j] == "\\" else None
        if src[j] == "\\" and not m:           # Lean fails in the middle of the string and reads tokens from there
            raise Unreadable("invalid escape in a string")
        j = m.end() if m else j + 1
    if j >= n:
        raise Unreadable("unclosed string")
    j += 1
    return j, [erased(src, i, j)]


def raw_string(src, i):
    """The r#"..."# that starts at i (RAW_STRING matches there): (end, its erased form)."""
    m = RAW_STRING.match(src, i)
    j = src.find('"' + m.group(1), m.end()) + len(m.group(1)) + 1
    if j <= len(m.group(1)):
        raise Unreadable('unclosed r#"')
    return j, [erased(src, i, j)]


def quote(src, i, prev):
    """The ' at i: part of an identifier (x') or a character literal: (end, pieces to append to out)."""
    c = src[i]
    k = i                                   # the identifier characters before the ', less a leading ! or ?
    while k and ID_REST.match(src[k - 1]):
        k -= 1
    before, k = src[k - 1] if k else " ", k + len(re.match(r"[!?]*", src[k:i]).group())
    if k < i:                               # x' is an identifier, not a number (1') and not after a token (#check')
        if not (ID_FIRST.match(src[k]) and before in IDENT_AFTER):
            raise Unreadable("a ' that continues neither an identifier nor a token start")
        return i + 1, [c]
    m = CHAR_LITERAL.match(src, i)
    if not m or prev not in OPEN_OK:
        raise Unreadable("a ' that is neither part of an identifier nor a character literal at a token start")
    return m.end(), ["'x' "]


def strip_comments(src):
    """Lean source without comments (nested /- -/, and -- to the end of the line) and with the content of every string
    erased: "" stays, and so do the line breaks. No string is read as interpolated, because forbidden_lean forbids the
    parsers that interpolate. A «simple identifier» is its text between spaces, any other «...» the atom «x». Raises
    Unreadable for what Lean would reject or the scanner cannot tell: an unclosed /-, string, r#" or «, a stray '."""
    out, i, n = [], 0, len(src)
    while i < n:
        two, c, prev = src[i:i + 2], src[i], src[i - 1] if i else " "
        if two in ("/-", "--") and prev not in BLANK:
            raise Unreadable(f"{two} after {prev!r}: Lean may read a token that ends in it")
        if two == "/-":
            j, pieces = block_comment(src, i, out)
        elif two == "--":
            j, pieces = line_comment(src, i)
        elif c == "«":
            j, pieces = guillemets(src, i, out)
        elif c == '"':
            j, pieces = string(src, i, prev)
        elif c == "r" and RAW_STRING.match(src, i) and prev in OPEN_OK:
            j, pieces = raw_string(src, i)
        elif c == "'":
            j, pieces = quote(src, i, prev)
        else:
            j, pieces = i + 1, [c]
        out += pieces
        i = j
    out = "".join(out)
    if out.count("\n") != src.count("\n"):
        raise Unreadable("a line break inside a «...»")      # the line numbers of the two texts must agree
    return out
