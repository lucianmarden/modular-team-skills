## What it does

`test-module` verifies whether a module's implementation actually satisfies its Module Spec and versioned **interface contracts** by authoring and executing black-box tests through the module's **public interface entrypoint**.

It derives its verification matrix in a fresh [context window](https://www.aihero.dev/ai-coding-dictionary/context-window) *before* reading any internal implementation file, and the verifier [subagent](https://www.aihero.dev/ai-coding-dictionary/subagent) writes only tests, never production code. That separation breaks the author blind spot of slice-by-slice [tdd](https://aihero.dev/skills-tdd), where the same [agent](https://www.aihero.dev/ai-coding-dictionary/agent) that misunderstood an invariant writes a test encoding the same misunderstanding.

## When to reach for it

Type `/test-module`, or let [implement](https://aihero.dev/skills-implement) and [implement-spec](https://aihero.dev/skills-implement-spec) invoke it automatically when closing out a Module Spec or a final `[module-acceptance]` [ticket](https://www.aihero.dev/ai-coding-dictionary/ticket).

| Situation | Mode or skill |
| --- | --- |
| All slices of a Module Spec are built and you want full functional and contract verification | `/test-module` (`module` mode, the default) |
| You want an independent black-box check on a single partial ticket while sibling tickets remain unbuilt | `/test-module` (`ticket` mode, scoped strictly to that ticket) |
| Writing new feature slices red-green one behaviour at a time | [tdd](https://aihero.dev/skills-tdd) |
| Reviewing a diff for coding standards, spec compliance and defects | [change-review](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/change-review.md) |

## Prerequisites

`test-module` fetches the target Module Spec and authoritative Feature Spec contract versions from the tracker configured by [setup-matt-pocock-skills](https://aihero.dev/skills-setup-matt-pocock-skills), and runs the repository's existing test runner and typechecker.

## Blind matrix before black-box execution

The verifier runs in two gated stages so implementation details cannot bias what gets tested:

1. **Stage A (blind matrix)**: reading only the global `GLOSSARY.md` and `docs/adr/` (never a module's internal glossary or ADRs), the Module Spec, the Feature Spec contracts (`C-xx@vN`), and the public entrypoint signatures, the verifier writes a four-dimensional test matrix to a temporary file covering functional user stories, provided contract invariants, declared error modes, and consumed contract boundary faults.
2. **Stage B (audit and execution)**: operating under [module-isolation](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/module-isolation.md), the verifier audits existing tests for tautological assertions, internal coupling, and mock drift, adds missing black-box tests through the public entrypoint, and executes the suite.

## Common questions

**Why doesn't `/implement` run full-module verification after every intermediate ticket?**

When [to-tickets](https://aihero.dev/skills-to-tickets) splits a Module Spec into four vertical slices, ticket `01` deliberately leaves slices `02` through `04` unbuilt. Testing the whole Module Spec on ticket `01` would fail on those unbuilt slices and push the agent to implement sibling tickets out of turn. Instead, `to-tickets` appends a final `[module-acceptance]` ticket blocked by every slice, and `module` mode runs there once the module is complete.

**The module is delivered in several parts. What gets verified?**

Each part is verified against the stories and contracts in its own Module Spec. The acceptance tests of earlier parts stay in the suite, so they still guard what has already shipped.

**What happens if I run `/test-module` standalone and it finds failing cases?**

It never weakens a spec-derived assertion, and in standalone runs it never commits failing red tests onto a shared branch. Each failure is classified as a module implementation defect (reported with a repro or filed as a module bug), a cross-module contract gap (routed to an `interface-change` issue), or a [spec](https://www.aihero.dev/ai-coding-dictionary/spec) ambiguity escalated back to you.

## It's working if

- A four-dimensional verification matrix file lands in the OS temp directory before any private module implementation file is opened.
- Every added test imports only the module's declared public interface entrypoint and stays inside the module's owned scope.
- Declared contract error modes and upstream boundary faults are exercised explicitly alongside happy-path stories.
- Passing module-mode verification inside a build flow commits the acceptance tests before [change-review](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/change-review.md) runs, letting the module PR move from Draft to Ready (`Closes #<module-spec>`).

## Where it fits

`test-module` sits between [tdd](https://aihero.dev/skills-tdd) (author-driven red-green micro-cycles) and [change-review](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/change-review.md) (static diff audit) at the close of a module build in [implement](https://aihero.dev/skills-implement) and [implement-spec](https://aihero.dev/skills-implement-spec). Once it and `change-review` pass, [pr](https://aihero.dev/skills-pr) marks the module PR ready for review, and merging that PR closes the Module Spec to unblock the downstream Composition slice emitted by [to-module-specs](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/to-module-specs.md). See [ask-matt](https://aihero.dev/skills-ask-matt) for the complete flow map.
