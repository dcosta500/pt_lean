"""Self-test cases of the style rules (tools/cicheck/style.py): for each rule a line that fails, a line that passes and an
old line outside the rule that is not changed, and the edge cases of the diff, the lines and the declarations."""
import collections, re

from ..style import changed_lines, comments, find, signature, style_findings

PLAIN, ACTS = "Law/x.lean", "Law/Acts/DL_1_2000/P001.lean"
KEEP = "def keep : Nat := 1\n"
SECTIONS = "## Formalized\n\nx\n\n## Modeling\n\nx\n\n## Findings\n\nx\n\n## Left out\n\nx\n"
HEADER = f"/-! # Foo\n\n{SECTIONS}-/\n"
MODULE = f"import Law.Common\n\n{HEADER}\nnamespace Law.Acts.Foo\n\n/-- Source: art. 1 -/\ndef taxa : Nat := 1\n\nend Law.Acts.Foo\n"
SKIPS = "  skip\n"


def messages(base, head, path=PLAIN):
    fails, warns = style_findings(path, base, head)
    return fails + warns


def tags(base, head, path=PLAIN):
    return {m[len(path) + 2:].split(" ", 1)[0] for m in messages(base, head, path)}


def lines_of(base, head, rule, path=PLAIN):
    """The text in parentheses of the finding of the rule, '' if there is none."""
    found = [re.search(r"\((lines? [^)]*)\)$", m) for m in messages(base, head, path) if m.startswith(f"{path}: {rule} ")]
    return found[0].group(1) if found and found[0] else ""


def theorem(n, name="keepA"):
    """A theorem whose proof, after the by, has n lines."""
    return f"theorem {name} : True := by\n" + SKIPS * n


# (name, rule, a line that fails, a line that passes)
TRIOS = (
    ("N1 def with underscore", "N1", "def keepA_b : Nat := 1\n", "def keepAb : Nat := 1\n"),
    ("N1 def in capitals", "N1", "def KeepA : Nat := 1\n", "def keepA : Nat := 1\n"),
    ("N1 structure in lower case", "N1", "structure keepA where\n  a : Nat\n", "structure KeepA where\n  a : Nat\n"),
    ("N1 inductive with underscore", "N1", "inductive Keep_a where\n  | a\n", "inductive KeepA where\n  | a\n"),
    ("N1 theorem in camel case", "N1", "theorem keepA : True := trivial\n", "theorem keep_a : True := trivial\n"),
    ("N2 short name", "N2", "def x1 : Nat := 1\n", "def keepA : Nat := 1\n"),
    ("N2 instance name", "N2", "instance ab : Inhabited Nat := ⟨1⟩\n", "instance instKeep : Inhabited Nat := ⟨1⟩\n"),
    ("N4 accent", "N4", "def keepAção : Nat := 1\n", "def keepAcao : Nat := 1\n"),
    ("N1 theorem after an attribute in two lines", "N1", "@[simp,\n  inherit_doc] theorem fooBar : True := trivial\n",
     "@[simp,\n  inherit_doc] theorem foo_bar : True := trivial\n"),
    ("N1 private theorem in the next line", "N1", "private\ntheorem fooBar : True := trivial\n",
     "private\ntheorem foo_bar : True := trivial\n"),
    ("N1 def followed by a binder", "N1", "def foo_bar⦃n : Nat⦄ : Nat := n\n", "def fooBar⦃n : Nat⦄ : Nat := n\n"),
    ("F5 with an empty comment before", "F5", "--\nset_option maxRecDepth 1000 in\ntheorem keepA : True := trivial\n",
     "-- deep\nset_option maxRecDepth 1000 in\ntheorem keepA : True := trivial\n"),
    ("C4 comment ending in \\r\\n", "C4", "-- TODO fix\r\ndef keepA : Nat := 1\r\n", "-- a Wednesday\r\ndef keepA : Nat := 1\r\n"),
    ("N4 greek letter", "N4", "def keepA (α : Type) : Nat := 1\n", "def keepA (a : Type) : Nat := 1\n"),
    ("N4 subscript", "N4", "def keepA (h₁ : True) : Nat := 1\n", "def keepA (h1 : True) : Nat := 1\n"),
    ("F1 101 characters", "F1", "-- " + "x" * 98 + "\n", "-- " + "x" * 97 + "\n"),
    ("F2 trailing space", "F2", "def keepA : Nat := 1 \n", "def keepA : Nat := 1\n"),
    ("F2 tab", "F2", "def keepA :\tNat := 1\n", "def keepA : Nat := 1\n"),
    ("F3 semicolon", "F3", "theorem keepA : True := by\n  skip; skip\n", "theorem keepA : True := by\n  skip <;> skip\n"),
    ("F3 two <;>", "F3", "theorem keepA : True := by\n  skip <;> skip <;> skip\n", "theorem keepA : True := by\n  skip\n"),
    ("F5 maxHeartbeats", "F5", "set_option maxHeartbeats 400000 in\ntheorem keepA : True := trivial\n",
     "-- a long decide\nset_option maxHeartbeats 400000 in\ntheorem keepA : True := trivial\n"),
    ("F5 maxRecDepth in two lines", "F5", "set_option maxRecDepth\n  1000 in\ntheorem keepA : True := trivial\n",
     "set_option maxRecDepth -- deep\n  1000 in\ntheorem keepA : True := trivial\n"),
    ("C1 Source above 400", "C1", "/-- Source: " + "x" * 393 + " -/\ndef keepA : Nat := 1\n",
     "/-- Source: " + "x" * 392 + " -/\ndef keepA : Nat := 1\n"),
    ("C1 Source in several lines", "C1", "/-- Source: " + "x \n  " * 200 + " -/\ndef keepA : Nat := 1\n",
     "/-- Source: " + "x \n  " * 190 + " -/\ndef keepA : Nat := 1\n"),
    ("C4 TODO", "C4", "-- TODO fix\ndef keepA : Nat := 1\n", "-- a Wednesday\ndef keepA : Nat := 1\n"),
    ("C4 #eval", "C4", "-- #eval f 3\ndef keepA : Nat := 1\n", "-- evaluates f\ndef keepA : Nat := 1\n"),
    ("C4 commented code", "C4", "-- def keepB : Nat := 2\ndef keepA : Nat := 1\n", "-- the other def\ndef keepA : Nat := 1\n"),
    ("P1 proof of 31 lines", "P1", theorem(31), theorem(30)),
    ("P1 def of 41 lines", "P1", "def keepA : Nat :=\n" + "  1\n" * 40, "def keepA : Nat :=\n" + "  1\n" * 39),
)


