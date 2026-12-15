"""The Lean build of the changed modules (--build, --build-all)."""
import os, subprocess, time

from .sources import changes


def acts_modules():
    out = []
    for root, _, files in os.walk("Law/Acts"):
        out += [os.path.join(root, f) for f in files if f.lower().endswith(".lean")]
    return sorted(out)


def module(path):
    return path[:-5].replace("/", ".")


def build(args):
    if args.build_all:
        targets = ["Law"] + [module(p) for p in acts_modules()]
    else:
        added, _ = changes(args.base, worktree=False)
        if {"lakefile.toml", "lean-toolchain"} & {p.lower() for p in added}:
            targets = ["Law"] + [module(p) for p in acts_modules()]
        else:
            targets = [module(p) for p in sorted(added) if p.lower().endswith(".lean") and p.lower().startswith(("law/", "ptlaw/", "gen/"))
                       or p.lower() in ("law.lean", "ptlaw.lean")]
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
        if path.lower().startswith("law/acts/") and not args.build_all:
            start = time.time()
            subprocess.run(["lake", "env", "lean", path], capture_output=True)
            took = time.time() - start
            print(f"{path}: {took:.0f} s")
            if took > 60:
                slow.append(f"{path} took {took:.0f} s (target under 60 s, .claude/rules/lean.md)")
    for s in slow:
        print("WARN", s)
    return 0
