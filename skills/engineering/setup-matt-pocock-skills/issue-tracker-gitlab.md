# Issue tracker: GitLab

Issues and specs for this repo live as GitLab issues. Use the [`glab`](https://gitlab.com/gitlab-org/cli) CLI for all operations.

## Conventions

- **Create an issue**: `glab issue create --title "..." --description "..."`. Use a heredoc for multi-line descriptions. Pass `--description -` to open an editor.
- **Read an issue**: `glab issue view <number> --comments`. Use `-F json` (or `glab api projects/:id/issues/<number>`) for machine-readable output.
- **Make an issue a sub-issue of a parent & decoupled trees**: GitLab issues express parent-child direction strictly by placing `Part of #<parent-iid>` as **line 1** of the child description (exact regex `^Part of #<parent-iid>$`; you may also link `--linked-issues <parent-iid> --link-type relates_to` for UI navigation, but never use bidirectional `relates_to` links or substring matches to infer parent vs child). Keep `wayfinder:map -> wayfinder:<type>` decision tickets as a separate 2-level exploration tree, and cap the delivery tree at three fixed semantic levels (`L1 feature-spec` root citing `Derived from #<map>` when applicable -> `L2 seam-skeleton / module-spec / composition / interface-change / standalone contract-impl` -> `L3 intra-module slice tickets / [module-acceptance] / in-flight contract-impl`, with a sliced single-module spec acting as its own root above its child slices). Walk line-1 `^Part of #<parent-iid>$` upward to resolve the enclosing `module-spec` and `feature-spec`; never nest recursive sub-modules below a `module-spec`.
- **List issues**: `glab issue list -O json` with appropriate `--label` filters.
- **Comment on an issue**: `glab issue note <number> --message "..."`. GitLab calls comments "notes".
- **Apply / remove labels**: `glab issue update <number> --label "..."` / `--unlabel "..."`. Multiple labels can be comma-separated or by repeating the flag.
- **Close**: `glab issue close <number>`. `glab issue close` does not accept a closing comment, so post the explanation first with `glab issue note <number> --message "..."`, then close.
- **Merge requests**: GitLab calls PRs "merge requests". Use `glab mr create`, `glab mr view`, `glab mr note create`, etc.: `gh pr ...` with `mr` in place of `pr`, and `note create --message` in place of `comment --body`.

Infer the repo from `git remote -v`; `glab` does this automatically when run inside a clone.

## Structural and category labels

Ensure these labels exist (`glab label create -n <name>` if missing):

- `feature-spec`: multi-module parent Feature Spec holding the module partition and authoritative versioned interface contracts (`C-01@v1`). Never carries `ready-for-agent`.
- `module-spec`: self-contained per-module spec linked to a Feature Spec.
- `seam-skeleton`: prerequisite signature-only stub issue landed on the base branch before parallel module specs unblock.
- `composition`: closing slice that wires concrete modules at the composition root once all participating `module-spec` issues close.
- `interface-change`: cross-module Interface Change Request (ICR) category label. Never carries `ready-for-agent`.
- `contract-impl`: cross-module contract-implementation issue spawned when `/triage` approves an `interface-change`. Always follows Tier 2 closing (never closed before merging into the base branch).

## Claiming

Agile pull coordination uses the issue's `assignees` field as an execution lease. Notice `glab issue update --assignee <user>` **without** a `+` prefix *replaces* existing assignees, `--unassign` clears *everyone*, and GitLab Free permits only a single assignee per issue (multiple assignees require GitLab Premium/Ultimate). Follow the exact additive/read-before-write sequence below:

- **Current user**: `ME="$(glab api user | jq -r .username)"` (or parse from `glab auth status`).
- **List unclaimed pull-ready items**: query `glab api "projects/:id/issues?state=opened&labels=ready-for-agent&assignee_id=None"`, then determine child issues strictly by checking whether another issue's description line 1 matches `^Part of #<iid>$`. Drop any candidate that has an open `blocked_by` link, an open linked MR (`glab mr list --state opened --search "#<iid>"`), an unclaimed parent `module-spec` (claim the parent `module-spec` unit instead), or **all** of its child issues already closed (awaiting MR review or `/triage` rollback). An unassigned, unblocked `module-spec` (or sliced single-module spec) with zero open MRs that has either zero child issues or still-open child issues is pullable as a module unit.
- **Pre-claim check**: immediately before claiming, read `glab api projects/:id/issues/<number>` (and any parent `module-spec` referenced in `Part of #<parent>`).
  - If `state != "opened"`, stop and report that `<number>` is already closed.
  - If `assignees` already contains only `$ME`, resume work.
  - If `assignees` (or the parent `module-spec`'s `assignees`) contains another user, **hard-stop**: report the current assignee and do not proceed unless the user explicitly confirms a handoff takeover.
- **Claim**: only after the immediate pre-claim read confirms `assignees` is empty, execute `glab issue update <number> --assignee "+$ME"` as the session's **first write**, then read `glab api projects/:id/issues/<number>` back to verify `$ME` holds the lease (on Premium/Ultimate, if multiple assignees appear simultaneously, keep the earliest assignment note/event or lexicographically smallest username and remove yours with `--assignee "-$ME"`).
- **Propagate active lease to child tickets**: when splitting an already-claimed `module-spec` (or single-module spec) via `/to-tickets`, pass `--assignee "$ME"` on `glab issue create` (and when claiming a released split `module-spec`, propagate `--assignee "+$ME"` onto its open child issues) so teammates do not pull slices inside an actively leased module.
- **Lease re-check**: immediately before the first `git commit` and again before `git push` or merge, re-read `glab api projects/:id/issues/<number>` and verify `assignees` still holds `$ME`. Hard-stop without pushing if reassigned away.
- **Release and stale recovery (cascades to open child tickets)**: release your lease on the parent `module-spec` (or sliced single-module spec) **and** on every still-open child issue beneath it with `glab issue update <id> --assignee "-$ME"`; never pass `--unassign`. During `/triage`, never release a claim while an open MR references `#<number>` and awaits review; reassign or cascade-release stale claims only after confirming no open review MR and no active work.

## MR delivery and two-tier closing

Code changes coordinate across teammates through branches and GitLab Merge Requests so downstream issues never unblock before upstream code lands on the base branch.

- **Base branch**: resolve the project's default branch via `BASE="$(glab api projects/:id | jq -r .default_branch)"` (typically `main`). Never commit directly to `$BASE`. GitLab only auto-closes `Closes #<iid>` when an MR merges into the project's **default branch**; if `$BASE` is explicitly overridden to a non-default branch, close Tier 2 issues manually (`glab issue close <iid>`) only after verifying `merged_at != null` on the MR.
- **Canonical flat branch formulas and MR lookup**:
  - `module-spec` or sliced single-module spec (plus all child slice tickets and any in-flight child `contract-impl` or bug sub-issues under it): share **one Module integration branch** `feat/mod-<spec-iid>-<module>`, backed by **one MR** targeting `$BASE`. Look up any existing open MR referencing `#<spec-iid>` (`glab mr list --state opened --search "#<spec-iid>"` or `--source-branch "<branch>"`) and reuse its branch if found; otherwise open a Draft MR on the first push ahead of `$BASE` (do not hand-prepend `Draft:` to `--title`, as `--draft` adds it automatically):
    `glab mr create --draft --target-branch "$BASE" --source-branch "<branch>" --title "[<module>] <summary>" --description "Closes #<spec-iid>"`.
  - `seam-skeleton` (`feat/seam-<iid>`), mandatory `composition` (`feat/comp-<iid>`), standalone `contract-impl` (`feat/icr-<iid>-<module>`), standalone issues (`feat/issue-<iid>-<slug>` or `fix/issue-<iid>-<slug>`), and global domain doc updates (`docs/<slug>-domain`) each open an MR targeting `$BASE` with one `Closes #<iid>` line per Tier 2 issue closed (`composition` is the sole MR that adds a separate `Closes #<feature-spec-iid>` line for a multi-module `feature-spec`).
- **Two-tier closing and rollback rule**:
  1. **Tier 1 (Intra-module child slice tickets without `contract-impl`, including `[module-acceptance]`)**: close immediately via `glab issue note <ticket> --message "Landed on <branch> (<sha>), tracked in !<mr>." && glab issue close <ticket>` once pushed to the **Module integration branch**, unblocking the next intra-module ticket with zero MR-review wait. If the module MR is closed unmerged, `/triage` flags it and reopens those Tier 1 child tickets (`glab issue reopen <ticket>`).
  2. **Tier 2 (Cross-module gates: `seam-skeleton`, `module-spec`, sliced or unsliced single-module specs, every `contract-impl` issue whether standalone or a sub-issue of an in-flight `module-spec`, `composition`, and standalone code/bug issues)**: **never close manually via `glab issue close` before merge**. Keep a separate `Closes #<iid>` line for each Tier 2 issue in the MR description, update the description with the `pr` skill, and mark ready via `glab mr update <mr> --ready`. GitLab closes `#<iid>` automatically when the MR merges into `$BASE`. (Non-code issues such as `wayfinder` decision tickets and `/triage` `wontfix` rejections still close directly via `glab issue close`.)

## Merge requests as a triage surface

**MRs as a request surface: no.** _(Set to `yes` if this repo treats external merge requests as feature requests; `/triage` reads this flag.)_

When set to `yes`, MRs run through the same labels and states as issues, using the `glab mr` equivalents:

- **Read an MR**: `glab mr view <number> --comments` and `glab mr diff <number>` for the diff.
- **List external MRs for triage**: `glab mr list -O json`, then keep only MRs whose author is not a project member/owner (a contributor's MR, not a maintainer's in-flight work).
- **Comment / label / close**: `glab mr note create`, `glab mr update --label`/`--unlabel`, `glab mr close`.

Unlike GitHub, GitLab numbers issues and MRs separately, so `#42` is unambiguous once you know which surface the maintainer means.

## When a skill says "publish to the issue tracker"

Create a GitLab issue.

## When a skill says "fetch the relevant ticket"

Run `glab issue view <number> --comments`.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a single issue with **child** issues as tickets.

- **Map**: a single issue labelled `wayfinder:map`, holding the Notes / Decisions-so-far / Fog body. `glab issue create --label wayfinder:map`. (On GitLab tiers with native epics, an epic may hold the map instead; a labelled issue works everywhere.)
- **Child ticket**: an issue carrying `Part of #<map>` at the top of its description, linked to the map (`glab issue create --linked-issues <map> --link-type relates_to`), and labels `wayfinder:<type>` (`research`/`prototype`/`grilling`/`task`). Once claimed, the ticket is assigned to the driving dev.
- **Blocking**: GitLab's **native blocking link**, the canonical, UI-visible representation. Add it with the `/blocked_by #<n>` quick action, posted as a note (`glab issue note <child> --message "/blocked_by #<blocker>"`). Native blocking links are a Premium/Ultimate feature; on the free tier (or where unavailable) fall back to a `Blocked by: #<n>, #<n>` line at the top of the description. A ticket is unblocked when every blocker is closed.
- **Frontier query**: list the map's children with `glab api projects/:id/issues/<map>/links`, keeping open issues that carry a `wayfinder:<type>` label; drop any with an open blocker: a native `blocked_by` link to an open issue (`glab api projects/:id/issues/<child-iid>/links`), or an open issue in the `Blocked by` line, or an assignee; first in map order wins.
- **Claim**: follow **Claim** above (`glab issue update <n> --assignee "+$ME"` after verifying `assignees` is empty), as the session's first write.
- **Resolve**: `glab issue note <n> --message "<answer>"`, then `glab issue close <n>`, then re-fetch the latest map description (`glab api projects/:id/issues/<map> | jq -r .description`) and merge a context pointer (gist + link) under `## Decisions so far` before updating the map description.
