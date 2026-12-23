"""Self-test cases of the base of a PR whose branch left main before the last commit of main: the style rules read the
merge-base and the permissions read the tip of main and the base of the PR (sources.pr_change), with a fake GitHub API
and no network."""
import argparse, contextlib, io, json
from unittest import mock

from . import each
from .paths_cases import TEXT, git, local, write
from .pr_cases import cfg
from .sync_cases import FakeApi
from .. import check as checker
from .. import sources
from ..pr_rules import GATE_AUTHOR, HUMAN, REPO, SETTINGS, UPSTREAM
from ..sources import ApiError

# where the branch left main, the base that the API gives for the PR, the head of the PR and the tip of main
FORK, BASE, HEAD, TIP = "a" * 40, "b" * 40, "c" * 40, "d" * 40
MODULE, AGENT = "Law/x.lean", ".claude/agents/a.md"
LONG = "-- " + "x" * 110 + "\n"
SHORT = "-- the same line, shorter\n"
CODE = "def soma (n : Nat) : Nat := n + 1\n"
LONG_LINE = "F1 line above 100 characters"


class OldBranch(FakeApi):
    """The PR #9 that changes one file: its text where the branch left main, in the base of the PR, in the head and at the
    tip of main (None: as in the base). compared and ref are what the API answers to compare and to the ref of main, as
    text; None gives the merge-base and TIP."""

    def __init__(self, path, fork, base, head, tip=None, compared=None, ref=None, **pr):
        super().__init__({}, {}, **{"branch": "feat/x", "login": "mallory", **pr})
        texts = ((FORK, fork), (BASE, base), (HEAD, head), (TIP, base if tip is None else tip))
        self.trees.update({sha: {path: text} for sha, text in texts})
        self.path, self.compared, self.ref = path, compared, ref

    def pull(self):
        return {**super().pull(), "head": {"sha": HEAD, "ref": self.pr["branch"], "repo": {"full_name": self.pr["repo"]}},
                "base": {"sha": BASE}, "changed_files": 1}

    def answer(self, path, repo):
        if path == "pulls/9/files":
            return [{"filename": self.path, "status": "modified", "additions": 1}]
        if path == "issues/88":
            return {"body": "### Scope\n`**`"}
        return super().answer(path, repo)

    def __call__(self, path, paginate=False, raw=False, repo=None, binary=False):
        if path == "git/ref/heads/main" and repo != UPSTREAM:
            if isinstance(self.ref, ApiError):
                raise self.ref
            return json.dumps({"object": {"sha": TIP}}) if self.ref is None else self.ref
        if path.startswith("compare/") and not path.endswith("...tip"):
            if (path, repo or REPO) != (f"compare/{BASE}...{HEAD}", REPO):
                raise ApiError(f"{path} of {repo}: HTTP 404")
            if isinstance(self.compared, ApiError):
                raise self.compared
            return json.dumps({"merge_base_commit": {"sha": FORK}}) if self.compared is None else self.compared
        if HEAD in path and (repo or REPO) != self.pr["repo"]:
            raise ApiError(f"{path}: HTTP 404")      # the files of the head are only in the repository of the branch
        return super().__call__(path, paginate, raw, repo, binary)


class SettingsAndAgent(OldBranch):
    """The PR #9 that changes .claude/settings.json and an agent; tips counts how often the tip of main is asked."""

    def __init__(self, **pr):
        super().__init__(SETTINGS, cfg(deny=("a", "x")), cfg(deny=("a", "x")), cfg(deny=("a",)), **pr)
        self.tips = 0
        for sha in (FORK, BASE, HEAD, TIP):
            self.trees[sha][AGENT] = agent("permissionMode: plan" if sha == HEAD else "model: a")

    def pull(self):
        return {**super().pull(), "changed_files": 2}

    def answer(self, path, repo):
        if path == "pulls/9/files":
            return [{"filename": p, "status": "modified", "additions": 1} for p in (SETTINGS, AGENT)]
        return super().answer(path, repo)

    def __call__(self, path, paginate=False, raw=False, repo=None, binary=False):
        self.tips += path == "git/ref/heads/main" and repo != UPSTREAM
        return super().__call__(path, paginate, raw, repo, binary)


def policy(*args, **pr):
    return check_with(OldBranch(*args, **pr))


def check_with(api):
    """(exit status, output) of the check of the PR; a FAIL of the API gives the status 1, as in ci_check.py."""
    out = io.StringIO()
    with mock.patch.object(sources, "gh_api", api), contextlib.redirect_stdout(out):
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


