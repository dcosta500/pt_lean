"""Self-test cases of the paths of a local change (sources.local_change), read by the whole check of --issue from a real git
repository in a temporary folder: accents, characters that git writes between quotes, and paths that cannot be read."""
import argparse, contextlib, io, os, subprocess, tempfile
from unittest import mock

from .. import check as checker
from .. import sources

FOLDER = "Law/Acts/Decreto_de_aprovação_da_Constituição"
MODULE, OTHER, MOVED = f"{FOLDER}/P002.lean", f"{FOLDER}/P003.lean", "Law/Acts/Resolução/P002.lean"
ODD = 'Law/a\tb "c" d\\e\n{f => g}.lean'                             # git quotes it even with core.quotepath off
TEXT = "/-! header -/\n" + "".join(f"theorem um_mais_{n} : 1 + {n} = {n} + 1 := by decide\n" for n in range(9))
SORRY = "theorem t_qa : False := by sorry\n"
# with quotes too, because core.quotepath off already gives a path with only accents as it is
QUOTED, CLASH = (f'Law/Acts/Resolução/a "é"/{name}' for name in ("Ção.lean", "ção.lean"))
SUBMODULE = 'Law/Acts/Resolução/a "submódulo"'
OUTSIDE = "tools/Aprovação/P002.lean"                                 # not in SCOPE
FORBIDDEN = "forbidden construct outside comments: sorry"
SCOPE = f"### Âmbito\n`{FOLDER}/**`\n`Law/Acts/Resolução/**`\n`Law/a*`\n"


def git(*args, data=None):
    who = ("-c", "user.name=t", "-c", "user.email=t@example.com", "-c", "commit.gpgsign=false")
    return subprocess.run(["git", *who, *args], input=data, capture_output=True, check=True).stdout


def write(path, text=TEXT + SORRY):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


@contextlib.contextmanager
def repository(quotepath, paths):
    """The current folder is a new repository with these files in main; no configuration or variable of git from outside."""
    clean = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    back = os.getcwd()
    with tempfile.TemporaryDirectory() as tmp, \
            mock.patch.dict(os.environ, {**clean, "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1"}, clear=True):
        os.chdir(tmp)
        try:
            git("init", "-q", "-b", "main")
            git("config", "core.quotepath", quotepath)
            for path in paths:
                write(path, TEXT)
            git("add", "-A")
            git("commit", "-q", "--allow-empty", "-m", "base")
            yield
        finally:
            os.chdir(back)


def local(change, quotepath="on", paths=(MODULE,), scope=SCOPE):
    """(exit status, output) of --issue after change() in a repository with these files."""
    out = io.StringIO()
    with repository(quotepath, paths):
        change()
        with mock.patch.object(sources, "gh_json", lambda path: {"body": scope}), contextlib.redirect_stdout(out):
            status = checker.check(argparse.Namespace(pr=None, issue=57, base="main"))
    return status, out.getvalue()


def rename(old, new, text=TEXT + SORRY):
    os.makedirs(os.path.dirname(new), exist_ok=True)
    git("mv", old, new)
    write(new, text)


def link():
    os.symlink("P002.lean", OTHER)
    git("add", "-A")


def index(mode, sha, path):
    """The path gets this entry in the index of git."""
    git("update-index", "-z", "--add", "--index-info", data=f"{mode} {sha}\t{path}\0".encode())


def clash():
    """A new file spelled like QUOTED but for the case; only the index has both on a disk that does not tell them apart."""
    write(CLASH, TEXT)
    index("100644", git("hash-object", "-w", CLASH).decode().strip(), CLASH)


def submodule():
    os.makedirs(SUBMODULE)
    index("160000", "1" * 40, SUBMODULE)


def refused(result, path, added=1):
    """The sorry fails with the path as it is on the disk, the added lines count and the path is in the scope."""
    status, out = result
    return status == 1 and f"FAIL {path}: {FORBIDDEN}" in out and f"\n{added} added lines counted" in out \
        and "outside the scope" not in out and "cannot be read" not in out


