---
name: to-module-specs
description: "Split a multi-module Feature Spec into self-contained, unassigned Module Specs, a closing composition slice, and an optional seam-skeleton issue for agile pull-based team development."
disable-model-invocation: true
---

# To Module Specs

Turn a multi-module **Feature spec** into independent, self-contained **Module specs** in the agile pull pool so developers can pull and build modules in parallel without touching each other's files or waiting on peer internals.

The issue tracker should have been provided to you. If not, or if its doc lacks an operation a skill names or a script it calls, tell the user to run `/setup-matt-pocock-skills`.

## Process

### 1. Gather the Feature Spec and check idempotency

Fetch the **Feature spec** the user references (or synthesize from the current conversation if a **Feature spec** was just published). An optional module filter argument restricts emission to the named module(s).

Run **Claim** on the **Feature spec** (tracker doc) before reading further, so two people never split it at once, and hard-stop if someone else holds it. **Release** it on every exit: when publishing is done, and whenever you stop early (domain docs not on the base branch yet, a single-module spec, or a user who abandons the split).

Query the **Issue tracker** for any existing, open or closed, `module-spec`, `seam-skeleton`, or `composition` child issues (or `.scratch/<feature-slug>/modules/*/spec.md` files) already attached to this **Feature spec**. Never publish the same **Module spec** twice: skip every module that already has one, and for a module in **Parts** publish only a part that is missing (the titles say how many there are). Always **reconcile the `composition`** in step 4, because a later phase adds modules it must wait for. Offer an in-place contract-version sync only if the user asks.

If this feature's global domain docs have not reached the base branch yet (a `docs/<slug>-domain` PR is still open, or commits on the local base branch are not pushed), tell the user to merge or push them first: developers read the shared glossary from the base branch.

If the **Feature spec** touches only a single module, stop and tell the user no split is needed: they can run `/to-tickets` or `/implement` directly against that single-module spec.

### 2. Validate the four modular invariants

Before presenting the breakdown, verify against the codebase and the **Feature spec**:

1. **Disjoint Owned scopes (flat Level 2 modules, no recursive sub-module nesting)**: every participating module declares a module root glob (such as `packages/billing/**`), and no two modules' **Owned scopes** overlap. Check open specs from **other** features too: if one already covers a module (`gh issue list --state open --label "module:<name>"`), tell the user, because the tracker's claim lets only one developer work in a module at a time. Keep every **Module spec** at Level 2 directly under the **Feature spec**: never split a **Module spec** into nested sub-module specs. If a module clearly will not fit one reviewable PR, propose **Parts** (tracker doc): several Level 2 **Module specs** for that same module, in sequence.
2. **Acyclic dependency graph**: module dependencies form a strict DAG with zero cycles.
3. **Authoritative contract versions**: every cross-module dependency maps to a numbered, versioned **Interface contract** (`C-01@v1`, `C-02@v1`, ...) in the parent **Feature spec**, with matching `Provided` and `Consumed` references.
4. **Shared scope & Composition slice coverage**: repo-wide files (lockfiles, migrations) have an explicit **Shared scope policy**, and every multi-module **Feature spec** concludes with a mandatory **Composition slice** (`composition`) blocked by every participating **Module spec**. Even when runtime wiring already lives inside a host module, the closing **Composition slice** verifies real cross-module end-to-end integration on the base branch and serves as the single deterministic PR gate that closes the parent **Feature spec**.

Check whether a **Phase 0 Seam skeleton** (`seam-skeleton`) is needed: in statically typed codebases where consumer modules import provider public entrypoints directly (rather than defining consumer-owned port interfaces), if any `C-xx@v1` introduces or changes a public entrypoint not yet present on the base branch, propose a prerequisite `seam-skeleton` issue containing **only** public entrypoint type definitions and unimplemented signature stubs. If a later phase needs new stubs after the first skeleton has closed, publish another one.

### 3. Confirm the agile pull breakdown with the user

Present the proposed issues as a concise table:

- Optional `[seam-skeleton] <feature>`: signature-only stubs to land on the base branch first (blockers: None)
- One `[module-spec][<module>] <summary>` per module, or one per part with the reason why one PR is not enough: **Owned scope**, user stories for a part, `Provided` contract IDs, `Consumed` contract IDs, blockers (`[seam-skeleton]` if present, and the previous part of the same module; **Module specs** of different modules do **not** block each other, parts included, because consumers test against contract-faithful doubles)
- Mandatory closing `[composition] <feature>`: wires concrete modules at the composition root (or runs real cross-module end-to-end verification when a host module already wires them) and closes the parent **Feature spec** on merge; blocked by every participating **Module spec**

All issues default to **unassigned** (`assignees: []`) so any free developer on the agile team can pull ready work on demand. Only set an assignee if the user explicitly asks to assign a specific item.

Iterate on scope globs, parts, contract pairings, or skeleton necessity until the user approves.

### 4. Publish to the configured tracker

Do **not** close or strip labels from the parent **Feature spec** (it keeps `feature-spec` and carries no `ready-for-agent` label).

Ensure the modular labels exist first, including one `module:<name>` per module (`gh label create <name> --force`). Then publish in dependency order so blocking edges reference real identifiers:

