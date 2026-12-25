# Domain Docs

How the engineering skills should consume this repo's domain documentation when exploring the codebase.

## Before exploring, read these

Domain documentation has two tiers: a **global tier** for cross-module vocabulary and seam contracts, and an optional **module tier** hidden inside each module's `Owned scope`.

- **Global tier (`/GLOSSARY.md` and `/docs/adr/`)**: always read `/GLOSSARY.md` at the repo root (or the relevant context's glossary via `/GLOSSARY-MAP.md` in multi-context repos) plus root `docs/adr/` files touching the area. Global docs define external capabilities, module boundaries, and inter-module interface contract terms, never internal module implementation mechanics. When editing global docs on a PR-backed repo, land them via a dedicated `docs/<slug>-domain` PR (or alongside `seam-skeleton`), never on a single-module PR.
- **Module tier (`<module-root>/docs/GLOSSARY.md` and `<module-root>/docs/adr/`)**. Two special cases: when a `GLOSSARY-MAP.md` context root is also a single module's root, the module tier is `<module-root>/docs/internal/GLOSSARY.md` and `<module-root>/docs/internal/adr/`, because the context's own `GLOSSARY.md` and `docs/adr/` are seam docs; when one module is the whole repo, there is no module tier and the root docs are in scope.
  - When working **inside one module's `Owned scope`** (`<module-root>/**`), also read its module-tier docs if they exist, and write any new module-internal terms or internal ADRs only there. Never read sibling modules' module-tier docs.
  - When planning **across modules** or deriving **black-box acceptance matrices** (Stage A of `/test-module`), read **only** the global tier so verification tests external contracts and functional design rather than private module internals.

If any of these files don't exist, **proceed silently**. Don't flag their absence; don't suggest creating them upfront. The `/domain-modeling` skill (reached via `/grill-with-docs` and `/improve-codebase-architecture`) creates them lazily when terms or decisions actually get resolved.

## File structure

Single-context modular repo (most repos):

```
/
├── GLOSSARY.md                        <- global tier: shared domain & contract vocabulary
├── docs/adr/                          <- global tier: system-wide & cross-module seam decisions
└── packages/ (or src/)
    ├── ordering/                      <- ordering module Owned scope
    │   └── docs/
    │       ├── GLOSSARY.md            <- module tier (lazy): internal ordering sub-concepts
    │       └── adr/                   <- module tier (lazy): internal ordering decisions
    └── billing/
```

Multi-context repo (presence of `GLOSSARY-MAP.md` at the root):

```
/
├── GLOSSARY-MAP.md
├── docs/adr/                          <- system-wide decisions
└── src/
    ├── ordering/                      <- context containing multiple modules
    │   ├── GLOSSARY.md                <- bounded-context glossary (global to ordering)
    │   ├── docs/adr/                  <- context-scoped seam decisions
    │   └── checkout/                  <- module Owned scope inside ordering context
    │       └── docs/
    │           ├── GLOSSARY.md        <- module tier (lazy): internal checkout sub-concepts
    │           └── adr/               <- module tier (lazy): internal checkout decisions
    └── billing/                       <- 1:1 context == single module
        ├── GLOSSARY.md                <- context-global glossary (edited via docs/*-domain PR)
        └── docs/
            ├── adr/                   <- context-global ADRs (edited via docs/*-domain PR)
            └── internal/              <- module tier (lazy): GLOSSARY.md and adr/
```

## Use the glossary's vocabulary

When your output names a domain concept (in an issue title, a refactor proposal, a hypothesis, a test name), use the term as defined in `GLOSSARY.md`. Don't drift to synonyms the glossary explicitly avoids.

If the concept you need isn't in the glossary yet, that's a signal: either you're inventing language the project doesn't use (reconsider) or there's a real gap (note it for `/domain-modeling`).

## Flag ADR conflicts

If your output contradicts an existing ADR, surface it explicitly rather than silently overriding:

> _Contradicts ADR-0007 (event-sourced orders), but worth reopening because…_
