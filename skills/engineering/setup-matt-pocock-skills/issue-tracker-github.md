# Issue tracker: GitHub

Issues and specs for this repo live as GitHub issues. Use the `gh` CLI for all operations.

## Conventions

- **Pin the repo first**: `gh` resolves `{owner}/{repo}` from the git remotes, and in a fork or a clone with an `upstream` remote it can pick the wrong one. Before the first write of a session, check `gh repo view --json nameWithOwner`; if it is not the user's repo, run `gh repo set-default <owner>/<repo>`.
- **Create an issue**: `gh issue create --title "..." --body "..."`. Use a heredoc for multi-line bodies.
- **Read an issue**: `gh issue view <number> --json number,title,body,state,labels,assignees,comments`. For hierarchy and blockers (`gh` 2.94+): `gh issue view <number> --json parent,subIssues,subIssuesSummary,blockedBy`. On older `gh`, read `gh api repos/{owner}/{repo}/issues/<number>` (`sub_issues_summary`, `issue_dependencies_summary`) and `gh api repos/{owner}/{repo}/issues/<number>/parent` (404 at the root).
- **List issues**: `gh issue list --state open --limit 200 --json number,title,body,labels,assignees,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], assignees: [.assignees[].login], comments: [.comments[].body]}]'` with appropriate `--label` and `--state` filters.
- **Make an issue a sub-issue of a parent**: `gh issue create --parent <parent> ...`, or `gh issue edit <child> --parent <parent>` afterwards (`gh` 2.94+). Older `gh`: `gh api --method POST repos/{owner}/{repo}/issues/<parent>/sub_issues -F sub_issue_id=<child-db-id>` (database id, as in **Blocking** below). Without sub-issues, put `Part of #<parent>` on line 1 of the child body.
- **List sub-issues**: `gh api --paginate repos/{owner}/{repo}/issues/<n>/sub_issues --jq '.[] | {number, title, state, labels: [.labels[].name]}'`.
- **Two separate trees**: never nest delivery specs under a `wayfinder:map`.
  - **Exploration tree (2 levels)**: `wayfinder:map` -> `wayfinder:<type>` decision tickets.
  - **Delivery tree (3 levels at most)**: `L1 feature-spec` (citing `Derived from #<map>` when born from wayfinding) -> `L2 seam-skeleton / module-spec / composition / interface-change / contract-impl / bug` -> `L3 slice tickets / [module-acceptance] / contract-impl / bug` under a `module-spec`. A single-module spec is its own root, with its slices directly beneath it.
  - From any child, walk `parent` upward to find the enclosing `module-spec` (or single-module spec) and `feature-spec`.
- **Blocking**: GitHub's **native issue dependencies**. Add an edge with `gh issue create --blocked-by <n>,<n> ...` or `gh issue edit <child> --add-blocked-by <blocker>` (`gh` 2.94+); remove one with `--remove-blocked-by <blocker>`. Older `gh`: `gh api --method POST repos/{owner}/{repo}/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`, where `<blocker-db-id>` is the numeric **database id** (`gh api repos/{owner}/{repo}/issues/<n> --jq .id`, _not_ the `#number` or `node_id`). Where dependencies aren't available, fall back to a `Blocked by: #<n>, #<n>` line in the child body, below any `Part of` line. A ticket is unblocked when every blocker is closed.
- **Count open blockers**: `gh api repos/{owner}/{repo}/issues/<n> --jq .issue_dependencies_summary.blocked_by` (0 means startable).
- **Comment on an issue**: `gh issue comment <number> --body "..."`
- **Apply / remove labels**: `gh issue edit <number> --add-label "..."` / `--remove-label "..."`. `ready-for-agent`, `needs-triage` and the other triage roles are canonical names, here and in every skill: pass `gh` the string that `docs/agents/triage-labels.md` maps them to.
- **Close**: post the explanation with `gh issue comment <number> --body "..."`, then `gh issue close <number>`. On an already-closed issue, `gh issue close --comment` drops the comment and still exits 0.

