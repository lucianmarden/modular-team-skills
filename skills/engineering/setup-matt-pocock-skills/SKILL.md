---
name: setup-matt-pocock-skills
description: "Configure this repo for the engineering skills: set up its issue tracker, triage label vocabulary, and domain doc layout. Run before first use of the other engineering skills, and again after updating them."
disable-model-invocation: true
---

# Setup Matt Pocock's Skills

Scaffold the per-repo configuration that the engineering skills assume:

- **Issue tracker**: where issues live (GitHub by default; local markdown is also supported out of the box)
- **Triage labels**: the strings used for the five canonical triage roles
- **Domain docs**: where `GLOSSARY.md` and ADRs live, and the consumer rules for reading them

This is a prompt-driven skill, not a deterministic script. Explore, present what you found, confirm with the user, then write.

## Process

### 1. Explore

Look at the current repo to understand its starting state. Read whatever exists; don't assume:

- `git remote -v` and `.git/config`: is this a GitHub repo? Which one?
- `AGENTS.md` and `CLAUDE.md` at the repo root: does either exist? Is one a symlink to the other? Is there already an `## Agent skills` section in either, and does `CLAUDE.md` already import `@AGENTS.md`?
- `GLOSSARY.md` and `GLOSSARY-MAP.md` at the repo root, and the legacy `CONTEXT.md` / `CONTEXT-MAP.md`. If a legacy file exists and is a glossary of domain terms (not, say, the agent context file `CLAUDE.md` links to), offer to `git mv` it to its `GLOSSARY` name and rewrite those names in `docs/agents/domain.md`.
- `docs/adr/` and any `src/*/docs/adr/` directories
- `docs/agents/`: does this skill's prior output already exist?
- `.scratch/`: a sign that a local-markdown issue tracker convention is already in use
- [Bounded contexts](https://martinfowler.com/bliki/BoundedContext.html), in the DDD sense. Almost every repo has just one.

### 2. Present findings and ask

Summarise what's present and what's missing. Then take the sections in order. One section, one answer, then the next.

Lead each section with the recommended answer so the user can accept it in a word. Give a one-line explainer only when the choice genuinely branches; skip the section entirely when exploration already settled it (Section B on the local tracker, Section C when there's only one bounded context).

**On a re-run** (`docs/agents/` already holds this skill's output), list the current tracker, label names and doc layout, and ask once whether to keep them. Then take only the sections the user wants to change, plus any whose file is missing. A kept GitHub tracker still needs Section A's repo check.

**Section A: Issue tracker.**

> Explainer: The "issue tracker" is where issues live for this repo. Skills like `to-tickets`, `triage`, and `to-spec` read from and write to it. Pick the place you actually track work.

Default posture: these skills were designed for GitHub. If a `git remote` points at GitHub, propose that. Otherwise (or if the user prefers), offer:

- **GitHub**: issues live in the repo's GitHub Issues (uses the `gh` CLI; recommended for multi-developer agile teams)
- **Local markdown**: issues live as files under `.scratch/<feature>/` in this repo (for one developer; needs neither a remote nor `gh`)
- **Other** (Jira, Linear, etc.): ask the user to describe the workflow in one paragraph, and record it as freeform prose. Cover every operation the GitHub template names under **Delivery lifecycle** and **Claiming**, because other skills call them by name. There is no script for it

Record the choice in `docs/agents/issue-tracker.md`. The GitHub template carries a "PRs as a request surface" flag, defaulted **off**. Leave it off on a first run: a user who wants external PRs in the triage queue can flip it in the file later.

A GitHub tracker needs a reachable repo. When the user picks it and no `git remote` points at GitHub, get the repo URL from them and wire it up (`git init` if needed, `git remote add origin <url>`) before going further. Done when `gh repo view --json nameWithOwner` prints the **user's** repo from inside this directory (with an `upstream` remote it may print the wrong one; fix that with `gh repo set-default <owner>/<repo>`); if it can't, stop and tell the user what's missing.

**Section B: Triage label vocabulary.** Several skills apply these labels, not only `triage`. On the local tracker, take the defaults without asking: the role is a `Status:` line there, always in its canonical name. Otherwise ask exactly one question:

> Do you want to keep the default triage labels? (recommended: **yes**)

The defaults are the five canonical roles, each label string equal to its name: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. On **yes**, write them as-is. Only if the user says no, usually because their tracker already uses other names (e.g. `bug:triage` for `needs-triage`), collect the overrides, leaving every other name as it was, so the skills apply existing labels instead of creating duplicates.

When a re-run changes a name on GitHub, check `gh label list --limit 200` for both. If only the old one exists, step 4 renames it. If both do, say so and let the user decide: move the issues to the new label, or leave them, where the skills no longer find them. Never delete a label.

**Section C: Domain docs.** Default to **single-context** (a global `GLOSSARY.md` + `docs/adr/` at the repo root, paired with lazy module-level `<module-root>/docs/GLOSSARY.md` and `<module-root>/docs/adr/` for large modules). This fits almost every repo; write it without asking.

Offer **multi-context** (a root `GLOSSARY-MAP.md` pointing to per-context `GLOSSARY.md` files) only when exploration found several bounded contexts. Then confirm which layout they want.

### 3. Confirm and edit

Show the user a draft of:

- The `## Agent skills` block for `AGENTS.md`, plus the `@AGENTS.md` line for `CLAUDE.md` when step 4 calls for one
- The contents of `docs/agents/issue-tracker.md`, `docs/agents/domain.md`, and `docs/agents/triage-labels.md`, plus `docs/agents/issue-tracker.sh` on GitHub
- Any label renames, or issues to move between labels

On a re-run, start each file from the current template and carry over what is the user's: their settings (the PR flag, label names, layout) and anything they added, reworded or removed, in the block too. Show a diff against the existing files and name what you carried over. `git log -p -- docs/agents` often tells the user's edits from an older template's wording; ask about anything it doesn't settle. After a tracker switch, carry over only what still applies and list what you dropped. A switch away from GitHub also deletes `docs/agents/issue-tracker.sh`, because only the GitHub doc calls it. An "other" tracker has no template: keep its prose, and ask only about operations it lacks.

Let them edit before writing.

### 4. Write

**Put the block in `AGENTS.md`**, creating the file if it doesn't exist. Codex and Antigravity don't read `CLAUDE.md`, so a block kept only there is invisible to teammates using them.

Then make sure Claude Code reaches it too:

- **No `CLAUDE.md`**: nothing more to do. Claude Code reads `AGENTS.md` directly.
- **`CLAUDE.md` exists**: add the line `@AGENTS.md` to it, unless it already imports that file. Leave the rest of its content where it is.
- **One is a symlink to the other**: they are the same file, so write the block once and add no import line.

If an `## Agent skills` block already exists in `AGENTS.md`, update it in place rather than appending a duplicate. If an earlier run left the block in `CLAUDE.md`, move it to `AGENTS.md`, keeping any edits the user made to it. Don't touch the surrounding sections of either file.

The block:

```markdown
## Agent skills

### Issue tracker

[one-line summary of where issues are tracked]. See `docs/agents/issue-tracker.md`.

### Triage labels

[one-line summary of the label vocabulary]. See `docs/agents/triage-labels.md`.

### Domain docs

[one-line summary of layout: "single-context" or "multi-context"]. See `docs/agents/domain.md`.
```

On GitHub, first make the renames and moves the user confirmed. `gh label edit <old> --name <new>` keeps a label on its issues, but fails once the new name exists. Then always ensure these labels exist via `gh label create <name> --force`: the five triage labels, under the names Section B settled, the six modular workflow labels (`feature-spec`, `module-spec`, `interface-change`, `contract-impl`, `seam-skeleton`, `composition`), `bug` and `enhancement`, and the five wayfinding labels (`wayfinder:map`, `wayfinder:research`, `wayfinder:prototype`, `wayfinder:grilling`, `wayfinder:task`). `--force` overwrites an existing label's colour and description, so skip labels that `gh label list --limit 200` already shows. `module:<name>` labels are created later, by the skills that publish module work.

Then write the docs files the user confirmed in step 3, from the seed templates in this skill folder:

- [issue-tracker-github.md](./issue-tracker-github.md): GitHub issue tracker
- [issue-tracker-github.sh](./issue-tracker-github.sh): the checks that doc calls. On GitHub only, write it to `docs/agents/issue-tracker.sh` and make it executable
- [issue-tracker-local.md](./issue-tracker-local.md): local-markdown issue tracker
- [triage-labels.md](./triage-labels.md): label mapping, with the Section B names in the "Label in our tracker" column
- [domain.md](./domain.md): domain doc consumer rules + layout

### 5. Done

Tell the user the setup is complete. Mention they can edit the files in `docs/agents/` directly later, and should re-run this skill after updating the skills, or to switch issue trackers: a re-run keeps their edits.

After a switch from local markdown to GitHub, say that the existing `.scratch/` issues stay where they are, and offer to publish the open ones to GitHub, but do so only after the user confirms.
