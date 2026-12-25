# Issue tracker: Local Markdown

Issues and specs for this repo live as markdown files in `.scratch/`.

> **Scope note:** Uncommitted `.scratch/` files on one developer's machine or branch are invisible to teammates on other machines. Multi-developer agile teams working concurrently across machines must configure a shared remote tracker (such as GitHub or GitLab). Use Local Markdown for solo development, offline prototyping, or single-checkout agent workflows.

## Conventions

- One feature per directory: `.scratch/<feature-slug>/`
- Single-module or top-level Feature Spec: `.scratch/<feature-slug>/spec.md`
- Multi-module layout (emitted by `/to-module-specs`):
  - Prerequisite seam skeleton (if needed): `.scratch/<feature-slug>/issues/00-seam-skeleton.md`
  - Level 2 Interface Change Requests and standalone contract implementations under the Feature Spec: `.scratch/<feature-slug>/issues/icr-<NN>-<slug>.md` and `.scratch/<feature-slug>/issues/contract-impl-<NN>-<slug>.md` (carrying `Target module: <module-name>`)
  - Per-module self-contained Module Spec (Level 2): `.scratch/<feature-slug>/modules/<module-name>/spec.md`
  - Per-module implementation issues, in-flight child `contract-impl-<NN>-<slug>.md` issues, and final `[module-acceptance]` issue (Level 3): `.scratch/<feature-slug>/modules/<module-name>/issues/<NN>-<slug>.md`, numbered from `01`, one file per issue
  - Mandatory closing composition slice (Level 2): `.scratch/<feature-slug>/issues/99-composition.md`
- Single-module implementation issues (when `/to-module-specs` was not used): `.scratch/<feature-slug>/issues/<NN>-<slug>.md`, numbered from `01`, never a single combined tickets file
- Structural role is recorded as a `Kind:` line (`feature-spec`, `module-spec`, `seam-skeleton`, `composition`, `interface-change`, `contract-impl`, or `ticket`) near the top of each file
- Triage state is recorded as a `Status:` line near the top of each issue file (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`, or `closed`)
- Claim lease is recorded on a separate `Claimed by: <user-or-none>` line near the top of each issue file (never overload `Status:` with claim state)
- Comments and conversation history append to the bottom of the file under a `## Comments` heading
- **Worktree rule:** When running parallel git worktrees (such as in `/implement-spec`), read and update `.scratch/` state exclusively in the **main checkout** (pass absolute paths to `.scratch/` in the main checkout) so worktree copies never diverge on claim or status lines

## Claiming

- **List unclaimed pull-ready items**: scan `.scratch/<feature-slug>/` in the main checkout for files with `Status: ready-for-agent`, `Claimed by: none` (or absent `Claimed by:`), all listed `Blocked by:` files in `Status: closed`, and either zero child files under `modules/<module>/issues/` or remaining open child files on a released `modules/<module>/spec.md` (claimed as a module unit, cascading `Claimed by:` onto its open child files).
- **Pre-claim check & Claim**: read `Claimed by:` in the main checkout before editing code. If set to another user, hard-stop and report the current holder; if set to you, resume; if `none`/absent, write `Claimed by: <your-git-user>` (and cascade to open child files if claiming a split module spec) and save as the session's first write.
- **Lease re-check & Release**: re-check `Claimed by:` in the main checkout before committing; to release an unfinished module back to the pool, set `Claimed by: none` on `modules/<module>/spec.md` and on every open child file under `modules/<module>/issues/`.

## When a skill says "publish to the issue tracker"

Create a new file under `.scratch/<feature-slug>/` following the layout above (creating directories if needed).

## When a skill says "fetch the relevant ticket"

Read the file at the referenced path. The user will normally pass the path or the issue number directly.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a file with one **child** file per ticket.

- **Map**: `.scratch/<effort>/map.md` (the Notes / Decisions-so-far / Fog body).
- **Child ticket**: `.scratch/<effort>/decisions/NN-<slug>.md`, numbered from `01`, with the question in the body (kept under `decisions/` so decision tickets never collide with delivery issues under `.scratch/<slug>/issues/`). A `Type:` line records the ticket type (`research`/`prototype`/`grilling`/`task`); `Status:` records `open` or `resolved`; `Claimed by:` records `<user>` or `none`.
- **Blocking**: a `Blocked by: NN, NN` line near the top. A ticket is unblocked when every file it lists has `Status: resolved`.
- **Frontier**: scan `.scratch/<effort>/decisions/` for files with `Status: open`, `Claimed by: none` (or absent), and no open blocker; first by number wins.
- **Claim**: set `Claimed by: <your-git-user>` and save before any work.
- **Resolve**: append the answer under an `## Answer` heading, set `Status: resolved`, re-read `map.md`, and add a context pointer (gist + link) under `## Decisions so far` in `map.md`.
