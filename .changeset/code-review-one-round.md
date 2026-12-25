---
"modular-team-skills": patch
---

`code-review` now waits for both sub-agent reports before aggregating, asks for a file and line on every finding, reports at most five smells plus a count, and does one fix round that confirms each finding first. `implement` and `implement-spec` inherit the limit.
