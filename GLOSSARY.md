# Modular Team Skills

A universal collection of agent skills for contract-first, module-isolated agile software engineering, adapted from Matt Pocock's `mattpocock/skills`. Skills are organized into buckets and consumed by per-repo configuration emitted by `/setup-matt-pocock-skills`.

## Language

**Issue tracker**:
The tool that hosts a repo's issues: GitHub Issues, a local `.scratch/` markdown convention for one developer, or another tool the user describes during setup. Skills like `to-spec`, `to-module-specs`, `to-tickets`, `implement`, and `triage` read from and write to it.
_Avoid_: backlog manager, backlog backend, issue host

**Issue**:
A single tracked unit of work inside an **Issue tracker**: a bug, task, **Feature spec**, **Module spec**, **Interface change request**, or slice produced by `to-tickets`. An **Issue** that is one slice or task is also called a **ticket**.
_Avoid_: ticket for a spec or an **Interface change request**

**Decision ticket**:
A `wayfinder` unit: a child **Issue** of a `wayfinder:map` holding a *question* whose resolution is a decision, not a slice of a build to execute. The **decision** qualifier is what keeps it distinct from an implementation ticket; `wayfinder` introduces the term, then uses "ticket" for short.

**Triage role**:
A canonical state-machine label applied to an **Issue** during triage (e.g. `needs-triage`, `ready-for-agent`). Each role maps to a real label string in the **Issue tracker** via `docs/agents/triage-labels.md`.

**Feature spec**:
A top-level **Issue** (labelled `feature-spec`) that captures user stories, the module partition table, and the authoritative versioned **Interface contracts** across multiple modules.
_Avoid_: master spec, global spec, epic spec

**Module spec**:
A self-contained child **Issue** of a **Feature spec** (labelled `module-spec`) scoped to a single module: its **Owned scope**, shared scope policy, referenced **Interface contract** versions, and module acceptance criteria, published unassigned to the agile pull pool.
_Avoid_: sub-spec, component spec, service spec

**Part**:
One of several **Module specs** (or single-module specs) for the same module, each blocked by the previous one, used when the module's work does not fit one reviewable pull request. Parts split by size; modules split by design.
_Avoid_: sub-module, nested spec, phase

**Owned scope**:
The disjoint module root glob (such as `packages/billing/**`) that a **Module spec** grants write permission over during implementation and module verification.
_Avoid_: module boundary, file whitelist

**Interface contract**:
A versioned public agreement (such as `C-01@v1`) at a seam between a provider module and one or more consumer modules, specifying the public entrypoint, signatures and data shapes, invariants, and error modes.
_Avoid_: API spec, internal API

**Interface change request**:
An **Issue** (labelled `interface-change`) targeting the module that provides the contract, whichever side asks for the change (attached at Level 2 under an open **Feature spec**) whenever an **Interface contract** must be added or amended, routing cross-module changes asynchronously instead of editing outside **Owned scope**.
_Avoid_: cross-module patch, drive-by interface edit

**Contract implementation issue**:
A Tier 2 **Issue** (labelled `contract-impl` and `ready-for-agent`) spawned when `triage` approves an **Interface change request** that cannot be delivered inside an existing issue, or needs a consumer migration, closing only when its code is merged into the base branch.
_Avoid_: untagged ICR follow-up, drive-by contract commit

**Seam skeleton**:
An unassigned prerequisite **Issue** (labelled `seam-skeleton`) that lands public entrypoint type and signature stubs on the base branch before parallel **Module specs**, or consumers of a new **Interface contract** version, unblock in statically typed codebases.
_Avoid_: mock branch, bootstrap PR

**Composition slice**:
The mandatory unassigned closing **Issue** (labelled `composition`) of a multi-module **Feature spec**, blocked by all participating **Module specs** (and any Level 2 **Interface change requests** or **Contract implementation issues**), that wires concrete module implementations together at the composition root, verifies real end-to-end behaviour, and closes the **Feature spec** when it merges. Reserve "integration" for a **Module integration branch**.
_Avoid_: integration ticket, glue ticket

**Module integration branch**:
The single feature branch (`feat/mod-<module-spec-id>-<module>`) and accompanying pull request dedicated to one **Module spec**, onto which all child slice **Issues** (and any in-flight `contract-impl` **Issues**) of that spec land sequentially (via `implement`) or concurrently (via `implement-spec`) before merging into the base branch to close the **Module spec**.
_Avoid_: per-ticket PR chain, shared multi-module dev branch

**Claim**:
An active execution lease on a spec, all its child **Issues**, and the module it edits, recorded through the **Issue tracker**'s assignee field before work begins and re-verified before committing and pushing so concurrent developers never build the same item or edit the same module. A **Claim** on a **Feature spec** covers that **Issue** alone, never its children. The local markdown tracker, being for one developer, records none.
_Avoid_: lock, hard reservation

## Relationships

- An **Issue tracker** holds many **Issues**
- An **Issue** carries at most one **Triage role** at a time and may hold an active **Claim**
- A **Decision ticket** is an **Issue** (a child of a `wayfinder:map`)
- A **Feature spec** owns versioned **Interface contracts**, an optional **Seam skeleton** **Issue**, one **Module spec** per participating module (or several **Parts**), any Level 2 **Interface change request** and standalone **Contract implementation issue** **Issues**, and one mandatory closing **Composition slice** **Issue**
- Each **Module spec** has one **Owned scope**, shared only with the other **Parts** of its module, and may be split into module-scoped child **Issues** (plus any in-flight Level 3 **Contract implementation issue** **Issues**) ending in a module-acceptance **Issue**
- An **Interface change request** proposes a new version of an **Interface contract** and, once approved in triage, is delivered by the requester's own ticket, by an unclaimed unsplit **Module spec** updated in place, or by a **Contract implementation issue** scoped to the target module

## Flagged ambiguities

- "backlog" was previously used to mean both the *tool* hosting issues and the *body of work* inside it. Resolved: the tool is the **Issue tracker**; "backlog" is no longer used as a domain term.
- "backlog backend" / "backlog manager". Resolved: collapsed into **Issue tracker**.
- "ticket" was listed as a word to avoid while every skill used it. Resolved: a **ticket** is an **Issue** that is one slice or task; inside `wayfinder` it is short for **Decision ticket**.
- "integration" was overloaded across `implement-spec`'s integration branch and cross-module wiring at the composition root. Resolved: cross-module wiring is a **Composition slice**; "integration" refers to the integration branch.
