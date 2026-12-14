"""Mechanical checks for a pull request of the dcosta500/pt_lean team (CONTRIBUTING.md, section 2).

    python3 tools/ci_check.py --issue <n>            # locally, in a worktree: committed and uncommitted changes vs origin/main
    python3 tools/ci_check.py --pr <n> --base <ref>  # in CI: PR body, labels and branch come from GitHub
    python3 tools/ci_check.py --build --base <ref>   # compile the changed Lean modules
    python3 tools/ci_check.py --build-all            # lake build Law and every module under Law/Acts

Checks: the PR names its issue (Closes #n); every changed file is in the issue's scope; no forbidden construct in
changed Lean files; Law/Acts modules have a header; triage lines are valid; the size cap; sensitive paths need the
label aprovado-humano. Exit status 1 when any check fails.
"""
import argparse, json, os, re, subprocess, sys, time

REPO = os.environ.get("GITHUB_REPOSITORY", "dcosta500/pt_lean")
SENSITIVE = ["CLAUDE.md", "CHARTER.md", "CONTRIBUTING.md", ".claude/**", ".github/**", "tools/ci_check.py",
             "tools/worktree.sh", "lakefile.toml", "lean-toolchain", "LICENSE"]
CAP = 1500                                   # added lines, CONTRIBUTING.md section 3
UNCAPPED = ["results/triage/**"]
APPROVED = "aprovado-humano"
TRIAGE_CODES = {"open-textured", "organisational", "reference-only", "superseded", "data-gap"}  # tools/FORMALIZING.md
# same rule as tools/batches.py check
FORBIDDEN = re.compile(r"\b(sorry|admit|axiom|native_decide|unsafe)\b|set_option\s+maxHeartbeats\s+0")
COMMENTS = re.compile(r"/-.*?-/|--.*", re.S)


def sh(*args, check=True):
    return subprocess.run(args, capture_output=True, text=True, check=check).stdout


def glob_re(pattern):
    out, i = "", 0
    while i < len(pattern):
        if pattern.startswith("**", i):
            out, i = out + ".*", i + 2
            if pattern.startswith("/", i):
                out, i = out + "/?", i + 1
        elif pattern[i] == "*":
            out, i = out + "[^/]*", i + 1
        else:
            out, i = out + re.escape(pattern[i]), i + 1
    return re.compile(out + r"\Z")


def matches(path, patterns):
    return any(glob_re(p).match(path) for p in patterns)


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


def gh_json(path):
    return json.loads(sh("gh", "api", f"repos/{REPO}/{path}"))


def scope_of(body):
    m = re.search(r"^###\s+Âmbito\s*$(.*?)(?=^###\s|\Z)", body or "", re.M | re.S)
    if not m:
        return None
    text = m.group(1)
    ticked = re.findall(r"`([^`]+)`", text)
    if ticked:
        return [t.strip() for t in ticked if t.strip()]
    return [re.sub(r"^[-*]\s*", "", l).strip() for l in text.splitlines() if l.strip() and l.strip() != "_No response_"]


