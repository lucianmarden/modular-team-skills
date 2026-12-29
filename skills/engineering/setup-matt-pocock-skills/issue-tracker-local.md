# Issue tracker: Local Markdown

Issues and specs for this repo live as markdown files in `.scratch/`.

> **Scope note:** Uncommitted `.scratch/` files on one developer's machine or branch are invisible to teammates on other machines. Multi-developer agile teams working concurrently across machines must use the GitHub tracker instead. Use Local Markdown for solo development, offline prototyping, or single-checkout agent workflows.

## Conventions

- One feature per directory: `.scratch/<feature-slug>/`
- Single-module or top-level Feature Spec: `.scratch/<feature-slug>/spec.md`
- Multi-module layout (emitted by `/to-module-specs`):
  - Prerequisite seam skeleton (if needed): `.scratch/<feature-slug>/issues/00-seam-skeleton.md` (a later one: `seam-skeleton-<NN>-<slug>.md`)
  - Level 2 Interface Change Requests and standalone contract implementations under the Feature Spec: `.scratch/<feature-slug>/issues/icr-<NN>-<slug>.md` and `.scratch/<feature-slug>/issues/contract-impl-<NN>-<slug>.md` (carrying `Target module: <module-name>`)
  - Per-module self-contained Module Spec (Level 2): `.scratch/<feature-slug>/modules/<module-name>/spec.md`
  - Per-module implementation issues, in-flight child `contract-impl-<NN>-<slug>.md` issues, and final `[module-acceptance]` issue (Level 3): `.scratch/<feature-slug>/modules/<module-name>/issues/<NN>-<slug>.md`, numbered from `01`, one file per issue
  - Mandatory closing composition slice (Level 2): `.scratch/<feature-slug>/issues/99-composition.md`