def trio_cases(case):
    for name, rule, bad, good in TRIOS:
        old = bad + KEEP
        other = bad + KEEP.replace("keep", "other")
        case(f"style: {name} fails in a new line", rule in tags(KEEP, KEEP + bad))
        case(f"style: {name} passes when conform", rule not in tags(KEEP, KEEP + good))
        case(f"style: {name}, an old line, passes next to a changed one", rule not in tags(old, other))


def module_cases(case):
    lines = lambda n: "-- c\n" * n
    case("style: a module of 1400 lines with 200 lone \\r in comments passes",
         "P1" not in tags(None, "-- c\rd\n" * 200 + lines(1200)))
    case("style: the message of the module cap says the lines of the file",
         "has 1501 lines" in messages(None, "-- c\rd\n" * 10 + lines(1491))[0])
    case("style: module of 1500 lines passes", "P1" not in tags(None, lines(1500)))
    case("style: module of 1501 lines fails", "P1" in tags(None, lines(1501)))
    case("style: a module already above the cap that grows fails", "P1" in tags(lines(1600), lines(1601)))
    case("style: a module already above the cap that changes without growing passes",
         "P1" not in tags(lines(1600), lines(1599) + "-- d\n"))
    case("style: a module that grows to above the cap fails", "P1" in tags(lines(1400), lines(1501)))
    case("style: a module of 1500 lines with \\r\\n passes", "P1" not in tags(None, "-- c\r\n" * 1500))


