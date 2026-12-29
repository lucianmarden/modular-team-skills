## What it does

`module-isolation` keeps an [agent](https://www.aihero.dev/ai-coding-dictionary/agent) confined to one module's **owned scope** while it writes, tests, or debugs code, and routes any cross-module contract change into an **interface change request** issue instead of a cross-module edit.

It never edits a peer module to unblock the current one, and it forbids changing your own module's promised public contract silently from the inside. Both sides of a seam change through an explicit issue on the tracker so teammates working in parallel branches never collide or build against drifting interfaces.

## When to reach for it

Type `/module-isolation`, or the agent reaches for it automatically during modular implementation, bug fixing, and verification.

| Situation | What to use |
| --- | --- |
| Building a module ticket or Module Spec without touching peer modules | `module-isolation` (pulled in automatically by [implement](https://aihero.dev/skills-implement) and [implement-spec](https://aihero.dev/skills-implement-spec)) |
| A peer module's interface lacks a parameter, error type, or invariant you need | `module-isolation` files an `interface-change` issue against that module |
| Designing a deep module's interface shape before code begins | [codebase-design](https://aihero.dev/skills-codebase-design) |
| Splitting a multi-module Feature Spec into per-module work items | [to-module-specs](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/to-module-specs.md) |

## Prerequisites

Filing an interface change request or re-checking an active claim lease requires an issue tracker configured by [setup-matt-pocock-skills](https://aihero.dev/skills-setup-matt-pocock-skills).

## Owned scope and bidirectional contract discipline

Every unit of module work names one **owned scope** root glob (such as `packages/billing/**`, which also encloses optional module-tier `<module-root>/docs/GLOSSARY.md` and `<module-root>/docs/adr/` while keeping root `/GLOSSARY.md` and `/docs/adr/` off-limits), one **public interface entrypoint**, and an explicit **shared scope policy** for repo-wide files like lockfiles or migrations. Imports from peer modules cross only their declared public entrypoints, never their internal files, and dependencies between modules stay acyclic.

Before every commit, a small script compares every changed path, committed or not, with the owned scope. Before the first commit and again before pushing, the skill re-verifies that your tracker claim lease still belongs to you. If an internal edit turns another module's existing tests red, that breakage counts as a contract change: revert it or file an interface change request, and never rewrite the peer module's tests.

## Common questions

**Why do I need an Interface Change Request when I am changing my own module's `Provided` contract?**

Because every file you touch sits inside your own owned scope, a path-only check would let a breaking change slip straight onto the branch while teammates build against the version agreed in the [spec](https://www.aihero.dev/ai-coding-dictionary/spec). Requiring an `interface-change` issue on both `Provided` and `Consumed` changes lets [triage](https://aihero.dev/skills-triage) check consumer blast radius and bump the authoritative contract version (`C-01@v2`) in one place.

**What happens right after an Interface Change Request is approved or rejected?**

Approval settles the new contract, even though its code may not exist yet. Triage bumps the contract version on the Feature Spec (or, when that has already closed, on the `interface-change` issue itself) and updates the target module (or your own [ticket](https://www.aihero.dev/ai-coding-dictionary/ticket), when the contract is one your module provides). If another module delivers the change, you update your double to the new version and carry on with your new code, as you did with the first version. Calls that already work on the base branch stay on the old version, and a separate migration issue moves them after the provider has merged. Your ticket waits in only two cases: your code imports the provider directly in a statically typed codebase, so it needs a `seam-skeleton` with the new signature first, or the Feature Spec has already closed, so it needs the provider's code merged. If triage closes the request as `wontfix`, it removes the blocker edge and explains why, and `module-isolation` checks that resolution comment before resuming so a rejected request is never misread as an approved change.

## It's working if

- The scope check in the trace says every changed path is inside the allowed globs, and the diff shows edits strictly inside the target module's owned scope (plus any allowed shared-scope lockfile or migration).
- Peer modules are imported only through their public entrypoints and doubled at the seam from frozen `Consumed` contracts.
- Discovering a missing field on a peer module produces a well-formed `interface-change` issue on the tracker and zero edits in the peer module's directory.
- Resuming a ticket after a closed `interface-change` blocker starts by reading whether the request was approved or closed as `wontfix`.

## Where it fits

`module-isolation` is a **discipline layer** that runs underneath [implement](https://aihero.dev/skills-implement), [implement-spec](https://aihero.dev/skills-implement-spec), [test-module](https://github.com/lucianmarden/modular-team-skills/blob/main/docs/engineering/test-module.md), and [diagnosing-bugs](https://aihero.dev/skills-diagnosing-bugs). It draws its seam vocabulary from [codebase-design](https://aihero.dev/skills-codebase-design) and hands cross-module contract proposals to [triage](https://aihero.dev/skills-triage). For routing across the full workflow, see [ask-matt](https://aihero.dev/skills-ask-matt).
