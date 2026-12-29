---
name: implement
description: "Claim and implement a piece of work based on a Module Spec, single-module spec, or ticket, or from a plain description or the plan in this conversation."
disable-model-invocation: true
---

Implement the work described by the user in the spec, **Module spec**, or ticket, or in a plain description or a plan agreed in this conversation.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`, unless you work **Without an issue**. Do the same if its doc lacks an operation a skill names or a script it calls. That doc owns the **Claiming** and **Delivery lifecycle** operations named in bold below.

## Small change

Take this path instead of the full **Process** only when **all** of these hold. Before editing, state in one line each why they do:

- **One place**: every edit stays inside one module's **Owned scope**, or the repo has no modules. Prose outside every module (a root `README.md`) counts too, except global-tier domain docs.
- **No contract change**: signatures, data shapes, invariants and error modes at the public entrypoint stay as agreed, and other modules' tests pass unedited.
- **No open spec covers it**: check the tracker's open specs. An issue that is a spec, has a parent, or carries `seam-skeleton`, `composition`, `interface-change` or `contract-impl` never qualifies.
- **Reviewable in a few minutes**: it does one thing, its effect shows in the diff alone, and it touches no data migration, permissions or concurrency.

1. **Start.** With an issue, run step 1 of the **Process**. Without one, start as **Without an issue** says.
2. **Build.** Call the Skill tool with "module-isolation" when you edit a module, and with "tdd" when behaviour changes: failing test first. Ask for any scope and seam confirmation in one question. Run the project's own checks, then reread your diff once against the documented standards instead of running "test-module" and "change-review".
3. **Deliver.** With an issue, follow steps 4 and 6 of the **Process**. Without one, deliver as **Without an issue** says. Call the Skill tool with "pr" for the PR body.

If a condition turns out false, stop and say which:

- **Only "reviewable in a few minutes" fails**: continue with the full **Process**, with or without an issue. If the plan is too big for one session or one PR, suggest `/to-spec` first, but let the user decide.
- **A contract must change**: follow `module-isolation` to file an `interface-change` issue. With no issue of your own, its requester ticket is `none (no issue)`.
- **An open spec covers it**: tell the user to run `/implement` on that spec or its ticket.
- **It is unclear or crosses modules**: tell the user to run `/triage` on the issue, or `/to-spec` without one.

## Without an issue

A small change, or a larger plan that exists only in the conversation, needs no issue, so don't create one. This section replaces steps 1 and 6 of the **Process**, and there is no lease to re-check.

- **Start**: in a repo with modules and a tracker, run the **Holder check** for the module, without an issue number, and stop if it names another developer. This takes no lease, so someone can still claim the module while you work. Then create `fix/<slug>`, `chore/<slug>` or `feat/<slug>` from the freshly fetched base branch on GitHub, run **Get the branch** on a local tracker, or stay on the active branch with no tracker. Note the commit you start from.
- **Deliver**: commit. On GitHub, push, open a Draft PR with the body from the "pr" skill, and mark it ready once the **CI check** of the **Ready gate** passes. On a local tracker, ask before merging into the base branch.

## Process

1. **Fetch, check blockers, claim the lease, and prepare the branch.** If the user passes an issue/ticket reference, fetch it (plus its parent **Module spec** and **Feature spec**, if any) from the **Issue tracker** and state its title, target module, and **Owned scope** before starting. If the reference is ambiguous, ask.
   - If the target carries `feature-spec` (a multi-module parent spec), hard-stop and tell the user to run `/to-module-specs` first.
   - On GitHub, run the **Open PR lookup** (for a closed child ticket, on its parent spec). If the PR is open and Ready, or the user passed such a PR, follow **PR follow-up** instead of the steps below.
   - If the target has open blockers, hard-stop and name them, even when the user passed the reference directly.
   - Run **Claim**. Hard-stop if another developer holds the issue, its parent spec, or its module.
   - If the target is a `contract-impl` or `bug` whose parent **Module spec** is already closed, it missed that module's PR: re-parent it to the open **Feature spec** (or make it top-level if that is closed too), add it as a blocker on the open `composition`, and deliver it on its own branch.
   - If that parent **Module spec** is still open but its PR is already Ready, without this issue in it, re-parent the target the same way, block it on the **Module spec**, and stop: it starts once the PR merges.
   - If this issue was previously blocked by an **Interface change request** (`interface-change`), read the closed ICR's resolution comment before writing code and resume as `module-isolation` describes: approval settles the contract but does not mean the provider's code exists, and `wontfix` means the contract stays as it was.
   - Run **Get the branch** for the row of the lifecycle table that matches the issue. Never commit directly on the base branch.

2. **Build inside Owned scope.** Call the Skill tool twice, for "module-isolation" and "tdd", driving red-green slices at pre-agreed seams strictly inside **Owned scope** (and any allowed **Shared scope policy**). Read the global-tier domain docs plus only the active module's module-tier docs, if present (`docs/agents/domain.md` says where both live).
   - If you discover that any `Consumed` or `Provided` **Interface contract** must change, stop editing across the seam and follow `module-isolation` to file an `interface-change` issue, leaving peer modules untouched.

3. **Run module-level acceptance verification when closing a module.** This applies to an unsplit **Module spec** (or single-module spec) and to a closing `[module-acceptance]` ticket.
   - First list the spec's open sub-issues. If any slice, `contract-impl` or `bug` has not **landed**, stop and tell the user to `/implement` it before this one.
   - Call the Skill tool with "test-module" (`module` mode) from this top-level session. Fix any module-internal defects inside **Owned scope** until all black-box verification tests pass, and commit the acceptance tests (`test(<module>): module acceptance`) alongside your implementation commit(s).

4. **Verify scope & lease, and commit.** Re-check your **Owned scope** as `module-isolation` describes and run the **Lease re-check**, then commit your work to the active branch.

5. **Review once per PR.** The review runs when the PR is about to become Ready, over everything the PR delivers.
   - **A slice ticket, `contract-impl` or `bug` under an open spec**: skip the review. It lands on the shared **Module integration branch**, which is reviewed as a whole when the module closes.
   - **Anything else** (a `[module-acceptance]` ticket, an unsplit spec, an issue with its own PR, or work without an issue): call the Skill tool with "change-review", giving the tracker doc's **base ref**, freshly fetched, as the fixed point so it covers the whole branch and not just this session's commits. When there is no base ref to compare with, because you work on the base branch itself or the repo has no tracker, use the commit you started from. Without an issue, the agreed plan is the spec to review against. Commit any fixes inside **Owned scope** on top.

6. **Deliver and close out.** Run the **Lease re-check** again, push the branch (`git push -u origin <branch>`) on GitHub, then follow the matching case:
   - **Slice ticket**: make sure the **Draft PR** for the spec exists, then close the ticket (Tier 1). Leave the PR in Draft and the spec open.
   - **`contract-impl` or `bug` under an open spec**: comment the landing commit and add its own `Closes #<n>` line to the module PR body. Leave the issue open (Tier 2) and the PR in Draft; the `[module-acceptance]` ticket (or, for an unsplit spec, `/implement` on the spec itself) finishes the module.
   - **`[module-acceptance]` ticket**: call the Skill tool with "pr" to write the complete PR body, run the **Ready gate**, mark the PR ready, then close this ticket. Do not close the spec.
   - **Anything else (Tier 2)**: call the Skill tool with "pr" to open or update the PR with one `Closes #<n>` line per issue it delivers, run the **Ready gate**, and mark it ready. Leave the issue open to close on merge.
   - **Local Markdown (`.scratch/`)**: there is no PR. Close Tier 1 files directly; for Tier 2 run the **Ready gate**, then **Merge and close**. For custom trackers, follow `docs/agents/issue-tracker.md`.
