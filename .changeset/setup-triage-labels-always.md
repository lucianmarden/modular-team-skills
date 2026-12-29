---
"modular-team-skills": patch
---

`setup-matt-pocock-skills` always writes `docs/agents/triage-labels.md` and, on GitHub, creates the triage labels, because `to-spec`, `to-tickets`, `module-isolation` and others apply them even when `triage` isn't installed. The GitHub **Pull pool** query now reads your name for `ready-for-agent` from that file instead of hard-coding the default. Re-run setup to pick up both: it now recommends keeping the names already in that file, instead of the defaults.