- Single-module implementation issues (when `/to-module-specs` was not used): `.scratch/<feature-slug>/issues/<NN>-<slug>.md`, numbered from `01`, never a single combined tickets file
- Structural role is recorded as a `Kind:` line (`feature-spec`, `spec` for a single-module spec, `module-spec`, `seam-skeleton`, `composition`, `interface-change`, `contract-impl`, `bug`, or `ticket`) near the top of each file
- Parent and module are recorded as `Parent: <path>` and `Target module: <module-name>` lines
- Blocking is recorded as a `Blocked by:` line listing paths relative to `.scratch/<feature-slug>/` (or `none`). An issue is unblocked when every listed file has `Status: closed`
- Triage state is recorded as a `Status:` line near the top of each issue file (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`, or `closed`), always in these canonical names
- Claim lease is recorded on a separate `Claimed by: <user-or-none>` line near the top of each issue file (never overload `Status:` with claim state)
- Comments and conversation history append to the bottom of the file under a `## Comments` heading
- **Worktree rule:** When running parallel git worktrees (such as in `/implement-spec`), read and update `.scratch/` state exclusively in the **main checkout** (pass absolute paths to `.scratch/` in the main checkout) so worktree copies never diverge on claim or status lines

## Claiming

The `Claimed by:` line is an execution lease. The unit of lease is a spec: a `module-spec` or single-module spec and all its child files have one holder. The exception is a `feature-spec`, whose unit is that one file: no operation on it changes the `Claimed by:` line of its children, and a claim on it and a claim on one of its children never block each other.

- **Pull pool**: scan `.scratch/<feature-slug>/` in the main checkout for files with `Status: ready-for-agent`, `Claimed by: none` (or absent) and no open blocker. For a `module-spec` or single-module spec, list the spec, not its children.
- **Claim**: read the file (and its parent spec) in the main checkout first. Hard-stop if `Claimed by:` names someone else, if another open file with the same `Target module:` is claimed by someone else, or if the issue you are about to build, or its spec, has an open blocker (planning with `/grill-with-docs` or `/to-tickets` may go ahead). Otherwise write `Claimed by: <your-git-user>` on the spec and every open child file (for a `feature-spec`, on that file only) as the session's first write, then read it back.
- **Already claimed by you, but not by this session**: the line cannot tell two sessions of one git user apart. Check `git worktree list` for the branch in another worktree, then ask the user once whether another session is still on it. If so, stop. Don't ask if the user said to resume or continue, or an orchestrator dispatched you under its claim.
- **Holder check / Lease re-check**: re-read `Claimed by:` in the main checkout before committing.
- **Handoff / Release**: overwrite `Claimed by:` with the new user, or with `none`, on the spec and every child file (for a `feature-spec`, on that file only). A handoff needs the user's explicit confirmation.

## Delivery lifecycle

There are no PRs, but the two tiers still hold: an issue that another module waits for closes only when its code is on the **base branch** (the branch the repo was on when the work started, typically `main`). The **base ref** is that local branch.

| Issue | Tier | `Status: closed` when |
| --- | --- | --- |
| Slice ticket, `[module-acceptance]` | 1 | its commits are on the module branch |
| `contract-impl` or `bug` under a spec | 2 | the module branch is merged into the base branch |
| Spec, `seam-skeleton`, `composition`, any other code issue | 2 | its branch is merged into the base branch |
| Issue that delivers no code (decision ticket, resolved ICR, `wontfix`, an issue that a spec replaced) | none | it is resolved |

- **Get the branch**: `feat/mod-<feature-slug>-<module>` for a spec and all its children; `feat/seam-<feature-slug>`, `feat/comp-<feature-slug>`, `feat/icr-<NN>-<module>` or `fix/<slug>` otherwise. Reuse it if it exists, else create it from the base branch. A reused branch may predate code its issue was blocked on, so before writing anything on it, and only once your **Claim** has succeeded, check it out and run `git merge <base-branch>`. Never rebase or force-push it: others may have it. Resolve conflicts only in files you may edit (**Owned scope**, or as the **Shared scope policy** allows). If any other file conflicts, run `git merge --abort`, stop, and tell the user which files. If uncommitted changes block the checkout or the merge, stop and tell the user; never discard them. A repo with no modules may stay on its active branch.
- **Parts**: one spec is one branch and one merge. If a module's work is clearly too large to review as one merge, publish several specs for that module and deliver them in sequence. Splitting into parts is for size; splitting into modules is for design. The default is one part.
  - A part is an ordinary spec: same module, **Owned scope**, `Kind:` and `Parent:`. Its title shows the order, as in `[module-spec][billing] 1/2: <summary>`, and every part after the first has the previous one in `Blocked by:`.
  - Split by vertical behaviour, not by layer. Each part leaves the base branch working and can be reviewed alone. It lists only the user stories and `Provided` contract versions that it delivers.
  - An earlier part never waits for a later one, directly or through another issue.
  - **Names**: the first part keeps the plain names. A later part takes the next free `<n>`, from 2. A **Module spec** then uses `<module>-part-<n>` as the module name in every path and branch (`modules/billing-part-2/spec.md`), while `Target module:` stays `<module>`. A single-module spec gets its own feature directory, `.scratch/<feature-slug>-part-<n>/`, with that directory name as its slug in the branch. It names the previous part by path, such as `../<feature-slug>/spec.md`.
- **Landed**: a Tier 2 child has landed when its commits are on the module branch and its file has a `Landed on: <branch> (<sha>)` line.
- **Same-PR rule**: never write a `Blocked by:` line that points at a Tier 2 issue landing on the same branch.
- **Contract record**: the one place that lists a contract's supported versions. It is the Feature Spec, unless the issue has a `Contract record: <path>` line (post-ship work, written by `/triage`). Then it is that file: in an ICR, its `## Supported contract versions` section, which is still read and edited after the issue closes. If the Feature Spec is reopened, first merge that section into it, delete the section, and point every `Contract record:` line at the Feature Spec, so there is never a second list. A listed version is supported, even when a newer one is listed beside it.
- **Ready gate**: before merging, confirm that you hold the claim, the issue has no open blocker, every open child except `[module-acceptance]` has landed, and every contract version the code was built against is still listed in its **Contract record**. For a `composition`, also confirm that every module in the partition table has a `spec.md`, that all of its parts are closed, that the `composition` is the only open file under the feature, and that it wires the latest listed version of every contract.
- **Merge and close**: ask the user before merging into the base branch. On yes, merge, then set `Status: closed` on the issue and its landed Tier 2 children. Merging the `composition` also closes the top-level `.scratch/<feature-slug>/spec.md`. On no, add `Landed on: <branch> (<sha>)` and leave it open, so nothing downstream unblocks early.
- **Catch up**: at the start of a run, close any issue whose `Landed on:` commit the user has since merged (`git merge-base --is-ancestor <sha> <base-branch>`).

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
