"""Self-test cases of the rules about files (tools/cicheck/files.py): scope, content, binary files, modes and case clashes,
and the groups that give each verdict to the case function of cicheck.tests.self_test."""
from . import each
from ..check import settings_reasons
from ..files import binary_failures, case_clashes, content_failures, matches, mode_failures, outside_scope, scope_of
from ..pr_rules import HUMAN_PATHS, SENSITIVE

BINARY_PATHS = ("p.dylib", "p.so", "p.dll", "x.a", "x.o", "x.olean", "x.ilean", "x.c", "x.h", "P.DYLIB")


def scope_cases(case):
    # scope: both headings are read, a path outside the scope is found
    case("scope: '### Scope'", scope_of("### Scope\n\n- `Law/Acts/x.lean`\n\n### Other\n") == ["Law/Acts/x.lean"])
    case("scope: '### Âmbito'", scope_of("### Âmbito\n`Law/Acts/**` `results/*.jsonl`") == ["Law/Acts/**", "results/*.jsonl"])
    case("scope: no section", scope_of("### Problem\nx") is None)
    case("scope: path outside is a failure", outside_scope(["Law/Acts/x.lean", "tools/ci_check.py"], ["Law/Acts/**"]) == ["tools/ci_check.py"])
    case("scope: paths inside pass", outside_scope(["Law/Acts/a/b.lean"], ["Law/Acts/**"]) == [])


def content_cases(case):
    case("case: patterns and the settings path ignore case", matches("LAKEFILE.toml", HUMAN_PATHS) and matches(".Claude/Settings.json", SENSITIVE)
         and settings_reasons({"deleted": [], "read": lambda p: None, "read_bases": (lambda p: None,)}, [".claude/Settings.json"]) != [])
    case("case: Q.LEAN and q.Lean fail, a module is checked by its lowercase suffix", content_failures("Law/Acts/X/Q.LEAN", "/-! -/\ndef f := 1") != []
         and content_failures("law/acts/x/q.lean", "def f := 1") != [] and content_failures("Law/Acts/X/Q.lean", "/-! -/\ndef f := 1") == [])
    case("content: a Law/Acts module needs a header", content_failures("Law/Acts/x.lean", "def f := 1") != [])
    case("content: a .py is compiled, not run", content_failures("tools/x.py", "import os\nos.system('exit 1')\n") == [])
    case("content: a .py syntax error fails", content_failures("tools/x.py", "def (:\n") != [])


def binary_cases(case):
    each(case, BINARY_PATHS, lambda path: f"binary: {path} fails", lambda path: binary_failures(path, b"text") != [])
    case("binary: p.dylib with Mach-O bytes fails", binary_failures("p.dylib", b"\xcf\xfa\xed\xfe\x00") != [])
    case("binary: bytes that are not UTF-8 fail", binary_failures("a.png", b"\x89PNG\r\n\x1a\n\xff") != [])
    case("binary: a NUL byte fails", binary_failures("a.txt", b"a\x00b") != [])
    case("binary: UTF-8 text passes", binary_failures("Law/Acts/x.lean", "def «ç» := 1\n".encode()) == [] and binary_failures("a.md", b"") == [])


def mode_cases(case):
    case("modes: a symlink fails", mode_failures({"a.lean": "120000"}) != [])
    case("modes: a submodule fails", mode_failures({"a": "160000"}) != [])
    case("modes: files and executables pass", mode_failures({"a": "100644", "b": "100755", "c": "000000"}) == [])


def clash_cases(case):
    tree = {(): {"a", "Law"}, ("a",): {"B.lean", "c.lean"}}
    case("case: a path that differs only in case from the tree clashes, in the file or in a folder",
         case_clashes(["a/b.lean", "a/c.lean", "law/x"], lambda ps: tree.get(tuple(ps), ())) == ["a/b.lean", "law/x"])
