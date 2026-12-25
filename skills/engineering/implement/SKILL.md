---
name: implement
description: "Claim and implement a piece of work based on a Module Spec, single-module spec, or ticket."
disable-model-invocation: true
---

Implement the work described by the user in the spec, **Module spec**, or ticket.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`.

## Process

1. **Fetch, check blockers, claim the lease, and prepare the branch.** If the user passes an issue/ticket reference, fetch it (plus its parent **Module spec** and **Feature spec**, if any) from the **Issue tracker** and state its title, target module, and **Owned scope** before starting. If the reference is ambiguous, ask.
   - If the target carries `feature-spec` (a multi-module parent spec), hard-stop and tell the user to run `/to-module-specs` first.
   - Claim the issue as the tracker doc's **Claiming** section describes (`Pre-claim check`, `Claim`, and tie-break). Hard-stop if another developer already holds the claim.
   - If this issue was previously blocked by an **Interface change request** (`interface-change`), read the closed ICR's resolution comment before writing code so a `wontfix` rejection is never mistaken for an implemented contract change (and when resuming after an approved ICR whose target PR merged into the base branch, rebase or merge the latest base branch onto your module branch first).
   - **Branch setup (GitHub / GitLab trackers)**: never commit directly on the base branch (`main`).
     - If the target is a **Module spec**, a sliced single-module spec, or any child issue of an open **Module spec** or sliced single-module spec (including regular slice tickets and in-flight child `contract-impl` or bug sub-issues), look up any open PR/MR referencing the parent spec (`#<spec-id>`) first and reuse its branch; otherwise check out the canonical flat **Module integration branch** `feat/mod-<spec-id>-<module>` from the up-to-date base branch.
     - For `seam-skeleton` (`feat/seam-<id>`), `composition` (`feat/comp-<id>`), standalone `contract-impl` without an open parent **Module spec** (`feat/icr-<id>-<module>`), or unsliced standalone issues (`feat/issue-<id>-<slug>` / `fix/issue-<id>-<slug>`), check out their dedicated branch from the base branch.

2. **Build inside Owned scope.** Call the Skill tool twice, for "module-isolation" and "tdd", driving red-green slices at pre-agreed seams strictly inside **Owned scope** (and any allowed **Shared scope policy**). Read the global `GLOSSARY.md` and `docs/adr/` plus only the active module's `<module-root>/docs/GLOSSARY.md` and `<module-root>/docs/adr/` if present.
   - If you discover that any `Consumed` or `Provided` **Interface contract** must change, stop editing across the seam and follow `module-isolation` to file an `interface-change` issue, leaving peer modules untouched.
   - Run typechecking regularly, single test files regularly, and the full test suite once at the end.

3. **Run module-level acceptance verification when closing a module.** When the target work item is an unsplit **Module spec** (or single-module spec) or a closing `[module-acceptance]` ticket, call the Skill tool with "test-module" (`module` mode) from this top-level session. Fix any module-internal defects inside **Owned scope** until all black-box verification tests pass, verify scope and claim lease (`git diff --name-only --merge-base <base>` plus `git ls-files --others --exclude-standard`), and commit the acceptance tests (`test(<module>): module acceptance`) alongside your implementation commit(s).

4. **Verify scope & lease, commit, and review.** Re-check your **Owned scope** and tracker **Lease re-check**, then commit your work to the active branch. Call the Skill tool with "code-review" to review all commits made in this session. Commit any fixes inside **Owned scope** on top and re-check your lease before pushing.

5. **Deliver via PR/MR and apply two-tier close-out.**
   - **On GitHub / GitLab trackers**: push the branch (`git push -u origin <branch>`).
     - **Intermediate child slice ticket of a `Module spec` or sliced single-module spec (without `contract-impl`)**: ensure a **Draft PR/MR** exists from the **Module integration branch** to the base branch carrying `Closes #<parent-spec>`, then **close this child slice ticket immediately** on the tracker (Tier 1, citing the branch commit SHA and Draft PR/MR) so the next intra-module ticket unblocks with zero wait. Keep the parent spec open and the PR/MR in Draft.
     - **In-flight child `contract-impl` (or cross-module bug) sub-issue of an open `Module spec`**: always obeys **Tier 2** (never close manually before merge into the base branch). Ensure the module PR/MR body carries a separate `Closes #<sub-issue>` line alongside `Closes #<module-spec>`.
     - **Closing `[module-acceptance]` ticket**: before marking the PR/MR ready, query the parent spec's open sub-issues to confirm **no open `contract-impl` (or child slice) sub-issue remains unimplemented** (if one is still unimplemented, stop and leave the PR/MR in Draft; if implemented on this branch, include a separate `Closes #<contract-impl>` line for each). Close the `[module-acceptance]` child ticket on the tracker (Tier 1), call the Skill tool with "pr" to write the complete PR/MR body (keeping a separate `Closes #<id>` line for `#<parent-spec>` and each implemented Tier 2 child `contract-impl`), and mark the Draft PR/MR **Ready for review** (`gh pr ready` / `glab mr update --ready`). **Do not manually close `#<parent-spec>` before merge**.
     - **Unsplit `Module spec`, unsliced single-module spec, `seam-skeleton`, `composition`, standalone `contract-impl`, or standalone issue**: when closing an unsplit `Module spec`, first query its open sub-issues to confirm no open `contract-impl` sub-issue was attached mid-flight without being implemented and listed under `Closes #`. Call the Skill tool with "pr" to open (or update and mark ready) the PR/MR targeting the base branch with one `Closes #<id>` line per Tier 2 issue closed (`composition` is the sole PR that adds a separate `Closes #<feature-spec>` line for a multi-module **Feature spec**). Leave Tier 2 issues open to close on merge into the base branch.
   - **On Local Markdown (`.scratch/`), no-tracker same-session work, or custom trackers (`Other`)**: in `.scratch/` mode mark completed items `Status: closed` directly; for custom trackers (`Jira`, `Linear`, etc.), follow the closing rules recorded in `docs/agents/issue-tracker.md`.
