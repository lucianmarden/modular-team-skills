---
name: domain-modeling
description: Build and sharpen a project's domain model. Use when discussing codebase terminology, writing or editing a GLOSSARY.md, or recording or editing an ADR.
---

# Domain Modeling

Actively build and sharpen the project's domain model as you design. This is the *active* discipline: challenging terms, inventing edge-case scenarios, and writing the glossary and decisions down the moment they crystallise. (Merely *reading* `GLOSSARY.md` for vocabulary is not this skill: that's a one-line habit any skill can do. This skill is for when you're changing the model, not just consuming it.)

## File structure and two-tier scoping

Domain docs split into a **global tier** (shared seams and external behaviour) and an optional **module tier** (module-internal concepts hidden under `<module-root>/docs/` inside a module's **Owned scope**):

```
/
├── GLOSSARY.md                        <- global tier: cross-module vocabulary & contract terms only
├── docs/
│   └── adr/                           <- global tier: system-wide, module-partition & seam ADRs
└── packages/ (or src/)
    ├── ordering/                      <- Owned scope of the ordering module
    │   └── docs/
    │       ├── GLOSSARY.md            <- module tier (lazy): internal ordering sub-concepts only
    │       └── adr/                   <- module tier (lazy): internal ordering implementation ADRs
    └── billing/                       <- Owned scope of the billing module
```

If a `GLOSSARY-MAP.md` exists at the root, the repo has multiple [bounded contexts](https://martinfowler.com/bliki/BoundedContext.html) in the DDD sense: each mapped context root (`src/<context>/GLOSSARY.md` and `src/<context>/docs/adr/`) acts as the global tier for that context. When a context encloses multiple sub-modules (`src/<context>/<module>/`), module-tier docs live under `<module-root>/docs/GLOSSARY.md` and `<module-root>/docs/adr/`. When a mapped context root coincides 1:1 with a single module (`<context-root> == <module-root>`, with no nested sub-modules), `src/<context>/GLOSSARY.md` and `src/<context>/docs/adr/` stay context-global seam docs (landed via `docs/<slug>-domain` PRs, never modified on a single-module branch), and the **module tier moves to `<module-root>/docs/internal/GLOSSARY.md` and `<module-root>/docs/internal/adr/`** so internal terms still have a home and never mix with seam docs.

If the module is the **whole repo** (`Owned scope` is `**`), there is only one tier: use root `GLOSSARY.md` and `docs/adr/` directly, on the working branch.

Create files lazily: only when you have something that clears the bar to write. Small modules need neither `<module-root>/docs/GLOSSARY.md` nor `<module-root>/docs/adr/`.

### Global tier vs module tier rules

1. **Global tier (`/GLOSSARY.md` and `/docs/adr/`) owns seams and external behaviour, never module internals.** Record shared business concepts, module-partition trade-offs, and terms appearing in **Interface contracts** (`C-xx@vN`). Never write a single module's internal sub-components, private state-machine terms, or internal implementation decisions into global docs. On GitHub repos that protect the base branch, land global-tier doc edits via a dedicated `docs/<slug>-domain` branch and PR (or alongside the feature's `seam-skeleton` PR), never directly on `main` and never piggybacked onto a single-module PR.
2. **Module tier (`<module-root>/docs/GLOSSARY.md` and `<module-root>/docs/adr/`, or `docs/internal/` in the 1:1 case above) stays strictly inside `Owned scope`.** When working on a single **Module spec** or module-scoped issue:
   - **Read** the global tier first, then overlay **only** the active module's module-tier docs (if present). Never read sibling modules' internal glossaries or internal ADRs.
   - **Write** resolved module-internal terms and module-internal ADRs exclusively in the module tier inside **Owned scope**, so parallel module branches and pull requests never collide on root files. Module-tier definitions refine internal vocabulary and must never redefine or contradict a term in the global `/GLOSSARY.md`.
   - **Separate pure terminology gaps from contract changes.** If work inside a module uncovers a missing shared term that does **not** alter any **Interface contract** (`C-xx@vN`), propose it on a separate lightweight `docs/<slug>-domain` PR rather than editing root `/GLOSSARY.md` on the module branch. Reserve **Interface change requests** (`interface-change`) strictly for actual changes to `Provided` or `Consumed` **Interface contracts** (`C-xx@vN`).

## During the session

### Challenge against the glossary

When the user uses a term that conflicts with the existing language in `GLOSSARY.md`, call it out immediately. "Your glossary defines 'cancellation' as X, but you seem to mean Y. Which is it?"

### Sharpen fuzzy language

When the user uses vague or overloaded terms, propose a precise canonical term. "You're saying 'account': do you mean the Customer or the User? Those are different things."

### Qualify generic nouns

When a generic noun (action, event, status, type) would mean two things in one context, **qualify** it with the concept that owns it: **Message Action**, not **Action**. Across contexts, leave it bare: the context already **qualifies** it.

### Discuss concrete scenarios

When domain relationships are being discussed, stress-test them with specific scenarios. Invent scenarios that probe edge cases and force the user to be precise about the boundaries between concepts.

### Cross-reference with code

When the user states how something works, check whether the code agrees. If you find a contradiction, surface it: "Your code cancels entire Orders, but you just said partial cancellation is possible. Which is right?"

### Update GLOSSARY.md inline

When a term is resolved, update `GLOSSARY.md` right there. Don't batch these up: capture them as they happen. Use the format in [GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md).

`GLOSSARY.md` should be totally devoid of implementation details. Do not treat `GLOSSARY.md` as a spec, a scratch pad, or a repository for implementation decisions. It is a glossary and nothing else.

### Offer ADRs sparingly

Only offer to create an ADR when all three are true:

1. **Hard to reverse**: the cost of changing your mind later is meaningful
2. **Surprising without context**: a future reader will wonder "why did they do it this way?"
3. **The result of a real trade-off**: there were genuine alternatives and you picked one for specific reasons

If any of the three is missing, skip the ADR. Use the format in [ADR-FORMAT.md](./ADR-FORMAT.md).
