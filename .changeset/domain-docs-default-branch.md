---
"modular-team-skills": patch
---

Global domain docs (`GLOSSARY.md` and `docs/adr/`) need a `docs/<slug>-domain` branch and PR only when the default branch is protected. Otherwise they are committed directly to it, and the agent asks before pushing. The GitHub tracker doc used to require the PR always, while `domain-modeling` and `grill-with-docs` required it only on protected branches. The rule now lives in the tracker doc alone and the skills point to it. Code still always goes through a branch and PR. Re-run `/setup-matt-pocock-skills` to refresh `docs/agents/issue-tracker.md` and `docs/agents/domain.md`.