def acts_cases(case):
    case("style: a good module of Law/Acts passes", messages(None, MODULE, ACTS) == [])
    no_source = MODULE.replace("/-- Source: art. 1 -/\n", "")
    case("style: C1 without Source: fails in a new module", "C1" in tags(None, no_source, ACTS))
    case("style: C1 without Source: fails in a changed module", "C1" in tags(MODULE, no_source, ACTS))
    no_findings = MODULE.replace("## Findings\n\nx\n\n", "")
    case("style: C5 without the Findings section fails", "C5" in tags(None, no_findings, ACTS))
    case("style: C5 with the section deleted fails", "C5" in tags(MODULE, no_findings, ACTS))
    case("style: C5 names the section that is missing", "findings" in messages(None, no_findings, ACTS)[0])
    case("style: C5 says modelling choices or readings",
         "modelling choices or readings" in messages(None, MODULE.replace("## Modeling", "## Other"), ACTS)[0])
    case("style: C5 with 'Observations (not counted as findings)' fails",
         "C5" in tags(None, MODULE.replace("## Findings", "## Observations (not counted as findings)"), ACTS))
    case("style: C5 with 'Findings (none)' passes", "C5" not in tags(None, MODULE.replace("## Findings", "## Findings (none)"), ACTS))
    case("style: C5 with 'Finding' passes", "C5" not in tags(None, MODULE.replace("## Findings", "## Finding"), ACTS))
    for title, ok in (("No findings", True), ("Findings: there are no findings", True), ("Findings (none)", True),
                      ("Observations (not findings)", False), ("Remarks that are not findings", False)):
        case(f"style: C5 with '{title}' {'passes' if ok else 'fails'}",
             ("C5" not in tags(None, MODULE.replace("## Findings", "## " + title), ACTS)) == ok)
    case("style: C5 without a header fails", "C5" in tags(None, MODULE.replace(HEADER, "/- x -/\n"), ACTS))
    case("style: C5 with an old header passes next to a changed line",
         "C5" not in tags(no_findings, no_findings.replace("def taxa", "def taxas"), ACTS))
    case("style: C5 with the headings in the lines that do not start with # or ** fails",
         "C5" in tags(None, MODULE.replace("## ", ""), ACTS))
    case("style: outside Law/Acts there is no C5, P2, P3 or presence",
         not {"C5", "P2", "P3"} & tags(None, "def taxa : Nat := 1\n")
         and not any("Source:" in m for m in messages(None, "def taxa : Nat := 1\n")))


def order_cases(case):
    no_space = MODULE.replace("namespace Law.Acts.Foo\n", "")
    case("style: P2 without namespace fails", "P2" in tags(MODULE, no_space, ACTS))
    case("style: P2 with the old file without namespace passes next to a changed line",
         "P2" not in tags(no_space, no_space.replace("def taxa", "def taxas"), ACTS))
    late = MODULE.replace("import Law.Common\n\n", "").replace("end Law", "import Law.Gen\nend Law")
    case("style: P2 with an import after the header fails", "P2" in tags(MODULE, late, ACTS))
    case("style: P2 with a declaration before the namespace fails",
         "P2" in tags(None, MODULE.replace("namespace", "def early : Nat := 1\nnamespace"), ACTS))
    case("style: P2 is not counted when the import and namespace lines are the same",
         "P2" not in tags(MODULE, MODULE.replace("namespace", "def early : Nat := 1\nnamespace"), ACTS))
    case("style: P2 with a header after the namespace fails",
         "P2" in tags(None, f"import Law.Common\nnamespace Foo\n{HEADER}end Foo\n", ACTS))
    case("style: P2 without a final end fails", "P2" in tags(None, MODULE.replace("end Law.Acts.Foo\n", ""), ACTS))
    case("style: P3 with an import of Law.Acts fails", "P3" in tags(MODULE, MODULE.replace("Law.Common", "Law.Acts.Bar"), ACTS))
    case("style: P3 ignores case", "P3" in tags(None, MODULE.replace("Law.Common", "Law.ACTS.Bar"), ACTS))
    case("style: P3 passes with Law.Common", "P3" not in tags(None, MODULE, ACTS))
    old = MODULE.replace("Law.Common", "Law.Acts.Bar")
    case("style: P3 with an old import passes next to a changed line",
         "P3" not in tags(old, old.replace("def taxa", "def taxas"), ACTS))


def name_cases(case):
    def n(head):
        return tags(None, head) & {"N1", "N2"}

    case("style: a name in the next line is read", "N1" in n("def\n  keepA_b : Nat := 1\n"))
    case("style: «a_b» passes N1", "N1" not in n("def «a_b» : Nat := 1\n"))
    case("style: «a b» passes N1", "N1" not in n("def «a b» : Nat := 1\n"))
    case("style: Valido by cases passes N1", "N1" not in n("def Valido : Nat → Prop\n  | 0 => True\n  | _ => False\n"))
    case("style: A.b_c fails N1", "N1" in n("def A.keep_b : Nat := 1\n"))
    case("style: the f. of f.{u} is the name", n("def taxa.{u} : Nat := 1\n") == set())
    case("style: def Dia : Type passes N1", "N1" not in n("def Dia : Type := Nat\n"))
    case("style: abbrev Dia := Nat passes N1", "N1" not in n("abbrev Dia := Nat\n"))
    case("style: def Valido : Prop passes N1", "N1" not in n("def Valido (n : Nat) : Prop := n = 1\n"))
    case("style: def Taxa : Nat fails N1", "N1" in n("def Taxa : Nat := 3\n"))
    case("style: def LIMITE := 30 fails N1", "N1" in n("def LIMITE := 30\n"))
    case("style: a notation and a macro have no name findings",
         n("notation \"a\" => 1\nmacro \"foo\" : tactic => `(tactic| skip)\n") == set())


