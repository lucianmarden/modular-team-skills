# Inter-Module Interface Contracts

When multiple developers or agents build a feature across modules concurrently, each cross-module **Seam** needs an explicit, versioned **Interface contract** settled before implementation starts.

## Deep-Module First (do not over-split)

Partition into multiple modules **only** when genuinely distinct responsibilities or parallel team seams exist:

- If a feature lives naturally behind one existing deep module's interface, keep it inside that single module. Do not carve one cohesive module into shallow pass-through slices just to create parallel work.
- Apply the **deletion test** to every proposed module: if removing a seam collapses pass-through boilerplate without spreading complexity across callers, merge the modules back together.
- Dependencies between modules must form a strict directed acyclic graph (DAG). Never allow circular dependencies across module interfaces.

## The five elements of a versioned Interface Contract

Assign every cross-module seam a stable identifier and version (`C-01@v1`, `C-02@v1`, ...), with the parent **Feature spec** serving as the single authoritative source of truth:

1. **Contract ID, version, provider, and consumers**: e.g., `C-01@v1: billing -> consumed by checkout, subscriptions`.
2. **Public interface entrypoint**: the exact exported module entrypoint callers import (e.g., `packages/billing/src/index.ts`). Internal files behind that entrypoint remain private to the provider's **Owned scope**.
3. **Signatures and data shapes**: exact function/method/protocol signatures and input/output data types. Unlike internal implementation snippets (which go stale and stay out of specs), public seam signatures *are* the contract that lets provider and consumer build concurrently.
4. **Invariants, preconditions, and postconditions**: what callers must guarantee before calling, what the provider guarantees on return, plus ordering, idempotency, or concurrency expectations.
5. **Declared error modes**: the explicit domain error types or failure values a caller must handle. Undeclared exceptions crossing a seam are contract violations.

## Composition root ownership

Independent modules verify their `Consumed` contracts against contract-faithful doubles inside their own **Owned scope**, which leaves concrete cross-module wiring (dependency injection, HTTP/CLI route registration, application startup, and real cross-module end-to-end tests) at the **composition root**.

Always assign the composition root explicitly during partitioning. A designated host/app module may own the wiring paths; otherwise the closing **Composition slice** (`composition`) does. Either way, a multi-module feature always ends with that slice, which runs the real cross-module end-to-end tests once every participating **Module spec** has closed. Owning the wiring does not make a host module wait for its providers: like every other module, it builds against doubles until then.
