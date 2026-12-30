---
name: implement-spec
description: "Claim and implement a Module Spec (or single-module spec) and its ticket graph on one integration branch."
disable-model-invocation: true
---

You have been provided a **Module spec** (or single-module spec) and its associated tickets describing how to implement it.

The issue tracker should have been provided to you. If not, or if its doc lacks an operation a skill names or a script it calls, tell the user to run `/setup-matt-pocock-skills`. Its doc owns the **Claiming** and **Delivery lifecycle** operations named in bold below.

If the target carries the `feature-spec` label or lists multiple modules in `Module Partition & Ownership`, **hard-stop** and tell the user to run `/to-module-specs` first: `implement-spec` orchestrates a single module's ticket graph within one **Owned scope** so agile teammates can pull and build sibling modules concurrently without branch collisions.

The goal is the entire **Module spec** implemented on a single **integration branch**, verified at the module seam, and resolved the way the issue tracker closes work (unless one or more tickets become `parked` on an **Interface change request**).

The tickets are not a linear list of steps. They are a **task graph** with blocking relationships between them, so there is always a **frontier** of tickets ready to be worked.

Delegate all hands-on work, including debugging, to subagents, each started with a fresh context window.

Communication to and from subagents should be sparse. Communicate primarily through **context pointers**: to the **Module spec**, parent **Feature spec** contracts (`C-xx@vN`), tickets, research notes, and previous commits. Don't duplicate information already available via pointers.

Run **implementer subagents** in parallel, in the background, each in its own git worktree. Setting that up is your job: an implementer sees only its own ticket, so it cannot know what else could run beside it. If the harness cannot run subagents in parallel, tell the user and work the frontier one ticket at a time.

## Steps

1. **Read the spec, guard scope, and claim leases.** Read the **Module spec** (plus parent **Feature spec** contracts `C-xx@vN`) and tickets to understand the task graph, **Owned scope**, and **Shared scope policy**. Hard-stop if the spec has open blockers, and name them. If its PR is already Ready (**Open PR lookup**), stop and tell the user to run `/implement <spec>`, which handles review comments and failing checks. Run **Claim** on the spec, which cascades to its child tickets (in local `.scratch/` mode, perform all `.scratch/` reads and updates exclusively in the main checkout). Hard-stop if another developer holds the module. For any ticket resuming after a closed ICR blocker, read the ICR's resolution first (`wontfix` or approved) and resume it as `module-isolation` describes.

2. **Create or check out the Module integration branch.** Run **Get the branch** for the spec (never work directly on the base branch). On GitHub, open the **Draft PR** after the first ticket merges in step 5.

3. **(optional) Explore once.** On the checked-out branch, use an **exploration subagent** started with a fresh context window to conduct exploration required by the tickets. Save its markdown notes in a temporary directory outside the repo, accessible by future subagents, so implementer subagents focus on implementation rather than exploration.

4. **Dispatch implementer subagents across the whole ready frontier.**
   - **Pick the batch**: every ready implementation ticket (hold any closing `[module-acceptance]` ticket until step 7). Hold a ticket back only when the tickets or exploration notes point to a specific file that it and another ticket in the batch or in flight would both edit, because a worktree only postpones that conflict to the merge. Name the file when you hold one. Sharing a module is not a reason: every ticket here does.
   - **Give each ticket its own worktree and branch.** Use the harness's own worktree isolation for subagents if it has one (in Claude Code, `isolation: "worktree"` on the Agent tool). Otherwise run `git worktree add <path outside the repo> -b <ticket-branch> <integration-branch>` yourself before dispatching, and tell the implementer to work only under that absolute path.
   - **Dispatch the whole batch at once**, in a single message: one fresh **implementer subagent** (fresh context window) per ticket. Don't wait for one to finish before starting the next.

   Each implementer subagent:
   - before writing anything, confirms its new worktree is based on the integration branch, and resets onto it if not;
   - installs dependencies the way the project does, because a new worktree holds only what git tracks;
   - calls the Skill tool twice, for "module-isolation" and "tdd", building the ticket strictly inside **Owned scope**;
   - if a `Consumed` or `Provided` **Interface contract** must change, files an `interface-change` issue via `module-isolation` without touching external modules and returns `PARKED_ON_ICR: <icr-ref>`;
   - otherwise merges the integration branch tip into its own branch (not the base ref, which **Get the branch** already merged), and reports done.

