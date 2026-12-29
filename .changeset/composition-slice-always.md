---
"modular-team-skills": patch
---

`codebase-design` and the `to-spec` template now agree with `/to-module-specs` that every multi-module feature ends with a Composition slice. A host module may own the wiring paths, but it no longer replaces the slice or waits for its providers.