SYNC = {"login": GATE_AUTHOR, "branch": "sync/x"}
NEEDS = f"FAIL needs the label {HUMAN}: "


def permission_cases(case):
    # the permissions are compared with the tip of main, which neither the base of the PR nor the merge-base has to be, and
    # with the base of the PR (the merge-base in a sync PR)
    rest = ("model: a", "color: b", "memory: c")
    mode = "permissionMode: bypassPermissions"
    twice = cfg(deny=("a",))[:-2] + ', "deny": ["a"]}}'
    changed = (
        ("an allow entry that main does not have", SETTINGS,
         cfg(allow=("x", "a", "b")), cfg(allow=("a", "b")), cfg(allow=("a", "b", "x")), 'permissions.allow gains: "x"'),
        ("a deny entry of main that the head does not have", SETTINGS,
         cfg(deny=("a",)), cfg(deny=("a", "x")), twice, 'permissions.deny loses: "x"'),
        ("a permissionMode that main does not have", AGENT,
         agent(mode, *rest), agent(*rest), agent(*rest, mode), "frontmatter key permissionMode changed"))
    for kind, pr in (("a branch", {}), ("a sync branch", SYNC)):
        for name, path, old, tip, head, reason in changed:
            _, out = policy(path, old, old, head, tip, **pr)
            case(f"base: {name} needs the label in {kind} older than main", NEEDS in out and reason in out)
        _, out = policy(SETTINGS, cfg(deny=("a",)), cfg(deny=("a",)), cfg(deny=("a", "x", "y")), cfg(deny=("a", "x")), **pr)
        case(f"base: a deny entry more than main needs no label in {kind} older than main",
             NEEDS not in out and "added lines counted" in out)
        for name, path, _, before, head, reason in changed:
            # only the base of the PR (in a sync PR, the merge-base) differs from the head
            fork, base = (before, head) if pr else (head, before)
            _, out = policy(path, fork, base, head, head, **pr)
            case(f"base: {name.replace('main', 'the base')} needs the label in {kind} when the tip of main has the same text",
                 NEEDS in out and reason in out)


def once_cases(case):
    # the two files are compared with the same tip, even if main moves during the check
    for kind, pr in (("a branch", {}), ("a sync branch", SYNC)):
        api = SettingsAndAgent(**pr)
        _, out = check_with(api)
        case(f"base: {kind} that changes the settings and an agent asks for the tip of main once",
             api.tips == 1 and 'permissions.deny loses: "x"' in out and "frontmatter key permissionMode changed" in out)


def untouched_cases(case):
    # the tip is read only for the files of the permissions
    for kind, pr in (("a branch", {}), ("a sync branch", SYNC)):
        _, out = policy(MODULE, SHORT, SHORT, SHORT + CODE, LONG, ref=ApiError("not to be read"), **pr)
        case(f"base: {kind} older than main that changes no permissions does not read its tip",
             "added lines counted" in out and NEEDS not in out and "could not read" not in out)


def unread(path, key):
    """(name, answer) of what the API can answer to path without a commit in its object key."""
    return (("an error of the API", ApiError(f"{path}: HTTP 404")), ("an empty answer", ""), ("no JSON", "<html>"),
            ("a list", "[]"), ("an object without it", "{}"), ("a null commit", json.dumps({key: None})),
            ("a null SHA", json.dumps({key: {"sha": None}})), ("an empty SHA", json.dumps({key: {"sha": ""}})),
            ("a short SHA", json.dumps({key: {"sha": "abc1234"}})))


def unread_cases(case):
    # never another commit in silence
    def fails(path, *args, **answer):
        try:
            status, out = policy(*args, **answer)
        except Exception:                            # a traceback is not a FAIL that says what is wrong
            return False
        return status == 1 and f"FAIL could not read from GitHub: {path}" in out and "\nOK" not in out

    each(case, unread("compare", "merge_base_commit"), lambda answer: f"base: {answer[0]} where the merge-base should be fails",
         lambda answer: fails("compare", MODULE, SHORT, SHORT, SHORT + CODE, compared=answer[1]))
    ref, texts = "git/ref/heads/main", (cfg(deny=("a",)), cfg(deny=("a",)), cfg(deny=("a", "b")))
    for kind, pr in (("", {}), (" of a sync PR", SYNC)):
        each(case, unread(ref, "object"), lambda answer: f"base: {answer[0]} where the tip of main{kind} should be fails",
             lambda answer: fails(ref, SETTINGS, *texts, ref=answer[1], **pr))


def all_cases(case):
    for group in (style_cases, permission_cases, once_cases, untouched_cases, unread_cases):
        group(case)
