"""Self-test cases of the sync PRs: which files are exempt in policy (sources.sync_files, check.sync_check) and in ci
(build.upstream_modules, build.built_failures), with a fake GitHub API, a fake git and a fake record of lake."""
import argparse, contextlib, io, json, os, tempfile
from unittest import mock

from .. import build as builder
from .. import check as checker
from .. import sources
from ..pr_rules import GATE_AUTHOR, HUMAN, REPO, UPSTREAM
from ..sources import ApiError

MANY = {f"results/triage/{n}.jsonl": "x" for n in range(3100)}      # more than the API lists
OURS = {".claude/own.md": "ours", "README.md": "fork"}
OLD = {"CONTRIBUTING.md": "old", "README.md": "original"}           # the last commit of the original that main has
SORRY = "Law/Acts/A.lean:1:8: declaration uses 'sorry'"


class FakeApi:
    """GitHub with a PR #9 of the files `head` on a main with the files `base`, and an original whose main is `tip`."""

    def __init__(self, head, tip, base=None, **pr):
        self.trees = {"base": {**OLD, **OURS} if base is None else base, "head": head, "old": OLD, "tip": tip}
        self.pr = {"login": GATE_AUTHOR, "branch": "sync/x", "repo": REPO, "labels": (), "cut": (), "count": None, **pr}

    def pull(self):
        base, head = self.trees["base"], self.trees["head"]
        count = sum(base.get(p) != head.get(p) for p in base.keys() | head.keys())
        return {"number": 9, "body": "Closes #88", "user": {"login": self.pr["login"]}, "commits": 2,
                "head": {"sha": "head", "ref": self.pr["branch"], "repo": {"full_name": self.pr["repo"]}},
                "base": {"sha": "base"}, "labels": [{"name": l} for l in self.pr["labels"]],
                "changed_files": self.pr["count"] or count}

    def tree(self, name, recursive):
        commit, _, folder = name.partition(":")
        files = {p[len(folder):]: text for p, text in self.trees[commit].items() if p.startswith(folder)}
        entries = {p: {"path": p, "mode": "100644", "type": "blob", "sha": text} for p, text in files.items()}
        if not recursive:
            entries = {p.split("/")[0]: entries[p] if "/" not in p else {
                "path": p.split("/")[0], "mode": "040000", "type": "tree", "sha": f"{commit}:{folder}{p.split('/')[0]}/"}
                for p in files}
        return {"tree": list(entries.values()), "truncated": commit in self.pr["cut"]}

    def answer(self, path, repo):
        kind, _, rest = path.partition("/")
        if path == "git/ref/heads/main":
            return {"object": {"sha": "tip" if repo == UPSTREAM else "base"}}
        if path.startswith("git/commits/"):
            return {"tree": {"sha": path.split("/")[-1] + ":"}}
        if path.startswith("git/trees/"):
            return self.tree(path.split("/", 2)[2].split("?")[0], "recursive" in path)
        if kind == "compare":
            return {"merge_base_commit": {"sha": "old" if rest.endswith("tip") else "base"}, "commits": [{"sha": "theirs"}]}
        if path == "pulls/9/files":
            return [{"filename": p, "status": "added", "additions": 1} for p in sorted(self.trees["head"])][:3000]
        if path == "pulls/9/commits":
            return [{"sha": s, "parents": ["p"], "commit": {"author": {"email": "a@b.c"}, "message": "x"}}
                    for s in ("theirs", "mine")]
        return {"pulls/9": self.pull(), "issues/9/comments": [], "issues/88": {"body": "### Scope\n`Law/**`"}}[path]

    def __call__(self, path, paginate=False, raw=False, repo=None, binary=False):
        if not path.startswith("contents/"):
            return json.dumps(self.answer(path, repo))
        name, ref = path[len("contents/"):].split("?ref=")
        if name not in self.trees[ref]:
            raise ApiError("HTTP 404")
        text = self.trees[ref][name]
        return text.encode() if binary else text


def policy(*args, **pr):
    """(exit status, output) of the check of the PR; a FAIL of the API gives the status 1, as in ci_check.py."""
    out = io.StringIO()
    with mock.patch.object(sources, "gh_api", FakeApi(*args, **pr)), contextlib.redirect_stdout(out):
        try:
            status = checker.check(argparse.Namespace(pr=9, issue=None, base=""))
        except ApiError as e:
            status = 1
            print("FAIL", e)
    return status, out.getvalue()


TIP = {**MANY, "README.md": "original"}                  # the original deleted its CONTRIBUTING.md
HEAD = {**MANY, **OURS}


def policy_cases(case):
    # what policy reads of a sync PR, and what makes it fail
    status, out = policy(HEAD, TIP)
    case("sync: more than 3000 files as in the original pass without the gate", status == 0 and "3101 files are as" in out)
    for tree in ("base", "head", "old", "tip"):
        status, out = policy(HEAD, TIP, cut=(tree,))
        case(f"sync: a cut tree ({tree}) fails", status == 1 and "did not return the whole tree" in out)
    status, out = policy(HEAD, TIP, count=5000)
    case("sync: fewer files than the PR has fails", status == 1 and "3101 of 5000" in out)
    for name, pr in (("a fork", {"repo": "mallory/pt_lean"}), ("another author", {"login": "mallory"}),
                     ("another branch", {"branch": "feat/x"})):
        status, out = policy(HEAD, TIP, **pr)
        case(f"sync: {name} has no exemption", status == 1 and "the API returned 3000 of 3101 files" in out)


