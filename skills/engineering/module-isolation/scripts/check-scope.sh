#!/usr/bin/env bash
# Finds changed paths that no allowed glob covers: committed since the merge
# base, staged, unstaged and untracked. It only reads, so fetch the base first.
#
# Usage: check-scope.sh <base-ref> <allowed-glob>...
# Exit:  0 all inside, 1 some outside (listed), 2 usage or git error

set -euo pipefail
export LC_ALL=C # paths are bytes: other locales reject names that are not valid UTF-8

fail() {
  echo "check-scope: $1" >&2
  exit 2
}

[ $# -ge 2 ] || fail "usage: check-scope.sh <base-ref> <allowed-glob>..."
base_ref=$1
shift

outside_globs=(":/")
for glob in "$@"; do
  # Git reads an empty pattern as "everything", which would hide every breach.
  [ -n "$glob" ] || fail "empty glob"
  outside_globs+=(":(top,exclude,glob)$glob")
done

root=$(git rev-parse --show-toplevel) || fail "not in a git work tree"
cd "$root"
merge_base=$(git merge-base "$base_ref^{commit}" HEAD) || fail "no merge base between '$base_ref' and HEAD"

changed() {
  # --no-renames reports a rename as both paths, so a file moved across the boundary counts.
  git diff --name-only -z --no-renames "$@" -- "${outside_globs[@]}"
}

outside=$(
  {
    changed "$merge_base" HEAD &&
      changed --cached HEAD &&
      changed &&
      git ls-files -z --others --exclude-standard -- "${outside_globs[@]}"
  } | tr '\0' '\n' | sort -u
) || fail "git could not list the changed paths"

if [ -n "$outside" ]; then
  echo "Outside the allowed globs:"
  echo "$outside"
  exit 1
fi
echo "Every changed path is inside the allowed globs."
