# Modular Team Skills

A universal collection of agent skills for contract-first, module-isolated agile software engineering, adapted from Matt Pocock's `mattpocock/skills`. Skills are organized into buckets and consumed by per-repo configuration emitted by `/setup-matt-pocock-skills`.

## Language

**Issue tracker**:
The tool that hosts a repo's issues: GitHub Issues, GitLab Issues, Linear, a local `.scratch/` markdown convention, or similar. Skills like `to-spec`, `to-module-specs`, `to-tickets`, `implement`, and `triage` read from and write to it.
_Avoid_: backlog manager, backlog backend, issue host

**Issue**:
A single tracked unit of work inside an **Issue tracker**: a bug, task, **Feature spec**, **Module spec**, **Interface change request**, or slice produced by `to-tickets`.
_Avoid_: ticket (use only when quoting external systems that call them tickets, or for a **Decision ticket**, see below)

**Decision ticket**:
A `wayfinder` unit: a child **Issue** of a `wayfinder:map` holding a *question* whose resolution is a decision, not a slice of a build to execute. The **decision** qualifier is what keeps it distinct from an implementation ticket; `wayfinder` introduces the term, then uses "ticket".

**Triage role**:
A canonical state-machine label applied to an **Issue** during triage (e.g. `needs-triage`, `ready-for-agent`). Each role maps to a real label string in the **Issue tracker** via `docs/agents/triage-labels.md`.

**Feature spec**:
A top-level **Issue** (labelled `feature-spec`) that captures user stories, the module partition table, and the authoritative versioned **Interface contracts** across multiple modules.
_Avoid_: master spec, global spec, epic spec

**Module spec**:
A self-contained child **Issue** of a **Feature spec** (labelled `module-spec`) scoped to a single module: its **Owned scope**, shared scope policy, referenced **Interface contract** versions, and module acceptance criteria, published unassigned to the agile pull pool.
_Avoid_: sub-spec, component spec, service spec

**Owned scope**:
The disjoint module root glob (such as `packages/billing/**`) that a single **Module spec** grants write permission over during implementation and module verification.
_Avoid_: module boundary, file whitelist

**Interface contract**:
A versioned public agreement (such as `C-01@v1`) at a seam between a provider module and one or more consumer modules, specifying the public entrypoint, signatures and data shapes, invariants, and error modes.
_Avoid_: API spec, internal API

**Interface change request**:
An **Issue** (labelled `interface-change`) filed against a target module whenever an **Interface contract** must be added or amended, routing cross-module changes asynchronously instead of editing outside **Owned scope**.
_Avoid_: cross-module patch, drive-by interface edit

**Seam skeleton**:
An unassigned prerequisite **Issue** (labelled `seam-skeleton`) that lands public entrypoint type and signature stubs on the base branch before parallel **Module specs** unblock in statically typed codebases.
_Avoid_: mock branch, bootstrap PR

**Composition slice**:
An unassigned closing **Issue** (labelled `composition`), blocked by all participating **Module specs**, that wires concrete module implementations together at the composition root and verifies real end-to-end behaviour. Reserve "integration" for a **Module integration branch**.
_Avoid_: integration ticket, glue ticket

**Module integration branch**:
The single feature branch (`feat/mod-<module-spec-id>-<module>`) and accompanying pull request / merge request dedicated to one **Module spec**, onto which all child slice **Issues** (and any in-flight `contract-impl` **Issues**) of that module land sequentially (via `implement`) or concurrently (via `implement-spec`) before merging into the base branch to close the **Module spec**.
_Avoid_: per-ticket PR chain, shared multi-module dev branch

**Claim**:
An active execution lease on an **Issue**, recorded through the **Issue tracker**'s assignee field before work begins and re-verified before committing and pushing so concurrent developers do not build the same item.
_Avoid_: lock, hard reservation

## Relationships

- An **Issue tracker** holds many **Issues**
- An **Issue** carries at most one **Triage role** at a time and may hold an active **Claim**
- A **Decision ticket** is an **Issue** (a child of a `wayfinder:map`)
- A **Feature spec** owns versioned **Interface contracts**, optional **Seam skeleton** and **Composition slice** **Issues**, and one **Module spec** per participating module
- Each **Module spec** defines one disjoint **Owned scope** and may be split into module-scoped child **Issues** ending in a module-acceptance **Issue**
- An **Interface change request** proposes a new version of an **Interface contract** and, once approved in triage, spawns a contract-implementation **Issue** scoped to the target module

## Flagged ambiguities

- "backlog" was previously used to mean both the *tool* hosting issues and the *body of work* inside it. Resolved: the tool is the **Issue tracker**; "backlog" is no longer used as a domain term.
- "backlog backend" / "backlog manager". Resolved: collapsed into **Issue tracker**.
- "integration" was overloaded across `implement-spec`'s integration branch and cross-module wiring at the composition root. Resolved: cross-module wiring is a **Composition slice**; "integration" refers to the integration branch.
