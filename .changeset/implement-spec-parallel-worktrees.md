---
"modular-team-skills": patch
---

`implement-spec` now starts every ready ticket at once, each in its own git worktree. The orchestrator sets the worktrees up, through the harness's own isolation or `git worktree add`, instead of assuming they exist. It holds a ticket back only for a specific file that two tickets would both edit, not because they share a module. Cleanup no longer risks discarding a worktree with uncommitted changes.
