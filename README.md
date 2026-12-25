# Modular Team Skills

Universal, agent-agnostic engineering skills for **contract-first, module-isolated agile software teams**.

> **Attribution:** This project is a secondary development and team-engineering adaptation based on Matt Pocock's [**`mattpocock/skills`**](https://github.com/mattpocock/skills) (MIT License). It preserves the original composable workflow philosophy (*real engineering, not vibe coding*) and extends it from solo full-repo builds to multi-developer agile pull workflows with explicit module seams, versioned interface contracts, atomic issue claiming, cross-module interface change requests, and independent black-box module verification.

## What This Adaptation Adds for Agile Teams

Upstream `mattpocock/skills` assumes a single developer takes one feature spec and edits across the entire repository on one branch. When multiple developers (each driving their own coding agent) work concurrently, cross-module edits cause merge collisions, implicit coupling, and duplicate ticket pickup.

**Modular Team Skills** introduces six team-scale mechanisms while keeping every skill portable across Claude Code, Codex, GitHub Copilot, Gemini CLI, Cursor, Windsurf, OpenCode, and Antigravity:

1. **Pre-Development Module Partition & Versioned Interface Contracts (`C-01@v1`)**: [`/wayfinder`](./skills/engineering/wayfinder/SKILL.md), [`/grill-with-docs`](./skills/engineering/grill-with-docs/SKILL.md), and [`/to-spec`](./skills/engineering/to-spec/SKILL.md) settle disjoint module **Owned scopes**, acyclic dependency direction, composition-root ownership, and explicit seam contracts before implementation begins, while [`/domain-modeling`](./skills/engineering/domain-modeling/SKILL.md) separates **global** seam docs (`/GLOSSARY.md`, `/docs/adr/`) from lazy **module-tier** internal docs (`<module-root>/docs/GLOSSARY.md`, `<module-root>/docs/adr/`) inside each module's **Owned scope**.
2. **Agile Pull-Ready `Module Specs`**: [`/to-module-specs`](./skills/engineering/to-module-specs/SKILL.md) splits a multi-module Feature Spec into self-contained, **unassigned** `Module Specs`, a mandatory closing `composition` slice, and an optional signature-only `seam-skeleton` so any available developer can pull work without top-down pre-assignment bottlenecks.
3. **Atomic Issue Claiming & Lease Verification**: Tracker primitives prevent two developers from picking up the same issue, or two issues in the same module, via pre-claim checks, deterministic simultaneous-claim tie-breaking, parent-to-child lease inheritance, and pre-commit / pre-push lease re-checks.
4. **Strict Module Isolation & Bidirectional Interface Change Requests (ICR)**: [`/module-isolation`](./skills/engineering/module-isolation/SKILL.md) keeps internal edits inside **Owned scope** and tests external dependencies via contract-faithful doubles. Whenever a `Consumed` or `Provided` contract must change, the implementer leaves peer modules untouched and files an `interface-change` issue routed through [`/triage`](./skills/engineering/triage/SKILL.md).
5. **Fresh-Context Black-Box Module Verification**: [`/test-module`](./skills/engineering/test-module/SKILL.md) dispatches a fresh-context verifier that derives a four-dimensional test matrix from the global domain docs and the `Module Spec` before reading internals, then authors and executes black-box tests through the module's public entrypoint.
6. **PR-Driven State Machine & Two-Tier Closing**: [`/implement`](./skills/engineering/implement/SKILL.md), [`/implement-spec`](./skills/engineering/implement-spec/SKILL.md), and [`/pr`](./skills/engineering/pr/SKILL.md) aggregate each module's slices onto one **Module integration branch** (`feat/mod-<id>-<module>`) with an auto-opened Draft PR: intra-module child slice tickets close immediately on push (zero self-blocking), whereas cross-module gates (`seam-skeleton`, `module-spec`, `contract-impl`, cross-module `bug`, `composition`) close automatically via `Closes #<n>` only when their PR merges into the default base branch.

## Installation (30-second setup)

A plugin updates itself. `skills.sh` copies editable files into your project, and you update them by hand. Pick one per agent, because installing both gives you every skill twice.

### 1. Get the skills

<details>
<summary><strong>Claude Code</strong></summary>

```bash
claude plugin marketplace add lucianmarden/modular-team-skills
claude plugin install modular-team-skills@lucianmarden
```

</details>

<details>
<summary><strong>Codex</strong></summary>

```bash
codex plugin marketplace add lucianmarden/modular-team-skills
codex plugin add modular-team-skills@lucianmarden
```

Updates itself at startup.

</details>

<details>
<summary><strong>GitHub Copilot</strong> (CLI and VS Code)</summary>

```bash
copilot plugin marketplace add lucianmarden/modular-team-skills
copilot plugin install modular-team-skills@lucianmarden
```

