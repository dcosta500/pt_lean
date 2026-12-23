"""Reading a change: through the GitHub API (a PR, never checked out or run) or from git (local, in a worktree)."""
import difflib, functools, json, os, re, subprocess, urllib.parse

from .files import case_clashes
from .pr_rules import REPO, UPSTREAM, is_sync


def sh(*args, check=True):
    return subprocess.run(args, capture_output=True, text=True, check=check).stdout


class PathError(Exception):
    pass


def git_records(*args):
    """The NUL-separated records of a git command with -z, the only format where git writes every path as it is: without it a
    path with an accent (core.quotepath), a tab, a quote or a backslash comes between quotes and escaped. Fails for a path
    that is not UTF-8."""
    out = subprocess.run(["git", *args], capture_output=True, check=True).stdout
    try:
        return [r.decode("utf-8") for r in out.split(b"\0") if r]
    except UnicodeDecodeError:
        bad = next(r for r in out.split(b"\0") if r.decode("utf-8", "replace").encode() != r)
        raise PathError(f"a path of git is not UTF-8: {bad!r}") from None


def with_paths(records):
    """(status, path, old) of each file of git diff --name-status -z or --raw -z; a renamed or copied file has two paths, the
    old and the new, and any other file has None as old."""
    records = iter(records)
    for status in records:
        path = next(records)
        yield (status, next(records), path) if status.split()[-1][0] in "RC" else (status, path, None)


def changes(base, worktree):
    """{path: added lines} for files added or modified, and the list of deleted paths, with the old name of a renamed file,
    as in listed_files."""
    ref = sh("git", "merge-base", base, "HEAD").strip() if worktree else f"{base}...HEAD"
    added, deleted = {}, []
    records = iter(git_records("diff", "--numstat", "-z", "-M", ref))
    for record in records:
        a, _, path = record.split("\t", 2)
        if not path:                         # rename: the old and the new name are the next two records
            _, path = next(records), next(records)
        added[path] = int(a) if a != "-" else 0
    for status, path, old in with_paths(git_records("diff", "--name-status", "-z", "-M", ref)):
        if status == "D":
            deleted.append(path)
            added.pop(path, None)
        elif status[0] == "R":
            deleted.append(old)
    if worktree:
        for path in git_records("ls-files", "-z", "--others", "--exclude-standard"):
            try:
                added[path] = sum(1 for _ in open(path, encoding="utf-8", errors="replace"))
            except OSError:
                added[path] = 0
    return added, deleted


class ApiError(Exception):
    pass


def complete(what, items, want):
    """The pages of the API are cut silently (3000 files, 250 commits): fail when the PR says there are more."""
    if len(items) != want:
        raise ApiError(f"the API returned {len(items)} of {want} {what}")
    return items


def gh_api(path, paginate=False, raw=False, repo=None, binary=False):
    """Text (bytes with binary) of GET repos/<repo>/<path> through gh; only reads."""
    cmd = ["gh", "api"] + (["-H", "Accept: application/vnd.github.raw"] if raw else []) \
        + (["--paginate"] if paginate else []) + [f"repos/{repo or REPO}/{path}"]
    r = subprocess.run(cmd, capture_output=True, **({} if binary else {"text": True, "encoding": "utf-8", "errors": "replace"}))
    if r.returncode:
        err = r.stderr or r.stdout
        raise ApiError(f"{path}: {(err.decode('utf-8', 'replace') if binary else err).strip()}")
    return r.stdout


def json_pages(text):
    """Concatenated JSON documents (one per page of --paginate) as one list."""
    dec, i, out = json.JSONDecoder(), 0, []
    while True:
        while i < len(text) and text[i].isspace():
            i += 1
        if i >= len(text):
            return out
        v, i = dec.raw_decode(text, i)
        out += v if isinstance(v, list) else [v]


def gh_json(path, paginate=False, repo=None):
    pages = json_pages(gh_api(path, paginate, repo=repo))
    return pages if paginate else pages[0]


def gh_file(path, ref, repos, binary=False):
    """Text (bytes with binary) of a file at a commit, read through the API; None when it does not exist there."""
    last = None
    for repo in repos:
        try:
            return gh_api(f"contents/{urllib.parse.quote(path)}?ref={ref}", raw=True, repo=repo, binary=binary)
        except ApiError as e:
            last = e
    if "HTTP 404" in str(last):
        return None
    raise last


