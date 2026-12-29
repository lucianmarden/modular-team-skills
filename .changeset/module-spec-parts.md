---
"modular-team-skills": minor
---

A module that is too large for one pull request no longer has to be split into two modules. It can now have several specs, called **parts**, delivered in sequence: each part is one branch and one PR, and waits for the previous one to merge. Any developer can take the next part. `/to-module-specs` and `/to-spec` propose parts when one PR is clearly not enough, and you confirm them. If the size only shows in `/to-tickets`, it can move the rest of the work to a next part. `/triage` knows which part delivers a contract change, and the `composition` waits for every part. A ticket can also no longer be started while its spec is still blocked. Re-run `/setup-matt-pocock-skills` to refresh `docs/agents/issue-tracker.md`.
