---
name: test-module
description: "Verify a module's implementation against its Module Spec and versioned interface contracts through black-box functional, invariant, error-mode, and boundary-fault tests at its public entrypoint. Use when closing out a Module Spec or module-acceptance ticket, or when the user asks to verify or acceptance-test a module against its spec."
---

# Test Module

Independently verify that a module's implementation satisfies its functional design and **Interface contracts** through its public entrypoint, eliminating author blind spots left by slice-by-slice TDD.

The issue tracker should have been provided to you. If not, or if its doc lacks an operation a skill names or a script it calls, tell the user to run `/setup-matt-pocock-skills`.

## Modes

Pick the mode that matches the target work item before doing anything else:

- **`module` mode (default)**: used when the target is an unsplit **Module spec** (or single-module spec) or a closing `[module-acceptance]` ticket. Verifies the **entire** **Module spec** and every `Provided` and `Consumed` **Interface contract** (`C-xx@vN`, read from the authoritative parent **Feature spec**). When the spec is one of several **parts** of its module, that means what this part lists, not what a later part delivers. The acceptance tests of earlier parts stay in the suite and must keep passing.
- **`ticket` mode**: used only when explicitly invoked on a partial slice ticket while sibling slices of the same **Module spec** remain open. Verifies **only** that ticket's acceptance criteria, the `Contracts touched` it declares, and existing test suite green status. Do not write tests for unbuilt sibling tickets.

## Process

### 1. Gather authoritative contract truth

Fetch the target **Module spec** (walking up from the ticket's parent if needed) and the parent **Feature spec** (if one exists) to resolve the contract versions (`C-xx@vN`) this module is built against: the ones its **Module spec** names, plus any newer version its tickets, `contract-impl` children or approved ICRs brought in. A newer version in the **Feature spec** alone does not apply to this module yet. Identify:

- `Target module`, `Owned scope`, `Shared scope policy`, and `Public interface entrypoint`
- Scoped user stories and acceptance criteria (all of them in `module` mode; current ticket only in `ticket` mode)
- `Provided` and `Consumed` **Interface contracts** (`C-xx@vN`)

### 2. Dispatch a fresh-context black-box verifier subagent

Spawn a verifier subagent started with a **fresh context window**. The verifier subagent **writes and runs tests only; it must never edit production implementation files**.

Give the verifier subagent this strict two-stage procedure:

#### Stage A: Blind verification matrix (before reading internals)

Read **only** the global-tier domain docs (root `GLOSSARY.md` and `docs/adr/`, or the enclosing bounded context's via `GLOSSARY-MAP.md`), the **Module spec** (and parent **Feature spec** contracts `C-xx@vN`), the module's `Public interface entrypoint` file (for exported symbol/type names), and the repo's test runner configuration. **Do not open internal implementation files or module-tier domain docs in Stage A** so the matrix derives strictly from external contract obligations and functional design rather than module-internal decisions.

Write a verification matrix Markdown file to the OS temporary directory (`$TMPDIR`, `/tmp`, or `%TEMP%`, outside the repo worktree) covering four dimensions:

1. **Functional stories & edge boundaries**: every scoped user story, state transition, and boundary input.
2. **Provided contract invariants**: preconditions, postconditions, return shapes, and state invariants for each provided `C-xx@vN`.
3. **Declared error modes**: invalid inputs and conflicting states that must produce each contract's specified domain error rather than an unhandled failure.
4. **Consumed contract fault handling**: scenarios where contract-faithful boundary doubles for consumed `C-xx@vN` return boundary values or declared upstream errors.

Stage A is complete only once this matrix file exists on disk.

#### Stage B: Audit, author black-box tests, and execute

Call the Skill tool twice, for "module-isolation" and "tdd". From `tdd`, apply **only** `What a good test is` and `Anti-patterns` (tautological assertions, implementation coupling, mock drift); `tdd`'s red-green loop rules do not apply to post-implementation verification, and the module's `Public interface entrypoint` serves as the pre-agreed seam.

1. Audit existing tests inside **Owned scope** against the Stage A matrix (you may inspect existing test setup and module-tier docs in Stage B to follow test harness conventions, without dropping or weakening any Stage A matrix item). Flag tautological assertions, tests reaching past the public entrypoint into private internals, and boundary mocks that drift from `Consumed` **Interface contracts**.
2. Author missing black-box tests strictly inside **Owned scope**, exercising the module exclusively through its `Public interface entrypoint` and contract-faithful doubles.
3. Run the module's test suite and typechecker, plus any existing cross-module test check required by `module-isolation`.
4. Verify with `module-isolation`'s scope check that only test files inside **Owned scope** were added or modified. Return the matrix path, test files touched, command outputs, and per-item pass/fail results.

### 3. Act on the verdict (never weaken spec-faithful assertions)

Never delete, skip, or weaken a spec-derived test assertion to make broken code pass.

- **All verification tests and typechecks pass**:
  - Inside `/implement` or `/implement-spec`: commit the new/updated acceptance tests in their own commit (`test(<module>): module acceptance`) **before** running `change-review` so the review diff includes them. The calling skill then takes the module through the tracker doc's **Ready gate**.
  - When invoked standalone by the user: report the four-dimensional coverage summary and leave the passing tests ready to commit (or commit if asked).
- **One or more verification tests fail**: classify each failure into one of three buckets:
  1. **Module implementation defect**: behavior inside **Owned scope** violates the spec or contract.
     - Inside `/implement`: fix the production implementation inside **Owned scope** until green, then proceed.
     - Inside `/implement-spec`: dispatch a fresh implementer subagent inside **Owned scope** to make the failing acceptance tests green, then re-verify.
     - Standalone `/test-module`: **do not commit failing red tests onto a shared branch**. Keep them uncommitted (or on a separate `test-module/<module>` branch if requested), output the defect report, and offer to file a module-scoped bug issue on the **Issue tracker**.
  2. **Cross-module contract gap or mismatch**: satisfying the design requires changing a `Provided` or `Consumed` **Interface contract**. Follow `module-isolation` to file an **Interface change request** (`interface-change`) without touching external modules.
  3. **Spec ambiguity**: the **Module spec** or contract leaves two valid interpretations open. Stop and escalate the exact ambiguity to the user rather than forcing arbitrary code changes.
