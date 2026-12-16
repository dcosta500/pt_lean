"""Self-test cases of the new compiler warnings of a module (tools/cicheck/lean_warnings.py): the warnings of a module
against those of its base version, and the groups that give each verdict to the case function of cicheck.tests.self_test."""
import os, tempfile

from ..lean_warnings import declarations, new_warnings, read_messages, read_source

UNUSED_H, UNUSED_G = "unused variable `h`", "unused variable `g`"
THEOREM_A = "theorem a (h : True) : True := trivial\n"
THEOREM_B = "theorem b : True := trivial\n"
SORRY_TEXT = "declaration uses 'sorry'"
LINE_CHARS = ("\r\n", "\r", "\x0b", "\x0c", "\x1c", "\x85", "\u2028", "\u2029")   # none ends a line for lean but \n
CONTA = "def conta (n : Nat) (h : True) : Nat :=\n  match n with\n  | 0 => 0\n  | k + 1 => conta k h\n"
REINDENT = ("theorem a (h : True) :\n    True ∧\n    True ∧\n    True := by\n  trivial\n",
            "theorem a :\n  True ∧\n  True ∧\n    (fun h => True) trivial := by\n  trivial\n")
DEEP = "theorem a (h : True) :\n    True := by\n  have g : True := trivial\n  trivial\n"
# lean --json 4.23.0, as recorded: the warning of the sources of sorry in the issue 54, and what `apply?` adds to it
SORRY = ('{"severity":"warning","pos":{"line":1,"column":8},"kind":"hasSorry","keepFullRange":false,"isSilent":false,'
         '"fileName":"%s.lean","endPos":{"line":1,"column":9},"data":"declaration uses \'sorry\'","caption":""}')
TRY_THIS = ('{"severity":"information","pos":{"line":1,"column":24},"kind":"[anonymous]","keepFullRange":false,'
            '"isSilent":false,"fileName":"d.lean","endPos":{"line":1,"column":30},"data":"Try this: refine '
            'Nat.not_succ_le_zero ?_ ?_","caption":""}')
SORRIES = (("a", "theorem t : False := @sorryAx False true", SORRY % "a"),
           ("b", "theorem t : False := sorryAx _ true", SORRY % "b"),
           ("c", "theorem t : False := by\n  stop\n  trivial", SORRY % "c"),
           ("d", "theorem t : False := by apply?", TRY_THIS + "\n" + SORRY % "d"))


def fresh(base_src, base, head_src, head):
    return len(new_warnings(base_src, base, head_src, head))


def raises_value_error(text):
    try:
        read_messages(text)
    except ValueError:
        return True
    return False


def move_cases(case):
    # the old warning moves, or its line is edited
    base = THEOREM_A + "\n" + THEOREM_B
    case("warnings: an old one pushed down by lines added above is not new",
         fresh(base, [(0, UNUSED_H)], "/-! one -/\n\ntheorem c : True := trivial\n\n" + base, [(4, UNUSED_H)]) == 0)
    case("warnings: a declaration moved in the file is not new",
         fresh(base, [(0, UNUSED_H)], THEOREM_B + "\n" + THEOREM_A, [(2, UNUSED_H)]) == 0)
    case("warnings: an edited line that had the warning is not new",
         fresh(base, [(0, UNUSED_H)], THEOREM_A.replace(":= t", ":= by t") + "\n" + THEOREM_B, [(0, UNUSED_H)]) == 0)
    hinted = (SORRY % "a").replace("sorry'", "sorry'\\n\\nHint: x")
    case("warnings: the same text with another Hint is the same warning",
         read_messages(hinted) == read_messages(SORRY % "a"))


