---
name: ask-matt
description: Ask which skill or flow fits your situation. A router over the skills in this repo.
disable-model-invocation: true
---

# Ask Matt

You don't remember every skill, so ask.

Before stating what a skill does or recommending a step be skipped, read that skill's SKILL.md: the summaries here are for orientation only.

A **flow** is a path through the skills. Most paths run along one **main flow**, and three **on-ramps** merge onto it. Everything else is standalone, or a discipline and vocabulary layer that runs underneath.

## The main flow: idea -> ship

The route most work travels. You have an idea and want it built, either solo inside one module or across an agile team working multiple modules in parallel.

1. **`/grill-with-docs`** sharpens the idea by interview. Start here whenever you are **working in a working directory**: it is stateful, retaining cross-module vocabulary and seam decisions in the **global tier** (root `GLOSSARY.md` and `docs/adr/`), and it settles whether the change fits one deep module or spans multiple modules with explicit **Interface contracts** at every seam. (No working directory? Use `/grill-me` instead, covered under Standalone.)
2. **Branch: can you settle every question in conversation?** If a question needs a runnable answer (state, business logic, a UI you have to see), detour through a prototype, bridged by **`/handoff`** in both directions:
   - **`/handoff`** out, then open a fresh session against that file,
   - **`/prototype`** to answer the question with throwaway code,
   - **`/handoff`** back what you learned, and reference it from the original idea thread.
