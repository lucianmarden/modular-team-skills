# Issue tracker: Local Markdown

Issues and specs for this repo live as markdown files in `.scratch/`. This tracker is for one developer; a team needs the GitHub tracker, because these files cannot coordinate who works on what.

## Conventions

Each feature has a directory, `.scratch/<feature-slug>/`, with one file per issue:

| File | Issue |
| --- | --- |
| `spec.md` | the Feature Spec, or a single-module spec |
| `issues/<NN>-<slug>.md` | a ticket of a single-module spec, or an issue without a spec |
| `issues/00-seam-skeleton.md` | the seam skeleton (a later one: `seam-skeleton-<NN>-<slug>.md`) |
| `issues/icr-<NN>-<slug>.md`, `issues/contract-impl-<NN>-<slug>.md`, `issues/bug-<NN>-<slug>.md` | an issue that sits beside the modules, not under a Module Spec |
| `issues/99-composition.md` | the closing composition slice |
| `modules/<module>/spec.md` | a Module Spec |
| `modules/<module>/issues/<NN>-<slug>.md` | a ticket of that Module Spec (`contract-impl-<NN>-<slug>.md` or `bug-<NN>-<slug>.md` for those kinds) |

Number from `01`. These lines sit near the top of each file:

- `Kind:` `feature-spec`, `spec` (single-module), `module-spec`, `seam-skeleton`, `composition`, `interface-change`, `contract-impl`, `bug` or `ticket`.
- `Status:` a triage role by its canonical name, `open` when none applies, or `closed`. An issue is **open** unless this says `closed` or `wontfix`.
- `Parent:` a path, and `Target module:` a module name.
- `Blocked by:` paths relative to `.scratch/<feature-slug>/`, or `none`. A listed file blocks while it is open.

Comments go at the bottom, under `## Comments`. "Publish to the issue tracker" means create a file, and "fetch the ticket" means read it. Where a skill shows a `gh` command or a label, do the same with these files and lines.

**Worktree rule:** read and write `.scratch/` only in the **main checkout**, by absolute path, so copies in other worktrees never diverge. Its files are never an edit outside **Owned scope**: allow `.scratch/**` in every scope check.

## Claiming

- **Claim**: check that the issue is open and that neither it nor its spec has an open blocker; otherwise stop and name the reason. Planning (`/grill-with-docs`, `/to-tickets`) may go ahead while blocked. Then, unless the user said to continue or an orchestrator dispatched you, look with `git worktree list` for its branch in another worktree. If it is there, ask the user once whether another session is still on it, and stop if so.
- **Holder check**, **Lease re-check**, **Handoff**, **Release** and **Stale recovery** always succeed: nothing is recorded, and there is no holder to assign or mention.
- Where a skill asks whether a spec is claimed: it is once its branch exists.
- **Pull pool**: files with `Status: ready-for-agent`, no open blocker and no `Landed on:` line. List a spec, not its children.

## Delivery lifecycle

An issue that another module may wait for closes only when its code is on the **base branch**: the branch the repo was on when the work started, typically `main`. The **base ref** is that local branch.

| Tier | Issue | Set `Status: closed` when |
| --- | --- | --- |
| 1 | Slice ticket, `[module-acceptance]` | its commits are on the module branch |
| 2 | Every other issue that delivers code | its branch is merged into the base branch |
| none | Issue that delivers no code (decision ticket, decided ICR, an issue that a spec replaced) | it is resolved |

A `contract-impl` or `bug` under a spec is Tier 2 and shares the spec's branch. It has **landed** when its commits are on that branch and its file has a `Landed on: <branch> (<sha>)` line.

There are no PRs, so skip **Open PR lookup**, **Draft PR**, **CI check**, **PR follow-up** and **Rollback**. Where a skill asks for the state of a spec's PR: it is Ready once the spec has a `Landed on:` line, and merged once the spec is closed.