def rename_cases(case):
    # a declaration renamed, or in a namespace renamed
    wrapped = "namespace A\n" + THEOREM_A + "end A\n"
    case("warnings: a declaration renamed with nothing else changed is not new",
         fresh(THEOREM_A, [(0, UNUSED_H)], THEOREM_A.replace("theorem a", "theorem c"), [(0, UNUSED_H)]) == 0)
    case("warnings: a namespace renamed is not new",
         fresh(wrapped, [(1, UNUSED_H)], wrapped.replace("A", "B"), [(1, UNUSED_H)]) == 0)
    case("warnings: renamed and the body changed is new",
         fresh(THEOREM_A, [(0, UNUSED_H)], THEOREM_A.replace("theorem a", "theorem c").replace(":= t", ":= by t"),
               [(0, UNUSED_H)]) == 1)
    both = THEOREM_A + THEOREM_A.replace("theorem a", "theorem c")
    case("warnings: a renamed declaration serves one head declaration only",
         fresh(THEOREM_A, [(0, UNUSED_H)], both.replace("theorem a", "theorem e"), [(0, UNUSED_H), (1, UNUSED_H)]) == 1)
    followed = THEOREM_A + "\n/-- one -/\n" + THEOREM_B
    case("warnings: renamed and the docstring of the next declaration changed is not new",
         fresh(followed, [(0, UNUSED_H)], followed.replace("theorem a", "theorem c").replace("one", "two"),
               [(0, UNUSED_H)]) == 0)
    last = THEOREM_A.replace("theorem a", "theorem c") + "\n/-- doc -/\n" + THEOREM_B
    case("warnings: renamed, it was the last, and another declaration with a docstring follows is not new",
         fresh(THEOREM_A, [(0, UNUSED_H)], last, [(0, UNUSED_H)]) == 0)
    named_below = "theorem\n  a (h : True) : True := trivial\ntheorem\n  b : True := trivial\n"
    case("warnings: a name in the next line tells the declarations apart",
         fresh(named_below, [(1, UNUSED_H)], "theorem\n  a : True := trivial\ntheorem -- b\n  b (h : True) : True := trivial\n",
               [(3, UNUSED_H)]) == 1)
    keys = declarations("class inductive A where\n  | x\nclass inductive B where\n  | y\n")
    case("warnings: class inductive has the name after inductive", keys[0] != keys[2] and keys[0][1] == "class A")
    two = "namespace A\n" + THEOREM_A + "end A\nnamespace B\n" + THEOREM_B + "end B\n"
    case("warnings: the same name in two namespaces is not mixed up",
         fresh(two, [(1, UNUSED_H)], two.replace(THEOREM_B, THEOREM_A), [(1, UNUSED_H), (4, UNUSED_H)]) == 1)


def recursion_cases(case):
    # the name is erased in the whole declaration, but only as a whole identifier
    case("warnings: a recursive declaration renamed is not new",
         fresh(CONTA, [(0, UNUSED_H)], CONTA.replace("conta", "contagem"), [(0, UNUSED_H)]) == 0)
    base = "def conta : Nat := conta' + contagem\n"
    case("warnings: a name that is the start of another is not erased in it",
         fresh(base, [(0, UNUSED_H)], base.replace("conta", "total"), [(0, UNUSED_H)]) == 1)
    case("warnings: the other names stay when only the declared one is renamed",
         fresh(base, [(0, UNUSED_H)], base.replace("def conta", "def total"), [(0, UNUSED_H)]) == 0)


def reindent_cases(case):
    # spaces do not count in the diff
    before, after = REINDENT
    case("warnings: the same warning in another block, with the lines between only reindented, is new",
         fresh(before, [(0, UNUSED_H)], after, [(3, UNUSED_H)]) == 1)
    case("warnings: a line that is only reindented and had the warning is not new",
         fresh(before, [(1, UNUSED_H)], before.replace("    True ∧", "  True ∧"), [(1, UNUSED_H)]) == 0)


def sorry_cases(case):
    # a sorry never pairs
    case("warnings: a sorry that was in the base is returned", fresh(THEOREM_A, [(0, SORRY_TEXT)], THEOREM_A,
                                                                      [(0, SORRY_TEXT)]) == 1)
    case("warnings: another quote of sorry is returned too",
         fresh(THEOREM_A, [(0, "declaration uses ‘sorry’")], THEOREM_A, [(0, "declaration uses ‘sorry’")]) == 1)
    two = THEOREM_A + THEOREM_B
    case("warnings: with an old warning and an old sorry only the sorry is returned",
         new_warnings(two, [(0, UNUSED_H), (1, SORRY_TEXT)], two, [(0, UNUSED_H), (1, SORRY_TEXT)]) == [(1, SORRY_TEXT)])