def accent_cases(case):
    # the same result with both values of core.quotepath
    new = len((TEXT + SORRY).splitlines())
    for quote in ("on", "off"):
        name = f"paths (quotepath {quote}):"
        case(f"{name} a sorry in a module with accents fails", refused(local(lambda: write(MODULE), quote), MODULE))
        case(f"{name} and in a new one without git add", refused(local(lambda: write(OTHER), quote), OTHER, new))
        case(f"{name} and in one renamed in its folder", refused(local(lambda: rename(MODULE, OTHER), quote), OTHER))
        case(f"{name} and in one moved to another folder", refused(local(lambda: rename(MODULE, MOVED), quote), MOVED))
        status, out = local(lambda: os.remove(MODULE), quote)
        case(f"{name} a deleted one in the scope passes", status == 0 and out.startswith("1 files changed"))
        status, out = local(lambda: os.remove(MODULE), quote, scope="### Scope\n`tools/**`")
        case(f"{name} outside the scope it fails with its name", status == 1 and f"outside the scope of #57: {MODULE}" in out)
        status, out = local(link, quote)
        case(f"{name} a symlink with accents fails", status == 1 and f"FAIL {OTHER}: is a symlink" in out)


def odd_cases(case):
    # characters that git quotes with any core.quotepath, and the arrow of its renames
    new = len((TEXT + SORRY).splitlines())
    for quote in ("on", "off"):
        name = f"paths (quotepath {quote}): a tab, quotes, a backslash, a line break and an arrow,"
        case(f"{name} in a changed file", refused(local(lambda: write(ODD), quote, (ODD,)), ODD))
        case(f"{name} in a new file", refused(local(lambda: write(ODD), quote), ODD, new))
        case(f"{name} in a renamed file", refused(local(lambda: rename(MODULE, ODD), quote), ODD))
        status, out = local(lambda: os.remove(ODD), quote, (ODD,))
        case(f"{name} in a deleted file", status == 0 and out.startswith("1 files changed"))


def tree_cases(case):
    # what the whole tree or the mode says of a path that git writes between quotes
    for quote in ("on", "off"):
        name = f"paths (quotepath {quote}):"
        status, out = local(clash, quote, (QUOTED,))
        case(f"{name} a path with accents and quotes that differs from another only in the case fails",
             status == 1 and f"FAIL {CLASH}: spelled like another path of the tree, but for the case" in out)
        status, out = local(submodule, quote)
        case(f"{name} a submodule with accents and quotes fails",
             status == 1 and f"FAIL {SUBMODULE}: is a submodule (mode 160000)" in out and "cannot be read" not in out)


def moved_cases(case):
    # the old name of a renamed file is in the change too
    for quote in ("on", "off"):
        name = f"paths (quotepath {quote}): a file renamed"
        status, out = local(lambda: rename(OUTSIDE, MODULE, TEXT), quote, (OUTSIDE,))
        case(f"{name} from outside the scope into it fails with its old name",
             status == 1 and f"FAIL outside the scope of #57: {OUTSIDE}\n" in out and out.startswith("2 files changed"))
        _, out = local(lambda: rename(MODULE, MOVED, TEXT), quote)
        case(f"{name} inside the scope is not outside it", "outside the scope" not in out and out.startswith("2 files changed"))


def not_utf8():
    """main gets a file whose name is not UTF-8, only in git, because APFS refuses it; so the change deletes it."""
    blob = git("hash-object", "-w", "--stdin", data=b"x").strip()
    git("update-index", "-z", "--index-info", data=b"100644 " + blob + b"\tLaw/\xe7.lean\0")
    git("commit", "-q", "-m", "not UTF-8")


def unread_cases(case):
    # a path that cannot be read fails, never in silence
    status, out = local(lambda: git("init", "-q", f"{FOLDER}/repo"))
    case("paths: a new path that cannot be read fails", status == 1 and f"FAIL {FOLDER}/repo/: cannot be read" in out)
    status, out = local(not_utf8)
    case("paths: a path that is not UTF-8 fails", status == 1 and "FAIL a path of git is not UTF-8" in out
         and "Law/\\xe7.lean" in out)


def ascii_cases(case):
    # the paths without accents, as before
    old, new = "Law/Acts/DR_1/P001.lean", "Law/Acts/DR_2/P001.lean"
    scope = "### Scope\n`Law/Acts/DR_*/**`"
    case("paths: a sorry in an ASCII path fails", refused(local(lambda: write(old), paths=(old,), scope=scope), old))
    case("paths: and in an ASCII path moved to another folder",
         refused(local(lambda: rename(old, new), paths=(old,), scope=scope), new))


def all_cases(case):
    for group in (accent_cases, odd_cases, tree_cases, moved_cases, unread_cases, ascii_cases):
        group(case)
