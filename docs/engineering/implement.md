## What it does

`implement` claims and builds work that has already been decided. You point it at a [ticket](https://www.aihero.dev/ai-coding-dictionary/ticket), a Module Spec or single-module [spec](https://www.aihero.dev/ai-coding-dictionary/spec), or the plan you just agreed in the conversation, and it checks out the shared **Module integration branch** (`feat/mod-<id>-<module>`), drives [tdd](https://aihero.dev/skills-tdd) inside the module's owned scope, reviews the whole branch once with [change-review](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/change-review.md) before the pull request goes ready, and delivers through a Draft-to-Ready pull request with two-tier issue closing.

It never reopens the plan. There is no interview, no clarifying round, no proposal of a different approach. Whatever was settled upstream is the input, and the skill's whole job is to turn that into reviewed, isolated module code. That is what separates it from typing "build this" at a fresh [agent](https://www.aihero.dev/ai-coding-dictionary/agent), which often redesigns the work while it builds it.

## When to reach for it

You invoke this by typing `/implement` yourself, and the agent won't reach for it on its own. It ships with `disable-model-invocation: true`, so no other skill can call it either. Wherever [ask-matt](https://aihero.dev/skills-ask-matt) or [to-tickets](https://aihero.dev/skills-to-tickets) says "then `/implement` per ticket", that is an instruction to you, not something the agent will do unprompted.

Where the work currently lives decides whether this is the right skill:

| The work is… | Reach for |
| --- | --- |
| A ticket on the tracker | `/implement #42`, one ticket per [session](https://www.aihero.dev/ai-coding-dictionary/session), [clearing](https://www.aihero.dev/ai-coding-dictionary/clearing) context between tickets |
| A spec, not yet split up, and the build spans sessions | [to-tickets](https://aihero.dev/skills-to-tickets) first, then `/implement` per ticket |
| A spec, and the build is small | `/implement` directly against the spec |
| Only in the conversation you just had, it stays in one module, and it fits one session | `/implement` right there, in the same window |
| A typo, a config value or a one-function fix, with or without an issue | `/implement <what to change>`, which takes the small-change path below |
| Not written down anywhere yet | [grill-with-docs](https://aihero.dev/skills-grill-with-docs), or [grill-me](https://aihero.dev/skills-grill-me) if there's no codebase |
| One concrete behaviour you want test-first, with no spec | [tdd](https://aihero.dev/skills-tdd) directly |
| A pull request that is Ready and got review comments, a failing check or a merge conflict | `/implement #42`, with the issue or the PR number |
| Already built, and you want it checked | [change-review](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/change-review.md) directly |

If the plan lives only in the thread, say so when you invoke it, so the [model](https://www.aihero.dev/ai-coding-dictionary/model) doesn't look for an issue or file that doesn't exist. It needs no issue and no spec: a small one takes the small-change path below, and a larger one gets the full run, review included. If it is too big for one session or one pull request, [to-spec](https://aihero.dev/skills-to-spec) in the same window is the better start, but that is your choice. A plan that crosses modules or changes an interface contract can't skip that planning.

## Prerequisites

On a GitHub tracker, `implement` checks out (or creates from the base branch) the shared **Module integration branch** (`feat/mod-<id>-<module>`) for a Module Spec and its child tickets, never committing directly to `main`. On a local `.scratch/` tracker it uses the same branch names, and asks before merging into your base branch. Work without an issue needs no tracker: on GitHub it gets its own short-lived branch and pull request, and in a repo with no tracker it is committed on your active branch.

If the tickets came from [to-tickets](https://aihero.dev/skills-to-tickets) or [to-module-specs](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/to-module-specs.md), [setup-matt-pocock-skills](https://aihero.dev/skills-setup-matt-pocock-skills) configured the tracker they live on. `change-review` reads the same configuration to find the originating spec at close-out.

## What one run does

A full run has six steps, in order:

1. Check for open blockers and claim the lease on the tracker (hard-stopping if the work is blocked, or if a teammate already holds the issue or its module), read the ticket and its enclosing Module Spec, lock the **owned scope**, and check out the Module integration branch (or dedicated gate branch).
2. Drive [module-isolation](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/module-isolation.md) and [tdd](https://aihero.dev/skills-tdd) at the pre-agreed seams (reading global and active module-tier domain docs), routing any cross-module contract change into an `interface-change` issue instead of editing peer modules.
3. Run single test files as it goes, then the typecheck and the full test suite once after the last slice. `tdd` owns this rule.
4. When closing out an unsplit Module Spec or a final `[module-acceptance]` ticket, run [test-module](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/test-module.md) in a fresh context window to verify functional stories, invariants, and error modes at the public entrypoint.
5. Verify owned scope and claim lease, and commit. If this run finishes a pull request, run [change-review](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/change-review.md) over the whole branch. An ordinary slice ticket skips the review, because its module is reviewed once when it closes.
6. Push and apply **two-tier close-out**: close intra-module child tickets immediately upon pushing to the Module integration branch (keeping a Draft PR open with `Closes #<module-spec>`), and on module completion format the PR with [pr](https://aihero.dev/skills-pr) and mark it ready for review, once CI passes, so merging into `main` automatically closes the Module Spec and unblocks downstream `[composition]`.

One run covers one ticket. The tickets [to-tickets](https://aihero.dev/skills-to-tickets) produces are tracer-bullet vertical slices sized to fit a single fresh [context window](https://www.aihero.dev/ai-coding-dictionary/context-window), so the intended rhythm is: clear context, implement one ticket, commit, clear again. Each run needs only its ticket and the spec, so you can discard the previous ticket's context.

Your claim on the spec carries over from ticket to ticket. GitHub records your account, not your session, so it cannot stop a second session of yours from editing the same branch. That is why a fresh session that finds the spec already claimed by you asks once whether another session is still working on it. Type `/implement #43, continue` to skip the question. The local tracker is for one developer and records no claim, so there the agent asks only when the branch is open in another worktree.

## Small changes

A typo should not cost as much process as a module. `/implement fix the typo in the billing error message` takes a lighter path when the change stays in one module, changes no interface contract, belongs to no open spec, and can be reviewed in a few minutes. The agent states why each of these holds before it edits.

| Kept, because it protects your teammates | Dropped |
| --- | --- |
| Owned scope and public entrypoints | A spec and tickets |
| Stopping when someone else holds the module | Creating an issue for it |
| A branch and a pull request on GitHub | [test-module](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/test-module.md) |
| A failing test first when behaviour changes | [change-review](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/change-review.md): the agent rereads its own diff once |
| The project's checks, and green CI before the PR is ready | The long PR body |

If the change already has its own issue, the agent claims it and the pull request closes it, as usual. A ticket under a spec never takes this path. If it only turns out too big to review in a few minutes, the agent carries on with the full run, issue or not. If it needs a contract change, crosses modules or belongs to an open spec, the agent stops and names the route to take instead.

## Pre-agreed seams

The skill's central idea is the **seam**, the public boundary you observe behaviour at without reaching inside. Tests live at seams. When the seam is agreed before any code exists, the tests last, and you can rewrite the implementation underneath without changing them.

The "pre-agreed" part matters, and it is also the skill's weakest point. Nothing inside `implement` agrees the seams. `tdd` is the skill that asks, and it refuses to write a test at an unconfirmed seam. So in practice the agreement happens either upstream in the spec, or in the first exchange of the run. If it happens nowhere, the run becomes "just write the code" and nothing warns you. Naming the seams in the spec is what stops that.

## Common questions

**It finished, but my ticket is still open and the acceptance criteria are still unchecked.**

In older solo versions `implement` stopped at the local commit and left every ticket open. It now uses **two-tier closing**: ordinary intra-module slice tickets close automatically as soon as their commits push to the Module integration branch (unblocking your next intra-module ticket immediately), while cross-module gate issues (`seam-skeleton`, `module-spec`, `contract-impl`, cross-module `bug`, and `composition`) intentionally stay open on the PR until that PR merges into the default base branch so downstream teammates never unblock before `main` has the code. It still does not tick individual `- [ ]` markdown checkboxes inside issue bodies unless you ask.

**Can I point it at all my tickets at once, or run several in parallel?**

Not with `/implement`: one invocation, one ticket. For a whole spec in one run, use [implement-spec](https://aihero.dev/skills-implement-spec), which gives each ticket on the ready frontier to a [subagent](https://www.aihero.dev/ai-coding-dictionary/subagent) in its own worktree, then merges the results onto one Module integration branch. Running several `/implement` sessions side by side in one checkout is worse than unsupported. One field report describes a `git commit --amend` in one session landing on another session's commit, a stash vanishing from `refs/stash`, and commits landing on the wrong branch, all in a single afternoon across three issues. The sessions share one working directory, one index, and one HEAD. Users work around this with git worktrees, but `refs/stash` is shared across worktrees too, so worktrees alone do not fix the stash case.

**Can it open a pull request instead of committing?**

Yes, on a GitHub tracker. Every slice ticket of one Module Spec commits onto the shared Module integration branch (`feat/mod-<id>-<module>`): pushing the first slice opens a Draft PR targeting `main` (`Closes #<module-spec>`), intermediate slices push to that same Draft PR, and completing the final `[module-acceptance]` ticket (or an unsplit Module Spec) updates the body via [pr](https://aihero.dev/skills-pr) and marks it ready for review. On an offline `.scratch/` tracker with no remote, `implement` skips PR creation, closes slices on the branch, and closes the Module Spec once you let it merge into the base branch.

**My reviewer asked for changes, or CI went red. What now?**

Run `/implement` again on the same issue or on the pull request. It sees that the PR is already Ready and follows up instead of building again:

| What came back | What it does |
| --- | --- |
| A small fix from someone who can write to the repo | Fixes it, pushes, and replies in the thread. The PR stays Ready |
| A comment from anyone else, one outside the PR's scope, or one the agent disagrees with | Shows it to you and lets you decide |
| A check that fails because of this module | Fixes it |
| A check that fails because of something outside the module | Reports it to you and leaves it |
| A conflict with the base branch | Merges the base in and resolves conflicts in the module's own files. A conflict in any other file stops the run |
| A request to change an interface contract | Files an `interface-change` issue. The PR goes back to Draft only if it can't merge without the change |

It reviews only the new commits, and only when they change behaviour. It leaves threads for the reviewer to resolve, and never merges the PR.

**Can I keep the review out of the run?**

Yes. Some people do not want it there, because an agent reviewing the code it just wrote is biased toward its own solution. Running [change-review](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/change-review.md) in a fresh session against a fixed point is a valid alternative. The same bias is why that skill runs its three axes in separate sub-agents. Slice tickets of an open spec already skip it: the review runs once, when the module closes.

**One ticket burned 150k tokens. Am I using it wrong?**

Probably not. The ticket is more likely too big. A run does codebase exploration, a red-green loop per seam and a full suite, so a non-trivial ticket exceeding 100k [tokens](https://www.aihero.dev/ai-coding-dictionary/token) is normal rather than a sign something broke. The fix is upstream. Right-size the tickets in [to-tickets](https://aihero.dev/skills-to-tickets) so each fits one fresh window. If a single ticket keeps going over, split it rather than raising the [effort](https://www.aihero.dev/ai-coding-dictionary/effort) level.

**`/implement #2` in a fresh session worked on something completely unrelated.**

The agent resolved `#2` against another numbered list in context, such as a todo file or checklist, rather than the configured tracker. `implement` now fetches a passed reference (and its spec, if any) from the issue tracker, states the ticket's title before starting, and asks when the reference is ambiguous. Check that title matches the ticket you meant; passing the issue URL or `owner/repo#2` removes the ambiguity entirely.

## It's working if

- The session opens by reading the ticket or spec and restating what it will build, rather than asking you what to build.
- You can see an actual `tdd` Skill tool call in the trace, not just tests appearing in the diff.
- Single test files run during the red-green loop, and the typecheck and full suite run once after it, not after every edit.
- The run reaches a pushed commit on the Module integration branch (closing intra-module slice tickets on push and marking the module PR ready on module completion) without you prompting it to carry on.
- The diff is one ticket's worth of change: a vertical slice through every layer, not several tickets swept together.

## Where it fits

`implement` is the build step of the main chain:

```txt
grill-with-docs → to-spec → to-tickets → implement → change-review → retro
```

Its neighbours are [to-tickets](https://aihero.dev/skills-to-tickets), which produces the tickets it consumes and declares the blocking edges that decide their order; [tdd](https://aihero.dev/skills-tdd), which it drives internally at each seam; and [change-review](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/change-review.md), which it runs once per pull request, before marking it ready. It sits downstream of the planning skills and trusts them. It does not re-validate the shape of what it was handed, so a badly-structured map or a horizontally-layered ticket gets built as written.

That trust is why [wayfinder](https://aihero.dev/skills-wayfinder) merges onto the chain at [to-spec](https://aihero.dev/skills-to-spec) rather than looping its map straight into `implement`. Go straight to `implement` from a map only when the effort turned out small.

[ask-matt](https://aihero.dev/skills-ask-matt) is the router over the whole set when you are not sure which flow you are in.
