"""Self-test cases of the base of a PR whose branch left main before the last commit of main: the style rules read the
merge-base and the permissions read the base of the PR (sources.pr_change), with a fake GitHub API and no network."""
import argparse, contextlib, io, json
from unittest import mock

from . import each
from .paths_cases import TEXT, git, local, write
from .pr_cases import cfg
from .sync_cases import FakeApi
from .. import check as checker
from .. import sources
from ..pr_rules import HUMAN, REPO, SETTINGS, agent_changes, settings_weakened
from ..sources import ApiError

FORK, BASE, HEAD = "a" * 40, "b" * 40, "c" * 40      # where the branch left main, the base of the PR and its head
MODULE, AGENT = "Law/x.lean", ".claude/agents/a.md"
LONG = "-- " + "x" * 110 + "\n"
SHORT = "-- the same line, shorter\n"
CODE = "def soma (n : Nat) : Nat := n + 1\n"
LONG_LINE = "F1 line above 100 characters"


class OldBranch(FakeApi):
    """The PR #9 that changes one file: its text where the branch left main, in the base of the PR and in the head.
    compared is what the API answers to compare, as text; None gives the merge-base."""

    def __init__(self, path, fork, base, head, repo=REPO, compared=None):
        super().__init__({}, {}, branch="feat/x", login="mallory", repo=repo)
        self.trees.update({sha: {path: text} for sha, text in ((FORK, fork), (BASE, base), (HEAD, head))})
        self.path, self.compared = path, compared

    def pull(self):
        return {**super().pull(), "head": {"sha": HEAD, "ref": "feat/x", "repo": {"full_name": self.pr["repo"]}},
                "base": {"sha": BASE}, "changed_files": 1}

    def answer(self, path, repo):
        if path == "pulls/9/files":
            return [{"filename": self.path, "status": "modified", "additions": 1}]
        if path == "issues/88":
            return {"body": "### Scope\n`**`"}
        return super().answer(path, repo)

    def __call__(self, path, paginate=False, raw=False, repo=None, binary=False):
        if path.startswith("compare/"):
            if (path, repo or REPO) != (f"compare/{BASE}...{HEAD}", REPO):
                raise ApiError(f"{path} of {repo}: HTTP 404")
            if isinstance(self.compared, ApiError):
                raise self.compared
            return json.dumps({"merge_base_commit": {"sha": FORK}}) if self.compared is None else self.compared
        if HEAD in path and (repo or REPO) != self.pr["repo"]:
            raise ApiError(f"{path}: HTTP 404")      # the files of the head are only in the repository of the branch
        return super().__call__(path, paginate, raw, repo, binary)


def policy(*args, **pr):
    """(exit status, output) of the check of the PR; a FAIL of the API gives the status 1, as in ci_check.py."""
    out = io.StringIO()
    with mock.patch.object(sources, "gh_api", OldBranch(*args, **pr)), contextlib.redirect_stdout(out):
        try:
            status = checker.check(argparse.Namespace(pr=9, issue=None, base=""))
        except ApiError as e:
            status = 1
            print("FAIL could not read from GitHub:", e)
    return status, out.getvalue()


def style_cases(case):
    # main shortened a line after the branch left it
    for name, repo in (("a branch of this repository", REPO), ("a fork", "mallory/pt_lean")):
        _, out = policy(MODULE, LONG, SHORT, LONG + CODE, repo=repo)
        case(f"base: a line that {name} did not change has no style findings",
             LONG_LINE not in out and "cannot be read" not in out and "added lines counted" in out)
        _, out = policy(MODULE, SHORT, SHORT, SHORT + LONG, repo=repo)
        case(f"base: a long line that {name} adds fails", f"FAIL {MODULE}: {LONG_LINE}" in out)

    def old_branch():
        git("checkout", "-q", "-b", "feat")
        git("checkout", "-q", "main")
        write(MODULE, SHORT)
        git("commit", "-q", "-a", "-m", "shorter")
        git("checkout", "-q", "feat")
        write(MODULE, LONG + TEXT + CODE)

    def long_first():
        write(MODULE, LONG + TEXT)
        git("commit", "-q", "-a", "-m", "long")
        old_branch()

    status, out = local(long_first, paths=(MODULE,), scope=f"### Scope\n`{MODULE}`")
    case("base: --issue reads the same commit as --pr for the style", LONG_LINE not in out and "added lines counted" in out)


def agent(*lines):
    return "---\n" + "\n".join(lines) + "\n---\nbody\n"


def hidden_cases(case):
    # the author chooses where the branch leaves main: a merge without conflicts brings back what main took out, and
    # against the merge-base nothing changed
    rest = ("model: a", "color: b", "memory: c")
    mode = "permissionMode: bypassPermissions"
    twice = cfg(deny=("a",))[:-2] + ', "deny": ["a"]}}'
    hidden = (
        ("an allow entry that main removed and the branch moved", SETTINGS,
         cfg(allow=("x", "a", "b")), cfg(allow=("a", "b")), cfg(allow=("a", "b", "x")), 'permissions.allow gains: "x"'),
        ("a deny entry that main added, under a repeated deny key", SETTINGS,
         cfg(deny=("a",)), cfg(deny=("a", "x")), twice, 'permissions.deny loses: "x"'),
        ("a permissionMode that main removed and the branch moved", AGENT,
         agent(mode, *rest), agent(*rest), agent(*rest, mode), "frontmatter key permissionMode changed"))
    for name, path, fork, base, head, reason in hidden:
        _, out = policy(path, fork, base, head)
        unseen = settings_weakened(fork, head) if path == SETTINGS else agent_changes(path, fork, head)
        case(f"base: {name} needs the label", unseen == [] and f"FAIL needs the label {HUMAN}: " in out and reason in out)


UNREAD = (("an error of the API", ApiError("compare: HTTP 404")), ("an empty answer", ""), ("no JSON", "<html>"),
          ("a list", "[]"), ("an object without it", "{}"), ("a null commit", '{"merge_base_commit": null}'),
          ("a null SHA", '{"merge_base_commit": {"sha": null}}'), ("an empty SHA", '{"merge_base_commit": {"sha": ""}}'),
          ("a short SHA", '{"merge_base_commit": {"sha": "abc1234"}}'))


def unread_cases(case):
    # never pr.base.sha in silence
    def fails(answer):
        try:
            status, out = policy(MODULE, SHORT, SHORT, SHORT + CODE, compared=answer[1])
        except Exception:                            # a traceback is not a FAIL that says what is wrong
            return False
        return status == 1 and "FAIL could not read from GitHub: compare" in out and "added lines counted" not in out

    each(case, UNREAD, lambda answer: f"base: {answer[0]} where the merge-base should be fails", fails)


def all_cases(case):
    for group in (style_cases, hidden_cases, unread_cases):
        group(case)
