---
"modular-team-skills": patch
---

Breaking contract changes no longer deadlock at the **Ready gate**. The gate now accepts any contract version the Feature Spec still lists, not only the newest. `triage` keeps the old version listed while consumers migrate, and the final Contract issue removes it. The `composition` must wire the latest versions, and `test-module` checks a module against the versions it was built on. When the Feature Spec has already closed, the `interface-change` issue lists the supported versions instead, and every follow-up issue names it on a `Contract record:` line. Re-run `/setup-matt-pocock-skills` to refresh `docs/agents/issue-tracker.md`.
