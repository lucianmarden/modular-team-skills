---
"modular-team-skills": minor
---

Two small read-only scripts now run the mechanical checks that agents used to assemble from long snippets. `module-isolation` ships one that lists every changed path outside the module's **Owned scope**, and every skill that checks scope uses it. On GitHub, `docs/agents/issue-tracker.sh` answers who holds a module, what is free to pull, whether CI passed, which review threads are open, and the mechanical part of the Ready gate. A failed GitHub call now stops with an error instead of looking like "free" or "passed". The tracker doc is shorter, and `implement-spec` no longer checks scope a second and third time for each ticket. Re-run `/setup-matt-pocock-skills` to get the script and the matching `docs/agents/issue-tracker.md`; it keeps your edits.