3. **Branch: is this a multi-session or multi-module build?**
   - **Multi-module team build** -> **`/to-spec`** publishes a top-level parent **Feature spec** (carrying `feature-spec`, the module partition table, and authoritative versioned **Interface contracts** `C-01@v1`), then **`/to-module-specs`** splits it into flat Level 2 unassigned, pull-ready **Module specs** (`module-spec` + `ready-for-agent`, never nested recursively into sub-modules; a module too large for one PR gets several, as **parts** in sequence), an optional prerequisite **`[seam-skeleton]`** (signature-only stubs on the base branch for statically typed direct imports), and a mandatory closing **`Composition slice`** (`composition`, blocked by every **Module spec** plus any Level 2 ICR or standalone `contract-impl` issues, and sole carrier of `Closes #<feature-spec>`). Together with Level 3 child tickets (and Level 3 in-flight `contract-impl` sub-issues), the delivery tracker forms a clean 3-level sub-issue tree (`L1 Feature spec -> L2 Module specs & gates -> L3 intra-module tickets`) that agents traverse upward via native `parent` links.
     - Free developers on the agile team pull ready items on demand. Claiming uses the tracker's assignee lease, and covers the whole module, so two developers never grab the same issue or edit the same module.
     - Inside a pulled **Module spec**, if the module is large enough to warrant deeper internal design before coding, run **`/grill-with-docs`** pointed at that **Module spec**: it verifies your claim lease, checks out the **Module integration branch** (`feat/mod-<module-spec-id>-<module>`), and writes internal sub-concepts and internal implementation ADRs lazily to the module-tier docs strictly inside **Owned scope** without touching root docs (routing any external contract flaw to an `interface-change` issue).
     - The developer then builds the **Module spec** directly with **`/implement`** (when small) or runs **`/to-tickets`** to slice it into module-scoped tracer-bullet tickets ending in a **`[module-acceptance]`** ticket, working them on that shared **Module integration branch** (`feat/mod-<module-spec-id>-<module>`) via **`/implement`** (one ticket per fresh session) or **`/implement-spec`** (concurrent worktree subagents across the module's ready frontier).
   - **Single-module multi-session build** -> **`/to-spec`** (publishes a single-module `ready-for-agent` spec, or several **parts** in sequence when one PR would be too large), then **`/to-tickets`**, then **`/implement`** per ticket or **`/implement-spec`**.
   - **Small change** (a typo, a config value, a one-function fix inside one module) -> **`/implement`** with a plain description or its issue, right here in the same context window. It needs no spec and no new issue, and it skips the heavy verification and review.
   - **Larger single-session change inside one module**, already settled in this conversation -> **`/implement`** right here too, without a spec or an issue. It gets the full review.

   During implementation, every edit runs under **`/module-isolation`** (strictly locked to the module's **Owned scope** and **Shared scope policy**, importing peers only through public entrypoints, testing consumed contracts via contract-faithful doubles) and drives **`/tdd`** (one red-green slice at a time). Whenever a `Consumed` or `Provided` **Interface contract** needs to change, the implementer leaves peer modules untouched and files an **Interface change request** (`interface-change`) routed through **`/triage`**.

   On a GitHub tracker, delivery runs through **PRs and two-tier closing** (the local tracker keeps the same two tiers, with a merge into the base branch in place of the PR):
   - **Tier 1 (intra-module slice tickets)**: the first push of a **Module integration branch** opens a **Draft PR** (`Closes #<module-spec>`). Each ordinary child slice ticket closes immediately upon landing on the **Module integration branch**, unblocking the next intra-module ticket with zero PR-approval wait.
   - **Tier 2 (everything another module may wait for: specs, `seam-skeleton`, `contract-impl`, `bug`, `composition`)**: never close manually before merge. When closing out a **Module spec** or its final `[module-acceptance]` ticket, **`/test-module`** spawns a fresh-context black-box verifier (reading only the global-tier domain docs, the **Module spec**, parent **Feature spec** contracts, and the public entrypoint before reading internals) to run four-dimensional black-box tests. Then **`/change-review`** reviews the whole branch on three axes (standards, spec, correctness). It runs once per PR, not once per ticket. Once both pass, **`/pr`** shapes the PR body (visual summary, `Module & Contract Scope`, verification evidence, merge danger, and one `Closes #<gate-issue>` line per Tier 2 issue) and the PR passes the tracker's **Ready gate** to become **Ready for review**. Merging the PR into the default base branch automatically closes the **Module spec** and safely unblocks the closing **Composition slice** (whose own PR merges last to close the **Feature spec**). Reach for **`/test-module`** or **`/change-review`** (including `/change-review #42`) standalone any time you want an independent check of a module, branch, or teammate's PR, or straight after a risky ticket (a migration, concurrency, permissions) that later tickets will build on.
   - **A Ready PR gets review comments, fails CI or conflicts with the base** -> **`/implement`** on its issue or PR. It fixes what belongs to the PR and answers the reviewers. Merging stays with your team.

4. **`/retro`** closes the loop. After a build, and especially one that went sideways, it looks back over the session and suggests changes to the agent's **environment**, not the code: navigation pointers, automated checks, the coding standards `/change-review` enforces, steering files, tooling.

### Context hygiene

Keep planning steps in **one unbroken context window** (do not compact or clear between `/grill-with-docs`, `/to-spec`, and `/to-module-specs` or `/to-tickets`) so the grilling, contracts, and specs share the same primary-source thinking. Each pulled `/implement` run then starts fresh from its **Module spec** or ticket.

The limit on this is the **[smart zone](https://www.aihero.dev/ai-coding-dictionary/smart-zone)**: the window (~150k tokens on state-of-the-art models) within which the model still reasons sharply. If a session approaches it before slicing finishes, `/compact` at the nearest phase boundary and carry on (see Phase boundaries).

## On-ramps

A starting situation that generates work, then merges onto the main flow.

- **Bugs, feature requests, and cross-module interface change requests piling up** -> **`/triage`**. It moves incoming issues through triage roles and produces agent-ready briefs. For an approved `interface-change` (ICR), it bumps the contract version (`C-xx@v(N+1)`) on the **Feature spec** and routes the work by the provider module's live state: the requester's own ticket when it is the provider, an unclaimed **Module spec** updated in place, a `contract-impl` sub-issue for the holder while the module is in flight, or a separate `contract-impl` once its PR is Ready or merged. A breaking change with other consumers rolls out as expand, migrate, contract. While the **Feature spec** is open, the requester carries on with new code against a double of the new version, without waiting for the provider. Calls already on the base branch move later, in their own migration issue. An enhancement that spans modules gets no brief: triage records what is settled and sends you to **`/to-spec <issue>`**, which joins the main flow and closes the original issue. It also finds PRs that were closed without merging and rolls their issues back.

  Triage is for incoming bugs, external requests, and cross-module ICRs. Specs and tickets emitted by `/to-module-specs` and `/to-tickets` are already agent-ready, so **do not triage them**.

- **Something's broken** -> **`/diagnosing-bugs`**. Refuses to theorise until it has a **tight feedback loop** that goes red on *this* bug, diagnoses across seams as needed, then applies the fix strictly inside **Owned scope** under `/module-isolation` (or files a bug / `interface-change` issue against the owning peer module).

- **A huge, foggy effort: a greenfield project or large multi-module build, too big for one session** -> **`/wayfinder`**. Charts a **shared map** of **decision tickets** on the issue tracker (a dedicated 2-level exploration tree) and resolves them one at a time (using read-modify-write map updates so concurrent sessions do not overwrite each other), settling module partitioning and inter-module interface contracts before closing. When the map clears, merge onto the main flow at **`/to-spec`** (passing the map issue, which publishes a top-level root spec citing `Derived from #<map>`, back-links it on the map, and offers to close the completed map), then **`/to-module-specs`**.

## Codebase health

Not feature work, just upkeep.

- **`/improve-codebase-architecture`** surfaces **deepening opportunities** across the codebase as a visual HTML report, then grills through whichever candidate you pick. When a chosen deepening refactor crosses multiple modules, take it into the main flow at `/to-spec` and `/to-module-specs`.

## Discipline and vocabulary underneath

Model-invoked references and disciplines that run *beneath* the orchestration skills:

- **`/domain-modeling`**: sharpen the project's *domain* language across two tiers (global `GLOSSARY.md` + `docs/adr/` for shared seams and external contracts; lazy module-tier `<module-root>/docs/GLOSSARY.md` + `<module-root>/docs/adr/` inside **Owned scope** for internal module concepts and decisions).
- **`/codebase-design`**: the deep-module and versioned **Interface contract** vocabulary (module, interface, depth, seam, adapter, leverage, locality, `C-xx@vN`).
- **`/module-isolation`**: enforce single-module **Owned scope**, public-entrypoint imports, claim lease re-verification, Hyrum's Law cross-module test protection, and the bidirectional ICR protocol.
- **`/test-module`**: independent fresh-context black-box verification of a module against its **Module spec** and versioned **Interface contracts**.

## Phase boundaries

A **phase** is a chunk of work inside a session: the grilling, the implementation, the verification. At the **boundary** between two of them you have five options:

- **Continue**: stay put. Costs nothing, loses nothing.
- **`/clear`**: empty the window, when nothing here matters to what's next.
- **`/handoff`** writes a portable markdown file. Narrow: only for a **new harness**, a **new directory**, a **colleague**, or forking a side task **mid-phase**.
- **Subagent**: send a tightly-scoped task to its own fresh context window and get a report back.
- **`/compact`** compresses this context and seeds a fresh session with it. The **default**, at the bottom of the tree rather than the first reach.

Read [PHASE-BOUNDARIES.md](PHASE-BOUNDARIES.md) for the ordered tree.

## Standalone

Off the main flow entirely.

- **`/grill-me`**: stateless relentless interview when you are **not working in a working directory**.
- **`/grilling`**: the reusable interview primitive behind `/grill-me`, `/grill-with-docs`, `/triage`, `/wayfinder`, and `/improve-codebase-architecture`.
- **`/prototype`**: build a small, throwaway program to answer one UI or state/logic design question, preserved on a `prototype/<name>` branch.
- **`/research`**: delegate primary-source investigation to a **background agent** and capture a cited Markdown report.
- **`/to-questionnaire`**: interview you about the *send* and produce a Markdown questionnaire for the colleague or stakeholder holding missing answers.
- **`/wizard`**: generate an interactive bash script walking a human through steps only a human can perform (provisioning credentials, dashboards, cutovers).
- **`/wait-what`**: re-pitch a message that didn't land in plain English using `GLOSSARY.md` vocabulary.
- **`/teach`**: learn a concept over multiple sessions using the current directory as a stateful workspace.
- **`/writing-for-agents`**: reference guide for writing skills, `AGENTS.md`, and agent-consumed docs.

## Precondition

**`/setup-matt-pocock-skills`**: run once per repo before your first engineering flow, and again after updating the skills, to configure the issue tracker, claiming primitives, modular workflow labels, triage labels, and domain doc layout.
