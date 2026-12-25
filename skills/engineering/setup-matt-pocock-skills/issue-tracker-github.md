# Issue tracker: GitHub

Issues and specs for this repo live as GitHub issues. Use the `gh` CLI for all operations.

## Conventions

- **Create an issue**: `gh issue create --title "..." --body "..."`. Use a heredoc for multi-line bodies.
- **Read an issue**: `gh issue view <number> --json number,title,body,state,labels,assignees,comments`. To read native hierarchy and PR references (`gh` 2.94+), query `gh issue view <number> --json parent,subIssuesSummary,blockedBy,closedByPullRequestsReferences`; on older `gh` versions without those JSON fields, fall back to `gh api repos/<owner>/<repo>/issues/<number>` (for `sub_issues_summary` and `issue_dependencies_summary`) and `gh api repos/<owner>/<repo>/issues/<number>/parent` (returns 404 at the root).
- **List issues**: `gh issue list --state open --json number,title,body,labels,assignees,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], assignees: [.assignees[].login], comments: [.comments[].body]}]'` with appropriate `--label` and `--state` filters.
- **Make an issue a sub-issue of a parent**: `gh issue create --parent <parent> ...`, or `gh issue edit <parent> --add-sub-issue <child>` afterwards (`gh` 2.94+). Older `gh`: `gh api --method POST repos/<owner>/<repo>/issues/<parent>/sub_issues -F sub_issue_id=<child-db-id>` (database id, as in **Blocking** below). Without sub-issues, put `Part of #<parent>` on line 1 of the child body.
- **Decoupled trees (2-level exploration + capped 3-level delivery) and ancestor traversal**: GitHub supports multi-level sub-issues natively; keep planning and delivery in two separate, pure sub-issue trees rather than nesting delivery specs under a `wayfinder:map`:
  - **Exploration tree (2 levels)**: `wayfinder:map` -> `wayfinder:<type>` decision tickets (`research`, `prototype`, `grilling`, `task`).
  - **Delivery tree (capped at 3 levels, no recursive sub-module nesting)**: `L1 feature-spec` (top-level delivery root, citing `Derived from #<map>` when born from wayfinding) -> `L2 seam-skeleton / module-spec / composition / interface-change / standalone contract-impl` -> `L3 intra-module slice tickets / [module-acceptance] / in-flight contract-impl` (a sliced single-module spec without a multi-module `feature-spec` acts as its own root with child slice tickets directly beneath it).
  - Given any leaf or child delivery issue, walk its parent upward (`gh issue view <number> --json parent` or `gh api repos/<owner>/<repo>/issues/<number>/parent`, falling back to line-1 `Part of #<parent>`) to deterministically locate the enclosing `module-spec` (or single-module spec) and `feature-spec`.
- **Blocking**: GitHub's **native issue dependencies**, the canonical, UI-visible representation. Add an edge with `gh issue create --blocked-by <n>,<n> ...` or `gh issue edit <child> --add-blocked-by <blocker>` (`gh` 2.94+), and remove one with `gh issue edit <child> --remove-blocked-by <blocker>`. Older `gh`: `gh api --method POST repos/<owner>/<repo>/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`, where `<blocker-db-id>` is the blocker's numeric **database id** (`gh api repos/<owner>/<repo>/issues/<n> --jq .id`, _not_ the `#number` or `node_id`). Where dependencies aren't available, fall back to a `Blocked by: #<n>, #<n>` line at the top of the child body. A ticket is unblocked when every blocker is closed.
- **Count open blockers**: `gh api repos/<owner>/<repo>/issues/<n> --jq .issue_dependencies_summary.blocked_by` (open blockers only; 0 means startable). `gh issue view <n> --json blockedBy` also lists closed blockers, so filter it: `--jq '[.blockedBy.nodes[] | select(.state == "OPEN")] | length'`.
- **Comment on an issue**: `gh issue comment <number> --body "..."`
- **Apply / remove labels**: `gh issue edit <number> --add-label "..."` / `--remove-label "..."`
- **Close**: post the explanation with `gh issue comment <number> --body "..."`, then `gh issue close <number>`. On an already-closed issue, `gh issue close --comment` drops the comment and still exits 0.

