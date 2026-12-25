---
"modular-team-skills": minor
---

Separate global seam domain docs (`/GLOSSARY.md`, `/docs/adr/`) from lazy module-tier internal docs (`<module-root>/docs/GLOSSARY.md`, `<module-root>/docs/adr/`) inside Owned scope, and wire GitHub PR / GitLab MR delivery with canonical Module integration branches (`feat/mod-<id>-<module>`), `contract-impl` structural routing, and two-tier issue closing across `implement`, `implement-spec`, `pr`, `triage`, and `code-review`.