def head_modes(paths, head, repos, clashes=None):
    """{path: git mode} read through the trees API, as the contents API follows symlinks: from the tree of the head
    commit down the folders of the paths, one call for each folder."""
    last = None
    for repo in repos:
        try:
            root = gh_json(f"git/commits/{head}", repo=repo)["tree"]["sha"]
            break
        except ApiError as e:
            last = e
    else:
        raise last
    cache = {}

    def folder(parts):                       # {name: (mode, sha)} of the folder at the path `parts`
        key = "/".join(parts)
        if key not in cache:
            sha = root if not parts else folder(parts[:-1]).get(parts[-1], ("", ""))[1]
            tree = gh_json(f"git/trees/{sha}", repo=repo) if sha else {"tree": []}
            if tree.get("truncated"):
                raise ApiError(f"git/trees/{sha}: the folder is too big to read")
            cache[key] = {e["path"]: (e["mode"], e["sha"]) for e in tree["tree"]}
        return cache[key]

    if clashes is not None:
        clashes += case_clashes(paths, folder)
    return {p: folder(p.split("/")[:-1]).get(p.split("/")[-1], ("", ""))[0] for p in paths}


def listed_files(pr):
    """The files of a PR as the API lists them: what changed since the base of the PR."""
    added, deleted, paths = {}, [], set()
    listed = gh_json(f"pulls/{pr['number']}/files", paginate=True)
    for f in complete("files", listed, pr["changed_files"]):
        paths.add(f["filename"])
        if f.get("previous_filename"):
            paths.add(f["previous_filename"])
            deleted.append(f["previous_filename"])
        if f["status"] == "removed":
            deleted.append(f["filename"])
        else:
            added[f["filename"]] = f["additions"]
    return {"added": added, "deleted": deleted, "paths": sorted(paths)}


def commit_sha(path, key, what):
    """The SHA in the object `key` of what the API answers to path; fails when it cannot be read."""
    try:
        sha = gh_json(path)[key]["sha"]
    except (ValueError, LookupError, TypeError) as e:
        raise ApiError(f"{path}: no {what} in the answer ({type(e).__name__})") from None
    if not re.fullmatch(r"[0-9a-f]{40}", str(sha)):
        raise ApiError(f"{path}: the {what} {sha!r} is not a commit")
    return sha


def merge_base(pr):
    """The commit where the branch of a PR left main, as GitHub gives it."""
    return commit_sha(f"compare/{pr['base']['sha']}...{pr['head']['sha']}", "merge_base_commit", "merge-base")


def main_tip():
    """The last commit of main when the check runs."""
    return commit_sha("git/ref/heads/main", "object", "tip of main")


def file_tree(commit, repo=REPO):
    """{path: (mode, sha)} of all the files of a commit, through the trees API; fails when the API cuts the tree."""
    tree = gh_json(f"git/trees/{commit}?recursive=1", repo=repo)
    if tree.get("truncated") is not False:
        raise ApiError(f"git/trees/{commit}: the API did not return the whole tree")
    return {e["path"]: (e["mode"], e["sha"]) for e in tree["tree"] if e["type"] != "tree"}


def as_upstream(path, head, old, tip):
    """Whether the path is in the tree head as in tip, the main of the original. A deleted path is only if the original
    deleted it: it had it in old, the last commit of its main that ours has."""
    return head.get(path) == tip.get(path) and (path in head or path in old)


def added_lines(base, head):
    """How many lines a diff adds to the text base (None: a new file) to make head."""
    diff = difflib.SequenceMatcher(None, (base or "").splitlines(), (head or "").splitlines(), autojunk=False)
    return sum(j2 - j1 for op, _, _, j1, j2 in diff.get_opcodes() if op != "equal")


def sync_files(pr):
    """The files of a sync PR, from the trees of the commits, because the API lists only 3000. rest are the paths that are
    not as in the main of the original, and only they count in added; theirs are the commits of that main, whose tip is
    asked to the original and never taken from the PR."""
    head = pr["head"]["sha"]
    base = gh_json(f"compare/{pr['base']['sha']}...{head}")["merge_base_commit"]["sha"]
    tip = gh_json("git/ref/heads/main", repo=UPSTREAM)["object"]["sha"]
    news = gh_json(f"compare/{base}...{tip}")
    before, after, upstream = file_tree(base), file_tree(head), file_tree(tip, UPSTREAM)
    old = file_tree(news["merge_base_commit"]["sha"], UPSTREAM)
    paths = sorted(p for p in before.keys() | after.keys() if before.get(p) != after.get(p))
    if len(paths) < pr["changed_files"]:
        raise ApiError(f"the trees give {len(paths)} of {pr['changed_files']} files")
    rest = [p for p in paths if not as_upstream(p, after, old, upstream)]
    added = {p: added_lines(gh_file(p, base, [REPO]), gh_file(p, head, [REPO])) for p in rest if p in after}
    return {"base": base, "added": added, "deleted": [p for p in paths if p not in after], "paths": paths, "rest": rest,
            "theirs": {c["sha"] for c in news["commits"]}}