Infer the repo from `git remote -v`; `gh` does this automatically when run inside a clone.

File issues only into the user's own repo. Never file into `mattpocock/skills` or `lucianmarden/modular-team-skills` (the repos these skills come from) unless the user owns the target repo. In a fork, `gh` can default to the upstream parent, so before the first `gh issue create` of a session, check the target with `gh repo view --json nameWithOwner` and confirm it with the user if it is not their repo.

## Structural and category labels

Ensure these labels exist (create on demand with `gh label create <name> --force`):

- `feature-spec`: multi-module parent Feature Spec holding the module partition and authoritative versioned interface contracts (`C-01@v1`). Never carries `ready-for-agent`.
- `module-spec`: self-contained per-module spec issued under a Feature Spec.
- `seam-skeleton`: prerequisite signature-only stub issue landed on the base branch before parallel module specs unblock.
- `composition`: closing slice that wires concrete modules at the composition root once all participating `module-spec` issues close.
- `interface-change`: cross-module Interface Change Request (ICR) category label. Never carries `ready-for-agent`; once approved in `/triage`, a spawned implementation issue carries `contract-impl` and `ready-for-agent`.
- `contract-impl`: cross-module contract-implementation issue spawned when `/triage` approves an `interface-change`. Always follows Tier 2 closing (never closed before merging into the base branch).

## Claiming

Agile pull coordination uses the issue's `assignees` field as an execution lease so two developers never build the same issue at once.

- **Current user**: `ME="$(gh api user --jq .login)"`.
- **List unclaimed pull-ready items**: `gh issue list --state open --label ready-for-agent --search "no:assignee" --json number,title` is a fast discovery hint (search indexing lags by seconds, and `gh issue list --assignee ""` does not filter unassigned issues). Verify each candidate authoritatively with direct reads confirming zero assignees, zero open blockers, zero open linked PRs, and either zero sub-issues (unsplit leaf) **or** remaining open sub-issues on a released `module-spec` / sliced single-module spec (`completed < total`, pulled as a module unit; when `total > 0` and `completed == total`, all Tier 1 slices finished and the spec is either in PR review or awaiting `/triage` rollback):
  `gh api repos/{owner}/{repo}/issues/<n> --jq 'select(.state == "open" and (.assignees | length) == 0 and .issue_dependencies_summary.blocked_by == 0 and ((.sub_issues_summary.total // 0) == 0 or (.sub_issues_summary.completed // 0) < (.sub_issues_summary.total // 0))) | "#\(.number) \(.title)"'` and `gh issue view <n> --json closedByPullRequestsReferences --jq '[.closedByPullRequestsReferences.nodes[] | select(.state == "OPEN")] | length == 0'`. Never pull an unassigned child ticket whose parent `module-spec` is unclaimed without claiming the parent `module-spec` first.
