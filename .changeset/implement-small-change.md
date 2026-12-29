---
"modular-team-skills": minor
---

`/implement` now has a small-change path for a typo, a config value or a one-function fix. Describe the change, or pass its issue: you need no spec and no new issue. It applies only when the change stays in one module, changes no interface contract, belongs to no open spec, and can be reviewed in a few minutes. It still respects module boundaries and a teammate's claim, starts from a failing test when behaviour changes, and uses a branch, a pull request and green CI on GitHub. It skips `test-module` and `change-review`, and the PR body is just a summary and evidence. A larger plan from the conversation still needs no issue: it gets the full process, `change-review` included.

`/implement` without an issue and `diagnosing-bugs` on an untracked bug now check first whether another developer holds the module, and stop if so.
