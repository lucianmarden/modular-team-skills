---
name: module-isolation
description: "Enforce single-module owned-scope boundaries, public-entrypoint imports, claim lease re-checks, and the bidirectional Interface Change Request (ICR) issue protocol. Use whenever implementing, refactoring, testing, or fixing code in a modular codebase, or when an inter-module interface contract needs to change."
---

# Module Isolation

Keep each module's implementation decoupled so independent developers and agents can pull and build modules concurrently without merge conflicts or silent contract breakage.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`.

When designing or evaluating an interface seam, call the Skill tool with "codebase-design" for the deep-module and interface-contract vocabulary.

## 1. Lock the owned scope before editing

Before writing production code or tests, identify from the **Module spec**, ticket, or agent brief (walking the tracker's native `parent` chain `L3 -> L2 Module spec -> L1 Feature spec` when starting from a child issue):

- **Target module**: the single module this unit of work owns.
- **Owned scope**: the module root glob where edits are permitted (for example, `packages/billing/**` or `src/orders/**`).
- **Public interface entrypoint**: the module's sole external surface (for example, `packages/billing/src/index.ts`).
- **Shared scope policy**: explicit rules for repo-wide paths outside any single module (such as lockfiles recalculated strictly from this module's manifest, or module-prefixed migrations). Any shared path not permitted by the policy is off-limits.
- **Contract versions**: every `Provided` and `Consumed` **Interface contract** version (`C-xx@vN`), resolved against the parent **Feature spec** as the single source of truth.

**Prerequisite seam-skeleton exemption:** An issue carrying the `seam-skeleton` label exists solely to land public entrypoint type definitions and unimplemented signature stubs on the base branch before parallel module branches split. A `seam-skeleton` issue may touch multiple modules' public entrypoints, and must contain zero business logic.

If no **Owned scope** is declared and the repository contains multiple modules, state the inferred single-module root glob and confirm it with the user before editing.

## 2. Edit inside owned scope and cross seams cleanly

- **Edit only within Owned scope** (plus paths explicitly allowed by the **Shared scope policy**). Module-tier domain docs (`<module-root>/docs/GLOSSARY.md` and `<module-root>/docs/adr/`, when `<module-root>` is strictly narrower than the repo or `GLOSSARY-MAP.md` context root) sit inside **Owned scope**, whereas root `/GLOSSARY.md`, root `/docs/adr/`, and any `GLOSSARY-MAP.md`-mapped bounded-context `GLOSSARY.md` / `<context-root>/docs/adr/` belong to the global tier and must not be modified on a single-module branch. Keep temporary research or scratch notes either inside **Owned scope** or in the OS temporary directory outside the repository worktree.
- **Import peer modules exclusively through their declared public entrypoints.** Never import internal files from another module, and preserve the one-way acyclic dependency direction defined in the spec.
- **Test consumed contracts through contract-faithful doubles.** Build boundary fakes or adapters inside **Owned scope** directly from the frozen `Consumed` **Interface contract** (`C-xx@vN`) so work proceeds without waiting on peer module internals.
- **Treat cross-module test breakage as a contract change (Hyrum's Law).** If an edit inside **Owned scope** causes another module's existing tests to fail, treat that failure as an **Interface contract** change: revert the breaking edit or file an **Interface change request**. Never edit another module's tests to make your change pass.

## 3. Re-verify scope and claim lease before commit and push

Immediately before the first `git commit`, and again before `git push` or merge:

1. Check every modified, committed, and untracked path against **Owned scope** and **Shared scope policy**:
   ```bash
   git diff --name-only --merge-base <base-branch>
   git ls-files --others --exclude-standard
   ```
   Revert or relocate any file outside the permitted paths before committing.
2. Run the tracker doc's **Lease re-check** operation to confirm your **Claim** (`assignee`) still belongs to you. If the issue was reassigned away, hard-stop without pushing.

## 4. Route contract changes through Interface Change Requests (ICR)

File an **Interface change request** whenever either side of a seam needs a contract change:

- **Consumer-side trigger**: an upstream module's `Consumed` **Interface contract** lacks a required operation, parameter, invariant, or error mode.
- **Provider-side trigger**: you need to alter your own module's `Provided` **Interface contract** (signature, data shape, invariant, or error semantics), even when every file you would edit sits inside your own **Owned scope**.

Follow this exact sequence:

1. **Leave peer modules untouched.** Discard any exploratory edits outside **Owned scope** (or breaking edits to a `Provided` contract).
2. **Publish the ICR issue** to the configured **Issue tracker** using [INTERFACE-CHANGE-ISSUE.md](./INTERFACE-CHANGE-ISSUE.md). When an open parent **Feature spec** exists, attach the ICR as a Level 2 sub-issue of that **Feature spec** per the tracker doc's sub-issue convention (never under an unclaimed target **Module spec**, so leaf discovery stays intact) and add the ICR as a `blocked-by` blocker on the **Feature spec**'s open `composition` slice (if the **Feature spec** is already closed, publish the ICR as a top-level issue citing `Related to #<feature-spec>`). Apply the `interface-change` and `needs-triage` labels (or local fields). Never apply `ready-for-agent` to an ICR: `/triage` evaluates the blast radius first. If the target module's **Module spec** is currently open with an active assignee, mention that assignee on the ICR for visibility.
3. **Park or adapt cleanly.** Record the ICR reference on your current ticket and report the blocked status to the user (or to the `/implement-spec` orchestrator, which marks the ticket `parked` while keeping your **Claim**).

## 5. Resume safely after an ICR decision

Closing an ICR issue does **not** by itself mean new code exists on the base branch:

- **When `/triage` approves an ICR**, it bumps the contract version (`C-xx@v(N+1)`) in the parent **Feature spec** and routes target-module work by live state (updating an open unclaimed **Module spec** in place, attaching a Tier 2 Level 3 `contract-impl` sub-issue assigned to the holder when the target **Module spec** is in flight with a Draft PR, or publishing an unassigned Tier 2 Level 2 `contract-impl` issue when the target module's PR is already Ready or closed), rewiring your blocked ticket to wait on that target issue. On GitHub/GitLab trackers, that target issue closes automatically when its PR/MR merges into the base branch: rebase or merge the latest base branch onto your **Module integration branch** to pick up the landed contract (or update your local contract double inside **Owned scope** against `C-xx@v(N+1)` once unblocked).
- **When `/triage` rejects an ICR (`wontfix`)**, it removes the blocker edge and posts the rejection rationale. Always read the closed ICR's resolution comment before resuming: on `wontfix`, implement within the existing contract inside **Owned scope** or escalate to the user; never code against a rejected proposal.