def pairing_cases(case):
    # when the text is the same but the place is not
    case("warnings: the old one gone and the same text in another declaration is new",
         fresh(THEOREM_A, [(0, UNUSED_H)], "theorem a : True := trivial\n" + THEOREM_A.replace("a", "b"),
               [(1, UNUSED_H)]) == 1)
    case("warnings: the same text in another block of the declaration is new",
         fresh(DEEP, [(0, UNUSED_H)], DEEP.replace("a (h : True) :", "a :"), [(2, UNUSED_H)]) == 1)
    case("warnings: two where there was one on the same line is new",
         fresh(THEOREM_A, [(0, UNUSED_H)], THEOREM_A, [(0, UNUSED_H), (0, UNUSED_H)]) == 1)
    case("warnings: an unchanged line that now has the warning is new",
         fresh(DEEP, [(0, UNUSED_H)], DEEP.replace("trivial\n", "simp\n").replace("simp", "trivial", 1),
               [(0, UNUSED_H), (1, UNUSED_H)]) == 1)
    case("warnings: another text in the same place is new",
         fresh(THEOREM_A, [(0, UNUSED_H)], THEOREM_A, [(0, UNUSED_G)]) == 1)
    case("warnings: a module with no old warnings has all new", fresh(THEOREM_B, [], THEOREM_A, [(0, UNUSED_H)]) == 1)


def module_cases(case):
    # a module not in the base, a source that cannot be read, the keys of declarations
    head = [(0, UNUSED_H), (2, UNUSED_G)]
    case("warnings: a module that is not in the base has all new", fresh(None, [], THEOREM_A + "\n" + THEOREM_A, head) == 2)
    case("warnings: an unreadable source (an unclosed /-) has all new",
         fresh(THEOREM_A, [(0, UNUSED_H)], "/- open\n" + THEOREM_A, [(1, UNUSED_H)]) == 1)
    keys = declarations("namespace A\nnoncomputable section\ndef f := 1\nend\n"
                        "instance : Inhabited Nat := ⟨0⟩\nend A\nexample := 1")
    case("warnings: noncomputable section and end open and close a scope", keys[2] == (("A",), "def f") and keys[4][0] == ("A",))
    case("warnings: a head without a name is told apart by its line",
         keys[4][1] == "instance : Inhabited Nat := ⟨0⟩" and keys[6] == ((), "example := 1"))


def sorry_source_cases(case):
    # the four sources of sorry of the issue 54
    for name, src, output in SORRIES:
        warnings = read_messages(output)
        case(f"warnings: sorry ({name}) in a new module is new", fresh(None, [], src + "\n", warnings) == 1)
        case(f"warnings: sorry ({name}) added to a module is new",
             fresh("theorem u : True := trivial\n", [], src + "\ntheorem u : True := trivial\n", warnings) == 1)


def line_end_cases(case):
    # a character that is no line end for lean, in a docstring before the warnings: the lines are those of lean
    below = "theorem a :\n    ∀ h : True, True := fun h => trivial\n"
    head_below = "theorem a (_x : Nat) :\n    ∀ _h : True, True := fun _h => trivial\n"
    with tempfile.TemporaryDirectory() as folder:
        for char in LINE_CHARS:
            pieces = [f"theorem z : True := trivial\n/-- doc{char}x -/\n{below}theorem b : True := trivial\n",
                      f"theorem z : True := trivial\n/-- doc{char}x -/\n{head_below}theorem b (h : True) : True := trivial\n"]
            paths = [os.path.join(folder, f"{n}.lean") for n in range(2)]
            for path, text in zip(paths, pieces):
                with open(path, "wb") as f:
                    f.write(text.encode("utf-8"))
            extra = 1 if char == "\r\n" else 0       # the \r\n of the docstring is a line for lean
            fresh_here = fresh(*[read_source(paths[0]), [(3 + extra, UNUSED_H)], read_source(paths[1]), [(4 + extra, UNUSED_H)]])
            case(f"warnings: {char!r} in a docstring does not move the lines", fresh_here == 1)


def read_cases(case):
    case("warnings: only the warnings of lean --json count", read_messages(TRY_THIS + "\n\n" + SORRY % "d") ==
         [(0, "declaration uses 'sorry'")])
    case("warnings: an output that is not JSON is a ValueError", raises_value_error("error: unknown package"))
    case("warnings: a JSON that is not a message is a ValueError", raises_value_error('{"severity":"warning"}'))
    case("warnings: a U+2028 in the text is not the end of a message",
         read_messages('{"severity":"warning","pos":{"line":1,"column":0},"data":"a\u2028b"}') == [(0, "a\u2028b")])
    case("warnings: the Hint and the Note are not part of the text",
         read_messages('{"severity":"warning","pos":{"line":3,"column":0},"data":"x\\n\\nHint: y\\n\\nNote: z"}') == [(2, "x")])


def all_cases(case):
    for group in (move_cases, rename_cases, recursion_cases, reindent_cases, sorry_cases, pairing_cases, module_cases,
                  sorry_source_cases, line_end_cases, read_cases):
        group(case)