Then, once, add to `~/.copilot/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "lucianmarden": { "source": { "source": "github", "repo": "lucianmarden/modular-team-skills" }, "autoUpdate": true }
  }
}
```

In VS Code, run **Chat: Install Plugin From Source** and enter `https://github.com/lucianmarden/modular-team-skills`. It updates daily.

</details>

<details>
<summary><strong>Gemini CLI</strong> (manual updates)</summary>

```bash
gemini skills install https://github.com/lucianmarden/modular-team-skills.git --path skills/engineering
gemini skills install https://github.com/lucianmarden/modular-team-skills.git --path skills/productivity
```

Re-run both commands to update.

</details>

<details>
<summary><strong>Antigravity</strong> (manual updates)</summary>

```bash
agy plugin install https://github.com/lucianmarden/modular-team-skills
```

Re-run the command to update.

</details>

<details>
<summary><strong>Any other agent, or editable files</strong> (manual updates)</summary>

```bash
npx skills@latest add lucianmarden/modular-team-skills -a <agent>  # cursor, opencode, devin, windsurf, amp, pi; omit -a to choose
```

When the installer asks which skills to take, include `setup-matt-pocock-skills`. To update, run `npx skills@latest update`, and re-run `add` to pick up new skills.

</details>

### 2. Run `/setup-matt-pocock-skills`

In your agent, run it once per repo. It will:

- Configure your issue tracker and agile claiming primitives (GitHub, local files, or a custom tracker you describe)
- Ensure modular workflow labels (`feature-spec`, `module-spec`, `interface-change`, `contract-impl`, `seam-skeleton`, `composition`), wayfinding labels and triage labels exist
- Record your domain glossary and ADR layout (re-run `/setup-matt-pocock-skills` after major skill updates so `docs/agents/issue-tracker.md` and `docs/agents/domain.md` pick up new PR and domain-tier conventions)

## Reference

These split on one axis: who can invoke them. **User-invoked** skills are reachable only when you type them (e.g. `/grill-me`); their job is to orchestrate. **Model-invoked** skills can be invoked by you _or_ reached for automatically by the agent when the task fits; they hold the reusable discipline. A user-invoked skill may invoke model-invoked skills, but never another user-invoked one.

### Engineering

Skills for daily code work across modular agile teams.

**User-invoked**

- **[ask-matt](./skills/engineering/ask-matt/SKILL.md)**: Ask which skill or flow fits your situation. A router over the user-invoked skills in this repo.
- **[grill-with-docs](./skills/engineering/grill-with-docs/SKILL.md)**: Grilling session that sharpens a feature plan or Module Spec, settles deep module seams and interface contracts, and updates global or module-scoped `GLOSSARY.md` and ADRs inline.
- **[triage](./skills/engineering/triage/SKILL.md)**: Move bugs, enhancements, and cross-module interface change requests (`interface-change`) through a state machine of triage roles.
- **[improve-codebase-architecture](./skills/engineering/improve-codebase-architecture/SKILL.md)**: Scan a codebase for deepening opportunities, present them as a visual HTML report, then grill through whichever one you pick.
- **[setup-matt-pocock-skills](./skills/engineering/setup-matt-pocock-skills/SKILL.md)**: Configure this repo for the engineering skills (issue tracker, claiming primitives, modular labels, triage labels, domain doc layout). Run once per repo.
- **[to-spec](./skills/engineering/to-spec/SKILL.md)**: Turn the current conversation or a cleared wayfinder map into a spec with user stories, module partition, and versioned inter-module interface contracts.
- **[to-module-specs](./skills/engineering/to-module-specs/SKILL.md)**: Split a multi-module Feature Spec into self-contained, unassigned Module Specs, a closing composition slice, and an optional seam-skeleton issue for agile pull-based team development.
- **[to-tickets](./skills/engineering/to-tickets/SKILL.md)**: Break a single-module spec or Module Spec into module-scoped tracer-bullet tickets plus a closing module-acceptance ticket, each declaring its blocking edges.
- **[implement](./skills/engineering/implement/SKILL.md)**: Claim and build a Module Spec or ticket on its Module integration branch inside owned scope, driving `/tdd`, `/test-module`, `/change-review`, and two-tier PR close-out.
- **[implement-spec](./skills/engineering/implement-spec/SKILL.md)**: Claim and implement a whole Module Spec on one Module integration branch across a task graph of implementer subagents, enforcing owned-scope gates, `/test-module`, `/change-review`, and Draft-to-Ready PR delivery.
- **[wayfinder](./skills/engineering/wayfinder/SKILL.md)**: Plan a huge chunk of work, more than one agent session can hold, as a shared map of decision tickets on the issue tracker, and resolve them one at a time until the way to the destination is clear.
- **[retro](./skills/engineering/retro/SKILL.md)**: Suggest improvements to the coding agent's environment (navigation, automated checks, coding standards, steering files, tooling) after a session, most severe first.

