---
name: ask-matt
description: Ask which skill or flow fits your situation. A router over the skills in this repo.
disable-model-invocation: true
---

# Ask Matt

You don't remember every skill, so ask. This is a map: which skill to run now, and what comes after it.

Before stating what a skill does or recommending a step be skipped, read that skill's SKILL.md: the summaries here are for orientation only. How issues, branches and pull requests behave is in the repo's `docs/agents/issue-tracker.md`.

A **flow** is a path through the skills. Most work runs along one **main flow**, and three **on-ramps** merge onto it.

## The main flow: idea to ship

1. **`/grill-with-docs`** sharpens the idea by interview, and settles whether it fits one module or spans several. Start here whenever you are **working in a working directory**; without one, use `/grill-me`.
2. **Does a question need a runnable answer** (state, business logic, a UI you have to see)? **`/handoff`** out to a fresh session, answer it there with **`/prototype`**, then **`/handoff`** back what you learned.
3. **Pick the route by size:**

   | The work | Route |
   | --- | --- |
   | Small change in one module: a typo, a config value, a one-function fix | **`/implement`** right here, with a description or its issue |
   | Larger change in one module that fits one session, settled in this conversation | **`/implement`** right here, without a spec or an issue |
   | One module, several sessions | **`/to-spec`**, then **`/to-tickets`**, then build the tickets |
   | Several modules | **`/to-spec`**, then **`/to-module-specs`**, then build each module |
   | A module too large for one pull request | The same route as above. The planning skills propose **parts**: several specs for that module, built one after the other |

4. **Build.** With several modules, start with the `seam-skeleton` issue if there is one, then the **Module specs**, which teammates can pull in parallel, and last the `composition` issue. Run **`/implement`** on the first and the last. For each **Module spec**:
   - Its internals need designing first: **`/grill-with-docs`** pointed at that spec.
   - Small enough for one session: **`/implement`** on the spec.
   - Larger: **`/to-tickets`** on the spec, then **`/implement`** per ticket, each in a fresh session, or **`/implement-spec`** to run all its tickets with parallel subagents.
5. **Review and merge.** `/implement` and `/implement-spec` run `/test-module`, `/change-review` and `/pr` themselves when the work needs them. On GitHub, your team then reviews and merges the pull request. On the local tracker, the skill asks you before it merges.
6. **`/retro`** closes the loop after a build, especially one that went sideways: it suggests changes to the agent's **environment**, not the code.

Along the way:

- **An interface contract has to change**: the skill you are in files an `interface-change` issue. Run **`/triage`** on it, then resume the blocked ticket with **`/implement`** or **`/implement-spec`**.
- **A Ready pull request has review comments, failing CI or a conflict**: **`/implement`** on its issue or PR.
- **You want an independent check** of a module, a branch or a teammate's PR, or a risky ticket just landed (a migration, concurrency, permissions): **`/test-module`** against a module's spec, **`/change-review`** for a diff.

### Context hygiene

Keep planning, from `/grill-with-docs` through `/to-module-specs` or `/to-tickets`, in **one unbroken context window**, so the specs come from the grilling itself and not a summary. Start each issue you build from a spec in a fresh one.

The limit is the **[smart zone](https://www.aihero.dev/ai-coding-dictionary/smart-zone)** (~150k tokens on state-of-the-art models), within which the model still reasons sharply. If planning nears it, `/compact` at the nearest phase boundary and carry on.

## On-ramps

A starting situation that generates work, then merges onto the main flow.

- **Bugs, feature requests and `interface-change` requests piling up, or a PR closed without merging** -> **`/triage`**. Issues it marks ready for an agent go to **`/implement`**. An enhancement that spans modules goes to **`/to-spec <issue>`**. Don't triage what `/to-spec`, `/to-module-specs` or `/to-tickets` published: it is ready already.
- **Something's broken** -> **`/diagnosing-bugs`**. It finds the cause and fixes it, or files an issue when the cause sits in another module: a bug goes to **`/implement`**, an `interface-change` to **`/triage`**.
- **A huge, foggy effort, too big for one session** (a greenfield project, a large multi-module build) -> **`/wayfinder`**. It charts a map of decisions and settles them, one per session. When the map clears, run **`/to-spec`** on it, then follow the main flow.

## Codebase health

- **`/improve-codebase-architecture`** finds **deepening opportunities** and grills you through the one you pick. That is then an idea on the main flow: pick its route by size.

## Phase boundaries

A **phase** is a chunk of work inside a session: the grilling, the implementation, the verification. At the **boundary** between two of them, take the first that fits:

- **Continue**: the next phase needs this one verbatim, or there is smart zone left.
- **`/clear`**: nothing here matters to what's next.
- **`/handoff`**: the work moves to a **new harness**, a **new directory** or a **colleague**, or you fork a side task **mid-phase**.
- **Subagent**: the task is scoped tightly enough to run without you.
- **`/compact`**: none of the above. The **default**, not the first reach.

Read [PHASE-BOUNDARIES.md](PHASE-BOUNDARIES.md) for the ordered tree.

## Standalone

Off the main flow entirely.

- **`/grill-me`**: a relentless interview when you are **not working in a working directory**.
- **`/prototype`**: throwaway code that answers one UI or logic question.
- **`/research`**: a cited report from primary sources, written by a background agent.
- **`/to-questionnaire`**: a questionnaire for the colleague who holds the missing answers.
- **`/wizard`**: a bash script that walks a human through steps only a human can do (credentials, dashboards, cutovers).
- **`/wait-what`**: re-pitch a message that didn't land.
- **`/teach`**: learn a concept over several sessions.
- **`/writing-for-agents`**: write skills, `AGENTS.md` and other docs that agents read.

## Underneath

The other skills pull these in. Call one directly when you want only that:

- **`/grilling`**: the interview behind `/grill-me`, `/grill-with-docs` and others.
- **`/tdd`**: build one behaviour test-first.
- **`/domain-modeling`**: sharpen the project's domain language and record decisions.
- **`/codebase-design`**: design a module's interface.
- **`/module-isolation`**: keep edits inside one module, and request contract changes.
- **`/pr`**: write or rewrite a pull request body.

## Precondition

**`/setup-matt-pocock-skills`**: run once per repo before your first engineering flow, again after updating the skills, and to switch issue trackers.
