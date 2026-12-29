---
name: change-review
description: "Review the changes since a fixed point (commit, branch, tag, or merge-base) with a deterministic module-isolation pre-check followed by three parallel review axes: Standards (does the code follow this repo's documented coding standards?), Spec (does the code match what the originating issue/Module Spec and interface contracts asked for?) and Correctness (does the code break on some input or state?). Use when the user wants to review a branch, a PR, work-in-progress changes, or asks to \"review since X\"."
---

Three-axis review of the changes since a fixed point the user supplies, preceded by a deterministic module-isolation pre-check when an **Owned scope** is declared:

- **Standards**: does the code conform to this repo's documented coding standards?
- **Spec**: does the code faithfully implement the originating issue / **Module spec** and its versioned **Interface contracts** (`C-xx@vN`)?
- **Correctness**: does the code break on some input, state or timing, whatever the spec says?

The axes run as **parallel sub-agents** so they don't pollute each other's context, then this skill aggregates their findings. Start every sub-agent with a fresh context window.

The issue tracker should have been provided to you. If not, or if its doc lacks an operation a skill names or a script it calls, tell the user to run `/setup-matt-pocock-skills`.

## Process

### 1. Pin the fixed point or PR

Whatever the user said is the review target:

- **A GitHub PR (or issue backed by an open PR)** (`#42`, `PR 42`, or a GitHub PR URL): GitHub shares one number space across issues and PRs, so try `gh pr view <n> --json number,title,body,baseRefName,headRefName,headRefOid,commits` first; if `#<n>` is an issue rather than a PR, run the tracker doc's **Open PR lookup** and review the `OPEN` PR it returns. Inspect the diff with `gh pr diff <n>` (or `git fetch origin <baseRefName> && git fetch origin pull/<n>/head && git diff --merge-base origin/<baseRefName> FETCH_HEAD`, in that order and with a space between the refs, never `..`) and changed paths with `gh pr diff <n> --name-only`.
- **A local git fixed point** (a commit SHA, branch name, tag, `main`, `HEAD~5`, etc.; if the user specified nothing, ask for one): the diff is `git diff --merge-base <fixed-point>` plus untracked files (`git ls-files --others --exclude-standard`). Changed paths are `git diff --name-only --merge-base <fixed-point>` plus `git ls-files --others --exclude-standard`. List commits with `git log <fixed-point>..HEAD --oneline`.

Before going further, confirm the ref or PR resolves and the diff is non-empty. A bad ref or empty diff should fail here, not inside three parallel sub-agents.

### 2. Identify the spec source and run the deterministic module-isolation pre-check

Look for the originating spec, in this order:

1. Issue references in the PR body or commit messages (`Closes #45`, `#123`, etc.), fetched via the workflow in the tracker doc. When an issue is a child ticket of a **Module spec** (or **Feature spec**), also fetch its parent **Module spec** and parent **Feature spec** so **Owned scope**, **Shared scope policy**, and authoritative `C-xx@vN` **Interface contracts** are available in full. If the issue has a `Contract record:` line, fetch that issue too: the versions it lists replace the **Feature spec**'s.
2. A path the user passed as an argument.
3. A spec file under `docs/`, `specs/`, or `.scratch/` matching the branch name, module, or feature.
4. If nothing is found, ask the user where the spec is. If they say there isn't one, the **Spec** sub-agent will skip and report "no spec available".

**Deterministic module-isolation pre-check (when an Owned scope is declared):**

For a `seam-skeleton` or `composition`, the **Owned scope** is the `Allowed paths` section of its body. Call the Skill tool with "module-isolation" and run its scope check with the fixed point as the base ref. It reads the checked-out branch, so for a PR that is not checked out, run it in a temporary worktree of the PR's head (`git worktree add --detach <path> FETCH_HEAD` after step 1's fetch) with `origin/<baseRefName>`, and remove that worktree afterwards. Also check added imports in the diff for any direct import reaching into another module's private internal files (bypassing its declared `Public interface entrypoint`). Record any breach, or a scope check that could not run, as a hard violation to surface at the top of `## Module Isolation Pre-check` right above `## Standards`; do not stop the parallel sub-agents from running.

### 3. Identify the standards sources