def check(args):
    fails, warns = [], []
    labels, branch, issue = set(), "", args.issue
    if args.pr:
        pr = gh_json(f"pulls/{args.pr}")
        labels = {l["name"] for l in pr["labels"]}
        branch = pr["head"]["ref"]
        m = re.search(r"(?i)\b(?:closes|fixes|resolves)\s+#(\d+)", pr["body"] or "")
        issue = int(m.group(1)) if m else None
    if branch.startswith("sync/"):
        print("sync PR: scope, size and content checks do not apply (CONTRIBUTING.md, section 6)")
        return 0
    added, deleted = changes(args.base, worktree=not args.pr)
    paths = sorted(set(added) | set(deleted))
    print(f"{len(paths)} files changed against {args.base}")

    if issue is None:
        fails.append("the PR body does not name its issue (Closes #<n>)")
    else:
        scope = scope_of(gh_json(f"issues/{issue}")["body"])
        if not scope:
            fails.append(f"issue #{issue} has no '### Âmbito' section with paths")
        else:
            out = [p for p in paths if not matches(p, scope)]
            if out:
                fails.append(f"outside the scope of #{issue}: " + ", ".join(out))

    for path in added:
        if path.endswith(".lean") and os.path.exists(path):
            src = open(path, encoding="utf-8").read()
            if FORBIDDEN.search(COMMENTS.sub("", src)):
                fails.append(f"{path}: forbidden construct (sorry/admit/axiom/native_decide/unsafe/maxHeartbeats 0)")
            if path.startswith("Law/Acts/") and "/-!" not in src:
                fails.append(f"{path}: no module header /-! ... -/")
        if path.startswith("results/triage/") and path.endswith(".jsonl") and os.path.exists(path):
            for n, line in enumerate(open(path, encoding="utf-8"), 1):
                if not line.strip():
                    continue
                try:
                    r = json.loads(line)
                except ValueError as e:
                    fails.append(f"{path}:{n}: not JSON ({e})")
                    continue
                if set(r) != {"act", "ctx", "label", "code", "why"}:
                    fails.append(f"{path}:{n}: keys must be act, ctx, label, code, why")
                elif r["code"] not in TRIAGE_CODES:
                    fails.append(f"{path}:{n}: unknown code {r['code']!r}")
                elif len(str(r["why"]).strip()) < 15:
                    fails.append(f"{path}:{n}: 'why' is not a specific reason")
        if path.endswith(".py") and os.path.exists(path):
            r = subprocess.run([sys.executable, "-m", "py_compile", path], capture_output=True, text=True)
            if r.returncode:
                fails.append(f"{path}: {r.stderr.strip()}")

    size = sum(n for p, n in added.items() if not matches(p, UNCAPPED))
    print(f"{size} added lines counted against the cap of {CAP}")
    need = []
    if size > CAP:
        need.append(f"{size} added lines, above the cap of {CAP}")
    sensitive = [p for p in paths if matches(p, SENSITIVE)]
    if sensitive:
        need.append("sensitive paths: " + ", ".join(sensitive))
    for reason in need:
        if APPROVED in labels:
            print(f"approved by the human ({APPROVED}): {reason}")
        elif args.pr:
            fails.append(f"needs the label {APPROVED}: {reason}")
        else:
            warns.append(f"the PR will need the label {APPROVED}: {reason}")

    for w in warns:
        print("WARN", w)
    for f in fails:
        print("FAIL", f)
    print("OK" if not fails else f"{len(fails)} failed")
    return 1 if fails else 0


def acts_modules():
    out = []
    for root, _, files in os.walk("Law/Acts"):
        out += [os.path.join(root, f) for f in files if f.endswith(".lean")]
    return sorted(out)


def module(path):
    return path[:-5].replace("/", ".")


def build(args):
    if args.build_all:
        targets = ["Law"] + [module(p) for p in acts_modules()]
    else:
        added, _ = changes(args.base, worktree=False)
        if {"lakefile.toml", "lean-toolchain"} & set(added):
            targets = ["Law"] + [module(p) for p in acts_modules()]
        else:
            targets = [module(p) for p in sorted(added) if p.endswith(".lean") and p.startswith(("Law/", "PtLaw/", "Gen/"))
                       or p in ("Law.lean", "PtLaw.lean")]
    if not targets:
        print("no Lean module changed")
        return 0
    print(f"lake build: {len(targets)} targets")
    r = subprocess.run(["lake", "build", *targets])
    if r.returncode:
        return r.returncode
    slow = []
    for t in targets:
        path = t.replace(".", "/") + ".lean"
        if path.startswith("Law/Acts/") and not args.build_all:
            start = time.time()
            subprocess.run(["lake", "env", "lean", path], capture_output=True)
            took = time.time() - start
            print(f"{path}: {took:.0f} s")
            if took > 60:
                slow.append(f"{path} took {took:.0f} s (target under 60 s, .claude/rules/lean.md)")
    for s in slow:
        print("WARN", s)
    return 0


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--issue", type=int)
    p.add_argument("--pr", type=int)
    p.add_argument("--base", default="origin/main")
    p.add_argument("--build", action="store_true")
    p.add_argument("--build-all", action="store_true")
    args = p.parse_args()
    if args.build or args.build_all:
        sys.exit(build(args))
    if not (args.issue or args.pr):
        p.error("give --issue <n> (local) or --pr <n> (CI)")
    sys.exit(check(args))


if __name__ == "__main__":
    main()