def pr_change(n):
    """Everything about PR n, read through the API; nothing of the PR is checked out or run."""
    pr = gh_json(f"pulls/{n}")
    head, head_repo = pr["head"]["sha"], (pr["head"].get("repo") or {}).get("full_name")
    repos = [r for r in dict.fromkeys([head_repo, REPO]) if r]
    sync = is_sync(pr["user"]["login"], pr["head"]["ref"], head_repo)
    files = sync_files(pr) if sync else listed_files(pr)
    added, clashes, theirs = files["added"], [], files.get("theirs", ())
    # The style reads the merge-base, so that a line that only main changed does not count as changed by the PR. The
    # permissions read two commits, and what either comparison finds counts: the tip of main, asked once and only when the
    # PR changes one of their files, and the base of the PR (the merge-base in a sync PR).
    style_base = files["base"] if sync else merge_base(pr)
    old_base = files["base"] if sync else pr["base"]["sha"]
    tip = functools.lru_cache(maxsize=None)(main_tip)

    def commits():
        listed = complete("commits", gh_json(f"pulls/{n}/commits", paginate=True), pr["commits"])
        return [c for c in listed if c["sha"] not in theirs]

    return {
        "pr": pr, "labels": {l["name"] for l in pr["labels"]}, "branch": pr["head"]["ref"], "head": head, "sync": sync,
        **files,
        "read": lambda p: gh_file(p, head, repos),
        "read_bytes": lambda p: gh_file(p, head, repos, binary=True),
        "modes": lambda: head_modes(sorted(added), head, repos, clashes), "clashes": lambda: clashes,
        "read_bases": (lambda p: gh_file(p, tip(), [REPO]), lambda p: gh_file(p, old_base, [REPO])),
        "read_style_base": lambda p: gh_file(p, style_base, [REPO]),
        "commits": commits,
        "comments": lambda: gh_json(f"issues/{n}/comments", paginate=True),
    }


def local_change(base):
    ref = sh("git", "merge-base", base, "HEAD").strip()
    added, deleted = changes(base, worktree=True)

    def read(p):
        try:
            return open(p, encoding="utf-8").read()
        except OSError:
            return None

    def read_bytes(p):
        try:
            return open(p, "rb").read()
        except OSError:
            return None

    def modes():
        out = {path: meta.split()[1] for meta, path, _ in with_paths(git_records("diff", "--raw", "-z", "-M", ref))}
        return {**{p: "120000" for p in added if os.path.islink(p)}, **out}

    def clashes():
        tree = {}
        for q in git_records("ls-files", "-z"):
            for k, name in enumerate(q.split("/")):
                tree.setdefault(tuple(q.split("/")[:k]), set()).add(name)
        return case_clashes(sorted(added), lambda parts: tree.get(tuple(parts), ()))

    def read_base(p):
        r = subprocess.run(["git", "show", f"{ref}:{p}"], capture_output=True, text=True)
        return r.stdout if r.returncode == 0 else None

    def commits():
        out = []
        for rec in sh("git", "log", "--format=%H%x1f%P%x1f%ae%x1f%B%x1e", f"{ref}..HEAD").split("\x1e"):
            if rec.strip():
                sha, parents, email, msg = rec.strip("\n").split("\x1f", 3)
                out.append({"sha": sha, "parents": parents.split(), "commit": {"message": msg, "author": {"email": email}}})
        return out

    return {"pr": None, "labels": set(), "branch": "", "head": None, "sync": False, "added": added, "deleted": deleted,
            "paths": sorted(set(added) | set(deleted)), "read": read, "read_bytes": read_bytes, "modes": modes, "clashes": clashes,
            "read_bases": (read_base,), "read_style_base": read_base, "commits": commits,
            "comments": lambda: []}
