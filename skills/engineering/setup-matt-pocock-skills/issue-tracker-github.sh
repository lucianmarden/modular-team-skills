#!/usr/bin/env bash
# The mechanical checks of docs/agents/issue-tracker.md, which says what each
# answer means. Everything here only reads.

set -euo pipefail

usage() {
  cat >&2 <<'USAGE'
Usage: bash docs/agents/issue-tracker.sh <command>
  pull-pool               unclaimed, startable issues, oldest first
  holder <n>              free, mine, or taken: <logins>, for the issue and its module
  holder --module <name>  the same for a module, without an issue
  open-pr <n>             the PRs that close the issue
  ci <pr> [<commit>]      passed or failed; waits up to 30 minutes for pending checks
  threads <pr>            unresolved review threads
  ready <n> [<pr>]        the mechanical part of the Ready gate
Exit: 0 answered or passed, 1 a check failed, 2 no answer (bad arguments, or gh failed)
USAGE
  exit 2
}

die() {
  echo "issue-tracker: $*" >&2
  exit 2
}

pull_pool() {
  local labels_doc pool
  labels_doc="$(dirname "$0")/triage-labels.md"
  READY=$(awk -F'|' '$2 ~ /ready-for-agent/ {gsub(/^[ `]+|[ `]+$/, "", $3); print $3}' "$labels_doc") ||
    die "could not read $labels_doc"
  [ -n "$READY" ] || die "no ready-for-agent row in $labels_doc"
  export READY # the jq filter reads it
  pool=$(gh api graphql --paginate -F owner='{owner}' -F repo='{repo}' -f ready="$READY" -f query='
    query($owner:String!,$repo:String!,$ready:String!,$endCursor:String){repository(owner:$owner,name:$repo){
      issues(first:50,after:$endCursor,states:OPEN,labels:[$ready],orderBy:{field:CREATED_AT,direction:ASC}){
        pageInfo{hasNextPage endCursor}
        nodes{number title assignees(first:10){nodes{login}} parent{labels(first:20){nodes{name}}}
          issueDependenciesSummary{blockedBy} subIssuesSummary{total completed}
          closedByPullRequestsReferences(first:20){nodes{state isDraft}}}}}}' \
    --jq '.data.repository.issues.nodes[] | select(
      (.assignees.nodes | length) == 0
      and .issueDependenciesSummary.blockedBy == 0
      and ([.parent.labels.nodes[]?.name] | any(IN("module-spec", env.READY)) | not)
      and ([.closedByPullRequestsReferences.nodes[] | select(.state == "OPEN" and (.isDraft | not))] | length) == 0
      and (.subIssuesSummary.total == 0 or .subIssuesSummary.completed < .subIssuesSummary.total)
    ) | "#\(.number) \(.title)"') || die "could not list the pull pool"
  echo "${pool:-none}"
}

holder() {
  local logins="" labels label assigned me
  if [ "$1" = --module ]; then
    labels="module:${2#module:}"
  else
    logins=$(gh issue view "$1" --json assignees --jq '.assignees[].login') || die "could not read issue $1"
    # A feature-spec is leased alone, whatever modules it names.
    labels=$(gh issue view "$1" --json labels --jq '[.labels[].name]
      | select(any(. == "feature-spec") | not) | .[] | select(startswith("module:"))') || die "could not read issue $1"
  fi
  while read -r label; do
    [ -n "$label" ] || continue
    assigned=$(gh issue list --state open --limit 1000 --label "$label" --json labels,assignees \
      --jq '.[] | select(all(.labels[]; .name != "feature-spec")) | .assignees[].login') || die "could not list $label"
    logins="$logins"$'\n'"$assigned"
  done <<<"$labels"
  me=$(gh api user --jq .login) || die "could not read the current user"
  logins=$(sed '/^$/d' <<<"$logins" | sort -u)
  case "$logins" in
    "") echo "free" ;;
    "$me") echo "mine" ;;
    *) echo "taken: ${logins//$'\n'/ }" ;;
  esac
}

open_pr() {
  local prs
  # `gh issue view --json closedByPullRequestsReferences` leaves out the PR state.
  prs=$(gh api graphql -F owner='{owner}' -F repo='{repo}' -F n="$1" -f query='
    query($owner:String!,$repo:String!,$n:Int!){repository(owner:$owner,name:$repo){issue(number:$n){
      closedByPullRequestsReferences(first:20,includeClosedPrs:true){nodes{number state isDraft headRefName}}}}}' \
    --jq '.data.repository.issue.closedByPullRequestsReferences.nodes[]
      | "#\(.number) \(.state)\(if .isDraft then " draft" else "" end) \(.headRefName)"') ||
    die "could not look up the PRs of issue $1"
  echo "${prs:-none}"
}

# GitHub needs a moment to move the PR to a new push, and until then reports the old checks.
wait_for_head() {
  local pr=$1 commit=$2 head attempt
  for ((attempt = 0; attempt < 12; attempt++)); do
    [ "$attempt" -eq 0 ] || sleep 5
    head=$(gh pr view "$pr" --json headRefOid --jq .headRefOid) || die "could not read PR $pr"
    [[ $head != "$commit"* ]] || return 0
  done
  echo "failed: the head of PR $pr is $head, not $commit. Push first."
  return 1
}

ci() {
  local pr=$1 commit=${2:-} minute checks none_before="" mergeable
  [ -z "$commit" ] || wait_for_head "$pr" "$commit" || return 1
  for ((minute = 0; minute <= 30; minute++)); do
    [ "$minute" -eq 0 ] || sleep 60
    # Read the buckets, not the exit code: that is 0 for a cancelled check.
    if checks=$(gh pr checks "$pr" --json name,bucket,link \
      --jq '.[] | select(.bucket | IN("pass","skipping") | not) | "\(.bucket) \(.name) \(.link)"' 2>&1); then
      if [ -z "$checks" ]; then
        echo "passed"
        return 0
      fi
      if grep -qv '^pending ' <<<"$checks"; then
        printf 'failed:\n%s\n' "$checks"
        return 1
      fi
      printf 'waiting for:\n%s\n' "$checks" >&2
    elif [[ $checks != *"no checks reported"* ]]; then
      die "could not read the checks of PR $pr: $checks"
    elif [ -z "$none_before" ]; then
      none_before=yes # CI may not have started yet
    else
      mergeable=$(gh pr view "$pr" --json mergeable --jq .mergeable) || die "could not read PR $pr"
      case "$mergeable" in
        MERGEABLE) echo "passed: no checks run on this PR" && return 0 ;;
        # GitHub starts no pull request workflows on a PR with conflicts.
        CONFLICTING) echo "failed: no checks ran, because the PR conflicts with its base" && return 1 ;;
        *) die "no checks reported, and GitHub does not know yet whether PR $pr conflicts. Run this again." ;;
      esac
    fi
  done
  printf 'failed: still pending after 30 minutes:\n%s\n' "$checks"
  return 1
}

