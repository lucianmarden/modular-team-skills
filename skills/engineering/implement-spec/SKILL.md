---
name: implement-spec
description: "Claim and implement a Module Spec (or single-module spec) and its ticket graph on one integration branch."
disable-model-invocation: true
---

You have been provided a **Module spec** (or single-module spec) and its associated tickets describing how to implement it.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`. Its doc owns the **Claiming** and **Delivery lifecycle** operations named in bold below.

If the target carries the `feature-spec` label or lists multiple modules in `Module Partition & Ownership`, **hard-stop** and tell the user to run `/to-module-specs` first: `implement-spec` orchestrates a single module's ticket graph within one **Owned scope** so agile teammates can pull and build sibling modules concurrently without branch collisions.

The goal is the entire **Module spec** implemented on a single **integration branch**, verified at the module seam, and resolved the way the issue tracker closes work (unless one or more tickets become `parked` on an **Interface change request**).

The tickets are not a linear list of steps. They are a **task graph** with blocking relationships between them, so there is always a **frontier** of tickets ready to be worked.

Delegate all hands-on work, including debugging, to subagents, each started with a fresh context window.

Communication to and from subagents should be sparse. Communicate primarily through **context pointers**: to the **Module spec**, parent **Feature spec** contracts (`C-xx@vN`), tickets, research notes, and previous commits. Don't duplicate information already available via pointers.

**Implementer subagents** should be run in the background where possible for maximum concurrency.

## Steps

1. **Read the spec, guard scope, and claim leases.** Read the **Module spec** (plus parent **Feature spec** contracts `C-xx@vN`) and tickets to understand the task graph, **Owned scope**, and **Shared scope policy**. Hard-stop if the spec has open blockers, and name them. Run **Claim** on the spec, which cascades to its child tickets (in local `.scratch/` mode, perform all `.scratch/` reads and updates exclusively in the main checkout). Hard-stop if another developer holds the module. For any ticket resuming after a closed ICR blocker, read the ICR's resolution first (`wontfix` vs approved implementation).

2. **(optional) Explore once.** Use an **exploration subagent** started with a fresh context window to conduct exploration required by the tickets. Save its markdown notes in a temporary directory outside the repo, accessible by future subagents, so implementer subagents focus on implementation rather than exploration.

3. **Create or check out the Module integration branch.** Run **Get the branch** for the spec (never work directly on the base branch). On GitHub, open the **Draft PR** after the first ticket merges in step 5.

4. **Dispatch implementer subagents across the ready frontier.** Use a fresh **implementer subagent** (fresh context window) for each ready implementation ticket, each in its own worktree on its own branch (hold any closing `[module-acceptance]` ticket until step 7). When two ready tickets are likely to edit the same files, dispatch one and hold the other until it merges: they share one **Owned scope**, so worktrees only postpone the conflict. Each implementer subagent:
   - confirms its worktree is based on the integration branch before starting, and resets onto it if not;
   - calls the Skill tool twice, for "module-isolation" and "tdd", building the ticket strictly inside **Owned scope**;
   - if a `Consumed` or `Provided` **Interface contract** must change, files an `interface-change` issue via `module-isolation` without touching external modules and returns `PARKED_ON_ICR: <icr-ref>`;
   - otherwise merges the integration branch tip into its own branch, verifies changed/untracked paths stay within **Owned scope** / **Shared scope policy**, and reports done.

5. **Enforce the scope gate on merge and close by tier.** Once an **implementer subagent** completes, merge its work to the **Module integration branch** with a **merger subagent** (fresh context window). Before merging, the merger subagent checks `git diff --name-only --merge-base <integration-branch> <ticket-branch>` against **Owned scope** and **Shared scope policy**, rejecting the branch if any file violates module isolation. On a clean merge, push the branch (on GitHub, making sure the **Draft PR** is open), then:
   - If the merged child is labelled `contract-impl` or `bug`, it is Tier 2: comment the landing commit, add its own `Closes #<n>` line to the module PR body (locally, its `Landed on:` line), and leave it **open**. It has now **landed**, so schedule any ticket in this module that was waiting for it.
   - Otherwise close the slice ticket (Tier 1) so native `blocked-by` edges unblock dependent tickets live.

   If an implementer returned `PARKED_ON_ICR`, mark that ticket `parked`: keep your lease on it, confirm the ICR is recorded as its blocker, and leave dependents unscheduled.

6. **Advance the frontier and refresh sub-issues.** As merges unlock new tickets on the **frontier**, dispatch fresh **implementer subagents** until no ready implementation tickets remain. Before moving to step 7, re-query the spec's sub-issues so any `contract-impl` or `bug` attached mid-run is picked up onto the frontier rather than missed.

7. **Module-level verification and code review.**
   - **If one or more tickets are `parked`**: keep them and the spec open with your lease intact and the PR in Draft, and report every `parked` ticket alongside its blocking ICR reference. Leave the review until they land, because it runs once per PR. Stop here.
   - **If zero tickets are `parked`**: from this top-level orchestrator, call the Skill tool with "test-module" (`module` mode) on the integration branch (resolving any `[module-acceptance]` ticket). If `test-module` surfaces module-internal defects, fix them in a fresh **implementer subagent** inside **Owned scope** until green, commit the passing acceptance tests (`test(<module>): module acceptance`), then call the Skill tool with "change-review" on the integration branch, giving the tracker doc's **base ref** as the fixed point, and fix any review findings in a single fresh **implementer subagent** inside **Owned scope**.

8. **Close out (when zero tickets are `parked`).** Run the **Lease re-check** and push the final branch. On GitHub, call the Skill tool with "pr" to rewrite the PR body (one `Closes #<n>` line for the spec and for every landed Tier 2 child), comment the `/test-module` and `change-review` reports on the PR, run the **Ready gate**, mark the PR ready, and close any `[module-acceptance]` ticket last. If the gate finds a newly attached child, go back to step 6. In local `.scratch/` mode, run the **Ready gate**, then **Merge and close**. For custom trackers, follow `docs/agents/issue-tracker.md`.

9. **Clean up** all **implementer subagent** worktrees.
