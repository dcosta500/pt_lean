"""Reading a change: through the GitHub API (a PR, never checked out or run) or from git (local, in a worktree)."""
import json, os, re, subprocess, urllib.parse

from .files import case_clashes
from .pr_rules import REPO


def sh(*args, check=True):
    return subprocess.run(args, capture_output=True, text=True, check=check).stdout


def changes(base, worktree):
    """{path: added lines} for files added or modified, and the list of deleted paths."""
    if worktree:
        ref = sh("git", "merge-base", base, "HEAD").strip()
        numstat = sh("git", "diff", "--numstat", "-M", ref)
        status = sh("git", "diff", "--name-status", "-M", ref)
    else:
        numstat = sh("git", "diff", "--numstat", "-M", f"{base}...HEAD")
        status = sh("git", "diff", "--name-status", "-M", f"{base}...HEAD")
    added, deleted = {}, []
    for line in numstat.splitlines():
        a, _, path = line.split("\t", 2)
        if " => " in path:                   # rename: keep the new name
            path = re.sub(r"\{(.*) => (.*)\}", r"\2", path) if "{" in path else path.split(" => ")[1]
            path = path.replace("//", "/")
        added[path] = int(a) if a != "-" else 0
    for line in status.splitlines():
        parts = line.split("\t")
        if parts[0] == "D":
            deleted.append(parts[1])
            added.pop(parts[1], None)
    if worktree:
        for path in sh("git", "ls-files", "--others", "--exclude-standard").splitlines():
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


def pr_change(n):
    """Everything about PR n, read through the API; nothing of the PR is checked out or run."""
    pr = gh_json(f"pulls/{n}")
    head, base = pr["head"]["sha"], pr["base"]["sha"]
    repos = [r for r in dict.fromkeys([(pr["head"].get("repo") or {}).get("full_name"), REPO]) if r]
    added, deleted, paths, clashes = {}, [], set(), []
    for f in complete("files", gh_json(f"pulls/{n}/files", paginate=True), pr["changed_files"]):
        paths.add(f["filename"])
        if f.get("previous_filename"):
            paths.add(f["previous_filename"])
            deleted.append(f["previous_filename"])
        if f["status"] == "removed":
            deleted.append(f["filename"])
        else:
            added[f["filename"]] = f["additions"]
    return {
        "pr": pr, "labels": {l["name"] for l in pr["labels"]}, "branch": pr["head"]["ref"], "head": head,
        "added": added, "deleted": deleted, "paths": sorted(paths),
        "read": lambda p: gh_file(p, head, repos),
        "read_bytes": lambda p: gh_file(p, head, repos, binary=True),
        "modes": lambda: head_modes(sorted(added), head, repos, clashes), "clashes": lambda: clashes,
        "read_base": lambda p: gh_file(p, base, [REPO]),
        "commits": lambda: complete("commits", gh_json(f"pulls/{n}/commits", paginate=True), pr["commits"]),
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
        out = {}
        for line in sh("git", "-c", "core.quotepath=off", "diff", "--raw", "-M", ref).splitlines():
            meta, *names = line.split("\t")
            out[names[-1]] = meta.split()[1]
        return {**{p: "120000" for p in added if os.path.islink(p)}, **out}

    def clashes():
        tree = {}
        for q in sh("git", "-c", "core.quotepath=off", "ls-files").splitlines():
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

    return {"pr": None, "labels": set(), "branch": "", "head": None, "added": added, "deleted": deleted,
            "paths": sorted(set(added) | set(deleted)), "read": read, "read_bytes": read_bytes, "modes": modes, "clashes": clashes, "read_base": read_base, "commits": commits,
            "comments": lambda: []}
