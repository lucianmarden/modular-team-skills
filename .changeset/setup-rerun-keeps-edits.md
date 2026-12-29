---
"modular-team-skills": patch
---

Re-run `/setup-matt-pocock-skills` after updating the skills, or to switch trackers: its closing message used to say only the latter. A re-run now asks once whether to keep your tracker, labels and layout, refreshes `docs/agents/*.md` from the current templates, keeps your own settings and edits, and shows the diff before writing. Renaming a triage label renames it on GitHub, so issues that carry it stay in the **Pull pool**. If both labels already exist, setup asks what to do and never deletes one.