def size_cases(case):
    def p1(head, base=None):
        return "P1" in tags(base, head)

    case("style: a proof of 30 lines passes and one of 31 fails", not p1(theorem(30)) and p1(theorem(31)))
    case("style: a def of 40 lines passes and one of 41 fails",
         not p1("def keepA : Nat :=\n" + "  1\n" * 39) and p1("def keepA : Nat :=\n" + "  1\n" * 40))
    old = theorem(31)
    middle = old.split("\n")
    middle[15] = "  rfl"
    case("style: a declaration changed by a line in the middle fails", p1("\n".join(middle), old))
    blank = "/-- Source: a\n\n" + "x " * 300 + " -/\ndef keepA : Nat := 1\n"
    case("style: C1 stops at a blank line", "C1" not in tags(None, blank))
    docs = old + "\n/-- one -/\ndef keepB : Nat := 1\n"
    case("style: the docstring of the next declaration does not change this one", not p1(docs.replace("one", "two"), docs))
    case("style: only the long one of two equal examples is reported",
         lines_of(None, theorem(31, "example").replace("theorem example", "example") + "\n"
                  + theorem(29, "example").replace("theorem example", "example"), "P1") == "line 1")
    let = "theorem keepA :\n    let x := 3\n    x = 3 := by\n"
    case("style: the := of a let is not the start of the proof", not p1(let + SKIPS * 30) and p1(let + SKIPS * 31))
    case("style: the proof starts after := by", not p1(theorem(30)) and p1(theorem(31)))
    case("style: the proof after := by skip counts that line", not p1(theorem(29).replace("by\n", "by skip\n", 1))
         and p1(theorem(30).replace("by\n", "by skip\n", 1)))
    case("style: the by in the next line is skipped", not p1("theorem keepA : True :=\n  by\n" + SKIPS * 30)
         and p1("theorem keepA : True :=\n  by\n" + SKIPS * 31))
    case("style: bypass is not a by", p1("theorem keepA : True :=\n  bypass\n" + SKIPS * 30))
    matched = "theorem keepA : match 1 with\n  | 0 => True\n  | _ => False := by\n"
    case("style: a match in the statement does not start the proof", not p1(matched + SKIPS * 30) and p1(matched + SKIPS * 31))
    long = "theorem keepA :\n" + "    True ∧\n" * 38 + "    True := by\n  skip\n"
    case("style: a statement of 40 lines with a proof of one passes", not p1(long))
    case("style: a where at column 0 is part of the declaration",
         p1("structure Keep\nwhere\n" + "  a : Nat\n" * 39) and not p1("structure Keep\nwhere\n" + "  a : Nat\n" * 38))
    case("style: a deriving at column 0 is part of the declaration",
         p1("structure Keep where\n" + "  a : Nat\n" * 39 + "deriving Repr\n"))
    bars = "theorem keepA : ∀ n : Nat, n = n\n  | 0 => rfl\n"
    case("style: the proof by | starts at the bar", not p1(bars + "  | n => rfl\n" * 29) and p1(bars + "  | n => rfl\n" * 30))


def line_cases(case):
    case("style: a file all in \\r\\n gives no F2 and no F1",
         not {"F2", "F1"} & tags(KEEP * 2, KEEP.replace("\n", "\r\n") * 2 + "def other : Nat := 2\r\n"))
    for ch in ("\r", "\x0b", "\x0c", "\x1c", "\x85", "\u2028", "\u2029"):
        old = f"/-- {'x' * 120}{ch}b -/ \ndef keep_x : Nat := 1\n"      # the line of the docstring breaks F1 and F2
        base = re.sub(r"\r\n?", "\n", old)
        case(f"style: {ch!r} in an old docstring does not count lines",
             lines_of(base, old + "def other_x : Nat := 1\n", "N1") == "line 3")
        case(f"style: {ch!r} in an old docstring gives no F1 or F2 for the old line",
             not {"F1", "F2"} & tags(base, old + "def other_x : Nat := 1\n"))
    case("style: -- inside a string and a block is not a comment of C4",
         "C4" not in tags(None, 'def keepA : String := "-- TODO"\n/- -- TODO -/\n'))
    many = "".join(f"-- {'x' * 100}\n" for _ in range(25))
    case("style: more than 20 lines show 20 and the rest", "and 5 more" in lines_of(None, many, "F1"))
    case("style: N4 says the identifier", "keepAção" in messages(None, "def keepAção : Nat := 1\n")[0])
    deleted = "def keep_x : Nat :=\n  1\n  + 1\n"
    case("style: only deleted lines in an old declaration give nothing",
         messages(deleted, "def keep_x : Nat :=\n  1\n") == [])
    case("style: lambda glued to a name is not a non-ASCII identifier", "N4" not in tags(None, "def keepA := λx => x\n"))
    case("style: the lines are grouped and numbered from 1", lines_of(KEEP, KEEP + "-- " + "x" * 98 + "\n" * 2 + "-- " + "x" * 98, "F1")
         == "lines 2, 4")
    case("style: F3 is a warning and not a failure", style_findings(PLAIN, None, "def a_ := 1; 2\n")[1] != []
         and not any("F3" in m for m in style_findings(PLAIN, None, "def a_ := 1; 2\n")[0]))


