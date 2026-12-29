---
"modular-team-skills": patch
---

A bounded context that is a single module now has one tier of domain docs: its own `GLOSSARY.md` and `docs/adr/`, edited on the module's branch, as in a repo that is one module. The special `docs/internal/` folder is gone. If your repo has one, move its contents into the context's `GLOSSARY.md` and `docs/adr/` (renumber the ADRs if they clash), because the skills no longer read it. Re-run `/setup-matt-pocock-skills` to refresh `docs/agents/domain.md` and `docs/agents/issue-tracker.md`.
