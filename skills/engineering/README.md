# Engineering

Skills for daily software engineering work, adapted for contract-first, module-isolated agile teams.

## User-invoked

Reachable only when you type them (Claude Code: `disable-model-invocation: true`; Codex: `policy.allow_implicit_invocation: false` in `agents/openai.yaml`).

- **[ask-matt](./ask-matt/SKILL.md)**: Ask which skill or flow fits your situation. A router over the user-invoked skills in this repo.
- **[grill-with-docs](./grill-with-docs/SKILL.md)**: Grilling session that sharpens a feature plan or Module Spec, settles deep module seams and interface contracts, and updates global or module-scoped `GLOSSARY.md` and ADRs inline.
- **[triage](./triage/SKILL.md)**: Move bugs, enhancements, and cross-module interface change requests (`interface-change`) through a state machine of triage roles.
- **[improve-codebase-architecture](./improve-codebase-architecture/SKILL.md)**: Scan a codebase for deepening opportunities, present them as a visual HTML report, then grill through whichever one you pick.
- **[setup-matt-pocock-skills](./setup-matt-pocock-skills/SKILL.md)**: Configure this repo for the engineering skills (issue tracker, claiming primitives, modular workflow labels, triage labels, domain doc layout). Run once per repo, and again after updating the skills.
- **[to-spec](./to-spec/SKILL.md)**: Turn the current conversation, a tracker issue or a cleared wayfinder map into a spec with user stories, module partition, and versioned inter-module interface contracts.
- **[to-module-specs](./to-module-specs/SKILL.md)**: Split a multi-module Feature Spec into self-contained, unassigned Module Specs, a closing composition slice, and an optional seam-skeleton issue for agile pull-based team development.
- **[to-tickets](./to-tickets/SKILL.md)**: Break a single-module spec or Module Spec into module-scoped tracer-bullet tickets plus a closing module-acceptance ticket, each declaring its blocking edges.
- **[implement](./implement/SKILL.md)**: Claim and build a Module Spec or ticket on its Module integration branch inside owned scope, driving `/tdd`, `/test-module`, `/change-review`, and two-tier PR close-out.
- **[implement-spec](./implement-spec/SKILL.md)**: Claim and implement a whole Module Spec on one Module integration branch across a task graph of implementer subagents, enforcing owned-scope gates, `/test-module`, `/change-review`, and Draft-to-Ready PR delivery.
- **[wayfinder](./wayfinder/SKILL.md)**: Plan a huge chunk of work (more than one agent session can hold) as a shared map of decision tickets on the issue tracker, resolved one at a time until the way to the destination is clear.
- **[retro](./retro/SKILL.md)**: Suggest improvements to the coding agent's environment (navigation, automated checks, coding standards, steering files, tooling) after a session, most severe first.

## Model-invoked

Model- or user-reachable (rich trigger phrasing so the model can reach for them).

- **[module-isolation](./module-isolation/SKILL.md)**: Enforce single-module owned-scope boundaries, public-entrypoint imports, lease re-verification, and the bidirectional Interface Change Request (ICR) issue protocol across modules.
- **[test-module](./test-module/SKILL.md)**: Verify a module's implementation against its Module Spec and versioned interface contracts through black-box functional, invariant, error-mode, and boundary-fault tests in a fresh context window.
- **[prototype](./prototype/SKILL.md)**: Build a throwaway prototype to answer a design question: a single shareable HTML file for state/logic, or several toggleable UI variations.
- **[diagnosing-bugs](./diagnosing-bugs/SKILL.md)**: Disciplined diagnosis loop for hard bugs and performance regressions: build a feedback loop that goes red on this bug, minimise, hypothesise, instrument, fix within owned scope (or file a cross-module issue), and regression-test.
- **[research](./research/SKILL.md)**: Investigate a question against high-trust primary sources and capture the findings as a cited Markdown file in the repo, run as a background agent.
- **[tdd](./tdd/SKILL.md)**: Test-driven development with a red-green loop. Builds features or fixes bugs one vertical slice at a time.
- **[domain-modeling](./domain-modeling/SKILL.md)**: Actively build and sharpen a project's domain model across global seam docs (`/GLOSSARY.md`, `/docs/adr/`) and lazy module-tier internal docs (`<module-root>/docs/GLOSSARY.md`, `<module-root>/docs/adr/`).
- **[codebase-design](./codebase-design/SKILL.md)**: Shared discipline and vocabulary for designing deep modules and versioned inter-module interface contracts: small interfaces, clean seams, testable through the interface.
- **[change-review](./change-review/SKILL.md)**: Deterministic owned-scope pre-check followed by a three-axis parallel review of a PR or diff since a fixed point: **Standards** (repo coding standards, module ADRs, and a Fowler smell baseline) **Spec** (functional requirements plus provided/consumed interface contracts), and **Correctness** (defects with a named trigger).
- **[pr](./pr/SKILL.md)**: Shape and publish modular pull request bodies: a visual summary, module owned-scope and contract versions (`C-xx@vN`), before/after and `/test-module` evidence, merge-danger call, and two-tier `Closes #` lifecycle.
- **[wizard](./wizard/SKILL.md)**: Generate an interactive bash wizard that walks a human through steps only they can perform: provisioning infrastructure, setting up credentials or CI secrets, walking an unfamiliar third-party dashboard, or running a one-off migration or cutover.
