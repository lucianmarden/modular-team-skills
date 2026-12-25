---
"modular-team-skills": minor
---

Support GitHub and local markdown only: the GitLab tracker template is gone. The tracker doc now owns one **Delivery lifecycle** (tiers, branches, Ready gate, rollback) and one set of **Claiming** operations, and every skill refers to them by name. This fixes PR lookups that errored on every call, claims that could end with two holders or none, released modules nobody could pick up, `contract-impl` issues that deadlocked their own PR, and `composition` slices that closed a Feature Spec early. A claim now covers a whole module through `module:<name>` labels, and breaking contract changes roll out as expand, migrate, contract. Re-run `/setup-matt-pocock-skills` to refresh `docs/agents/issue-tracker.md` and `docs/agents/domain.md`.