- **Pre-claim check**: read `gh issue view <n> --json state,assignees` (and if `<n>` references a parent `module-spec`, check its assignees too).
  - If `state != "OPEN"`, stop and report that `<n>` is already closed.
  - If `assignees` already contains only `$ME`, resume work (idempotent re-entry across sessions).
  - If `assignees` (or the parent `module-spec`'s `assignees`) contains another login, **hard-stop**: tell the user who currently holds the claim and do not start work unless the user explicitly confirms a handoff takeover.
- **Claim and deterministic tie-break**: as the session's **first write** before exploring or editing code, run `gh issue edit <n> --add-assignee "@me"`, then immediately read back `gh issue view <n> --json assignees --jq '[.assignees[].login]'`.
  - If the list equals `[$ME]`, the claim succeeded.
  - If `length > 1` (a teammate claimed in the same second), break the tie deterministically using the earliest `assigned` event timestamp, breaking exact timestamp ties by lexicographic `login`:
    `WINNER="$(gh api repos/{owner}/{repo}/issues/<n>/events --jq '[.[] | select(.event == "assigned") | {who: .assignee.login, at: .created_at}] | sort_by(.at, .who) | .[0].who')"`.
    If `$WINNER != $ME`, run `gh issue edit <n> --remove-assignee "@me"`, stop, and tell the user that `@$WINNER` won the concurrent claim.
- **Propagate active lease to child tickets**: when splitting an already-claimed `module-spec` (or single-module spec) into child issues via `/to-tickets`, pass `--assignee "$ME"` on `gh issue create --parent <parent-spec> --assignee "$ME" ...` (and when claiming a previously split, released `module-spec`, propagate `--add-assignee "@me"` across its open sub-issues) so sibling developers never pull slices inside an actively leased module.
- **Lease re-check**: immediately before the first `git commit` and again before `git push` or merge, verify `gh issue view <n> --json assignees` still includes `$ME`. If the lease was reassigned away, hard-stop without pushing.
- **Release and stale recovery (cascades to open child tickets)**: a `module-spec` (or sliced single-module spec) is the unit of lease. To release an unfinished module back to the agile pull pool, remove your assignee from the parent spec **and** from every still-open sub-issue beneath it (`gh issue edit <id> --remove-assignee "@me"`). For stale claims with no activity over the team's agreed window, a maintainer first checks `gh issue view <n> --json closedByPullRequestsReferences` during `/triage`: **never** release a claim whose PR is open and awaiting review; only reassign or cascade-release an assignee after confirming there is no open PR awaiting review and no active work.

## PR delivery and two-tier closing

Code changes coordinate across teammates through branches and GitHub Pull Requests so downstream issues never unblock before upstream code actually lands on the base branch.

- **Base branch**: `BASE="$(gh repo view --json defaultBranchRef --jq .defaultBranchRef.name)"` (the repository's default branch, typically `main`). Never commit directly to `$BASE`. GitHub only auto-closes `Closes #<n>` keywords when a PR merges into the repository's **default branch**; if a project explicitly overrides `$BASE` to a non-default branch, Tier 2 issues must be closed manually (`gh issue close <n>`) **only after** confirming `gh pr view <pr> --json mergedAt --jq '.mergedAt != null'`.
- **Canonical flat branch formulas and PR lookup**:
  - `module-spec` or sliced single-module spec (plus all child slice tickets and any in-flight child `contract-impl` or bug sub-issues under it): share **one Module integration branch** named `feat/mod-<spec-number>-<module>` (flat under `feat/` to avoid git ref directory collisions), backed by **one PR** targeting `$BASE`. Before creating a branch or Draft PR, look up any existing open PR referencing `#<spec-number>` (`gh issue view <spec-number> --json closedByPullRequestsReferences --jq '[.closedByPullRequestsReferences.nodes[] | select(.state == "OPEN")]'` or `gh pr list --head "<branch>" --state open --json number,headRefName`): reuse its branch if found, otherwise open a Draft PR on the first push ahead of `$BASE`:
    `gh pr create --draft --base "$BASE" --head "<branch>" --title "[<module>] <summary>" --body "Closes #<spec-number>"`.
  - `seam-skeleton`: branch `feat/seam-<number>`, PR targeting `$BASE` with `Closes #<seam-skeleton>`.
  - `composition` (mandatory closing gate of every multi-module `feature-spec`): branch `feat/comp-<number>`, PR targeting `$BASE` with `Closes #<composition>` and a separate `Closes #<feature-spec>` line (`composition` is the sole PR that closes a multi-module `feature-spec`).
  - Standalone `contract-impl` (no open Draft parent `module-spec`), bug, or unsliced standalone issue: branch `feat/icr-<number>-<module>`, `feat/issue-<number>-<slug>`, or `fix/issue-<number>-<slug>`, PR targeting `$BASE` with `Closes #<number>`.
  - Global domain documentation updates (root `GLOSSARY.md` / root `docs/adr/` outside a `seam-skeleton`): branch `docs/<slug>-domain`, merged via a lightweight docs PR targeting `$BASE`.
  - **Multi-issue closing syntax**: GitHub does **not** parse comma-separated lists like `Closes #10, #11`. Repeat the keyword for every issue (`Closes #10` on its own line, `Closes #11` on the next line).
- **Two-tier closing and rollback rule**:
  1. **Tier 1 (Intra-module child slice tickets without `contract-impl`, including `[module-acceptance]`)**: blocked only by sibling tickets of the same `module-spec` (or sliced single-module spec) held by `$ME`. Close each child slice ticket via `gh issue comment <ticket> --body "Landed on <branch> (<sha>), tracked in PR #<pr>." && gh issue close <ticket>` **immediately after its commits are pushed to the Module integration branch**. This unblocks the next intra-module ticket with zero PR-approval wait while the parent spec remains open. **Rollback**: if a module PR is closed unmerged or abandoned, `/triage` flags it and runs `gh issue reopen <ticket>` on every Tier 1 child ticket closed on that unmerged branch.
  2. **Tier 2 (Cross-module synchronization gates: `seam-skeleton`, `module-spec`, sliced or unsliced single-module specs, every `contract-impl` issue whether standalone or a sub-issue of an in-flight `module-spec`, `composition`, and standalone code/bug issues)**: **never run `gh issue close` before the PR merges into `$BASE`**. Keep a separate `Closes #<number>` line for each Tier 2 issue in the PR body (when an in-flight module implements a child `contract-impl` or cross-module bug sub-issue, append `Closes #<sub-issue>` to the module PR body), update the body with the `pr` skill, and run `gh pr ready <pr>` once verification and `code-review` pass. GitHub closes `#<number>` automatically when the PR merges into `$BASE`. (Non-code issues such as `wayfinder` decision tickets and `/triage` `wontfix` rejections still close directly via `gh issue close`.)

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

- **Map**: a single issue labelled `wayfinder:map`, holding the Notes / Decisions-so-far / Fog body. `gh issue create --label wayfinder:map`.
- **Child ticket**: an issue linked to the map as a GitHub sub-issue (see **Make an issue a sub-issue of a parent**). Where sub-issues aren't enabled, add the child to a task list in the map body and put `Part of #<map>` at the top of the child body. Labels: `wayfinder:<type>` (`research`/`prototype`/`grilling`/`task`). Once claimed, the ticket is assigned to the driving dev.
- **Blocking**: see **Blocking** under Conventions.
- **Frontier query**: list the map's open decision sub-issues (`wayfinder:research`, `wayfinder:prototype`, `wayfinder:grilling`, `wayfinder:task`) with no assignee and no open blocker, in map order; the first wins. `gh api --paginate repos/{owner}/{repo}/issues/<map>/sub_issues --jq '.[] | select(.state == "open" and ([.labels[].name] | any(IN("wayfinder:research","wayfinder:prototype","wayfinder:grilling","wayfinder:task"))) and (.assignees | length) == 0 and .issue_dependencies_summary.blocked_by == 0) | "#\(.number) \(.title)"'`. Without sub-issues, read the children from the map's task list instead, and drop any with an assignee or an open issue in its `Blocked by` line.
- **Claim**: `gh issue edit <n> --add-assignee "@me"`, followed by the tie-break check under **Claiming**, as the session's first write.
- **Resolve**: `gh issue comment <n> --body "<answer>"`, then `gh issue close <n>`, then re-fetch the latest map body (`gh issue view <map> --json body --jq .body`) and merge a context pointer (gist + link) under `## Decisions so far` before writing back (`gh issue edit <map> --body ...`).
