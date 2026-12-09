#!/bin/bash
# Point a submodule at a branch: records the branch in .gitmodules, checks the
# submodule out at the tip of origin/<branch>, and stages the changes in the
# superproject (nothing is committed).
#
# usage: scripts/update.sh <submodule> <branch>

set -euo pipefail

if [ $# -ne 2 ]; then
    echo "usage: $0 <submodule> <branch>" >&2
    exit 1
fi

sub="${1%/}"
branch="$2"

root="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
cd "$root"

if ! git config -f .gitmodules --get "submodule.$sub.path" >/dev/null; then
    echo "error: '$sub' is not a submodule. Known submodules:" >&2
    git config -f .gitmodules --get-regexp '\.path$' | awk '{print "  " $2}' >&2
    exit 1
fi

echo "Fetching $sub ..."
git -C "$sub" fetch origin

if ! git -C "$sub" rev-parse --verify --quiet "origin/$branch" >/dev/null; then
    echo "error: branch '$branch' not found on origin of $sub" >&2
    exit 1
fi

# check out a local branch tracking origin/<branch> and fast-forward it
if git -C "$sub" rev-parse --verify --quiet "refs/heads/$branch" >/dev/null; then
    git -C "$sub" checkout "$branch"
else
    git -C "$sub" checkout -b "$branch" --track "origin/$branch"
fi
git -C "$sub" merge --ff-only "origin/$branch"

git submodule set-branch --branch "$branch" -- "$sub"
git add .gitmodules "$sub"

echo "$sub now at $branch ($(git -C "$sub" rev-parse --short HEAD)); changes staged, not committed."
