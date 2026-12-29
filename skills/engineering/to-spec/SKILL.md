---
name: to-spec
description: "Turn the current conversation, a tracker issue or a cleared wayfinder map into a spec with user stories, module partition, and versioned inter-module interface contracts, then publish it to the project issue tracker."
disable-model-invocation: true
---

This skill takes the current conversation context (or a tracker issue or cleared `wayfinder:map` passed as an argument) and codebase understanding and produces a spec. Don't interview the user: the decisions were settled upstream, so synthesize what you already know.

The issue tracker and triage label vocabulary should have been provided to you. If not, or if its doc lacks an operation a skill names or a script it calls, tell the user to run `/setup-matt-pocock-skills`.

## Process

1. If the user passed a `wayfinder:map` reference, read the map's `## Decisions so far` and fetch each linked closed decision ticket so none of the settled detail is lost. If they passed any other issue or a PR, read its full body and comments (for a PR, the diff too) as input. Explore the repo to understand the current state of the codebase, if you haven't already. Use the project's domain glossary vocabulary throughout the spec, and respect any ADRs in the area you're touching.

2. Sketch out the module partition, any inter-module **Interface contracts** (`C-01@v1`, ...), and the seams at which you're going to test the feature. Prefer keeping cohesive work inside a single deep module; existing seams should be preferred to new ones, at the highest point possible. When multiple modules participate, verify that their **Owned scope** root globs are disjoint, dependencies form a strict DAG, and composition-root wiring is explicitly accounted for.

Check with the user that the module partition, interface contracts, and test seams match their expectations. If the spec has a single module and clearly will not fit one reviewable PR, also propose how to split it into **Parts** (tracker doc).

3. Write the spec using the template below, then publish it to the project issue tracker as a **top-level root delivery issue** (if synthesized from a `wayfinder:map` issue `#<map>`, do **not** attach `--parent <map>` so the map's sub-issue list stays pure to `wayfinder:*` decision tickets; instead, record `Derived from #<map>` at the top of the spec body, post a comment linking the new spec on `#<map>`, and ask the user whether to close `#<map>` now or keep `#<map>` open to derive additional phased specs):
   - **Single-module spec** (only one module in `Module Partition & Ownership`): apply the `ready-for-agent` triage label (unassigned for agile pull), plus `module:<name>` in a repo with more than one module (locally: `Kind: spec`), and tell the user they can proceed to `/to-tickets` or `/implement`. If the user approved **Parts**, publish one such spec per part, in order. Each says what the other parts deliver under `Out of Scope`.
   - **Multi-module Feature Spec** (more than one module in `Module Partition & Ownership`): apply the `feature-spec` structural label (locally: `Kind: feature-spec`) and do **not** apply `ready-for-agent` (so agents never grab the multi-module parent directly). Tell the user to run `/to-module-specs` next to publish independent, unassigned **Module specs** into the agile pull pool.

If the source was any other issue or a PR, also record `Derived from #<source>` at the top of the spec body. Once the spec is published:

- **Issue**: make the spec (with **Parts**, the last one) block every issue that the source was blocking, comment on the source that the spec replaces it, with a link, then close it. Do not wait for a merge: the spec tracks the work now.
- **PR**: comment a link to the spec, and ask the user whether to close the PR. Never close it unasked.

<spec-template>

## Problem Statement

The problem that the user is facing, from the user's perspective.

## Solution

The solution to the problem, from the user's perspective.

## User Stories

A numbered list of user stories, each in the format of:

1. As an <actor>, I want a <feature>, so that <benefit>

<user-story-example>
1. As a mobile bank customer, I want to see balance on my accounts, so that I can make better informed decisions about my spending
</user-story-example>

Cover every actor and every distinct behaviour that was settled, including the error and edge cases that matter. Write one story per behaviour: each one becomes work to build and to verify, so don't pad the list with restatements or with behaviour nobody asked for.

## Module Partition & Ownership

List every module touched or introduced by this spec. Dependencies must form a strict DAG (no circular dependencies), and **Owned scope** root globs must not overlap. Also state where top-level composition-root wiring (DI, routing, startup, real cross-module E2E wiring) lives.

| Module | Responsibility | Owned Scope (Root Glob) | Public Interface Entrypoint | Allowed Module Dependencies |
| :--- | :--- | :--- | :--- | :--- |
| `<module-a>` | ... | `packages/module-a/**` | `packages/module-a/src/index.ts` | `<module-b>` (`C-01@v1`) |

- **Shared scope policy:** rules for repo-wide files such as lockfiles or migrations (or `None`).
- **Composition root:** the wiring paths, and the host module that owns them, or `Composition slice` if none does. A multi-module spec always ends with a closing `Composition slice`, even when a host module owns the wiring. (`None` for a single-module spec.)

## Inter-Module Interface Contracts

Authoritative single source of truth for every cross-module seam. If this spec touches only a single module, write `None (single-module change)`. Otherwise assign each seam a stable versioned ID (`C-01@v1`, `C-02@v1`, ...):

### `C-01@v1`: `<provider-module>` -> consumed by `<consumer-module(s)>`

- **Public entrypoint:** `<provider public entrypoint>`
- **Signatures & data shapes:** exact public function/method/type definitions
- **Invariants, preconditions & postconditions:** what callers guarantee and what the provider guarantees
- **Declared error modes:** explicit domain errors callers must handle

## Implementation Decisions

A list of implementation decisions that were made. This can include:

- Technical clarifications from the developer
- Architectural decisions
- Schema changes
- Specific interactions

Leave out internal implementation file paths, line numbers, or internal code snippets: they go stale quickly.

Exceptions:
1. Durable module root globs (`Owned Scope`), declared `Public Interface Entrypoints`, and public `Inter-Module Interface Contracts` (`C-xx@vN`) above are always written out, because other modules build against them.
2. If a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it within the relevant decision and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.

## Testing Decisions

A list of testing decisions that were made. Include:

- A description of what makes a good test (only test external behavior through public interfaces, not implementation details)
- Which module seams will be tested and how consumed contracts are doubled during isolated module builds
- Prior art for the tests (i.e. similar types of tests in the codebase)

## Out of Scope

A description of the things that are out of scope for this spec.

## Further Notes

Any further notes about the feature.

</spec-template>