File issues only into the user's own repo. Never file into `mattpocock/skills` or `lucianmarden/modular-team-skills` (the repos these skills come from) unless the user owns the target repo.

## Structural and category labels

Ensure these labels exist (create on demand with `gh label create <name> --force`):

- `feature-spec`: multi-module parent Feature Spec holding the module partition and authoritative versioned interface contracts (`C-01@v1`). Never carries `ready-for-agent`.
- `module-spec`: self-contained per-module spec issued under a Feature Spec.
- `seam-skeleton`: prerequisite signature-only stub issue landed on the base branch before parallel module specs, or consumers of a new contract version, unblock.
- `composition`: closing slice that wires concrete modules at the composition root once every participating `module-spec` closes.
- `interface-change`: cross-module Interface Change Request (ICR). Never carries `ready-for-agent`.
- `contract-impl`: implementation issue spawned when `/triage` approves an `interface-change`.
- `module:<name>`: one per module. In a repo with more than one module, put it on every issue that edits that module (`module-spec`, single-module spec, slice, `contract-impl`, `bug`), and on a `seam-skeleton` or `composition` once per module it edits. It is what makes a claim exclusive to a **module**, across Feature Specs, rather than to one issue.

## Delivery lifecycle

This section is the single source of truth for branches, tiers and closing. Skills refer to its operations by name.

| Issue | Tier | Branch | Closes when |
| --- | --- | --- | --- |
| Slice ticket under a spec | 1 | the spec's **Module integration branch** | its commits are pushed to that branch |
| `[module-acceptance]` | 1 | same | the module PR has been marked Ready |
| `contract-impl` or `bug` **under an open spec** | 2 | same | the module PR merges |
| `module-spec`, single-module spec | 2 | `feat/mod-<spec-number>-<module>` | its PR merges |
| `seam-skeleton` | 2 | `feat/seam-<number>` | its PR merges |
| `contract-impl` under a `feature-spec` or with no parent | 2 | `feat/icr-<number>-<module>` | its PR merges |
| Any other code issue | 2 | `feat/issue-<number>-<slug>` or `fix/issue-<number>-<slug>` | its PR merges |
| `composition` | 2 | `feat/comp-<number>` | its PR merges, which also closes the `feature-spec` |

- **Tier 1 closes on push**: `gh issue comment <ticket> --body "Landed on <branch> (<sha>), tracked in PR #<pr>." && gh issue close <ticket>`. This unblocks the next slice with no review wait.
- **Tier 2 closes only on merge**: never run `gh issue close` on it before its PR merges into the base branch. A child issue labelled `contract-impl` or `bug` is **always** Tier 2, because other modules may be waiting for it. It counts as **landed** once its commits are on the branch and the module PR body carries its own `Closes #<n>` line.
- **Same-PR rule**: never add a `blocked-by` edge from an issue to a Tier 2 issue delivered by the **same PR**. The blocker would close only on a merge that itself waits for the blocked issue. Order work inside one module by checking what has **landed**, as the **Ready gate** does.
- Issues that deliver no code (`wayfinder` decision tickets, resolved ICRs, `wontfix` rejections, an issue that a spec replaced) close directly with `gh issue close`.

**Base branch**: `BASE="$(gh repo view --json defaultBranchRef --jq .defaultBranchRef.name)"`. Never commit code directly to it; the only exception is documentation landing under **Global domain docs** below. Compare against the **base ref** `origin/$BASE`, after `git fetch origin`; the local `$BASE` may be stale. GitHub acts on `Closes #<n>` only when a PR merges into the **default branch**, and only while the repo's auto-close setting is on. Otherwise close Tier 2 issues by hand after `gh pr view <pr> --json mergedAt --jq '.mergedAt != null'` prints `true`.

**Open PR lookup**: `gh issue view --json closedByPullRequestsReferences` returns no PR state, so query it directly:

