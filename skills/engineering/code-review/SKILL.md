---
name: code-review
description: "Review the changes since a fixed point (commit, branch, tag, or merge-base) with a deterministic module-isolation pre-check followed by two parallel review axes: Standards (does the code follow this repo's documented coding standards?) and Spec (does the code match what the originating issue/Module Spec and interface contracts asked for?). Use when the user wants to review a branch, a PR, work-in-progress changes, or asks to \"review since X\"."
---

Two-axis review of the changes since a fixed point the user supplies, preceded by a deterministic module-isolation pre-check when an **Owned scope** is declared:

- **Standards**: does the code conform to this repo's documented coding standards?
- **Spec**: does the code faithfully implement the originating issue / **Module spec** and its versioned **Interface contracts** (`C-xx@vN`)?

Both axes run as **parallel sub-agents** so they don't pollute each other's context, then this skill aggregates their findings. Start every sub-agent with a fresh context window.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`.

## Process

### 1. Pin the fixed point or PR/MR

Whatever the user said is the review target:

- **A GitHub PR (or issue backed by an open PR)** (`#42`, `PR 42`, or a GitHub PR URL): GitHub shares one number space across issues and PRs, so try `gh pr view <n> --json number,title,body,baseRefName,headRefName,headRefOid,commits` first; if `#<n>` is an issue rather than a PR, query `gh issue view <n> --json closedByPullRequestsReferences` to locate its open PR and review that PR. Inspect the diff with `gh pr diff <n>` (or `git fetch origin pull/<n>/head && git diff --merge-base origin/<baseRefName> FETCH_HEAD`, separating the two refs with a space, never `..`) and changed paths with `gh pr diff <n> --name-only`.
- **A GitLab MR** (`!42`, `MR 42`, or a GitLab MR URL): GitLab numbers issues (`#42`) and MRs (`!42`) separately, so never pass a `#42` issue number directly to `glab mr view` (if given `#42` on GitLab, look up its open MR via `glab mr list --state opened --search "#42"` first). Fetch metadata via `glab mr view <n> -F json`, diff via `glab mr diff <n>`, and changed paths/commits via `glab api projects/:id/merge_requests/<n>/changes` and `glab api projects/:id/merge_requests/<n>/commits`.
- **A local git fixed point** (a commit SHA, branch name, tag, `main`, `HEAD~5`, etc.; if the user specified nothing, ask for one): the diff is `git diff --merge-base <fixed-point>` plus untracked files (`git ls-files --others --exclude-standard`). Changed paths are `git diff --name-only --merge-base <fixed-point>` plus `git ls-files --others --exclude-standard`. List commits with `git log <fixed-point>..HEAD --oneline`.

Before going further, confirm the ref or PR/MR resolves and the diff is non-empty. A bad ref or empty diff should fail here, not inside two parallel sub-agents.

### 2. Identify the spec source and run the deterministic module-isolation pre-check

Look for the originating spec, in this order:

1. Issue references in the PR/MR body or commit messages (`Closes #45`, `#123`, etc.), fetched via the workflow in the tracker doc. When an issue is a child ticket of a **Module spec** (or **Feature spec**), also fetch its parent **Module spec** and parent **Feature spec** so **Owned scope**, **Shared scope policy**, and authoritative `C-xx@vN` **Interface contracts** are available in full.
2. A path the user passed as an argument.
3. A spec file under `docs/`, `specs/`, or `.scratch/` matching the branch name, module, or feature.
4. If nothing is found, ask the user where the spec is. If they say there isn't one, the **Spec** sub-agent will skip and report "no spec available".

**Deterministic module-isolation pre-check (when an Owned scope is declared):**

Unless the issue carries `seam-skeleton` or `composition`, check every changed and untracked path from step 1 against the declared **Owned scope** and **Shared scope policy** (module-tier `<module-root>/docs/GLOSSARY.md` and `<module-root>/docs/adr/` are valid inside **Owned scope** when `<module-root>` is strictly narrower than the repo or `GLOSSARY-MAP.md` context root; edits to root `/GLOSSARY.md`, root `/docs/adr/`, or any `GLOSSARY-MAP.md`-mapped context `GLOSSARY.md` / `<context-root>/docs/adr/` from a single-module implementation branch violate **Owned scope**), and check added imports in the diff for any direct import reaching into another module's private internal files (bypassing its declared `Public interface entrypoint`). Record any breach as a hard violation to surface at the top of `## Module Isolation Pre-check` right above `## Standards`; do not stop the two parallel sub-agents from running.

### 3. Identify the standards sources

Search the repo for every file that documents how code should be written. When `CODING_STANDARDS.md` or `CONTRIBUTING.md` exists, it must be on the list. Include global ADRs under `docs/adr/` that apply, plus module-tier ADRs under `<module-root>/docs/adr/` when reviewing a single module (never sibling modules' internal ADRs).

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

### 4. Spawn both sub-agents in parallel

Issue both sub-agent calls together, in the foreground, each started with a fresh context window, and aggregate the reports they return.

**Standards sub-agent prompt** should include:

- Both diff commands and the commit list.
- The list of standards-source files you found in step 3, **plus the smell baseline from step 3** pasted in full (the sub-agent has no other access to it).
- The brief: "Report, per file/hunk where relevant, (a) every place the diff violates a documented standard: cite the standard (file + the rule); and (b) any baseline smell you spot: name it and quote the hunk. Distinguish hard violations from judgement calls: documented-standard breaches can be hard, but baseline smells are always judgement calls, and a documented repo standard overrides the baseline. Skip anything tooling enforces."

**Spec sub-agent prompt** should include:

- Both diff commands and the commit list.
- The fetched contents (or paths) of the ticket, enclosing **Module spec**, and any authoritative `C-xx@vN` **Interface contracts** from the parent **Feature spec**.
- The brief: "Report: (a) requirements or acceptance criteria the spec asked for that are missing or partial; (b) behaviour in the diff that wasn't asked for (scope creep, including implementing unscheduled sibling tickets); (c) requirements that look implemented but where the implementation looks wrong; and (d) any mismatch between the module's public entrypoint implementation/boundary doubles and the declared `Provided` or `Consumed` Interface Contracts (`C-xx@vN`: signatures, invariants, or declared error modes), or any cross-module import bypassing a peer module's public entrypoint. Quote the spec or contract line for each finding."

If the spec is missing, skip the Spec sub-agent and note this in the final report.

### 5. Aggregate

If step 2 found deterministic owned-scope or private-import breaches, present them first under `## Module Isolation Pre-check`. Then present the two sub-agent reports under `## Standards` and `## Spec` headings, verbatim or lightly cleaned. Do **not** merge or rerank findings, because the two axes are deliberately separate (see _Why two axes_).

End with a one-line summary: total findings per axis (plus pre-check breaches, if any), and the worst issue _within each axis_ (if any). Don't pick a single winner across axes: that's the reranking the separation exists to prevent.

## Why two axes

A change can pass one axis and fail the other:

- Code that follows every standard but implements the wrong thing or breaks an interface contract -> **Standards pass, Spec fail.**
- Code that does exactly what the issue and contract asked but breaks the project's conventions -> **Spec pass, Standards fail.**

Reporting them separately stops one axis from masking the other.
