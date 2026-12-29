---
"modular-team-skills": minor
---

Approving an `interface-change` now unblocks its requester straight away. While the Feature Spec is open, new consumer code builds and merges against a double of the new contract version instead of waiting for the provider's code, and the `composition` checks the real integration. Calls that already work on the base branch stay on the old version until the provider has merged, then move in their own migration issue, so the base branch never breaks. New code in a statically typed codebase that imports the provider directly waits only for a `seam-skeleton` with the new signature. After the feature has shipped, new code still waits for the provider's merge too.

`triage` no longer needs its cycle checks, and lets an in-flight consumer move its new code inside its own PR. A one-step breaking change keeps the old version listed until the issue that replaces it starts, so a provider PR that returns to Draft no longer deadlocks. A reopened Feature Spec takes its version list back. `implement-spec` resumes a parked ticket as soon as it has no open blockers. Re-run `/setup-matt-pocock-skills` to refresh `docs/agents/issue-tracker.md`.