def whole_cases(case):
    bad = "def x_1 : Nat := 1 \n"
    case("style: a new file is checked whole", {"N1", "N2", "F2"} <= tags(None, bad))
    case("style: a path that changed is a new file", {"N1", "N2", "F2"} <= tags(None, KEEP + bad))
    case("style: unreadable source gives nothing", style_findings(PLAIN, None, "/- never closed\n") == ([], []))
    old = theorem(31) + "\n/-- a -/\ndef keepB : Nat := 1\n"
    case("style: option A: a new module above the cap fails", "P1" in tags(None, "-- c\n" * 1501))
    case("style: a module changed with no growth passes", "P1" not in tags("-- c\n" * 1600, "-- d\n" + "-- c\n" * 1599))
    case("style: an old long declaration passes when another changes", "P1" not in tags(old, old.replace("keepB", "keepC")))


def helper_cases(case):
    src = "-- a\n/- b\n -/\ndef x := \"-- no\"\n/-- c -/\n"
    case("style: comments gives the line and the text", comments(src) == [(0, "-- a"), (1, "/- b\n -/"), (4, "/-- c -/")])
    case("style: signature reads the type and the value", signature(" (n : Nat) : Nat := n + 1") == (" Nat ", " n + 1"))
    case("style: signature skips the := of a let", signature(" : let x := 1\n  x = 1 := by") == (" let x := 1\n  x = 1 ", " by"))
    case("style: signature takes | as the start", signature(" : Nat → Nat\n  | 0 => 1") == (" Nat → Nat\n  ", "| 0 => 1"))
    case("style: signature has none without a value", signature(" : Nat") is None)


LAST = "  exact " + "(id " * 25 + "trivial" + ")" * 25         # a line above 100 characters
OLD = f"theorem oldBad : True := by\n  skip\n{LAST}\n"
NEW = f"theorem novo_x : True := by\n  skip\n{LAST}\n"
WHY = "-- why\nset_option maxRecDepth 1000 in\n"
PREFIXES = ("@[simp]\n", "private\n", "noncomputable\n", "open Classical in\n", WHY, "@[simp,\n  inherit_doc]\n",
            "@[simp]\nprivate\nopen Classical in\n" + WHY)


def own_line_cases(case):
    # attributes, modifiers and `in` heads in their own lines belong to the declaration after them
    for prefix in PREFIXES:
        name = repr(prefix)
        bad, good = "def keep_x : Nat := 1\n", "def taxaOk : Nat := 2\n"
        case(f"style: {name} above a declaration does not change the one before",
             "N1" not in tags(bad + good, bad + prefix + good))
        proof = theorem(30)
        case(f"style: {name} above a declaration does not lengthen the proof before",
             "P1" not in tags(proof + good, proof + prefix + good))
        case(f"style: {name} added above an old declaration makes it changed",
             "N1" in tags("def keepA_b : Nat := 1\n", prefix + "def keepA_b : Nat := 1\n"))
        case(f"style: {name} with \\r\\n does not change the one before",
             "N1" not in tags(bad + good, (bad + prefix + good).replace("\n", "\r\n")))
    alone = "@[simp]\n\ndef taxaOk : Nat := 2\n"
    before = "def keep_x : Nat := 1\n"
    case("style: an attribute and a blank line before a declaration belong to it, not to the one before",
         "N1" not in tags(before + alone, before + alone.replace("simp", "inline")))