- **Get the branch**: `feat/mod-<feature-slug>-<module>` for a spec and all its children; otherwise `feat/seam-<feature-slug>`, `feat/comp-<feature-slug>`, `feat/icr-<feature-slug>-<NN>-<module>` or `fix/<slug>`. Create it from the base branch. If it exists, check it out and run `git merge <base-branch>` before writing anything, because it may lack code its issue was blocked on. Never rebase it: `Landed on:` lines name its commits. If a file conflicts that neither **Owned scope** nor the **Shared scope policy** lets you edit, run `git merge --abort`, stop, and name it. If uncommitted changes are in the way, stop and say so; never discard them. A repo with no modules may stay on its active branch.
- **Parts**: one spec is one branch and one merge. If a module's work is clearly too large to review as one merge, publish several specs for it and deliver them in sequence. Parts are for size, modules for design.
  - Each part has the same module, **Owned scope** and parent. Its title shows the order, as in `[module-spec][billing] 1/2: <summary>`, and each later part is blocked by the previous one, never the other way round, even through another issue.
  - Split by vertical behaviour, not by layer. Each part leaves the base branch working, and lists only the user stories and `Provided` contract versions that it delivers.
  - **Names**: the first part keeps the plain names. A later part takes the next free `<n>`, from 2. A Module Spec then uses `<module>-part-<n>` in every path and branch (`modules/billing-part-2/spec.md`), while `Target module:` stays `<module>`. A single-module spec gets its own directory, `.scratch/<feature-slug>-part-<n>/`, with that name as the slug in its branch, and names the previous part by path (`../<feature-slug>/spec.md`).
- **Same-PR rule**: never write a `Blocked by:` line that points at a Tier 2 issue on the same branch.
- **Contract record**: the one place that lists a contract's supported versions. It is the Feature Spec, unless the issue has a `Contract record: <path>` line (post-ship work, written by `/triage`). Then it is that ICR's `## Supported contract versions` section, even after the ICR closes. If the Feature Spec is reopened, first merge that section into it, delete the section, and point every `Contract record:` line at the Feature Spec. Every listed version is supported, even beside a newer one.
- **Ready gate**: before merging a branch, confirm that
  - the issue has no open blocker, and every open child except `[module-acceptance]` has landed;
  - every contract version the code was built against is still listed in its **Contract record**;
  - for a `composition`: every module in the partition table has a `spec.md`, all of its parts are closed, no other child of the Feature Spec is open, and it wires the latest listed version of every contract.
- **Merge and close**: ask the user before merging into the base branch. On yes, merge, then close the issue and its landed children; a `composition` also closes the Feature Spec. On no, set its `Landed on:` line and leave it open, so nothing starts early. A `[module-acceptance]` ticket finishes its spec: close the ticket, then run the **Ready gate** and this step on the spec.
- **Catch up**: at the start of a run, close any Tier 2 issue whose `Landed on:` commit has since reached the base branch (`git merge-base --is-ancestor <sha> <base-branch>`), as **Merge and close** does.

## Wayfinding operations

Used by `/wayfinder`.

- **Map**: `.scratch/<effort>/map.md` (the Notes / Decisions-so-far / Fog body).
- **Child ticket**: `.scratch/<effort>/decisions/<NN>-<slug>.md`, with the question in the body, a `Type:` line (`research`, `prototype`, `grilling` or `task`) and a `Status:` line (`open` or `resolved`).
- **Blocking**: a `Blocked by: <NN>, <NN>` line. A ticket is unblocked when every ticket it lists is `resolved`.
- **Frontier**: the `open`, unblocked files in `decisions/`; the lowest number wins.
- **Claim**: nothing to record. To run several sessions at once, the user names a different ticket in each.
- **Resolve**: append the answer under `## Answer`, set `Status: resolved`, re-read `map.md`, and add a context pointer (gist + link) under its `## Decisions so far`.
