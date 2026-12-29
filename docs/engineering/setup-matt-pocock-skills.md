## What it does

`setup-matt-pocock-skills` answers three questions about one repo: where issues live, what the triage labels are called, and where the domain docs sit. It records the answers as files under `docs/agents/`.

Those files are the only thing that varies between repos. The skills themselves are identical everywhere. They read `docs/agents/issue-tracker.md` at run time and do what it says. That is why the set is not tied to GitHub, and why you never edit a skill file to point it at another tracker. Invoking it with "link the skills to a custom issue tracker" works with anything you can connect to programmatically, with no changes to the skills.

It is a prompt-driven skill, not a deterministic script. It reads your `git remote`, `CLAUDE.md` and `GLOSSARY.md`, proposes what it found, and waits for you to confirm before it writes anything.

## When to reach for it

You invoke this by typing `/setup-matt-pocock-skills`; the [agent](https://www.aihero.dev/ai-coding-dictionary/agent) won't reach for it on its own. Its metadata marks it non-invokable on purpose, so no other skill can fire it for you.

Reach for it once per repo, before the first use of any other engineering skill, and again after updating the skills or to switch trackers. If [triage](https://aihero.dev/skills-triage), [to-spec](https://aihero.dev/skills-to-spec), [to-tickets](https://aihero.dev/skills-to-tickets) or [wayfinder](https://aihero.dev/skills-wayfinder) start guessing where your issues go, or apply labels your tracker doesn't have, this repo has not been set up yet. You can run it in a repo halfway through a project. The skill reads what is already there, so no earlier work is lost.

## Prerequisites

It writes into the repo you run it in:

| It writes | Where |
| --- | --- |
| `issue-tracker.md` | `docs/agents/` |
| `issue-tracker.sh`, on GitHub only | `docs/agents/` |
| `domain.md` | `docs/agents/` |
| `triage-labels.md` | `docs/agents/` |
| An `## Agent skills` block | `AGENTS.md`, plus an `@AGENTS.md` line in `CLAUDE.md` if you have one |

You commit all of it. The script answers fixed questions, such as who holds a module and whether CI passed, so the agent doesn't have to build those queries itself. It only reads from GitHub. There is no user-level or global mode. The config lives in the repo, so every repo gets its own copy.

## The three decisions

It starts each section with the recommended answer, and skips any question its exploration already answered. Most first runs need only two confirmations. A re-run lists your current answers and asks once whether to keep them.

| Decision | What it proposes | When it asks |
| --- | --- | --- |
| **Issue tracker** | the one matching your `git remote` | always on a first run, because this is the one real choice |
| **Triage labels** | keep the five canonical names (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`) | always on a first run, except on local markdown, where a `Status:` line holds the canonical name |
| **Domain docs** | single-context: global `GLOSSARY.md` plus `docs/adr/` at the root, paired with lazy module-tier `<module-root>/docs/GLOSSARY.md` and `<module-root>/docs/adr/` inside individual modules' owned scopes | only if it finds several bounded contexts, and then it offers a multi-context `GLOSSARY-MAP.md` |

The tracker options:

| Option | Where issues live | Needs |
| --- | --- | --- |
| **GitHub** | the repo's GitHub Issues | the `gh` CLI |
| **Local markdown** | files under `.scratch/<feature>/` in this repo | nothing, not even a remote |
| **Other** | wherever you say | one paragraph from you describing the workflow |

The first two ship as templates in the skill and work out of the box. Local markdown is a full option for one developer, not a fallback, and works in a project with no remote. It does not record who is working on what, so a team needs GitHub. The two are alternatives: pick one per repo.

"Other" is a full option too. It is how Jira, Linear, Azure DevOps and Beads all work. You describe the workflow, the skill records your prose in `docs/agents/issue-tracker.md`, and the downstream skills follow the prose. Users have already built this: a Jira-over-[MCP](https://www.aihero.dev/ai-coding-dictionary/mcp) variant, a Gitea CLI shaped like `gh`, a hand-built local dashboard.

## Common questions

**Do I have to use GitHub?**

No. GitHub and local markdown under `.scratch/` ship as ready-made templates, and anything else works through the "other" path. This is the most-repeated question, in roughly these words: *"hard locked to github"*, *"can I use Jira"*, *"what about Azure DevOps"*. The answer is always the same: setup chooses the tracker, not the skill.

**Do I need to re-run it after updating the skills?**

Yes. The skills can update themselves, but the files in `docs/agents/` are copies, and an old `issue-tracker.md` can lack an operation that a newer skill calls by name, or its script. Earlier versions of the closing message told you to re-run only to switch trackers or start over. That was wrong.

**What happens to my local issues if I switch to GitHub?**

They stay in `.scratch/`. Setup offers to publish the open ones to GitHub, and does it only if you confirm.

**Will a re-run overwrite my edits?**

No. It refreshes each file from the current template and keeps your settings, such as the "PRs as a request surface" flag, and anything you added, reworded or removed. It shows you the diff before it writes, and asks when it can't tell your edit from an older template's wording.

**My team uses different agents. Do they all see the setup?**

Yes, as long as each [harness](https://www.aihero.dev/ai-coding-dictionary/harness) reads `AGENTS.md`, as Codex and Antigravity do. The `## Agent skills` block goes there, and if the repo has a `CLAUDE.md`, that file gets one `@AGENTS.md` line so Claude Code follows it. Earlier versions wrote the block to `CLAUDE.md` whenever that file existed, where Codex never read it. If your repo was set up that way, re-run the skill and it moves the block. The other rules in your `CLAUDE.md` stay there, so move any that your teammates' agents need too.

**It didn't create my triage labels.**

Earlier versions wrote `docs/agents/triage-labels.md` without running `gh label create`. Setup now ensures the six modular workflow labels (`feature-spec`, `module-spec`, `interface-change`, `contract-impl`, `seam-skeleton`, `composition`) and your configured triage labels exist on GitHub during step 4, along with `bug`, `enhancement` and the `wayfinder:map` and `wayfinder:<type>` labels that [wayfinder](https://aihero.dev/skills-wayfinder) needs. Existing labels keep their colour and description. Versions that did run it still skipped the triage labels when the `triage` skill wasn't installed, although `to-spec`, `to-tickets` and others apply them. Re-run it on a repo set up before either change.

**Can I rename a triage label later?**

Yes. Edit the "Label in our tracker" column in `docs/agents/triage-labels.md`, and rename the label on GitHub with `gh label edit <old> --name <new>`, which keeps it on the issues that already carry it. Or re-run setup, and it renames the label for you. If both labels already exist, it asks whether to move the issues, and it never deletes a label. The skills and the query that lists startable work read the name from that table, so nothing else changes.

**Can I configure the other skills' behaviour here ([grilling](https://www.aihero.dev/ai-coding-dictionary/grilling) cadence, question format, tone)?**

No. It configures three things: tracker, labels, doc layout. Users have asked to make it the place for per-user preferences. The answer is that skills stay opinionated and take no per-user config. Preferences belong in your `CLAUDE.md` as plain instructions, which every skill already reads.

**Can I keep the config in `~/.claude` instead of committing it to every repo?**

Not today. A user who runs the skills across many repos has an open request for this, but no user-level mode exists. Every repo carries its own `docs/agents/`.

**Isn't it strange to have a skill that configures the other skills?**

One long-standing complaint says yes, in these words: *"having a skill to set up the other skill does not feel right to me: that means the LLM is configuring its own skills."* The trade-off is real. Without a setup step, every skill that touches issues would need its own copy of the tracker instructions. The output is markdown, plus one short script on GitHub, that you can read and edit, and that limits the risk. You can read every file it wrote and change it by hand. Make day-to-day changes that way.

## It's working if

- `docs/agents/issue-tracker.md`, `docs/agents/domain.md` and `docs/agents/triage-labels.md` exist, plus `docs/agents/issue-tracker.sh` on GitHub.
- An `## Agent skills` section appears in the instruction file your harness reads, with a one-line summary pointing at each of those files.
- The tracker it proposed matches the remote you use, and the label strings match labels that exist in your tracker.
- Afterwards, `/to-tickets` publishes without asking you where issues live, and `/triage` applies labels rather than inventing them.
- Nothing in the skill files themselves changed. If setup edited a `SKILL.md`, something went wrong.

## Where it fits

`setup-matt-pocock-skills` is the **setup** for the engineering flow, run once per repo and again after updates: the precondition everything else assumes rather than a step in the chain. Its neighbours are its readers: [triage](https://aihero.dev/skills-triage), which applies the label vocabulary written here; [to-spec](https://aihero.dev/skills-to-spec) and [to-tickets](https://aihero.dev/skills-to-tickets), which publish into the tracker named here; and [wayfinder](https://aihero.dev/skills-wayfinder), which reads the "Wayfinding operations" section of the same tracker file to learn how to store maps and child [tickets](https://www.aihero.dev/ai-coding-dictionary/ticket). [domain-modeling](https://aihero.dev/skills-domain-modeling) later fills in the domain-doc layout that setup records. It creates `GLOSSARY.md` and ADRs only when you resolve a term or decision, so a repo with no domain docs after setup is normal. For which skill to reach for next, [ask-matt](https://aihero.dev/skills-ask-matt) routes the whole set.
