# Interface Change Request (ICR) Templates

Use the template matching the repository's configured issue tracker (`docs/agents/issue-tracker.md`).

Never apply `ready-for-agent` to an ICR issue. Apply `interface-change` and `needs-triage`.

## Remote Issue Tracker Template (GitHub / GitLab / Linear)

**Title:** `[interface-change][<target-module>] <concise summary of requested contract change>`

```markdown
## Contract & Routing

- **Parent Feature Spec:** <title and #ref>
- **Contract ID & Current Version:** `<C-xx@vN>` (or `NEW` if proposing a new seam)
- **Requester Module & Ticket:** `<requester-module>` (<ticket title and #ref>)
- **Target Module & Module Spec:** `<target-module>` (<module spec title and #ref; mention @assignee if currently claimed>)

## Why Internal Changes Are Insufficient

Explain concretely why `<requester-module>` cannot satisfy its specification purely inside its own Owned scope (`<requester-glob>`) under `<C-xx@vN>`.

## Contract Diff

### Current Contract (`<C-xx@vN>`)

```<lang>
// Existing entrypoint signature, data shapes, invariants, and error modes
```

### Proposed Contract (`<C-xx@v(N+1)>`)

```<lang>
// Proposed entrypoint signature, data shapes, invariants, and error modes
```

## Compatibility & Blast Radius

- **Change kind:** additive (backward-compatible) / breaking
- **Other consumer modules affected:** list every module consuming `<C-xx>` in the Feature Spec

## Proposed Target Module Acceptance Criteria

- [ ] Bump `<C-xx>` to `v(N+1)` in the parent Feature Spec upon triage approval
- [ ] Update `<target-module>` public entrypoint (`<entrypoint-path>`) to satisfy `<C-xx@v(N+1)>`
- [ ] Verify `<target-module>` contract tests pass at the public entrypoint
```

## Local Markdown Template (`.scratch/`)

Write to `.scratch/<feature-slug>/modules/<target-module>/issues/icr-<NN>-<slug>.md` in the main checkout:

```markdown
# ICR-<NN>: [interface-change][<target-module>] <concise summary>

**Kind:** interface-change
**Status:** needs-triage
**Claimed by:** none
**Contract:** `<C-xx@vN>` -> `<C-xx@v(N+1)>`
**Requester:** `<requester-module>` (`<requester-ticket-path>`)
**Target module:** `<target-module>` (`.scratch/<feature-slug>/modules/<target-module>/spec.md`)

## Why Internal Changes Are Insufficient

Explain why `<requester-module>` cannot resolve this inside its Owned scope.

## Current vs Proposed Contract

- **Current (`<C-xx@vN>`):** ...
- **Proposed (`<C-xx@v(N+1)>`):** ...

## Compatibility & Blast Radius

- **Change kind:** additive / breaking
- **Affected consumers:** ...

## Target Module Acceptance Criteria

- [ ] Update `<C-xx>` to `v(N+1)` in `.scratch/<feature-slug>/spec.md`
- [ ] Implement `<C-xx@v(N+1)>` inside `<target-module>` Owned scope and pass contract tests
```
