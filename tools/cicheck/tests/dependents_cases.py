"""Self-test cases of the modules that import a changed one (build.dependents, build.build_dependents), with a tree of small
modules, a fake git and a fake lake."""
import argparse, contextlib, os, tempfile
from unittest import mock

from .. import build as builder

TREE = {"Law.lean": "import Law.A\n", "Law/A.lean": "def a := 1\n", "Law/B.lean": "import Law.A\n",
        "Law/Acts/C.lean": "import Law.Common\nimport Law.B\n", "Law/Acts/D.lean": "import Law.AB\n",
        "Law/Acts/É.lean": "import «Law».«B» import Law.X\n", "Gen/G.lean": "import all\n  Law.Gone\n"}
OF_B = ["Law/Acts/C.lean", "Law/Acts/É.lean"]


@contextlib.contextmanager
def tree(files):
    """The current folder is one with these files."""
    here = os.getcwd()
    with tempfile.TemporaryDirectory() as tmp:
        for path, text in files.items():
            os.makedirs(os.path.dirname(f"{tmp}/{path}"), exist_ok=True)
            with open(f"{tmp}/{path}", "w", encoding="utf-8") as f:
                f.write(text)
        os.chdir(tmp)
        try:
            yield
        finally:
            os.chdir(here)


def of(*paths):
    with tree(TREE):
        return builder.dependents(paths)


def graph_cases(case):
    # who imports whom
    case("dependents: those that import it and those that import these", of("Law/A.lean") == ["Law.lean", *OF_B, "Law/B.lean"])
    case("dependents: a name in guillemets and a second import in the line count", of("Law/B.lean") == OF_B == of("Law/X.lean",
         "Law/B.lean"))
    case("dependents: a name that only starts with it does not count", "Law/Acts/D.lean" not in of("Law/A.lean"))
    case("dependents: a module that no longer exists has them too", of("Law/Gone.lean") == ["Gen/G.lean"])
    case("dependents: a module that nobody imports has none", of("Law/Acts/D.lean") == [])
    case("dependents: a changed module is not its own dependent", of("Law/A.lean", "Law/B.lean") == ["Law.lean", *OF_B])


def run_build(changed, deleted=(), broken=(), new_warning=False):
    """(exit status, [targets of each lake build], output) of --build, with a lake that fails for the broken modules."""
    lakes, said = [], []

    def git(*args):
        if args[1] == "merge-base":
            return "base\n"
        return "".join(f"{p}\0" for p in (*changed, *(deleted if "--no-renames" in args else ())))

    def lake(command):
        lakes.append([a for a in command[2:] if not a.startswith("-")])
        return mock.Mock(returncode=int(bool(set(broken) & set(lakes[-1]))))

    args = argparse.Namespace(build_all=False, base="base", upstream=None, pr_head=None)
    with tree(TREE), mock.patch.multiple(
            builder, sh=git, say=lambda *a: said.append(" ".join(map(str, a))),
            compile_module=lambda path: builder.Compiled(0, "", 0.0, True),
            check_axioms=lambda *a: True,
            check_warnings=lambda *a: not new_warning), mock.patch.object(builder.subprocess, "run", side_effect=lake):
        return builder.build(args), lakes, "\n".join(said)


def build_cases(case):
    # what --build compiles, and what makes it fail
    importers = ["Law.Acts.C", "Law.Acts.É"]
    status, lakes, _ = run_build(["Law/B.lean"])
    case("dependents build: the changed module first, then those that import it", (status, lakes) == (0, [["Law.B"], importers]))
    status, lakes, said = run_build(["Law/B.lean"], broken=["Law.Acts.C"])
    case("dependents build: a module that no longer compiles fails", status == 1 and "FAIL a module that imports" in said)
    status, lakes, _ = run_build(["Law/Acts/D.lean"])
    case("dependents build: with none, lake runs once", (status, lakes) == (0, [["Law.Acts.D"]]))
    status, lakes, _ = run_build([], deleted=["Law/Gone.lean"], broken=["Gen.G"])
    case("dependents build: a deleted module that is still imported fails", (status, lakes) == (1, [["Gen.G"]]))
    status, lakes, _ = run_build([], deleted=["Law/Acts/D.lean"])
    case("dependents build: a deleted module that nobody imports passes", (status, lakes) == (0, []))
    status, lakes, said = run_build(["Law/B.lean"], new_warning=True)
    case("dependents build: after a failure of the changed module they are not built, and it says so",
         status == 1 and len(lakes) == 1 and "2 modules that import a changed one were not built" in said)
    status, lakes, _ = run_build(["README.md"])
    case("dependents build: without a Lean module lake does not run", (status, lakes) == (0, []))
    status, lakes, _ = run_build(["lakefile.toml", "Law/B.lean"])
    case("dependents build: with the lakefile, a module already built is not built again",
         status == 0 and "Law.Acts.C" in lakes[0] and len(lakes) == 1)


def all_cases(case):
    for group in (graph_cases, build_cases):
        group(case)
