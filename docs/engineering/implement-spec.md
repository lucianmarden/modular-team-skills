## What it does

`implement-spec` takes a [spec](https://www.aihero.dev/ai-coding-dictionary/spec) and its [tickets](https://www.aihero.dev/ai-coding-dictionary/ticket) and lands the whole thing in one run. The orchestrating [agent](https://www.aihero.dev/ai-coding-dictionary/agent) hands each ticket to an implementer [subagent](https://www.aihero.dev/ai-coding-dictionary/subagent) working in its own git worktree, merges each finished branch into a single **integration branch**, runs [change-review](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/change-review.md) over the result, and resolves the tickets.

It reads the tickets as a **task graph**, not a list. Blocking edges decide what can start, so at any moment there is a **frontier** of tickets whose blockers have all landed, and every ticket on the frontier runs at once. That is the difference from working the tickets one by one. The graph's shape sets the pace, not the tickets' order on the tracker.

## When to reach for it

You invoke this by typing `/implement-spec`, and the agent won't reach for it on its own.

| Your situation | Reach for |
| --- | --- |
| A single-module spec or pulled Module Spec, split into tickets with blocking edges, that you want landed in one run | `/implement-spec` |
| A multi-module Feature Spec (`feature-spec`) not yet split by module | [to-module-specs](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/to-module-specs.md) first |
| One ticket at a time, in your own [context window](https://www.aihero.dev/ai-coding-dictionary/context-window), [clearing](https://www.aihero.dev/ai-coding-dictionary/clearing) between tickets | [implement](https://aihero.dev/skills-implement) |
| A Module Spec that isn't split into tickets yet | [to-tickets](https://aihero.dev/skills-to-tickets) first |
| The spec's pull request is already Ready and got review comments or a failing check | [implement](https://aihero.dev/skills-implement) on the spec |
| A small piece of work with no real graph to it | [implement](https://aihero.dev/skills-implement) directly |

## Prerequisites

- **An issue tracker.** The skill reads the tickets from, and resolves them on, the tracker [setup-matt-pocock-skills](https://aihero.dev/skills-setup-matt-pocock-skills) configured. If none has been configured, it stops and tells you to run that first rather than guessing.
- **Tickets with blocking edges**, as [to-tickets](https://aihero.dev/skills-to-tickets) writes them. Without edges the graph is flat and every ticket starts at once.
- **A [harness](https://www.aihero.dev/ai-coding-dictionary/harness) that runs subagents in the background.** The skill exists to run tickets at the same time, so on a harness that runs subagents one at a time, it is only a slower `implement`. The harness does not need worktree support of its own: where it has none, the orchestrator creates the worktrees with `git worktree add`.

## The integration branch

Everything lands on one branch. Each implementer:

1. confirms its worktree is based on the integration branch and installs dependencies before it starts,
2. builds its ticket inside the module's owned scope with [module-isolation](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/module-isolation.md) and [tdd](https://aihero.dev/skills-tdd) (parking the ticket on an `interface-change` issue rather than touching peer modules if a contract must change, and picking it up again once that request is decided),
3. merges the integration branch tip into its own branch before reporting done, and once all tickets land with zero parked items, the orchestrator runs [test-module](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/test-module.md) before [change-review](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/change-review.md).

The tracker decides whether a pull request exists at all. On a GitHub tracker, the first ticket merged onto the **Module integration branch** opens a Draft PR (`Closes #<module-spec>`), and each merged child slice ticket closes immediately on the tracker (Tier 1 intra-module closing) so native `blocked-by` edges clear live mid-run. Once all tickets, [test-module](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/test-module.md), and [change-review](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/change-review.md) pass, the skill formats the PR body with [pr](https://aihero.dev/skills-pr), comments the verification and review reports, and marks the PR ready for review once CI passes (leaving the parent Module Spec to close automatically when the PR merges into the base branch). Offline against a local `.scratch/` markdown tracker, the run resolves every slice on the Module integration branch, then asks before merging it into your base branch; the Module Spec closes only once that merge has happened.

Implementers talk to the orchestrator through [context pointers](https://www.aihero.dev/ai-coding-dictionary/context-pointer) (the spec, the ticket, shared exploration notes, earlier commits) rather than pasted summaries. This keeps each subagent's prompt small and leaves room in the orchestrator's window for the graph.

## Common questions

**How is this different from running `/implement` on each ticket myself?**

This is the question the skill exists to answer. Before it shipped, people kept building their own versions, and one user described the need: they wanted "subagents implement the tickets" instead of having "to individually create new session and tell them to implement a ticket one by one, when a spec may contain over 5 tickets." With `implement` you are the dispatcher: one [session](https://www.aihero.dev/ai-coding-dictionary/session) per ticket, clearing in between, and keeping track yourself of which tickets are unblocked. `implement-spec` hands that job to one orchestrating session. The price is that you no longer read each ticket's work as it lands; you review the integration branch at the end. To start a run, clear the context and type `/implement-spec` with a pointer to the spec (an issue number or a file path). For a small change with no real graph, skip it and use `implement` directly.

**Does it need GitHub? I want it to stop at the branch.**

No, not when you use a local tracker. One user who liked the in-progress version had this complaint: "it creates a PR at the end, which requires an online repository like GitHub. I wish it could do the same work offline and stop at the branch where all the work is merged." On a GitHub tracker, the run opens a Draft PR on the first merge and marks it ready at close-out (`Closes #<module-spec>`). On a local `.scratch/` markdown tracker, it works completely offline and ends on the Module integration branch with every slice closed. Say no to the merge and the Module Spec stays open, marked with the commit it landed on, so nothing downstream starts against code that isn't there.

**Its review and fix loop ran for hours, or kept "fixing" tickets that hadn't been built yet.**

Both happen when `change-review` runs anywhere other than the one point the skill gives it. It compares the code against the whole spec, so it only makes sense once every ticket has landed. If it runs mid-run, every unbuilt ticket reads as a failure. The agent then builds that ticket, and that triggers another review. At the end, and only when no ticket is parked, the skill runs `change-review` once, sends the findings to one fix subagent, checks those fixes with their own tests, and stops. Before that limit was written down, one user reported a five-ticket feature where "the review and fix loop took roughly four hours". If you see a second broad review start, tell it to run focused checks for the fixed findings and stop. Expect that first review to find real problems. The run's output is a draft that the review completes, not something to ship on its own.

**Does it drive tdd like implement does?**

It does now, though it didn't at first. Users running the in-progress version noticed that "the implementer subagents don't inherit the /tdd directive", so red-green stopped as soon as they scaled up from one ticket to a whole spec. Each implementer now builds its ticket with `tdd`. There is still no step where you agree seams interactively, as there is in an `implement` session, so name the seams in the spec or the tickets if you want them pinned.

**My tickets still run one after another. Why?**

Check these in order:

| Cause | What to do |
| --- | --- |
| The blocking edges form a chain, so only one ticket is ever ready | Remove any edge that isn't a real dependency, or accept that this spec has no parallel work in it |
| The orchestrator held a ticket back because it would edit the same file as another | It names the file when it does this. If the guess is wrong, tell it to dispatch the ticket |
| The harness cannot run subagents in parallel | The skill tells you so and works one ticket at a time |

If none of these applies, tell the orchestrator to dispatch the whole ready frontier. Earlier versions asked for a worktree per ticket without saying who creates it or that the batch starts together, which left room to work through the tickets one by one.

**Two implementers running in parallel collided on the same file, or picked different names for the same thing.**

Worktrees don't remove collisions; they postpone them to merge time. A blocking edge written from ticket text is a guess about which files each ticket will touch, and two tickets on "different parts of the codebase" still share a message catalogue, a config registry, or a type. Each implementer sees only its own ticket and the shared notes, never the other's work in progress, so one user's web and mobile tickets added the same string as `blockedSince` and `blockedOn`. The orchestrator holds back a ready ticket only when the tickets or exploration notes point to a specific file that two of them would edit, so an overlap nobody wrote down gets through. When you know two frontier tickets touch one shared file, either add a blocking edge between them so they run one after the other, or have the exploration notes fix the exact names each ticket adds.

**Blocked tickets never start, even after their blocker has merged.**

Earlier versions hit this on GitHub because child tickets waited for the end-of-run PR merge to close, so native `blocked-by` counts stayed non-zero mid-run. Under **two-tier closing**, merging an ordinary child slice ticket into the Module integration branch closes that child ticket immediately on the tracker (citing the branch SHA and Draft PR), dropping its dependents' `blocked-by` count to zero right away while keeping `contract-impl` and cross-module `bug` issues and the parent Module Spec open under Tier 2 until the PR merges into `main`.

**Does this replace Sandcastle or an AFK script?**

No. People ask because the skills now reach into implementation: "is Sandcastle still relevant? Your skills now seem to be able to handle implementation as well." `implement-spec` puts an agent in charge of orchestration inside one harness session, which needs no infrastructure and lets you watch and steer. For work that is truly [AFK](https://www.aihero.dev/ai-coding-dictionary/afk), a deterministic loop ([Sandcastle](https://github.com/mattpocock/sandcastle), a shell script, a CI job) is faster, cheaper, and more reliable, because no agent makes the orchestration decisions.

**A ticket's key test was skipped inside its worktree, and it reported green.**

A worktree holds only what git tracks. Tests that read gitignored fixtures, local databases, or credentials can silently skip there. For a ticket whose verification depends on untracked material, tell the orchestrator to run it in the main checkout instead.

**What happens to the worktrees and ticket branches afterwards?**

Once every ticket has landed and the review is done, the skill removes each implementer's worktree and deletes its ticket branch, just before it closes out. The integration branch stays. It never forces either step: a worktree with uncommitted changes, or a branch with commits that did not land, is left in place and reported to you. A run that stops on a parked ticket skips the cleanup, so its worktrees and branches stay until a later run finishes the spec.

## It's working if

- Several implementers are running at once whenever the graph allows, not one after another.
- `git worktree list`, run mid-way, shows a separate worktree for each ticket in progress.
- A ticket starts as soon as its last blocker lands on the integration branch, not when the whole run ends.
- Every ticket's trace shows `tdd` running, with a failing test before the code.
- Merges into the integration branch are fast-forwards, not conflict resolutions.
- The run ends on one Module integration branch with Tier 1 child slice tickets closed and, on a GitHub tracker, the module PR marked ready for review (`Closes #<module-spec>`).
- After a finished run, `git worktree list` and `git branch` show no leftover ticket worktrees or branches, except any the skill reported to you.

## Where it fits

`implement-spec` is the build step of the main chain, as the parallel alternative to running [implement](https://aihero.dev/skills-implement) once per ticket:

```txt
grill-with-docs → to-spec → to-tickets → implement-spec → retro
```

Its neighbours are [to-tickets](https://aihero.dev/skills-to-tickets), which declares the blocking edges it reads as a task graph, and [change-review](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/change-review.md), which it runs over the integration branch before closing out. [ask-matt](https://aihero.dev/skills-ask-matt) is the router over the whole set when you are not sure which flow you are in.