def insertion_cases(case):
    # a new declaration is not aligned with an old one that stays
    base, tail = OLD + "\n", "".join(f"def taxa{k}Z : Nat := 1\n" for k in range(40))
    for name, head, line in (("after", base + NEW, 7), ("before", NEW + "\n" + OLD, 3),
                             ("in the middle", base + NEW + "\n" + tail, 7)):
        case(f"style: a new theorem {name} the old one: only its last line is checked",
             lines_of(base + (tail if "middle" in name else ""), head, "F1") == f"line {line}"
             and "N1" not in tags(base, head))
    doc = "/-- doc -/\n"
    case("style: a copy with its docstring is a new declaration",
         lines_of(doc + base, doc + base + doc + NEW, "F1") == "line 9")
    edited = base.replace("  skip\n", "  skip -- x\n")
    case("style: the old one edited too: only its edit and the new one count",
         lines_of(base, edited + NEW, "F1") == "line 7" and "C4" not in tags(base, edited + NEW))
    renamed = base.replace("oldBad", "oldBad2")
    case("style: the old one renamed too: the renamed line and the new one count",
         lines_of(base, renamed + NEW, "F1") == "line 7" and "N1" in tags(base, renamed + NEW))


def move_cases(case):
    # a block that moves has not changed
    one, two = OLD, OLD.replace("oldBad", "twoBad")
    case("style: two declarations swapped are not changed", messages(one + two, two + one) == [])
    spaced = lambda inside, outside: f"namespace A\n{inside}end A\nnamespace B\n{outside}end B\n"
    case("style: a declaration moved to another namespace is not changed",
         messages(spaced(OLD, ""), spaced("", OLD)) == [])
    ex = f"example : True := by\n  skip\n{LAST}\n"
    case("style: an exact copy of an example counts once, the one after the old", lines_of(ex, ex + "\n" + ex, "F1") == "line 7")
    heading = f"/-! # H\n\ncommon {'x' * 120} -/\n\ndef taxaA : Nat := 1\n"
    other = heading.split("def")[0].replace("# H", "# Other")
    case("style: two /-! blocks with the same last line are told apart",
         lines_of(heading, other + heading, "F1") == "line 3" and "line" in lines_of(heading, heading + other, "F1"))
    big = "/- alpha\n  " + "a" * 110 + "\n  mid\n  " + "b" * 110 + "\n  end -/\n"
    moved = "/- beta\n  other -/\n\ndef taxaD : Nat := 2\n\n" + big.replace("mid", "mid2")
    case("style: a new comment in the line of an old one does not take its key",
         "F1" not in tags(big + "\ndef taxaD : Nat := 1\n", moved))
    opener = "/-\n  one\n  " + "a" * 110 + "\n  tail\n-/\n"
    case("style: a moved comment whose first line is only the opener keeps its old lines",
         "F1" not in tags(opener + "\ndef taxaD : Nat := 1\n",
                          "/-\n  two\n-/\n\ndef taxaD : Nat := 2\n\n" + opener.replace("tail", "tail2")))
    case("style: blank lines added inside an old proof count", "P1" in tags(theorem(29), theorem(29).replace(
         "  skip\n  skip\n", "  skip\n\n\n  skip\n", 1)))
    blanks = "def taxaA : Nat := 1\n" + "\n" * 5000
    found = style_findings(PLAIN, blanks + "def taxaB : Nat := 1\n", blanks + "def taxaC : Nat := 1\n")
    gone = "theorem oldBad : True := by\n  simp\n  skip\n\n  trivial\n"
    case("style: a line deleted before a blank line in an old declaration gives nothing",
         messages(gone, gone.replace("  skip\n", "")) == [])
    case("style: a note between two blank lines is the only changed line",
         changed_lines("def taxaA : Nat := 1\n\n\ndef taxaB : Nat := 1\n",
                       "def taxaA : Nat := 1\n\n-- a note\n\ndef taxaB : Nat := 1\n") == ({2}, {2}))
    case("style: 5000 blank lines on both sides run", isinstance(found, tuple))


