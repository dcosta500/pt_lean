"""Self-test cases of reading a change (tools/cicheck/sources.py): the cut pages of the API and the modes of the trees API,
and the groups that give each verdict to the case function of cicheck.tests.self_test."""
from . import each
from .. import sources
from ..pr_rules import REPO, human_reasons
from ..sources import ApiError, complete, head_modes

SETTINGS_PATHS = (".claude/settings.local.json", ".mcp.json")


def api_cases(case):
    # the API cut a list, other files that change permissions, Dependabot
    def cut(items, want):
        try:
            return complete("files", items, want) is not items
        except ApiError as e:
            return str(e)

    case("api: a complete list passes", complete("files", [1, 2], 2) == [1, 2])
    case("api: a cut list fails with N of M", cut([1, 2], 3) == "the API returned 2 of 3 files")
    each(case, SETTINGS_PATHS, lambda path: f"human: {path} needs the label", lambda path: human_reasons([path], 10, []) != [])


def head_modes_cases(case):
    trees = {"c1": {"tree": {"sha": "t0"}},
             "t0": {"tree": [{"path": "Law", "mode": "040000", "sha": "t1"}, {"path": "l", "mode": "120000", "sha": "x"}]},
             "t1": {"tree": [{"path": "a.lean", "mode": "100644", "sha": "x"}, {"path": "m", "mode": "160000", "sha": "x"}]}}
    calls, real = [], sources.gh_json

    def fake(path, paginate=False, repo=None):
        calls.append(path)
        return trees[path.split("/")[-1]]

    sources.gh_json = fake
    try:
        got = head_modes(["Law/a.lean", "Law/m", "l"], "c1", [REPO])
    finally:
        sources.gh_json = real
    case("modes: the trees API gives the mode of each path", got == {"Law/a.lean": "100644", "Law/m": "160000", "l": "120000"})
    case("modes: one call per folder", len(calls) == 3)
