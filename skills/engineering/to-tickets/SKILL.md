---
name: to-tickets
description: Break a single-module spec, Module Spec, or conversation into module-scoped tracer-bullet tickets plus a closing module-acceptance ticket, each declaring its blocking edges, published to the configured tracker.
disable-model-invocation: true
---

# To Tickets

Break a single-module plan, spec, **Module spec**, or conversation into a set of **tickets**: tracer-bullet vertical slices inside one module's **Owned scope**, each declaring the tickets that **block** it, followed by a closing `[module-acceptance]` ticket when slicing a **Module spec** or single-module spec.

The issue tracker and triage label vocabulary should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`.

## Process

### 1. Gather context and guard against multi-module Feature Specs

Work from whatever is already in the conversation context. If the user passes a reference (a spec path, an issue number or URL) as an argument, fetch it and read its full body, labels, assignees, and comments.

- **Multi-module guard**: if the referenced issue carries the `feature-spec` label or lists more than one module in `Module Partition & Ownership`, **hard-stop** and tell the user to run `/to-module-specs` first so each module gets its own self-contained **Module spec** in the agile pull pool.
- **Claim check**: if the source is any open issue or spec file on the tracker, run the tracker doc's **Claim** on it first. Hard-stop if another developer already holds it.
- **Existing tickets**: list the source's sub-issues, open and closed, and read them. If it was sliced before, propose only what is missing and never publish a duplicate slice or a second `[module-acceptance]` ticket.

### 2. Explore the codebase (optional)

If you have not already explored the codebase, do so to understand the current state of the code inside the target module's **Owned scope**. Ticket titles and descriptions should use the project's domain glossary vocabulary (global `GLOSSARY.md` plus `<module-root>/docs/GLOSSARY.md` if present), and respect global and module-tier ADRs (`docs/adr/` and `<module-root>/docs/adr/`).

Look for opportunities to prefactor the code inside **Owned scope** to make the implementation easier. "Make the change easy, then make the easy change."

### 3. Draft module-scoped vertical slices

Break the work into **tracer bullet** tickets strictly confined to the target module's **Owned scope** (plus any allowed **Shared scope policy**).

<vertical-slice-rules>

- Every ticket owns files inside one single module's **Owned scope** (never edit peer modules; consume external modules strictly through their frozen `Consumed` **Interface contracts** `C-xx@vN`)
- Each slice cuts a narrow but complete path through the module's internal layers up to its **Public interface entrypoint**: vertical within the module, not a horizontal layer-only task
- A completed slice is verifiable on its own through the module's public seam
- Each slice is sized to fit in a single fresh context window
- Any prefactoring inside **Owned scope** should be done first
- When slicing a **Module spec** or a single-module spec, append one final `[module-acceptance] Verify <module-name> against spec` ticket blocked by every implementation slice ticket in that module; resolving that final ticket runs `/test-module` in `module` mode and takes the module PR through the tracker doc's **Ready gate**, so merging it closes the parent spec

</vertical-slice-rules>

Give each ticket its **blocking edges**: the other tickets that must complete before it can start. A ticket with no blockers can start immediately.

**Wide refactors within a module are the exception to vertical slicing.** When one mechanical change fans across an entire module so no vertical slice can land green alone, sequence it as **expand-contract**: expand (add the new form beside the old), migrate call sites in batches, then contract (delete the old form).

### 4. Quiz the user

Present the proposed breakdown as a numbered list. For each ticket, show:

- **Title**: short descriptive name
- **Target module & Owned scope**: module name and root glob
- **Contracts touched**: relevant `C-xx@vN` IDs (or `Internal only`)
- **Blocked by**: which other tickets (if any) must complete first
- **What it delivers**: the observable behaviour this ticket makes work

Ask the user:

- Does the granularity feel right? (too coarse / too fine)
- Are the blocking edges correct: does each ticket only depend on tickets that genuinely gate it?
- Should any tickets be merged or split further?

Iterate until the user approves the breakdown.

If the breakdown clearly will not fit one reviewable PR, say so and propose delivering the spec in **Parts** (tracker doc). When the user approves, do this before you publish any ticket:

1. Publish the next part, unassigned: a copy of this spec with only the stories, criteria and `Provided` contracts that move. A slice that already has a ticket stays here. The new part is blocked by this spec, and it blocks everything this spec was blocking.
2. Narrow this spec to what is left, and update the `<n>/<total>` titles and any `Part:` lines of all the module's parts.
3. Go on with the tickets of this spec only. The next part gets its own `/to-tickets` run.

### 5. Publish the tickets to the configured tracker

Publish the approved tickets. **How** depends on the tracker `/setup-matt-pocock-skills` configured; the tickets are the same either way, only the shape of the blocking edges changes:

- **Local files** -> write one file per ticket under `.scratch/<feature-slug>/modules/<module-name>/issues/<NN>-<slug>.md` when slicing a **Module spec** (or `.scratch/<feature-slug>/issues/<NN>-<slug>.md` for a standalone single-module feature), numbered from `01` in dependency order (blockers first), propagating `Claimed by:` from the parent **Module spec**. Use the per-ticket file template below: one ticket per file, never a single combined file.
- **A real issue tracker (GitHub, or one described under "Other")** -> publish one issue per ticket in dependency order (blockers first) so each ticket's blocking edges can reference real identifiers. Use the platform's native blocking relationship where it has one; otherwise set each ticket's "Blocked by" to the blocking issues. If the source was an existing issue, make each ticket its sub-issue and assign it to yourself (tracker doc's **Claim**, cascade step). A spec and its children always share one holder; to hand the work to someone else, **Release** the whole spec. Apply the `ready-for-agent` triage label unless instructed otherwise, plus the parent's `module:<name>` label.

Work the **frontier**: any ticket whose blockers are all done. For a purely linear chain that means top to bottom.

Don't close or modify any parent issue, except to narrow it for **Parts** in step 4.

<local-ticket-template>

# <NN>: <Ticket title>

**Kind:** ticket
**Parent:** <path to the parent spec>
**Status:** ready-for-agent
**Claimed by:** <owner-or-none>
**Target module:** `<module-name>`
**Owned scope:** `<module-root-glob>`
**Contracts touched:** `<C-xx@vN or None>`
**Blocked by:** paths (relative to `.scratch/<feature-slug>/`) of the tickets that gate this one, or `none`

**What to build:** the observable behaviour this ticket makes work behind the module's public interface, not a layer-by-layer implementation list.

- [ ] Acceptance criterion 1
- [ ] Acceptance criterion 2

</local-ticket-template>

<issue-template>

## Parent (optional)

The parent issue's title followed by its reference on the tracker.

## Module Scope

- **Target module:** `<module-name>`
- **Owned scope:** `<module-root-glob>`
- **Contracts touched:** `<C-xx@vN or None>`

## What to build

The observable behaviour this ticket makes work behind the module's public interface, not layer-by-layer implementation.

## Acceptance criteria

- [ ] Criterion 1
- [ ] Criterion 2

## Blocked by

- A reference to each blocking ticket, or "None (can start immediately)". Omit this section when blockers were set as native edges.

</issue-template>

In either form, avoid internal implementation file paths, line numbers, or internal code snippets: they go stale fast. Exceptions: (1) always include the durable module root glob in **Owned scope** and any `C-xx@vN` **Contracts touched** references; (2) if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it and note briefly that it came from a prototype, trimmed to the decision-rich parts.