```bash
gh api graphql -F owner='{owner}' -F repo='{repo}' -F n=<n> -f query='
query($owner:String!,$repo:String!,$n:Int!){repository(owner:$owner,name:$repo){issue(number:$n){
  closedByPullRequestsReferences(first:20,includeClosedPrs:true){nodes{number state isDraft headRefName}}}}}' \
  --jq '.data.repository.issue.closedByPullRequestsReferences.nodes'
```

`state` is `OPEN`, `MERGED` or `CLOSED` (closed without merging).

**Get the branch**: run `git fetch origin`, then take the first that exists: the `headRefName` of the open PR; `origin/<canonical branch>`; a local `<canonical branch>`; a new branch from `origin/$BASE`. A reused branch may lack a teammate's pushes, or code its issue was blocked on. So before writing anything on it, and only once your **Claim** has succeeded:

1. **Check it out.** With no local copy, create one from `origin/<branch>`.
2. **Catch up with the remote copy**, if there is one: `git merge origin/<branch>`. This fast-forwards a local copy that is only behind, and keeps both sides' commits when it has diverged.
3. **Catch up with the base**: `git merge origin/$BASE`.

Never rebase, reset or force-push it: others may have it. In either merge, resolve conflicts only in files you may edit (**Owned scope**, or as the **Shared scope policy** allows). If any other file conflicts, run `git merge --abort`, stop, and tell the user which files. If uncommitted changes block the checkout or a merge, stop and tell the user; never discard them.

**Draft PR**: open it on the first push that puts the branch ahead of the base ref:
`gh pr create --draft --base "$BASE" --head "<branch>" --title "[<module>] <summary>" --body "Closes #<number>"`.
If the repo's plan has no draft PRs, push the branch without a PR and open the PR at the **Ready gate**.

**Closing keywords**: GitHub ignores every number after the first in `Closes #10, #11`. Write one `Closes #<n>` line per Tier 2 issue. Only the `composition` PR closes a `feature-spec`.

**Contract record**: the one place that lists a contract's supported versions. It is the `feature-spec`, unless the issue has a `Contract record: #<n>` line (post-ship work, written by `/triage`). Then it is that issue: in an ICR, its `## Supported contract versions` section, which is still read and edited after the issue closes. If the `feature-spec` is reopened, first merge that section into it, delete the section, and point every `Contract record:` line at the `feature-spec`, so there is never a second list. A listed version is supported, even when a newer one is listed beside it.

**Ready gate**: run every check before `gh pr ready <pr>`. If one fails, leave the PR in Draft and report which.

1. The **Holder check** prints `$ME`.
2. The issue being delivered has 0 open blockers.
3. For a spec: every open sub-issue except `[module-acceptance]` is a Tier 2 child that has **landed**.
4. Every contract version the code was built against is still listed in its **Contract record**.
5. For a `composition`: every module in the partition table has a closed `module-spec`, the `composition` is the only open sub-issue of the `feature-spec`, and it wires the latest listed version of every contract.

Then run `gh pr ready <pr>` and repeat checks 2, 3 and 5 once. If something was attached in between, run `gh pr ready <pr> --undo` and handle it. Close the `[module-acceptance]` ticket last.

**Rollback** (a PR was closed without merging): `/triage` finds these and asks the maintainer to pick one.

- **Revive**: `gh pr reopen <pr>`, then `gh pr ready <pr> --undo`. Tier 1 children stay closed, because their commits are still on the branch.
- **Discard**: remove every assignee from the spec and **all** its children, open and closed; `gh issue reopen` each Tier 1 child; then move the old branch aside so the canonical name is free: `git fetch origin && git push origin "refs/remotes/origin/<branch>:refs/heads/abandoned/<branch>" ":refs/heads/<branch>"`. Anyone with a local copy of the old branch must rename it too.