def pairing_cases(case):
    # each step of pair_blocks and the lines that blocks_of takes
    x = "x" * 110
    d = f"theorem a_b : True := by\n  exact {x}\n"
    old = "namespace B\n" + d + "end B\n"
    case("style: the same key and text pairs first, in its namespace",
         lines_of(old, "namespace A\n" + d + "end A\n" + old, "F1") == "line 3")
    a = f"example : True := by\n  exact a{x}\n  exact b{x}\n  exact c{x}\n  skip\n\n"
    c = "example : True := by\n  trivial\n\n"
    case("style: the key is paired only when it is the only one left on each side",
         lines_of(a, c + a.replace("skip", "simp"), "F1") == "")
    ex = "example : True := by\n" + "".join(f"  exact a{i}\n" for i in range(33)) + "\n"
    case("style: the key is paired only when it is the only one left on each side (P1)",
         messages(ex, "example : True := by\n  trivial\n\n" + ex.replace("  exact a5\n", "")) == [])
    o, new = f"theorem oldBad : True := by\n  exact {x}\n", f"theorem novo_x : 2 = 2 := by\n  exact {x}\n"
    case("style: a renamed declaration pairs by its lines without the name",
         lines_of(o + "\n", o.replace("oldBad", "old_x") + "\n" + new + "\n", "F1") == "line 5")
    doc = f"/-- one\n{x} -/\n"
    block = doc + "def taxaA : Nat := 1\n"
    case("style: the docstring above a declaration is part of its block",
         lines_of(block + "\n", doc + "def taxaB : Nat := 2\n\n" + block + "\n", "F1") == "line 2")
    h, cm = "/-! # Header -/\n\n", f"/-! # A\nz\n{x} -/\n"
    other, edited = cm.replace("# A", "# B"), cm.replace("\nz", "\ny")
    case("style: a comment alone in its lines is a block of its own",
         lines_of(h + cm + "\n", h + edited + "\n" + other + "\n", "F1") == "line 9")


LONG = "x" * 110                       # a line with it is above 100 characters
LINE_RULES = {"F1", "F2", "F3", "F5", "N4", "C4", "C1"}


def kept_cases(case):
    # a line that was in the base is not a finding of the line rules wherever it goes, unless the head has more copies
    doc = f"/-- {LONG} -/\n"
    case("style: a blank line added between a long docstring and its declaration gives nothing",
         messages(doc + "def taxaA : Nat := 1\n", doc + "\ndef taxaA : Nat := 1\n") == [])
    case("style: a blank line deleted between a long docstring and its declaration gives nothing",
         messages(doc + "\ndef taxaA : Nat := 1\n", doc + "def taxaA : Nat := 1\n") == [])
    note = f"-- {LONG}\n"
    case("style: a new declaration between a long comment and the old declaration gives nothing",
         messages(note + "def taxaA : Nat := 1\n", note + "def taxaB : Nat := 1\ndef taxaA : Nat := 1\n") == [])
    split = f"theorem taxa_meio : True := by\n  skip\n  exact {LONG}1\n  exact {LONG}2\n  skip\n"
    cut = f"theorem taxa_meio : True := by\n  skip\n  exact {LONG}1\ntheorem segunda_metade : True := by\n"
    case("style: an old proof with long lines split by a new head gives no F1",
         messages(split, cut + f"  exact {LONG}2\n  skip\n") == [])
    case("style: an old def with long lines split by a new head gives no F1",
         messages(split.replace("theorem taxa_meio : True := by", "def taxaMeio : Nat :=").replace("exact ", ""),
                  cut.replace("theorem taxa_meio : True := by", "def taxaMeio : Nat :=").replace("exact ", "")
                  .replace("theorem segunda_metade : True := by", "def segundaMetade : Nat :=")
                  + f"  {LONG}2\n  skip\n") == [])


def join_cases(case):
    one = f"theorem prova_a : True := by\n  exact {LONG}a\n" + "  skip\n" * 19
    two = one.replace("prova_a", "prova_b").replace(f"{LONG}a", f"{LONG}b")
    joined = one + two.split("\n", 1)[1]
    case("style: two old proofs joined into one give P1 and no F1 on the old lines",
         "P1" in tags(one + "\n" + two, joined) and "F1" not in tags(one + "\n" + two, joined))
    first = "theorem prova_a : True := by\n  skip\n" + f"  exact {LONG}\n"
    second = "theorem oldBad : True := by\n  skip\n"
    moved = (first.replace(f"  exact {LONG}\n", ""), second + f"  exact {LONG}\n")
    got = tags(first + "\n" + second, moved[0] + "\n" + moved[1])
    case("style: an old long line moved to another old declaration gives no F1 but the N1 of that one",
         "F1" not in got and "N1" in got)
    copy = first + "\n" + first.replace("prova_a", "prova_b")
    case("style: one long line in the base and two copies in the head give exactly one F1",
         lines_of(first, copy, "F1") == "line 7")


def namespace_cases(case):
    fim = "def fim (a b : Nat) : Nat :=\n  match a with\n  | 0 => b\n  | _ => a\n"
    nova = "\n" + fim.replace("fim", "prazoTotal")
    resto = "".join(f"\n/-- Taxa. -/\ndef taxa{n} : Nat := 1\n" for n in ("Um", "Dois", "Tres", "Quatro", "Cinco"))
    base = "namespace Velho\n\n/-- Um. -/\n" + fim + resto + "\nend Velho\n"
    head = "namespace Novo\n\n/-- Um prazo. -/\n" + fim + nova + resto + "\nend Novo\n"
    case("style: an old declaration with a new namespace and docstring pairs by its code", "N2" not in tags(base, head))


