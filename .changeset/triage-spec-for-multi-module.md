---
"modular-team-skills": minor
---

`/triage` no longer marks an enhancement `ready-for-agent` when it changes the code of more than one module, because no single developer or agent could build it. It records what is settled, applies `ready-for-human` with the reason "needs a spec", and tells you to run `/to-spec` on the issue. `/to-spec` now accepts an existing issue: it reads the issue and its comments, links the new spec to it, and closes the original so the work is not tracked twice. It asks before closing a pull request. Bugs, enhancements inside one module, and repos without modules work as before. Re-run `/setup-matt-pocock-skills` to refresh `docs/agents/`.