**Global domain docs** (root `GLOSSARY.md` and `docs/adr/`, or a mapped context's own) never go on a `seam-skeleton` branch, nor on a single-module branch unless the module is its whole context (`docs/agents/domain.md`). Before writing them, check whether the base branch is protected. It is if either command prints `true`:

```bash
gh api "repos/{owner}/{repo}/branches/$BASE" --jq .protected
gh api "repos/{owner}/{repo}/rules/branches/$BASE" --jq 'any(.[]; .type == "pull_request" or .type == "required_status_checks")'
```

- **Protected, or a command failed**: work on a `docs/<slug>-domain` branch and open a small docs PR.
- **Not protected**: no branch or PR is needed. Update the local `$BASE` from `origin/$BASE`, commit only the domain docs there, and ask the user before pushing: teammates read the glossary from the base branch, so the push publishes it to them.

## Claiming

The `assignees` field is an execution lease. The unit of lease is a spec: a `module-spec` or single-module spec and all its children have one holder, and so does everything else carrying the same `module:<name>` label. The exception is a `feature-spec`, whose unit is that one issue: no operation on it changes the assignees of its children, and a claim on it and a claim on one of its children never block each other.

**Current user**: `ME="$(gh api user --jq .login)"`.

**Pull pool** (unclaimed, startable work). Run it as written: the first line looks up this repo's name for `ready-for-agent`.

```bash
export READY="$(awk -F'|' '$2 ~ /ready-for-agent/ {gsub(/^[ `]+|[ `]+$/, "", $3); print $3}' "$(git rev-parse --show-toplevel)/docs/agents/triage-labels.md")"
gh api graphql --paginate -F owner='{owner}' -F repo='{repo}' -f ready="${READY:?no ready-for-agent row in docs/agents/triage-labels.md}" -f query='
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
  ) | "#\(.number) \(.title)"'
```

It hides children of a spec (claim the spec instead) and work whose PR is in review. An unclaimed spec with an open **Draft** PR was released part-way: it is pullable, and its next holder continues on that PR's branch.

**Holder check**: prints who holds the lease, or nothing. When two people are assigned, the holder is whoever's **current** assignment is older; assignments that were since removed do not count.

```bash
HOLDER='[.. | objects | select(has("assignees")) | . as $i | $i.assignees.nodes[].login as $who
  | {who: $who, at: ([$i.timelineItems.nodes[] | select(.assignee.login == $who) | .createdAt] | max)}]
  | group_by(.who) | map(min_by(.at)) | sort_by(.at, .who) | .[0].who // ""'
FIELDS='assignees(first:10){nodes{login}} timelineItems(last:100,itemTypes:[ASSIGNED_EVENT]){nodes{... on AssignedEvent{createdAt assignee{... on Actor{login}}}}}'
# the issue itself
gh api graphql -F owner='{owner}' -F repo='{repo}' -F n=<n> --jq "$HOLDER" -f query="query(\$owner:String!,\$repo:String!,\$n:Int!){repository(owner:\$owner,name:\$repo){issue(number:\$n){$FIELDS}}}"
# its module: run this too when the issue carries a module:<name> label
gh api graphql -F owner='{owner}' -F repo='{repo}' -f label="module:<name>" --jq "$HOLDER" -f query="query(\$owner:String!,\$repo:String!,\$label:String!){repository(owner:\$owner,name:\$repo){issues(first:100,states:OPEN,labels:[\$label]){nodes{$FIELDS}}}}"
```

You hold the lease only when every command you ran prints `$ME`.

**Claim**: the session's first write, before exploring or editing code.

1. **Resolve the unit.** For a child of a `module-spec` or single-module spec, claim the parent spec; the child follows from step 5.
2. **Pre-claim check.** Hard-stop and report the reason if the issue is not `OPEN`, if a **Holder check** prints another login, or if the issue you are about to build has open blockers (name them). Planning on a spec (`/grill-with-docs`, `/to-tickets`) may go ahead while it is blocked; writing code may not. If you already hold it, resume.
3. **Write**: `gh issue edit <n> --add-assignee "@me"`.
4. **Holder check again.** If it prints another login, that person won: run `gh issue edit <n> --remove-assignee "@me"`, stop, and tell the user who holds it.
5. **Cascade** (skip for a `feature-spec`): `gh issue edit <child> <child> ... --add-assignee "@me"` on every open sub-issue. When `/to-tickets` creates children of a spec you hold, pass `--assignee "@me"`.

**Lease re-check**: before the first `git commit`, and again before `git push` or a merge, run the **Holder check**. If it does not print `$ME`, hard-stop without pushing. Being listed among the assignees is not enough.

**Handoff**: only when the user explicitly confirms the takeover. Remove the previous holder first (`gh issue edit <n> <child> ... --remove-assignee <login>`, without the children for a `feature-spec`), then **Claim**. While both are assigned, the previous holder keeps winning the check.

**Release**: push your commits, then remove your assignee from the spec and **every** sub-issue, open or closed (for a `feature-spec`, from that issue only). Leave the Draft PR open for the next holder.

**Stale recovery**: during `/triage`, a maintainer may release someone else's claim after confirming there is no active work. Never release a claim whose PR is open and Ready.

## Pull requests as a triage surface

**PRs as a request surface: no.** _(Set to `yes` if this repo treats external PRs as feature requests; `/triage` reads this flag.)_

When set to `yes`, PRs run through the same labels and states as issues, using the `gh pr` equivalents:

- **Read a PR**: `gh pr view <number>`, then `gh pr view <number> --comments` (off a TTY, `--comments` prints only the comments, not the body), and `gh pr diff <number>` for the diff.
- **List external PRs for triage**: `gh api --paginate 'repos/{owner}/{repo}/pulls?state=open' --jq '.[] | select(.author_association | IN("OWNER","MEMBER","COLLABORATOR") | not) | {number, title, author: .user.login, author_association, labels: [.labels[].name]}'`.
- **Comment / label / close**: `gh pr comment`, `gh pr edit --add-label`/`--remove-label`, `gh pr close`.

GitHub shares one number space across issues and PRs, so a bare `#42` may be either: resolve with `gh pr view 42` and fall back to `gh issue view 42`.

## When a skill says "publish to the issue tracker"

Create a GitHub issue.

## When a skill says "fetch the relevant ticket"

Read it as in **Read an issue** above.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a single issue with **child** issues as tickets.

- **Labels**: `wayfinder:map`, `wayfinder:research`, `wayfinder:prototype`, `wayfinder:grilling`, `wayfinder:task`. `gh issue create --label` fails on a missing label, so create any that are absent with `gh label create <name> --force`.
- **Map**: a single issue labelled `wayfinder:map`, holding the Notes / Decisions-so-far / Fog body. `gh issue create --label wayfinder:map`.
- **Child ticket**: an issue linked to the map as a GitHub sub-issue (see **Make an issue a sub-issue of a parent**). Where sub-issues aren't enabled, add the child to a task list in the map body and put `Part of #<map>` at the top of the child body. Labels: `wayfinder:<type>` (`research`/`prototype`/`grilling`/`task`). Once claimed, the ticket is assigned to the driving dev.
- **Blocking**: see **Blocking** under Conventions.
- **Frontier query**: list the map's open decision sub-issues (`wayfinder:research`, `wayfinder:prototype`, `wayfinder:grilling`, `wayfinder:task`) with no assignee and no open blocker, in map order; the first wins. `gh api --paginate repos/{owner}/{repo}/issues/<map>/sub_issues --jq '.[] | select(.state == "open" and ([.labels[].name] | any(IN("wayfinder:research","wayfinder:prototype","wayfinder:grilling","wayfinder:task"))) and (.assignees | length) == 0 and .issue_dependencies_summary.blocked_by == 0) | "#\(.number) \(.title)"'`. Without sub-issues, read the children from the map's task list instead, and drop any with an assignee or an open issue in its `Blocked by` line.
- **Claim**: `gh issue edit <n> --add-assignee "@me"`, followed by the **Holder check** under **Claiming**, as the session's first write. If another login holds it, remove yourself and take the next frontier ticket.
- **Resolve**: `gh issue comment <n> --body "<answer>"`, then `gh issue close <n>`, then re-fetch the latest map body (`gh issue view <map> --json body --jq .body`) and merge a context pointer (gist + link) under `## Decisions so far` before writing back (`gh issue edit <map> --body ...`).