def counting_cases(case):
    # the second comparison of what is left, and the count of the copies by text
    head, exact = "theorem base_um : True := by\n", f"  exact {LONG}\n"
    case("style: what is left is compared again, in order",
         lines_of(head + "  skip\n" + exact, head + "theorem novo_um : True := by\n" + exact + "  skip\n" + exact, "F1")
         == "line 3")
    case("style: a line counts only if the head has more copies of its text",
         lines_of(head + exact * 3, head + "theorem novo_um : True := by\n" + exact + "theorem novo_dois : True := by\n"
                  + exact * 2, "F1") == "")


def source_cases(case):
    doc = "/-- Frase.\nSource: art. 1: " + ("a" * 80 + "\n") * 6
    case("style: a Source: added below an old long one does not count for the old",
         "C1" not in tags(doc + "-/\ndef taxaA : Nat := 1\n", doc + "Source: art. 2.\n-/\ndef taxaA : Nat := 1\n"))

    def two(a, b):
        return f"/-- Source: {'a' * a}\n  Source: {'b' * b} -/\ndef taxaA : Nat := 1\n"

    case("style: two Source: of 240 characters in a docstring pass", "C1" not in tags(None, two(232, 232)))
    case("style: the first Source: with 401 characters fails alone", lines_of(None, two(393, 232), "C1") == "line 1")
    case("style: the second Source: with 401 characters fails alone", lines_of(None, two(232, 393), "C1") == "line 2")


OLD_MODULE = (f"/-- Source: {'a' * 200}\n  {'b' * 200} -/\ndef taxaUm : Nat := 1\n\n-- TODO later\n\n"
              f"set_option maxHeartbeats 400000 in\ntheorem prova_um : True := by\n  skip; skip\n  exact {LONG}\n\n"
              "def taxa\u03b1 : Nat := 1\ndef taxaDois : Nat := 1 \n\n"
              f"theorem prova_dois : True := by\n  skip; skip\n  exact {LONG}\n")
FRAGMENTS = ([""], ["-- a note"], ["def taxaNova : Nat := 1"], ["theorem prova_nova : True := by", f"  exact {LONG}"],
             ["theorem metade_b : True := by"])


def inserted(lines, at, fragment):
    return "\n".join(lines[:at] + fragment + lines[at:]) + "\n"


def line_findings_at(lines, at, fragment):
    """[(rule, text of the line, line)] of the line rules for the module with the fragment at `at`; None if unreadable."""
    text = inserted(lines, at, fragment)
    found = find(PLAIN, OLD_MODULE, text)
    rows = text.split("\n")
    return None if found is None else [(rule, rows[n], n) for rule, _, n in found if rule in LINE_RULES and n is not None]


def respects(found, at, fragment):
    """Identical lines are told apart by nobody, so a finding is counted by (rule, text): on an old line only if the
    fragment has that text, and never more than the copies of the text in the fragment."""
    copies = collections.Counter(fragment)
    counted = collections.Counter((rule, line) for rule, line, _ in found)
    old = [line for _, line, n in found if not at <= n < at + len(fragment)]
    return all(line in copies for line in old) and all(k <= copies[line] for (_, line), k in counted.items())


def property_cases(case):
    # an old violation stays unseen wherever a fragment goes: a line of the base is no finding of the line rules
    lines = OLD_MODULE.split("\n")[:-1]
    inside = {k for r, t in comments(OLD_MODULE) for k in range(r + 1, r + t.count("\n") + 1)}
    for fragment in FRAGMENTS:
        found = {at: line_findings_at(lines, at, fragment) for at in range(len(lines) + 1)
                 if not (at in inside and fragment != [""])}
        found = {at: f for at, f in found.items() if f is not None}
        bad = [at for at, f in found.items() if not respects(f, at, fragment)]
        case(f"style: inserting {fragment!r} anywhere gives no line finding on an old line", bad == [])
        if LONG in "".join(fragment):
            ones = [at for at, f in found.items() if sum(rule == "F1" for rule, _, _ in f) != 1]
            case(f"style: inserting {fragment!r} gives exactly one F1 wherever it goes", ones == [])


def all_cases(case):
    for group in (trio_cases, module_cases, acts_cases, order_cases, name_cases, size_cases, line_cases, whole_cases,
                  helper_cases, own_line_cases, insertion_cases, move_cases, pairing_cases, kept_cases, join_cases,
                  counting_cases, namespace_cases, source_cases, property_cases):
        group(case)