Search the repo for every file that documents how code should be written. When `CODING_STANDARDS.md` or `CONTRIBUTING.md` exists, it must be on the list. Include global ADRs under `docs/adr/` that apply, plus the module-tier ADRs when reviewing a single module (never sibling modules' internal ADRs).

On top of whatever the repo documents, the Standards axis always carries the **smell baseline** below: a fixed set of Fowler code smells (_Refactoring_, ch.3) that applies even when a repo documents nothing. Two rules bind it:

- **The repo overrides.** A documented repo standard always wins; where it endorses something the baseline would flag, suppress the smell.
- **Always a judgement call.** Each smell is a labelled heuristic ("possible Feature Envy"), never a hard violation. Like any standard here, skip anything tooling already enforces.

Each smell reads *what it is* -> *how to fix*; match it against the diff:

- **Mysterious Name**: a function, variable, or type whose name doesn't reveal what it does or holds. -> rename it; if no honest name comes, the design's murky.
- **Duplicated Code**: the same logic shape appears in more than one hunk or file in the change. -> extract the shared shape, call it from both.
- **Feature Envy**: a method that reaches into another object's data more than its own. -> move the method onto the data it envies.
- **Data Clumps**: the same few fields or params keep travelling together (a type wanting to be born). -> bundle them into one type, pass that.
- **Primitive Obsession**: a primitive or string standing in for a domain concept that deserves its own type. -> give the concept its own small type.
- **Repeated Switches**: the same `switch`/`if`-cascade on the same type recurs across the change. -> replace with polymorphism, or one map both sites share.
- **Shotgun Surgery**: one logical change forces scattered edits across many files in the diff. -> gather what changes together into one module.
- **Divergent Change**: one file or module is edited for several unrelated reasons. -> split so each module changes for one reason.
- **Speculative Generality**: abstraction, parameters, or hooks added for needs the spec doesn't have. -> delete it; inline back until a real need shows.
- **Message Chains**: long `a.b().c().d()` navigation the caller shouldn't depend on. -> hide the walk behind one method on the first object.
- **Middle Man**: a class or function that mostly just delegates onward. -> cut it, call the real target direct.
- **Refused Bequest**: a subclass or implementer that ignores or overrides most of what it inherits. -> drop the inheritance, use composition.

### 4. Spawn the three sub-agents in parallel

Issue all three sub-agent calls together, each started with a fresh context window. Some harnesses always run sub-agents in the background, so do not start step 5 until every report has come back.

**Standards sub-agent prompt** should include:

- Both diff commands and the commit list.
- The list of standards-source files you found in step 3, **plus the smell baseline from step 3** pasted in full (the sub-agent has no other access to it).
- The brief: "Report, per file/hunk where relevant, (a) every place the diff violates a documented standard: cite the standard (file + the rule); and (b) any baseline smell you spot: name it and quote the hunk. Distinguish hard violations from judgement calls: documented-standard breaches can be hard, but baseline smells are always judgement calls, and a documented repo standard overrides the baseline. Give a file and line for every finding. Report every hard violation, but only the five smells most worth fixing, plus a count of the rest. Skip anything tooling enforces."

**Spec sub-agent prompt** should include:

- Both diff commands and the commit list.
- The fetched contents (or paths) of the ticket, enclosing **Module spec**, and any authoritative `C-xx@vN` **Interface contracts** from their **Contract record** (the parent **Feature spec**, or the issue named on a `Contract record:` line).
- The brief: "Report: (a) requirements or acceptance criteria the spec asked for that are missing or partial; (b) behaviour in the diff that wasn't asked for (scope creep, including implementing unscheduled sibling tickets); (c) requirements that look implemented but where the implementation looks wrong; and (d) any mismatch between the module's public entrypoint implementation/boundary doubles and the declared `Provided` or `Consumed` Interface Contracts (`C-xx@vN`: signatures, invariants, or declared error modes), or any cross-module import bypassing a peer module's public entrypoint. Quote the spec or contract line for each finding, and give the file and line in the code that shows it."

**Correctness sub-agent prompt** should include:

- Both diff commands and the commit list.
- The brief: "Find defects this diff introduces or makes reachable: wrong results, crashes, races, mishandled empty or boundary input, unhandled failures, resource leaks, security holes, and callers broken by changed behaviour. Read the surrounding code and the callers, not just the hunks. For each finding give the file and line, the concrete input or state that triggers it, and what goes wrong. Leave out anything whose trigger you cannot name, bugs the diff neither caused nor exposed, and style, standards or missing requirements, which other reviewers cover."

If the spec is missing, skip the Spec sub-agent and note this in the final report. The other two still run.

### 5. Aggregate

If step 2 found deterministic owned-scope or private-import breaches, present them first under `## Module Isolation Pre-check`. Then present the sub-agent reports under `## Standards`, `## Spec` and `## Correctness` headings, verbatim or lightly cleaned. Do **not** merge or rerank findings, because the axes are deliberately separate (see _Why three axes_).

End with a one-line summary: total findings per axis (plus pre-check breaches, if any), and the worst issue _within each axis_ (if any). Don't pick a single winner across axes: that's the reranking the separation exists to prevent.

### 6. Fix once (only when the calling skill or the user asked for fixes)

A finding is a lead, not a fact: open the cited code and confirm it before changing anything. Fix the confirmed hard violations, **Spec** findings and **Correctness** findings; for a Correctness finding, write the failing test first when a seam reaches it. Fix a judgement call only when the change is small and clearly better. List what you left alone and why.

One round is enough. Check the fixes with the tests that cover them, and don't run this review again on its own fixes: a reviewer asked to find problems always finds some.

## Why three axes

A change can pass two axes and fail the third:

- Code that follows every standard but implements the wrong thing or breaks an interface contract -> **Spec fail.**
- Code that does exactly what the issue and contract asked but breaks the project's conventions -> **Standards fail.**
- Code that is clean and matches the spec, but loses an update when two requests overlap -> **Correctness fail.** The spec never mentioned it, so the Spec axis has no line to check it against.

Reporting them separately stops one axis from masking another.