threads() {
  local unresolved
  unresolved=$(gh api graphql --paginate -F owner='{owner}' -F repo='{repo}' -F n="$1" -f query='
    query($owner:String!,$repo:String!,$n:Int!,$endCursor:String){repository(owner:$owner,name:$repo){pullRequest(number:$n){
      reviewThreads(first:50,after:$endCursor){pageInfo{hasNextPage endCursor}
        nodes{id isResolved path line comments(first:100){nodes{author{login} body}}}}}}}' \
    --jq '.data.repository.pullRequest.reviewThreads.nodes[] | select(.isResolved | not)
      | {id, path, line, comments: [.comments.nodes[] | {author: .author.login, body}]}') ||
    die "could not read the review threads of PR $1"
  echo "${unresolved:-none}"
}

open_blockers() {
  local count
  count=$(gh api "repos/{owner}/{repo}/issues/$1" --jq .issue_dependencies_summary.blocked_by) ||
    die "could not read the blockers of issue $1"
  [ -n "$count" ] || die "GitHub gave no blocker count. Check the 'Blocked by:' line of issue $1 yourself."
  echo "$count"
}

# A child has landed when it is Tier 2 and the PR body has its own "Closes" line.
unlanded_children() {
  local n=$1 pr=$2 children body="" tier2 number title
  children=$(gh api --paginate "repos/{owner}/{repo}/issues/$n/sub_issues" --jq '.[]
    | select(.state == "open" and (.title | startswith("[module-acceptance]") | not))
    | "\([.labels[].name] | any(IN("contract-impl", "bug"))) \(.number) \(.title)"') ||
    die "could not list the sub-issues of issue $n"
  if [ -n "$pr" ]; then
    body=$(gh pr view "$pr" --json body --jq .body) || die "could not read PR $pr"
  fi
  while read -r tier2 number title; do
    [ -n "$number" ] || continue
    if [ "$tier2" = true ] && grep -qiE "(^|[^[:alnum:]])closes #$number([^0-9]|\$)" <<<"$body"; then
      continue
    fi
    echo "#$number $title"
  done <<<"$children"
}

ready() {
  local n=$1 pr=${2:-} answer commit failed=0
  verdict() {
    echo "$1  $2"
    [ "$1" = pass ] || failed=1
  }

  answer=$(holder "$n" 2>&1) || true
  if [ "$answer" = mine ]; then verdict pass "holder"; else verdict fail "holder: $answer"; fi

  answer=$(open_blockers "$n" 2>&1) || true
  if [ "$answer" = 0 ]; then verdict pass "open blockers"; else verdict fail "open blockers: $answer"; fi

  if answer=$(unlanded_children "$n" "$pr" 2>&1) && [ -z "$answer" ]; then
    verdict pass "sub-issues"
  else
    verdict fail "sub-issues not landed: $answer"
  fi

  if [ -z "$pr" ]; then
    echo "skip  CI: no PR yet"
  else
    commit=$(git rev-parse HEAD) || die "not in a git repository"
    if answer=$(ci "$pr" "$commit"); then
      verdict pass "CI: $answer"
    else
      verdict fail "CI: ${answer:-no answer, see the error above}"
    fi
  fi
  return "$failed"
}

require_number() {
  case "${1:-}" in "" | *[!0-9]*) usage ;; esac
}

command=${1:-}
[ $# -eq 0 ] || shift
case "$command:$#" in
  pull-pool:0) pull_pool ;;
  holder:2)
    [ "$1" = --module ] && [ -n "$2" ] || usage
    holder "$@"
    ;;
  holder:1) require_number "$1" && holder "$1" ;;
  open-pr:1) require_number "$1" && open_pr "$1" ;;
  ci:1) require_number "$1" && ci "$1" ;;
  ci:2)
    # An empty commit would skip the wait and read the previous push's checks.
    require_number "$1" && [ -n "$2" ] || usage
    ci "$@"
    ;;
  threads:1) require_number "$1" && threads "$1" ;;
  ready:1) require_number "$1" && ready "$1" ;;
  ready:2) require_number "$1" && require_number "$2" && ready "$@" ;;
  *) usage ;;
esac
