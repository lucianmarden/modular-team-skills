---
name: implement-spec
description: "Claim and implement a Module Spec (or single-module spec) and its ticket graph on one integration branch."
disable-model-invocation: true
---

You have been provided a **Module spec** (or single-module spec) and its associated tickets describing how to implement it.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`.

If the target carries the `feature-spec` label or lists multiple modules in `Module Partition & Ownership`, **hard-stop** and tell the user to run `/to-module-specs` first: `implement-spec` orchestrates a single module's ticket graph within one **Owned scope** so agile teammates can pull and build sibling modules concurrently without branch collisions.

The goal is the entire **Module spec** implemented on a single **integration branch**, verified at the module seam, and resolved the way the issue tracker closes work (unless one or more tickets become `parked` on an **Interface change request**).

The tickets are not a linear list of steps. They are a **task graph** with blocking relationships between them, so there is always a **frontier** of tickets ready to be worked.

Delegate all hands-on work, including debugging, to subagents, each started with a fresh context window.

Communication to and from subagents should be sparse. Communicate primarily through **context pointers**: to the **Module spec**, parent **Feature spec** contracts (`C-xx@vN`), tickets, research notes, and previous commits. Don't duplicate information already available via pointers.

**Implementer subagents** should be run in the background where possible for maximum concurrency.

## Steps

1. **Read the spec, guard scope, and claim leases.** Read the **Module spec** (plus parent **Feature spec** contracts `C-xx@vN`) and tickets to understand the task graph, **Owned scope**, and **Shared scope policy**. Claim the **Module spec** and ready child tickets using the tracker doc's **Claiming** operations (in local `.scratch/` mode, perform all `.scratch/` reads and updates exclusively in the main checkout). Hard-stop if the module is claimed by another developer. For any ticket resuming after a closed ICR blocker, read the ICR's resolution first (`wontfix` vs approved implementation).

2. **(optional) Explore once.** Use an **exploration subagent** started with a fresh context window to conduct exploration required by the tickets. Save its markdown notes in a temporary directory outside the repo, accessible by future subagents, so implementer subagents focus on implementation rather than exploration.

3. **Create or check out the Module integration branch.** Look up any open PR/MR already referencing `#<module-spec>` and reuse its branch; otherwise create the canonical flat branch `feat/mod-<module-spec-id>-<module>` from the base branch (never work directly on `main`). On GitHub or GitLab trackers, open a **Draft PR/MR** targeting the base branch after the first ticket merges in step 5 (carrying `Closes #<module-spec>`).

4. **Dispatch implementer subagents across the ready frontier.** Use a fresh **implementer subagent** (fresh context window) for each ready implementation ticket, each in its own worktree on its own branch (hold any closing `[module-acceptance]` ticket until step 7). Each implementer subagent:
   - confirms its worktree is based on the integration branch before starting, and resets onto it if not;
   - calls the Skill tool twice, for "module-isolation" and "tdd", building the ticket strictly inside **Owned scope**;
   - if a `Consumed` or `Provided` **Interface contract** must change, files an `interface-change` issue via `module-isolation` without touching external modules and returns `PARKED_ON_ICR: <icr-ref>`;
   - otherwise merges the integration branch tip into its own branch, verifies changed/untracked paths stay within **Owned scope** / **Shared scope policy**, and reports done.

5. **Enforce the scope gate on merge and apply two-tier child handling.** Once an **implementer subagent** completes, merge its work to the **Module integration branch** with a **merger subagent** (fresh context window). Before merging, the merger subagent checks `git diff --name-only --merge-base <integration-branch> <ticket-branch>` against **Owned scope** and **Shared scope policy**, rejecting the branch if any file violates module isolation. On a clean merge on GitHub or GitLab, push the **Module integration branch** and ensure the module's **Draft PR/MR** (`Closes #<module-spec>`) is open:
   - If the merged child issue carries `contract-impl`, keep it **open under Tier 2** and append a separate `Closes #<contract-impl>` line to the module PR/MR body so blocked consumers unblock only when the PR merges into the base branch.
   - Otherwise, immediately close that **child slice ticket** on the tracker (Tier 1 intra-module closing, citing the integration branch commit SHA and Draft PR/MR) so native `blocked-by` edges unblock dependent tickets live (in local `.scratch/` mode, set `Status: closed` on that child ticket in the main checkout).
   If an implementer returned `PARKED_ON_ICR`, mark that ticket `parked`: keep your assignee lease on it, record the blocker note/edge on the tracker, and leave dependents unscheduled.

6. **Advance the frontier and refresh sub-issues.** As merges unlock new tickets on the **frontier**, dispatch fresh **implementer subagents** until no ready implementation tickets remain. Before moving to step 7, re-query the **Module spec**'s sub-issues on the tracker so any `contract-impl` sub-issue attached mid-run by `/triage` is picked up onto the frontier rather than missed.

7. **Module-level verification and code review.**
   - **If one or more tickets are `parked`**: call the Skill tool with "code-review" on the work landed so far, commit in-scope review fixes via a fresh implementer subagent, keep `parked` tickets and the **Module spec** open with your assignee lease intact, and report every `parked` ticket alongside its blocking ICR reference.
   - **If zero tickets are `parked`**: from this top-level orchestrator, call the Skill tool with "test-module" (`module` mode) on the integration branch (resolving any `[module-acceptance]` ticket). If `test-module` surfaces module-internal defects, fix them in a fresh **implementer subagent** inside **Owned scope** until green, commit the passing acceptance tests (`test(<module>): module acceptance`), then call the Skill tool with "code-review" on the integration branch and fix any review findings in a single fresh **implementer subagent** inside **Owned scope**.

8. **Close out (when zero tickets are `parked`).** Re-verify your tracker **Lease re-check** and re-check the parent spec's open sub-issues so no newly attached `contract-impl` sub-issue was missed before pushing. Close any `[module-acceptance]` child ticket on the tracker (Tier 1). On GitHub or GitLab trackers, push the final **Module integration branch**, call the Skill tool with "pr" to rewrite the PR/MR body (keeping one `Closes #<id>` line per Tier 2 issue: `#<parent-spec>` and every implemented child `contract-impl`), comment the `/test-module` and `code-review` reports on the PR/MR, and mark it **Ready for review** (`gh pr ready` / `glab mr update --ready`). In offline `.scratch/` mode, set `Status: closed` on the parent spec directly and report the **Module integration branch**; for custom trackers, follow `docs/agents/issue-tracker.md`.

9. **Clean up** all **implementer subagent** worktrees.