**Model-invoked**

- **[module-isolation](./skills/engineering/module-isolation/SKILL.md)**: Enforce single-module owned-scope boundaries, public-entrypoint imports, lease re-verification, and the bidirectional Interface Change Request (ICR) issue protocol across modules.
- **[test-module](./skills/engineering/test-module/SKILL.md)**: Verify a module's implementation against its Module Spec and versioned interface contracts through black-box functional, invariant, error-mode, and boundary-fault tests in a fresh context window.
- **[prototype](./skills/engineering/prototype/SKILL.md)**: Build a throwaway prototype to answer a design question, either a single shareable HTML file for state/logic questions, or several radically different UI variations toggleable from one route.
- **[diagnosing-bugs](./skills/engineering/diagnosing-bugs/SKILL.md)**: Disciplined diagnosis loop for hard bugs and performance regressions: build a feedback loop that goes red on this bug, minimise, hypothesise, instrument, fix within owned scope, and regression-test.
- **[research](./skills/engineering/research/SKILL.md)**: Investigate a question against high-trust primary sources and capture the findings as a cited Markdown file in the repo, run as a background agent.
- **[tdd](./skills/engineering/tdd/SKILL.md)**: Test-driven development with a red-green-refactor loop. Builds features or fixes bugs one vertical slice at a time.
- **[domain-modeling](./skills/engineering/domain-modeling/SKILL.md)**: Actively build and sharpen a project's domain model across global seam docs (`/GLOSSARY.md`, `/docs/adr/`) and lazy module-tier internal docs (`<module-root>/docs/GLOSSARY.md`, `<module-root>/docs/adr/`).
- **[codebase-design](./skills/engineering/codebase-design/SKILL.md)**: Shared discipline and vocabulary for designing deep modules and versioned inter-module interface contracts: a lot of behaviour behind a small interface, placed at a clean seam, testable through that interface.
- **[change-review](./skills/engineering/change-review/SKILL.md)**: Deterministic owned-scope pre-check followed by a three-axis review of a PR or diff since a fixed point: **Standards** (repo coding standards, module ADRs, and a Fowler smell baseline) **Spec** (functional requirements plus provided/consumed interface contracts), and **Correctness** (defects with a named trigger), run as parallel sub-agents.
- **[pr](./skills/engineering/pr/SKILL.md)**: Shape and publish modular pull request bodies: a visual summary, module owned-scope and contract versions (`C-xx@vN`), before/after and `/test-module` evidence, merge-danger call, and two-tier `Closes #` lifecycle.
- **[wizard](./skills/engineering/wizard/SKILL.md)**: Generate an interactive bash wizard that walks a human through steps only they can perform: provisioning infrastructure, setting up credentials or CI secrets, walking an unfamiliar third-party dashboard, or running a one-off migration or cutover.

### Productivity

General workflow tools, not code-specific.

**User-invoked**

- **[grill-me](./skills/productivity/grill-me/SKILL.md)**: Get relentlessly interviewed about a plan or design until every branch of the design tree is resolved.
- **[handoff](./skills/productivity/handoff/SKILL.md)**: Compact the current conversation into a handoff document so another agent can continue the work.
- **[teach](./skills/productivity/teach/SKILL.md)**: Teach the user a new skill or concept over multiple sessions, using the current directory as a stateful teaching workspace.
- **[to-questionnaire](./skills/productivity/to-questionnaire/SKILL.md)**: Turn a decision you can't answer alone into a Markdown questionnaire for the one person who can, filled in async, or together over a meeting. It grills you about the send (who it's for, what you need back), not the subject.
- **[wait-what](./skills/productivity/wait-what/SKILL.md)**: Fire this the moment a message doesn't land. The agent re-pitches it with the context you're missing, in plain English, using your `GLOSSARY.md` vocabulary.

**Model-invoked**

- **[grilling](./skills/productivity/grilling/SKILL.md)**: Interview the user relentlessly about a plan, decision, or idea until every branch of the design tree is resolved. The reusable interview primitive behind `grill-me`, `grill-with-docs`, `triage`, `wayfinder` and `improve-codebase-architecture`.
- **[writing-for-agents](./skills/productivity/writing-for-agents/SKILL.md)**: Writing documents for agents: skills, AGENTS.md/CLAUDE.md, and any doc an agent reaches by a pointer.

## Credits & License

Originally created by [Matt Pocock](https://github.com/mattpocock) in [`mattpocock/skills`](https://github.com/mattpocock/skills). Adapted for modular agile team engineering in [`lucianmarden/modular-team-skills`](https://github.com/lucianmarden/modular-team-skills). Released under the [MIT License](./LICENSE).
