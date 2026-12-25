---
name: grill-with-docs
description: A relentless interview to sharpen a feature plan or Module Spec, settle deep module seams and interface contracts, and update global or module-scoped ADRs and glossaries as we go.
disable-model-invocation: true
---

Call the Skill tool three times, for "grilling", "domain-modeling", and "codebase-design".

Match the interview and documentation scope to what the user pointed you at:

1. **Global or feature-level planning (no single `Module spec` target)**:
   - On GitHub repos where the base branch is PR-gated, check out a `docs/<slug>-domain` branch before writing files and deliver global doc updates via a lightweight docs PR targeting the base branch, never committing directly onto `main`.
   - Settle whether the work fits cleanly inside a single existing deep module (preferred whenever cohesive) or genuinely spans multiple modules.
   - When multiple modules participate, settle each module's single responsibility, disjoint **Owned scope** root glob, acyclic dependency direction, composition-root ownership, and the exact **Interface contracts** (public entrypoint, signatures and data shapes, invariants, and declared error modes) at every cross-module seam.
   - Write resolved cross-module vocabulary and system-level ADRs to the **global tier** (root `GLOSSARY.md` and `docs/adr/`, or the mapped bounded-context root). Keep module-internal implementation choices out of global docs.

2. **Module-scoped planning (pointed at an existing `Module spec` or single module's `Owned scope` `<module-root>/**`)**:
   - **Claim and branch guard**: if pointed at an open **Module spec** on a configured tracker, run the tracker doc's **Claim** (hard-stop if another teammate holds it) and **Get the branch** for its **Module integration branch** before writing any module docs to disk. Commit and push the docs when the session ends.
   - Treat the module's **Owned scope** and its `Provided` and `Consumed` **Interface contracts** (`C-xx@vN` in the parent **Feature spec**) as fixed external constraints. Read global `GLOSSARY.md` and `docs/adr/` first, then the module-tier docs if present (never sibling modules' internal docs).
   - Interrogate the module's internal deep-module decomposition, internal sub-seams, state transitions, failure handling, and edge cases (ideal before slicing a large module with `/to-tickets`).
   - Write resolved module-internal vocabulary and internal implementation ADRs lazily to the **module tier** (`domain-modeling` gives the paths), strictly inside **Owned scope**; never modify global-tier docs from a module branch.
   - If the interview uncovers a defect in an external **Interface contract** (`C-xx@vN`), do not rewrite the contract locally: call the Skill tool with "module-isolation" to file an `interface-change` issue against the seam. (If a pure shared term is missing with no contract change, note it for a separate `docs/<slug>-domain` PR rather than filing an `interface-change` issue.)