5. **Merge and close by tier.** Once an **implementer subagent** completes, merge its work to the **Module integration branch** with a **merger subagent** (fresh context window). Merge one ticket at a time, because they all land on the same branch, while the other implementers keep running. On a clean merge, push the branch (on GitHub, making sure the **Draft PR** is open), then:
   - If the merged child is labelled `contract-impl` or `bug`, it is Tier 2: comment the landing commit, add its own `Closes #<n>` line to the module PR body (locally, its `Landed on:` line), and leave it **open**. It has now **landed**, so schedule any ticket in this module that was waiting for it.
   - Otherwise close the slice ticket (Tier 1) so native `blocked-by` edges unblock dependent tickets live.

   If an implementer returned `PARKED_ON_ICR`, mark that ticket `parked`: keep your lease on it, confirm the ICR is recorded as its blocker, and leave dependents unscheduled.

6. **Advance the frontier and refresh sub-issues.** After each merge, dispatch every ticket it unlocked or released from a hold, as in step 4, without waiting for the rest of the batch. Continue until no ready implementation tickets remain and no implementer is running. Before moving to step 7, re-query the spec's sub-issues so any `contract-impl` or `bug` attached mid-run is picked up onto the frontier rather than missed. A `parked` ticket returns to the frontier once it has no open blockers, normally as soon as its ICR is decided: run **Get the branch** again first, then dispatch it with a pointer to the ICR's resolution.

7. **Module-level verification and code review.**
   - **If one or more tickets are `parked`**: keep them and the spec open with your lease intact and the PR in Draft, and report every `parked` ticket alongside its open blocker (the ICR, or the issue `/triage` made it wait for). Leave the review until they land, because it runs once per PR. Stop here.
   - **If zero tickets are `parked`**: from this top-level orchestrator, call the Skill tool with "test-module" (`module` mode) on the integration branch (resolving any `[module-acceptance]` ticket). If `test-module` surfaces module-internal defects, fix them in a fresh **implementer subagent** inside **Owned scope** until green, commit the passing acceptance tests (`test(<module>): module acceptance`), then call the Skill tool with "change-review" on the integration branch, giving the tracker doc's **base ref** as the fixed point, and fix any review findings in a single fresh **implementer subagent** inside **Owned scope**.

8. **Clean up (when zero tickets are `parked`).** Do this before closing out, because a local merge can move off the integration branch or squash it, and git would then see the ticket branches as unmerged. With the integration branch checked out, for each **implementer subagent** worktree:
   - Note its branch from `git worktree list`, then run `git worktree remove <path>`. If git refuses because it has uncommitted changes, leave the worktree and its branch, and report the path to the user instead of forcing: that work exists nowhere else.
   - Delete its ticket branch with `git branch -d <ticket-branch>`. If the branch has an upstream, run `git branch --unset-upstream <ticket-branch>` first, because `-d` would compare it with that instead of the integration branch. If git still refuses, leave the branch and report it, never `-D`: it holds commits that did not land.

   Never delete the integration branch here.

9. **Close out (when zero tickets are `parked`).** Run the **Lease re-check** and push the final branch. On GitHub, call the Skill tool with "pr" to rewrite the PR body (one `Closes #<n>` line for the spec and for every landed Tier 2 child), comment the `/test-module` and `change-review` reports on the PR, run the **Ready gate**, mark the PR ready, and close any `[module-acceptance]` ticket. If the gate finds a newly attached child, go back to step 6. In local `.scratch/` mode, run the **Ready gate**, then **Merge and close**. For custom trackers, follow `docs/agents/issue-tracker.md`.
