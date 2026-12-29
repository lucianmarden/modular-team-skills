# Triage Labels

The skills speak in terms of five canonical triage roles. This file maps those roles to the actual label strings used in this repo's issue tracker.

| Label in mattpocock/skills | Label in our tracker | Meaning                                  |
| -------------------------- | -------------------- | ---------------------------------------- |
| `needs-triage`             | `needs-triage`       | Maintainer needs to evaluate this issue  |
| `needs-info`               | `needs-info`         | Waiting on reporter for more information |
| `ready-for-agent`          | `ready-for-agent`    | Fully specified, ready for an AFK agent  |
| `ready-for-human`          | `ready-for-human`    | Needs a human, to build it or get a spec |
| `wontfix`                  | `wontfix`            | Will not be actioned                     |

When a skill mentions a role (e.g. "apply the AFK-ready triage label"), use the corresponding label string from this table.

Edit the "Label in our tracker" column to match whatever vocabulary you actually use. The **Pull pool** query in `issue-tracker.md` reads this table on every run, so it needs no edit. The label itself must exist in the tracker: on GitHub, `gh label edit <old> --name <new>` renames it on every issue that carries it, as long as `<new>` doesn't exist yet. If both exist, move each issue with `gh issue edit <number> --add-label <new> --remove-label <old>`. If neither does, `gh label create <new>` adds it.

On the local markdown tracker, leave the column alone: `Status:` lines always use the canonical names.
