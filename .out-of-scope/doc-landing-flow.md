# Holding docs back until the code ships

The skills write a `GLOSSARY.md` change or an ADR when the decision is made, and land it without waiting for the code it describes. These requests are out of scope:

- holding planned decisions back until the code lands
- giving ADRs a proposed/accepted status with a promotion step
- keeping planning docs somewhere else until the work ships

## Why this is out of scope

Developers who build modules in parallel read the shared glossary and ADRs from the base branch. A decision held back, or kept somewhere else, is one they cannot see while they build against it. That is why shared docs land first: the **Global domain docs** rule in the GitHub tracker doc says how, and `/to-module-specs` publishes nothing until they are on the base branch.

A status with a promotion step adds a second place to track whether work has shipped. The issue tracker already does that, and a status nobody promotes is wrong forever.

## Prior requests

- #299: "grill-with-docs can write ADRs for unimplemented work, poisoning docs/adr/ as in-force context"
