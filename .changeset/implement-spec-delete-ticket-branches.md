---
"modular-team-skills": patch
---

`implement-spec` now deletes each merged ticket branch along with its worktree, instead of leaving one local branch behind per ticket. It cleans up before closing out, uses only `git branch -d`, and reports any worktree or branch that git refuses to remove.
