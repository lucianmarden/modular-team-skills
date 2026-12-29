---
"modular-team-skills": patch
---

`wayfinder` and `research`: research no longer creates a branch. `wayfinder` records a research ticket's full findings on the ticket itself instead of pushing a `research/<name>` branch that was never merged and broke the ticket's link once deleted. `research` stays on the current branch and leaves its file uncommitted unless you ask otherwise.
