---
"modular-team-skills": patch
---

After a breaking contract change, `triage` now makes the issue that removes the old version wait for the requester's change to merge, and for every Module Spec that was updated in place. Before, it could start first and break code on the base branch that still used the old version.
