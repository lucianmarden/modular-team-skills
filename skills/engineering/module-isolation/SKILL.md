---
name: module-isolation
description: "Enforce single-module owned-scope boundaries, public-entrypoint imports, claim lease re-checks, and the bidirectional Interface Change Request (ICR) issue protocol. Use whenever implementing, refactoring, testing, or fixing code in a modular codebase, or when an inter-module interface contract needs to change."
---

# Module Isolation

Keep each module's implementation decoupled so independent developers and agents can pull and build modules concurrently without merge conflicts or silent contract breakage.

The issue tracker should have been provided to you. If not, or if its doc lacks an operation a skill names or a script it calls, tell the user to run `/setup-matt-pocock-skills`.

When designing or evaluating an interface seam, call the Skill tool with "codebase-design" for the deep-module and interface-contract vocabulary.

## 1. Lock the owned scope before editing

Before writing production code or tests, identify from the **Module spec**, ticket, or agent brief (walking the tracker's native `parent` chain `L3 -> L2 Module spec -> L1 Feature spec` when starting from a child issue):

- **Target module**: the single module this unit of work owns.
- **Owned scope**: the module root glob where edits are permitted (for example, `packages/billing/**` or `src/orders/**`).
- **Public interface entrypoint**: the module's sole external surface (for example, `packages/billing/src/index.ts`).
- **Shared scope policy**: explicit rules for repo-wide paths outside any single module (such as lockfiles recalculated strictly from this module's manifest, or module-prefixed migrations). Any shared path not permitted by the policy is off-limits.
- **Contract versions**: every `Provided` and `Consumed` **Interface contract** version (`C-xx@vN`), resolved against its **Contract record** (tracker doc) as the single source of truth: the parent **Feature spec**, or the issue named on a `Contract record:` line.

**Prerequisite seam-skeleton exemption:** An issue carrying the `seam-skeleton` label exists solely to land public entrypoint type definitions and unimplemented signature stubs on the base branch before parallel module branches split, or before consumers move to a new contract version. A `seam-skeleton` issue may touch multiple modules' public entrypoints, and must contain zero business logic. It adds a stub beside a working implementation, never in place of it.

**Composition exemption:** An issue carrying the `composition` label may edit only the composition-root paths and cross-module end-to-end tests listed in its body. It wires modules through their public entrypoints and never edits a module's internals. If wiring exposes a defect inside a module, file it as a `bug` (or an ICR when the contract itself is wrong) and make it a blocker of the `composition`.

If no **Owned scope** is declared and the repository contains multiple modules, state the inferred single-module root glob and confirm it with the user before editing.

## 2. Edit inside owned scope and cross seams cleanly

- **Edit only within Owned scope** (plus paths explicitly allowed by the **Shared scope policy**). Module-tier domain docs sit inside **Owned scope**. Global-tier docs (root `/GLOSSARY.md`, root `/docs/adr/`, and any `GLOSSARY-MAP.md`-mapped context's `GLOSSARY.md` and `docs/adr/`) must not be modified on a single-module branch, except that a module that is its whole context edits that context's docs there (`docs/agents/domain.md`). Keep temporary research or scratch notes either inside **Owned scope** or in the OS temporary directory outside the repository worktree.
- **Import peer modules exclusively through their declared public entrypoints.** Never import internal files from another module, and preserve the one-way acyclic dependency direction defined in the spec.
- **Test consumed contracts through contract-faithful doubles.** Build boundary fakes or adapters inside **Owned scope** directly from the frozen `Consumed` **Interface contract** (`C-xx@vN`) so work proceeds without waiting on peer module internals.
- **Treat cross-module test breakage as a contract change (Hyrum's Law).** If an edit inside **Owned scope** causes another module's existing tests to fail, treat that failure as an **Interface contract** change: revert the breaking edit or file an **Interface change request**. Never edit another module's tests to make your change pass.

## 3. Re-verify scope and claim lease before commit and push

1. **Scope check, before every commit.** Run [scripts/check-scope.sh](./scripts/check-scope.sh) from this skill's folder. Pass the tracker doc's **base ref** (`origin/<base-branch>` on GitHub; with no base ref, the commit you started from) and one quoted glob for each permitted path: **Owned scope**, what the **Shared scope policy** allows, or an issue's `Allowed paths`.
   ```bash
   git fetch origin   # skip when there is no remote; a stale base lists teammates' merged files as yours
   bash <skill-folder>/scripts/check-scope.sh <base-ref> 'packages/billing/**' 'package-lock.json'
   ```
   It covers the branch's commits and everything uncommitted. Exit 0 is clean, 1 lists the paths outside, and 2 means it could not check, so don't commit. Whether an allowed shared file changed the way the policy says is yours to judge.

   Undo or relocate **your own** edits outside the permitted paths. A committed one stays listed until you commit its undo. If a listed file was last changed by a commit you did not write (`git log <base-ref>..HEAD -- <path>`), do not revert it: the base ref is wrong or stale, so fix that first.
2. **Lease, before the first commit, and again before `git push` or merge.** Run the tracker doc's **Lease re-check**, unless you work without an issue and so hold no lease. If the lease is no longer yours, hard-stop without pushing.

## 4. Route contract changes through Interface Change Requests (ICR)

File an **Interface change request** whenever either side of a seam needs a contract change:

- **Consumer-side trigger**: an upstream module's `Consumed` **Interface contract** lacks a required operation, parameter, invariant, or error mode.
- **Provider-side trigger**: you need to alter your own module's `Provided` **Interface contract** (signature, data shape, invariant, or error semantics), even when every file you would edit sits inside your own **Owned scope**.

Follow this exact sequence:

1. **Leave peer modules untouched.** Discard any exploratory edits outside **Owned scope** (or breaking edits to a `Provided` contract).
2. **Publish the ICR issue** to the configured **Issue tracker** using [INTERFACE-CHANGE-ISSUE.md](./INTERFACE-CHANGE-ISSUE.md), with the `interface-change` and `needs-triage` labels (or local fields). Never apply `ready-for-agent` to an ICR: `/triage` evaluates the blast radius first.
   - **Open parent Feature spec**: attach the ICR as a Level 2 sub-issue of it (never under a **Module spec**) and add the ICR as a blocker on the open `composition`. If that `composition` already has a Ready PR, convert it back to Draft and comment why, because GitHub does not stop a blocked issue's PR from merging.
   - **Closed or absent Feature spec**: publish the ICR as a top-level issue citing `Related to #<feature-spec>`.
   - If the target module is currently claimed, mention its holder on the ICR.
3. **Block your ticket on the ICR.** Add the ICR as a native blocker of the ticket you are working on (`gh issue edit <ticket> --add-blocked-by <icr>`, or its `Blocked by:` line locally), keep your **Claim**, and report the blocked status to the user (or to the `/implement-spec` orchestrator, which marks the ticket `parked`).

## 5. Resume safely after an ICR decision

Read the closed ICR's resolution comment before resuming.

- **When `/triage` approves an ICR**, the new version (`C-xx@v(N+1)`) in the **Contract record** is as settled as `v1` was, even though its code may not exist yet. Start as soon as your ticket has no open blockers.
  - **Another module delivers it**: update your contract double to `C-xx@v(N+1)` and build and merge new code against that, without waiting for the provider. Leave calls that are already on the base branch on `vN`: a separate migration issue moves them. Move them yourself only if your ticket is that migration, or waited for the provider's issue. If `/triage` did block your ticket on another issue (a `seam-skeleton`, or the provider's issue when the **Feature spec** is closed), wait for it to close, then merge the latest base ref into your branch, handling conflicts as the tracker doc's **Get the branch** says.
  - **Your own module delivers it** (a provider-side change): your ticket now includes the new contract version. Implement it there, unless the resolution names another part of your module as the one that delivers it.
- **When `/triage` rejects an ICR (`wontfix`)**, it removes the blocker edge and posts the rejection rationale. Implement within the existing contract inside **Owned scope** or escalate to the user; never code against a rejected proposal.
