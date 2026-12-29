## What it does

`to-module-specs` splits a multi-module Feature [Spec](https://www.aihero.dev/ai-coding-dictionary/spec) into self-contained, **unassigned** **Module Specs** on your issue tracker so developers on an agile team can pull and build modules concurrently without editing each other's files.

It publishes every work item unassigned by default rather than pre-assigning owners top-down, and sibling Module Specs do not block each other because each embeds its disjoint **owned scope** and tests external dependencies against versioned **interface contracts** (`C-01@v1`).

## When to reach for it

You invoke this by typing `/to-module-specs`, and the [agent](https://www.aihero.dev/ai-coding-dictionary/agent) won't reach for it on its own.

| Where you are | What to run |
| --- | --- |
| A multi-module Feature Spec (`feature-spec`) is ready to fan out to an agile team | `/to-module-specs #<feature_spec>` |
| A spec touches only one module | Skip this skill; run [to-tickets](https://aihero.dev/skills-to-tickets) or [implement](https://aihero.dev/skills-implement) directly |
| Module seams and contracts are still unsettled | [grill-with-docs](https://aihero.dev/skills-grill-with-docs) or [wayfinder](https://aihero.dev/skills-wayfinder), then [to-spec](https://aihero.dev/skills-to-spec) |
| You pulled one Module Spec and want smaller implementation slices inside it | [to-tickets](https://aihero.dev/skills-to-tickets) against that Module Spec |

## Prerequisites

[setup-matt-pocock-skills](https://aihero.dev/skills-setup-matt-pocock-skills) must first configure an issue tracker for the repository. Multi-developer teams pulling concurrently across machines need a shared remote tracker (GitHub) so assignee claim leases are visible in real time.

## The agile pull graph: seam skeleton, module specs, composition slice

Before publishing anything, `to-module-specs` checks four invariants: disjoint owned-scope root globs kept flat at Level 2 under the Feature Spec (never nested into recursive sub-module specs), an acyclic module dependency graph, matching versioned contract references (`C-xx@v1`) back to the parent Feature Spec, and explicit composition-root coverage. It also claims the Feature Spec and checks existing child issues first, so neither a re-run nor a teammate running it at the same moment duplicates published modules.

When statically typed modules import newly introduced public entrypoints directly, `to-module-specs` proposes three tiers in the unassigned pull pool:

- **`seam-skeleton` (optional prerequisite)**: lands public entrypoint types and unimplemented signature stubs on the base branch so every parallel module branch compiles cleanly. If a contract changes later, [triage](https://aihero.dev/skills-triage) can add another one for the new signature.
- **`module-spec` (one per module, parallel; a very large module gets several in sequence)**: unblocked as soon as any `seam-skeleton` closes; free developers pull and claim modules independently.
- **`composition` (mandatory closing slice)**: blocked by every participating `module-spec` (plus any Level 2 `interface-change` or standalone `contract-impl` spawned under the Feature Spec); once each module PR merges into `main` to close its `module-spec`, any available developer pulls the composition slice to wire concrete modules together (or run cross-module E2E verification) and close the Feature Spec on merge.

## Common questions

**Can I publish only some of the modules now?**

Yes, pass the module names. The `composition` slice is created, but it does not get `ready-for-agent` until every module in the partition table has a Module Spec. Each later run adds the missing `blocked-by` edges, so the Feature Spec cannot close while a module is still unpublished.

**What if one module is too large for a single pull request?**

It gets several Module Specs, called **parts**, with titles such as `[module-spec][billing] 1/2: ...`. All parts have the same owned scope, and each one waits for the previous one to merge. Each part is one branch and one reviewable PR that leaves the base branch working. `to-module-specs` proposes parts only when one PR is clearly not enough, and you confirm them with the rest of the breakdown.

Parts are for size, and modules are for design. Don't add a module and a contract only to get a smaller PR. When part 1 has merged, any developer can claim part 2. Other modules never wait for a part, and the `composition` slice waits for all of them.

**Why aren't consumer Module Specs blocked by provider Module Specs?**

If consumer `checkout` waited for provider `billing` to finish its full internal implementation, two developers would be serialized back into a waterfall. Because the interface contract `C-01@v1` (and any `seam-skeleton` type stub) is frozen upfront, `checkout` tests against a contract-faithful boundary double inside its own owned scope while `billing` builds in parallel, and the closing `composition` slice verifies real cross-module wiring once both close.

**Why leave the parent Feature Spec without `ready-for-agent` instead of stripping labels later?**

Modifying or stripping labels on parent issues breaks tracker hygiene and pushes unlabelled parents into [triage](https://aihero.dev/skills-triage). Keeping `feature-spec` (without `ready-for-agent`) on the multi-module parent while placing `ready-for-agent` on pullable items lets [AFK](https://www.aihero.dev/ai-coding-dictionary/afk) runners and developers filter for unassigned work cleanly.

## It's working if

- Every emitted Module Spec names a root glob that overlaps no other module's Module Spec.
- Issues land unassigned in the pull pool, with `blocked-by` edges pointing from Module Specs to an optional `seam-skeleton`, from each part to the previous one, and from the mandatory `composition` slice to every Module Spec (plus any Level 2 `interface-change` or `contract-impl` issues added later).
- Re-running `/to-module-specs` on the same Feature Spec skips modules that already have a `module-spec` child issue, open or closed, and adds only parts that are missing.
- A developer opening only their pulled Module Spec has the owned scope, shared scope policy, and provided/consumed contract signatures needed to start in a fresh [session](https://www.aihero.dev/ai-coding-dictionary/session).

## Where it fits

`to-module-specs` is the **team fan-out step** between [to-spec](https://aihero.dev/skills-to-spec) and per-developer execution in [to-tickets](https://aihero.dev/skills-to-tickets), [implement](https://aihero.dev/skills-implement), or [implement-spec](https://aihero.dev/skills-implement-spec). For single-module work, the flow bypasses it; for multi-module work, both `/to-tickets` and `/implement-spec` refuse a `feature-spec` parent until this skill has split it. See [ask-matt](https://aihero.dev/skills-ask-matt) for the full routing map.
