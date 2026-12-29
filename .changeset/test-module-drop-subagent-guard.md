---
"modular-team-skills": patch
---

`test-module` drops its rule against being called from a subagent. `implement` and `implement-spec` already run it from the top-level session, and its verifier always starts with a fresh context window.