def rest_cases(case):
    # a file that is not as in the main of the original follows the rules
    status, out = policy({**HEAD, "docs/x.md": "one\ntwo"}, {**TIP, "docs/x.md": "one"})
    case("sync: a file that differs needs the scope and the gate", status == 1 and "outside the scope of #88: docs/x.md" in out
         and "missing the label gate:qa" in out and "\n2 added lines counted" in out)
    case("sync: the DCO reads only the commits that are not of the original", "commit mine " in out and "theirs" not in out)
    status, out = policy({**HEAD, "Law/a.lean": "def x := sorry"}, TIP)
    case("sync: the content of a file that is not in the original is read", status == 1 and "forbidden construct" in out)
    status, out = policy({k: v for k, v in HEAD.items() if k != ".claude/own.md"}, TIP)
    case("sync: deleting a file that the original never had is not exempt", status == 1 and "#88: .claude/own.md" in out)
    script = {"tools/x.py": "x = 1"}
    status, out = policy({**HEAD, **script}, {**TIP, **script})
    case("sync: a script as in the original still needs decisão-humana", status == 1 and f"needs the label {HUMAN}" in out)
    case("sync: and passes with it", policy({**HEAD, **script}, {**TIP, **script}, labels=(HUMAN,))[0] == 0)


def fake_git(*args):
    """git for a HEAD that changes two modules, of which only Theirs is as in the original."""
    if args[1] == "merge-base":
        return "base\n"
    return "Law/Acts/Own.lean\0" if args[1] == "diff-tree" else "Law/Acts/Own.lean\0Law/Acts/Theirs.lean\0"


def run_build(pr_head, upstream="up", failures=()):
    """(exit status, modules compiled a second time) of --build, with each module giving a new warning."""
    again = []
    warning = json.dumps({"severity": "warning", "pos": {"line": 1}, "data": "unused variable"})

    def compile_again(path):
        again.append(path)
        return builder.Compiled(0, warning if path.endswith("Theirs.lean") else "", 0.0, True)

    args = argparse.Namespace(build_all=False, base="base", upstream=upstream, pr_head=pr_head)
    with mock.patch.multiple(builder, sh=fake_git, compile_module=compile_again, base_versions=lambda ref, paths: {},
                             read_source=lambda p: "", built_failures=lambda p: list(failures),
                             check_axioms=lambda targets: True), \
            mock.patch.object(builder.subprocess, "run", return_value=mock.Mock(returncode=0)), \
            contextlib.redirect_stdout(io.StringIO()), mock.patch.object(builder, "say"):
        return builder.build(args), again


def build_cases(case):
    # which modules ci compiles again, whose new warnings fail
    own, both = ["Law/Acts/Own.lean"], ["Law/Acts/Own.lean", "Law/Acts/Theirs.lean"]
    sync = (GATE_AUTHOR, "sync/x", REPO)
    case("sync build: a module as in the original compiles once and may have warnings", run_build(sync) == (0, own))
    case("sync build: and so in the push of the merge", run_build(None) == (0, own))
    case("sync build: a failure in the record of lake fails", run_build(sync, failures=["x"]) == (1, own))
    case("sync build: without the commit of the original there is no exemption", run_build(sync, None) == (1, both))
    for name, head in (("a fork", (GATE_AUTHOR, "sync/x", "mallory/pt_lean")), ("another author", ("mallory", "sync/x", REPO)),
                       ("another branch", (GATE_AUTHOR, "feat/x", REPO)), ("a deleted fork", (GATE_AUTHOR, "sync/x", ""))):
        case(f"sync build: {name} has no exemption", run_build(head) == (1, both))


def recorded(messages=("lean A.lean",), olean=2, text="olean", trace=None):
    """built_failures of a module for which lake wrote these messages; the setup file has the time 1 and the .olean, olean."""
    with tempfile.TemporaryDirectory() as tmp:
        lib, ir = f"{tmp}/lib/lean/Law", f"{tmp}/ir/Law"
        os.makedirs(lib), os.makedirs(ir)
        log = {"synthetic": False, "log": [{"level": "warning", "message": m} for m in messages]}
        for path, content, at in ((f"{lib}/A.trace", trace or json.dumps(log), 3), (f"{lib}/A.olean", text, olean),
                                  (f"{ir}/A.setup.json", "{}", 1)):
            if at is not None:
                with open(path, "w", encoding="utf-8") as f:
                    f.write(content)
                os.utime(path, (at, at))
        return " ".join(builder.built_failures("Law/A.lean", tmp))


def record_cases(case):
    # what lake recorded of a module that is not compiled again
    case("lake record: a module with only warnings passes", recorded(("lean A.lean", "A.lean:1:1: unused variable")) == "")
    case("lake record: a sorry fails", "1 declarations use sorry" in recorded(("lean A.lean", SORRY)))
    case("lake record: an .olean older than the compilation fails", "before the end" in recorded(olean=0))
    case("lake record: an empty .olean fails", "before the end" in recorded(text=""))
    case("lake record: no .olean fails", "cannot read" in recorded(olean=None))
    case("lake record: no messages fails", "no messages" in recorded(()))
    for name, trace in (("not JSON", "{"), ("without a log", '{"synthetic": false}'), ("not an object", "[]")):
        case(f"lake record: {name} fails", "cannot read" in recorded(trace=trace))
    case("lake record: a module taken from a cache, without its messages, fails",
         "no messages" in recorded(trace='{"synthetic": true, "log": [{"message": "x"}]}'))


def all_cases(case):
    for group in (policy_cases, rest_cases, build_cases, record_cases):
        group(case)
