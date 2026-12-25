---
name: to-module-specs
description: "Split a multi-module Feature Spec into self-contained, unassigned Module Specs, a closing composition slice, and an optional seam-skeleton issue for agile pull-based team development."
disable-model-invocation: true
---

# To Module Specs

Turn a multi-module **Feature spec** into independent, self-contained **Module specs** in the agile pull pool so developers can pull and build modules in parallel without touching each other's files or waiting on peer internals.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`.

## Process

### 1. Gather the Feature Spec and check idempotency

Fetch the **Feature spec** the user references (or synthesize from the current conversation if a **Feature spec** was just published). An optional module filter argument restricts emission to the named module(s).

Query the **Issue tracker** for any existing `module-spec`, `seam-skeleton`, or `composition` child issues (or `.scratch/<feature-slug>/modules/<module>/spec.md` files) already attached to this **Feature spec**. Skip already-published modules by default so phased or repeated runs never create duplicate **Module specs** (offer an in-place contract-version sync only if the user asks).

If the **Feature spec** touches only a single module, stop and tell the user no split is needed: they can run `/to-tickets` or `/implement` directly against that single-module spec.

### 2. Validate the four modular invariants

Before presenting the breakdown, verify against the codebase and the **Feature spec**:

1. **Disjoint Owned scopes (flat Level 2 modules, no recursive sub-module nesting)**: every participating module declares a module root glob (such as `packages/billing/**`), and no two modules' **Owned scopes** overlap. Keep every **Module spec** at Level 2 directly under the **Feature spec**: never split a **Module spec** into nested sub-module specs (if a module is too large for one **Module integration branch** and PR, split it into sibling Level 2 deep modules with an explicit `C-xx@v1` contract instead).
2. **Acyclic dependency graph**: module dependencies form a strict DAG with zero cycles.
3. **Authoritative contract versions**: every cross-module dependency maps to a numbered, versioned **Interface contract** (`C-01@v1`, `C-02@v1`, ...) in the parent **Feature spec**, with matching `Provided` and `Consumed` references.
4. **Shared scope & Composition slice coverage**: repo-wide files (lockfiles, migrations) have an explicit **Shared scope policy**, and every multi-module **Feature spec** concludes with a mandatory **Composition slice** (`composition`) blocked by every participating **Module spec**. Even when runtime wiring already lives inside a host module, the closing **Composition slice** verifies real cross-module end-to-end integration on the base branch and serves as the single deterministic PR gate that closes the parent **Feature spec**.

Check whether a **Phase 0 Seam skeleton** (`seam-skeleton`) is needed: in statically typed codebases where consumer modules import provider public entrypoints directly (rather than defining consumer-owned port interfaces), if any `C-xx@v1` introduces or changes a public entrypoint not yet present on the base branch, propose a prerequisite `seam-skeleton` issue containing **only** public entrypoint type definitions and unimplemented signature stubs.

### 3. Confirm the agile pull breakdown with the user

Present the proposed issues as a concise table:

- Optional `[seam-skeleton] <feature>`: signature-only stubs to land on the base branch first (blockers: None)
- One `[module-spec][<module>] <summary>` per module: **Owned scope**, `Provided` contract IDs, `Consumed` contract IDs, blockers (`[seam-skeleton]` if present, else None; sibling **Module specs** do **not** block each other because consumers test against contract-faithful doubles)
- Mandatory closing `[composition] <feature>`: wires concrete modules at the composition root (or runs real cross-module end-to-end verification when a host module already wires them) and closes the parent **Feature spec** on merge; blocked by every participating **Module spec**

All issues default to **unassigned** (`assignees: []`) so any free developer on the agile team can pull ready work on demand. Only set an assignee if the user explicitly asks to assign a specific item.

Iterate on scope globs, contract pairings, or skeleton necessity until the user approves.

### 4. Publish to the configured tracker

Do **not** close or strip labels from the parent **Feature spec** (it keeps `feature-spec` and carries no `ready-for-agent` label).

Ensure the modular labels exist first (`gh label create <name> --force` on GitHub; `glab label create` on GitLab). Then publish in dependency order so blocking edges reference real identifiers:

1. **Seam skeleton (if approved)**: publish as a sub-issue of the **Feature spec** with labels `seam-skeleton` and `ready-for-agent`, unassigned, blockers: None (locally: `.scratch/<feature-slug>/issues/00-seam-skeleton.md` with `Kind: seam-skeleton`, `Status: ready-for-agent`, `Claimed by: none`).
2. **Module specs**: publish one sub-issue per module under the **Feature spec** with labels `module-spec` and `ready-for-agent`, unassigned, `blocked-by` the `seam-skeleton` issue if one was created (locally: `.scratch/<feature-slug>/modules/<module-name>/spec.md` with `Kind: module-spec`, `Status: ready-for-agent`, `Claimed by: none`). Use `<module-spec-template>` below.
3. **Composition slice (mandatory for multi-module Feature Specs)**: publish as a sub-issue of the **Feature spec** with labels `composition` and `ready-for-agent`, unassigned, `blocked-by` every participating **Module spec** (locally: `.scratch/<feature-slug>/issues/99-composition.md` with `Kind: composition`, `Status: ready-for-agent`, `Claimed by: none`).

<module-spec-template>

# [module-spec][<module-name>] <concise capability summary>

## Parent Feature Spec

<Parent Feature Spec title and #ref or path> (authoritative source of truth for versioned Interface Contracts `C-xx@vN`).

## Module Ownership & Scope Lock

- **Target module:** `<module-name>`
- **Responsibility:** <one-sentence statement of the behaviour and secrets this module hides>
- **Owned scope (write-permitted root glob):** `<e.g. packages/billing/**>`
- **Public interface entrypoint:** `<e.g. packages/billing/src/index.ts>`
- **Shared scope policy:** `<explicit rule for lockfiles, migrations, or "None: no files outside Owned scope may be modified">`

## Provided Interface Contracts

List every contract version from the parent Feature Spec that this module exposes at its public interface entrypoint (include a concise signature/invariant snapshot for self-contained reading, citing `C-xx@v1` in the parent Feature Spec as authoritative):

- **`C-xx@v1` (`<symbol/operation>`)**: signatures, data shapes, invariants, and declared error modes.

## Consumed Interface Contracts

List every external module contract version this module calls (or `None`):

- **`C-yy@v1` from `<provider-module>` (`<provider-public-entrypoint>`)**: signatures, invariants, and error modes. Test against contract-faithful boundary doubles inside Owned scope; never import `<provider-module>` internal files.

## Module User Stories & Acceptance Criteria

1. As a <caller or actor>, I want <capability behind this module's interface>, so that <outcome>.

- [ ] Specific, observable acceptance criterion 1
- [ ] Specific, observable acceptance criterion 2

## Testing & Verification Seam

- **Primary test seam:** `<Public interface entrypoint>`
- **Verification gate:** passes `/test-module` across all scoped stories, provided contract invariants, declared error modes, and consumed contract fault scenarios.

## Cross-Module Change Escalation

Do not edit files outside **Owned scope** (beyond **Shared scope policy**). If any `Provided` or `Consumed` **Interface contract** needs to change, follow `module-isolation` to file an `interface-change` issue against the target module.

</module-spec-template>

Avoid internal implementation file paths and line numbers inside `<module-spec-template>`: they go stale fast. **Exemption:** always write the durable module root glob for **Owned scope**, the **Public interface entrypoint**, and exact public **Interface contract** type/signature shapes.
