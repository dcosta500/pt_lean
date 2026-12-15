#!/usr/bin/env bash
# Worktree of one issue in .worktrees/<issue> (.claude/processo.md, section 2).
#
#   tools/worktree.sh add <issue> <branch>   # new branch from origin/main, Lean build cache and DRE database ready
#   tools/worktree.sh rm <issue>             # only after the issue's PR is merged
set -euo pipefail
root=$(cd "$(git rev-parse --git-common-dir)/.." && pwd)
repo=dcosta500/pt_lean
cmd=${1:-}; n=${2:-}
[[ -n "$cmd" && "$n" =~ ^[0-9]+$ ]] || { sed -n '4,5p' "$0"; exit 2; }
wt="$root/.worktrees/$n"

case "$cmd" in
add)
  branch=${3:?branch name, e.g. batch/$n-dl-32-2018-003}
  [[ -e "$wt" ]] && { echo "$wt already exists"; exit 1; }
  git -C "$root" fetch -q origin main
  # the 1.2 GB of LFS data stay in the main checkout; the worktree needs only the database built from them
  GIT_LFS_SKIP_SMUDGE=1 git -C "$root" worktree add -q -b "$branch" "$wt" origin/main
  git -C "$wt" branch -q --unset-upstream 2>/dev/null || true
  if [[ -d "$root/.lake" ]]; then
    cp -cR "$root/.lake" "$wt/.lake" 2>/dev/null || cp -R "$root/.lake" "$wt/.lake"   # APFS clone: no extra space
  fi
  ln -s "$root/data/dre.sqlite3" "$wt/data/dre.sqlite3"
  echo "$wt  ($branch)"
  ;;
rm)
  [[ -d "$wt" ]] || { echo "no worktree $wt"; exit 1; }
  branch=$(git -C "$wt" branch --show-current)
  merged=$(gh pr list --repo "$repo" --head "$branch" --state merged --json number --jq length)
  [[ "$merged" -gt 0 ]] || { echo "the PR of $branch is not merged: worktree kept"; exit 1; }
  rm -f "$wt/data/dre.sqlite3"
  git -C "$root" worktree remove "$wt"
  git -C "$root" branch -D "$branch"
  git -C "$root" fetch -q --prune origin
  echo "removed $wt and $branch"
  ;;
*) sed -n '4,5p' "$0"; exit 2 ;;
esac
