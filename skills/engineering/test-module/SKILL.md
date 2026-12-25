---
name: test-module
description: "Verify a module's implementation against its Module Spec and versioned interface contracts through black-box functional, invariant, error-mode, and boundary-fault tests at its public entrypoint. Use when closing out a Module Spec or module-acceptance ticket, or when the user asks to verify or acceptance-test a module against its spec."
---

# Test Module

Independently verify that a module's implementation satisfies its functional design and **Interface contracts** through its public entrypoint, eliminating author blind spots left by slice-by-slice TDD.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`.

Always invoke this skill from a top-level session or top-level `/implement-spec` orchestrator, never from inside a nested implementer subagent.

## Modes

Pick the mode that matches the target work item before doing anything else:

- **`module` mode (default)**: used when the target is an unsplit **Module spec** (or single-module spec) or a closing `[module-acceptance]` ticket. Verifies the **entire** **Module spec** and every `Provided` and `Consumed` **Interface contract** (`C-xx@vN`, read from the authoritative parent **Feature spec**).
- **`ticket` mode**: used only when explicitly invoked on a partial slice ticket while sibling slices of the same **Module spec** remain open. Verifies **only** that ticket's acceptance criteria, the `Contracts touched` it declares, and existing test suite green status. Do not write tests for unbuilt sibling tickets.

## Process

### 1. Gather authoritative contract truth

Fetch the target **Module spec** (walking up from the ticket's parent if needed) and the parent **Feature spec** (if one exists) to resolve the latest approved contract versions (`C-xx@vN`). Identify:

- `Target module`, `Owned scope`, `Shared scope policy`, and `Public interface entrypoint`
- Scoped user stories and acceptance criteria (all of them in `module` mode; current ticket only in `ticket` mode)
- `Provided` and `Consumed` **Interface contracts** (`C-xx@vN`)

### 2. Dispatch a fresh-context black-box verifier subagent

Spawn a verifier subagent started with a **fresh context window**. The verifier subagent **writes and runs tests only; it must never edit production implementation files**.

Give the verifier subagent this strict two-stage procedure:

#### Stage A: Blind verification matrix (before reading internals)

Read **only** the global `GLOSSARY.md` at the repo root (or the enclosing bounded-context glossary via `GLOSSARY-MAP.md`), the **Module spec** (and parent **Feature spec** contracts `C-xx@vN`), the module's `Public interface entrypoint` file (for exported symbol/type names), and the repo's test runner configuration. **Do not open internal implementation files, `<module-root>/docs/GLOSSARY.md`, or `<module-root>/docs/adr/` in Stage A** so the matrix derives strictly from external contract obligations and functional design rather than module-internal decisions.

Write a verification matrix Markdown file to the OS temporary directory (`$TMPDIR`, `/tmp`, or `%TEMP%`, outside the repo worktree) covering four dimensions:

1. **Functional stories & edge boundaries**: every scoped user story, state transition, and boundary input.
2. **Provided contract invariants**: preconditions, postconditions, return shapes, and state invariants for each provided `C-xx@vN`.
3. **Declared error modes**: invalid inputs and conflicting states that must produce each contract's specified domain error rather than an unhandled failure.
4. **Consumed contract fault handling**: scenarios where contract-faithful boundary doubles for consumed `C-xx@vN` return boundary values or declared upstream errors.

Stage A is complete only once this matrix file exists on disk.

#### Stage B: Audit, author black-box tests, and execute

Call the Skill tool twice, for "module-isolation" and "tdd". From `tdd`, apply **only** `What a good test is` and `Anti-patterns` (tautological assertions, implementation coupling, mock drift); `tdd`'s red-green loop rules do not apply to post-implementation verification, and the module's `Public interface entrypoint` serves as the pre-agreed seam.

1. Audit existing tests inside **Owned scope** against the Stage A matrix (you may inspect existing test setup and `<module-root>/docs/` in Stage B to follow test harness conventions, without dropping or weakening any Stage A matrix item). Flag tautological assertions, tests reaching past the public entrypoint into private internals, and boundary mocks that drift from `Consumed` **Interface contracts**.
2. Author missing black-box tests strictly inside **Owned scope**, exercising the module exclusively through its `Public interface entrypoint` and contract-faithful doubles.
3. Run the module's test suite and typechecker, plus any existing cross-module test check required by `module-isolation`.
4. Verify with `git diff --name-only --merge-base <base>` and `git ls-files --others --exclude-standard` that only test files inside **Owned scope** were added or modified. Return the matrix path, test files touched, command outputs, and per-item pass/fail results.

### 3. Act on the verdict (never weaken spec-faithful assertions)

Never delete, skip, or weaken a spec-derived test assertion to make broken code pass.

- **All verification tests and typechecks pass**:
  - Inside `/implement` or `/implement-spec`: commit the new/updated acceptance tests in their own commit (`test(<module>): module acceptance`) **before** running `code-review` so the review diff includes them. When closing out a `[module-acceptance]` ticket or an unsplit **Module spec** after `code-review` passes, follow the tracker's two-tier close-out (close any `[module-acceptance]` child ticket immediately; on GitHub/GitLab mark the module PR/MR ready with `Closes #<module-spec>` so merging closes the **Module spec** and unblocks downstream **Composition slice** work, or close the **Module spec** directly in offline `.scratch/` mode).
  - When invoked standalone by the user: report the four-dimensional coverage summary and leave the passing tests ready to commit (or commit if asked).
- **One or more verification tests fail**: classify each failure into one of three buckets:
  1. **Module implementation defect**: behavior inside **Owned scope** violates the spec or contract.
     - Inside `/implement`: fix the production implementation inside **Owned scope** until green, then proceed.
     - Inside `/implement-spec`: dispatch a fresh implementer subagent inside **Owned scope** to make the failing acceptance tests green, then re-verify.
     - Standalone `/test-module`: **do not commit failing red tests onto a shared branch**. Keep them uncommitted (or on a separate `test-module/<module>` branch if requested), output the defect report, and offer to file a module-scoped bug issue on the **Issue tracker**.
  2. **Cross-module contract gap or mismatch**: satisfying the design requires changing a `Provided` or `Consumed` **Interface contract**. Follow `module-isolation` to file an **Interface change request** (`interface-change`) without touching external modules.
  3. **Spec ambiguity**: the **Module spec** or contract leaves two valid interpretations open. Stop and escalate the exact ambiguity to the user rather than forcing arbitrary code changes.
