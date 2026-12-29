---
"modular-team-skills": minor
---

A Ready PR that gets review comments, fails CI or conflicts with the base branch now has a route: run `/implement` on its issue or on the PR. It fixes what belongs to the PR, replies to the reviewers, and asks you about comments that are out of scope, that it disagrees with, or that come from people without write access. A request to change a contract becomes an `interface-change` issue. It never merges the PR. The **Ready gate** now also waits for CI, for at most 30 minutes, and keeps the PR in Draft when a check fails. Re-run `/setup-matt-pocock-skills` to refresh `docs/agents/issue-tracker.md`.
