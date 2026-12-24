"""Mechanical checks for a pull request of the dcosta500/pt_lean repository (.claude/processo.md, part 1, section "Checks").

    python3 tools/ci_check.py --issue <n>            # locally, in a worktree: committed and uncommitted changes vs origin/main
    python3 tools/ci_check.py --pr <n>               # in CI (policy workflow): everything comes from the GitHub API
    python3 tools/ci_check.py --self-test            # the rules against fixed cases, no network
    python3 tools/ci_check.py --build --base <ref>   # compile the changed Lean modules: fails with their new compiler warnings
                                                     # and the modules that import them: fails only with an error
        --upstream <ref> --pr-head <author> <branch> <repo>   # in CI: the original's main and whose PR it is, for a sync PR
    python3 tools/ci_check.py --build-all            # lake build Law and every module under Law/Acts
    python3 tools/ci_check.py --decls <files>        # hash and first line of each notation/macro declaration (MIXFIX_OK)

The --pr mode never checks out, compiles or runs anything of the PR: files, commits and comments are read through the
API, and a changed .py file is only compile()d, never executed.
CI runs it as python3 -I: it imports only the standard library and its own package tools/cicheck, loaded by path, so a new
tools/*.py cannot shadow a module of the standard library.

Checks: the PR names its issue (Closes #n); every changed file is in the issue's scope ('### Scope' or '### Âmbito');
no forbidden construct in changed Lean files; the style rules of .claude/rules/lean.md (names, lines, comments,
Source:, the caps of proofs, definitions and modules, the header, imports and namespace), applied only to the lines and
declarations that the change adds or changes; no binary file, symlink or submodule; Law/Acts modules have a header;
triage lines are valid; at most 1500 added lines, which the label does not lift; the gate (labels
gate:qa and gate:revisor, and a '## Gate QA' comment by the maintainer citing the head SHA); the DCO sign-off of every
commit; and the label decisão-humana for a notation or macro that main does not have, a change to .claude/settings.json (except more deny or
ask entries, or fewer allow entries), to .claude/settings.local.json, .mcp.json or the permission keys of an agent or
skill frontmatter, or to a tools/**/*.py script, the lakefile and toolchain or .github/workflows/. Lean source the scanner cannot read fails closed. Sensitive paths only warn,
for the reviewer. With --issue the gate, the DCO and decisão-humana are warnings; with --pr they fail. Exit status 1
when any check fails.

A Dependabot PR (dependabot[bot], branch dependabot/... here) is exempt from Closes, the scope and the DCO, but may
only change .github/workflows/** and .github/dependabot.yml.

In a sync PR (branch sync/... in this repository, by GATE_AUTHOR) the files that are as in the main of the original
project are exempt from everything but decisão-humana. Any other file of it follows all the rules, with the gate and the
DCO. Its files are read from the trees of the commits, because the API lists only 3000. --build compiles the exempt
modules once, in lake build, and their compiler warnings do not fail; a compilation error, a sorry or a module that lean
does not compile to the end does.

--build also compiles the modules that import a changed, renamed or deleted one, directly or through others. It does so
after the changed ones pass, and there only a compilation error fails.
"""
import argparse, hashlib, importlib.util, os, sys


def load_package():
    """tools/cicheck, loaded by its path: python3 -I does not put tools/ on sys.path, so `import cicheck` would fail."""
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "cicheck")
    spec = importlib.util.spec_from_file_location("cicheck", os.path.join(here, "__init__.py"), submodule_search_locations=[here])
    pkg = importlib.util.module_from_spec(spec)
    sys.modules["cicheck"] = pkg
    spec.loader.exec_module(pkg)
    return pkg


load_package()
from cicheck.build import build
from cicheck.check import check
from cicheck.lean_rules import mixfix_decls
from cicheck.sources import ApiError


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--issue", type=int)
    p.add_argument("--pr", type=int)
    p.add_argument("--base", default="origin/main")
    p.add_argument("--build", action="store_true")
    p.add_argument("--build-all", action="store_true")
    p.add_argument("--upstream", metavar="REF")
    p.add_argument("--pr-head", nargs=3, metavar=("AUTHOR", "BRANCH", "REPO"))
    p.add_argument("--self-test", action="store_true")
    p.add_argument("--decls", nargs="+", metavar="FILE")
    args = p.parse_args()
    if args.decls:
        for f in args.decls:
            for first, body in mixfix_decls(open(f, encoding="utf-8").read()):
                print(hashlib.sha256(body.encode()).hexdigest(), f"{f}: {first}")
        sys.exit(0)
    if args.self_test:
        from cicheck.tests import self_test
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