1. **Seam skeleton (if approved)**: publish as a sub-issue of the **Feature spec** with labels `seam-skeleton` and `ready-for-agent`, unassigned, blockers: None, plus the `module:<name>` label of each module whose entrypoint it edits. Use `<seam-skeleton-template>` below (locally: `.scratch/<feature-slug>/issues/00-seam-skeleton.md` with `Kind: seam-skeleton`, `Status: ready-for-agent`).
2. **Module specs**: publish one sub-issue per module, or per part, under the **Feature spec** with labels `module-spec`, `module:<name>` and `ready-for-agent`, unassigned, `blocked-by` the `seam-skeleton` issue if one was created and, for a part, the previous part (locally: `.scratch/<feature-slug>/modules/<module-name>/spec.md` with `Kind: module-spec`, `Status: ready-for-agent`). Use `<module-spec-template>` below.
3. **Composition slice (mandatory for multi-module Feature Specs)**: make sure exactly one exists, as an unassigned sub-issue of the **Feature spec** with the `composition` label, plus `module:<name>` when its composition root sits inside a host module. Use `<composition-template>` below (locally: `.scratch/<feature-slug>/issues/99-composition.md` with `Kind: composition`). On **every** run, new or repeated:
   - add a `blocked-by` edge for each **Module spec** (and each open Level 2 `interface-change`, `contract-impl` or `bug`) that it lacks;
   - add `ready-for-agent` (locally: `Status: ready-for-agent`) only once every module in the partition table has a published **Module spec**, with all its parts. Until then, leave it off and tell the user which modules or parts are missing: a `composition` that unblocks early closes the **Feature spec** early.

<seam-skeleton-template>

# [seam-skeleton] <feature>

## Parent Feature Spec

<title and #ref or path>

## Entrypoints to stub

- `<public interface entrypoint>` (`<module>`): `C-xx@v1` types and signatures. Every stub throws or returns the language's "not implemented" form.

## Allowed paths

Only the entrypoint files above and the manifests they need in order to compile. No business logic.

## Acceptance criteria

- [ ] Every contract version above is exported from its entrypoint and the repo typechecks
- [ ] Existing tests still pass

</seam-skeleton-template>

<composition-template>

# [composition] <feature>

## Parent Feature Spec

<title and #ref or path>

## Allowed paths

- **Composition root:** `<paths where DI, routing or startup wiring lives, or "none: a host module already wires it">`
- **Cross-module end-to-end tests:** `<path glob>`

Never edit a module's internals from this issue. File a `bug` or `interface-change` and block this issue on it.

## Contracts wired

Wire the latest version the Feature Spec lists, even if it is newer than the one below.

- `C-xx@vN`: `<provider>` -> `<consumer>`

## Acceptance criteria

- [ ] Every contract above runs against the real provider, with no doubles left in the wiring
- [ ] An end-to-end test covers each cross-module user story of the Feature Spec
- [ ] The full test suite passes on the base branch with this change

</composition-template>

<module-spec-template>

# [module-spec][<module-name>] <concise capability summary>

## Parent Feature Spec

<Parent Feature Spec title and #ref or path> (authoritative source of truth for versioned Interface Contracts `C-xx@vN`).

## Module Ownership & Scope Lock

- **Target module:** `<module-name>`
- **Part:** `<n>/<total>`, and what each other part delivers (omit this line when the module has one spec)
- **Responsibility:** <one-sentence statement of the behaviour and secrets this module hides>
- **Owned scope (write-permitted root glob):** `<e.g. packages/billing/**>`
- **Public interface entrypoint:** `<e.g. packages/billing/src/index.ts>`
- **Shared scope policy:** `<explicit rule for lockfiles, migrations, or "None: no files outside Owned scope may be modified">`

## Provided Interface Contracts

List every contract version from the parent Feature Spec that this spec delivers at the module's public interface entrypoint (include a concise signature/invariant snapshot for self-contained reading, citing `C-xx@v1` in the parent Feature Spec as authoritative):

- **`C-xx@v1` (`<symbol/operation>`)**: signatures, data shapes, invariants, and declared error modes.

## Consumed Interface Contracts

List every external module contract this module calls, at the latest version the parent Feature Spec lists (or `None`):

- **`C-yy@v1` from `<provider-module>` (`<provider-public-entrypoint>`)**: signatures, invariants, and error modes. Test against contract-faithful boundary doubles inside Owned scope; never import `<provider-module>` internal files.

## Module User Stories & Acceptance Criteria

1. As a <caller or actor>, I want <capability behind this module's interface>, so that <outcome>.

- [ ] Specific, observable acceptance criterion 1
- [ ] Specific, observable acceptance criterion 2

## Testing & Verification Seam

- **Primary test seam:** `<Public interface entrypoint>`
- **Verification gate:** passes `/test-module` across all scoped stories, provided contract invariants, declared error modes, and consumed contract fault scenarios.

## Cross-Module Change Escalation

Do not edit files outside **Owned scope** (beyond **Shared scope policy**). If any `Provided` or `Consumed` **Interface contract** needs to change, follow `module-isolation` to file an `interface-change` issue against the contract's provider.

</module-spec-template>

Avoid internal implementation file paths and line numbers inside `<module-spec-template>`: they go stale fast. **Exemption:** always write the durable module root glob for **Owned scope**, the **Public interface entrypoint**, and exact public **Interface contract** type/signature shapes.
