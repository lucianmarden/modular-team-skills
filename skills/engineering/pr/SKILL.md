---
name: pr
description: "Use when writing, opening, or updating a pull request (or GitLab merge request) body, or when marking a module draft PR ready for review."
metadata:
  credits:
    skill: show-me
    author: Dex Horthy
    organisation: Humanlayer
    url: "https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md"
---

Use this template for writing or updating the PR (or GitLab MR) body:

```markdown
## Summary

<diagram, diff-sketch, or tree>

## Module & Contract Scope

- **Owned scope:** `<module root glob, seam-skeleton, or composition>` (<verified clean against base branch>)
- **Contracts:** `Provided: <C-xx@vN or None>` | `Consumed: <C-yy@vN or None>`
- **Closes:**
  Closes #<gate-issue-number>
  <optional additional Closes #<second-gate-issue-number>, one keyword per line>

## Evidence

- **Before:** <screenshot/output/failing test run>
  **After:** <screenshot/output/passing test run + /test-module black-box matrix pass count when closing a module>

## Merge Danger

**Door:** <one-way or two-way>

<optional: description>

**Blast Radius:** <one-word description>

<optional: potential ramifications of merge>
```

_(Omit `## Module & Contract Scope` only for standalone non-modular changes that have no `Module spec`, contract, or tracker issue.)_

## Sections

Skip all preambles and keep prose brief. Use the user's domain language from `GLOSSARY.md`.

### Summary

Pick the smallest view that makes the key point clear.

- Show logic or an algorithm as pseudocode:

```text
on(save)
  if content is unchanged
    return cached result
  write new content
  return fresh result
```

- Show runtime control flow as a call tree:

```text
submitForm
  createSession
    persistPrompt
    launchAgent
  navigateToSession
```

- Show UI structure as a component tree, including state and module boundaries that matter:

```text
<SessionPage> (apps/example/src/routes/session.tsx)
  useSessionEvents()
  <SessionToolbar>
    <RunSkillButton> (packages/ui)
```

- Show file responsibility or a broad refactor as a shallow file tree:

```text
src/
├── commands/       # parses user actions
├── sessions/       # owns session state
└── transport/      # sends API requests
```

- Show component interaction, control flow, or data flow with Mermaid:

```mermaid
sequenceDiagram
    participant User
    participant UI
    participant Daemon
    User->>UI: choose command
    UI->>Daemon: send expanded prompt
    Daemon-->>UI: stream result
```

- Use `diff` when the point is what changes and the surrounding shape already exists. Match the diff shape to the topic.

For a component change:

```diff
 <SessionPage>
   useSessionEvents()
   <SessionToolbar>
+    <RunSkillButton />
   <SessionTimeline>
+    <SkillResultCard />
```

For a file-layout change:

```diff
 src/
 ├── commands/
+│   └── show-me.ts       # expands the slash command
 ├── sessions/
-└── transport.ts
+└── transport/
+    ├── client.ts
+    └── stream.ts
```

For a call-tree or call-stack change:

```diff
 submitForm
   createSession
     persistPrompt
+    expandSkillMention
     launchAgent
-  navigateToSession
+  navigateToSession
+    subscribeToEvents
```

For a state or control-flow change:

```diff
 on(save)
-  write content
+  if content is unchanged
+    return cached result
+  write new content
+  invalidate cache
```

- Show the whole block when most of it is new, when omitted context would hide ownership or order, or when the user needs a copyable target shape:

```ts
function expandSkill(command: string): string {
  const skillName = command.slice(1);
  return `use the ${skillName} skill`;
}
```

#### Guidance

Place each visual next to the short text it supports. Keep only the calls, files, props, states, and boundaries needed to answer the user's current question or the options to resolve the current discussion point.

You may use one of these, you may use several, it is unlikely you will use all of them. Use your judgement and don't overwhelm the user.

### Evidence

Concrete evidence that the change works. Show a before and after.

Screenshots are S-tier - when the environment is set up for it and the change is visual.

Execution-based evidence is A-tier. Test results, console output. Show the exact test that now fails and passes, using pseudocode.

### Merge Danger

Describe whether it's a one-way or two-way door. You can walk back through two-way doors, but not one-way doors. A PR that is cheap to roll back is lower risk. Changes that involve destructive actions or hard-to-reverse decisions are one-way doors.

The blast radius is the potential impact or scope of the changes introduced by this PR. Consider all possibilities. Examples are layout shift, breakages for consumers, mobile responsiveness, etc.

### Module & Contract Scope and PR Lifecycle

When the repo tracks work on GitHub or GitLab, the PR/MR is the state-transition gate that closes cross-module issues on merge:

- **Closing keywords follow two-tier closing (one `Closes #<id>` per issue)**:
  - Repeat `Closes #<id>` separately for every Tier 2 issue closed by the PR (never write `Closes #10, #11`: GitHub ignores comma-separated numbers after the first).
  - Put `Closes #<parent-spec>` (plus a separate `Closes #<contract-impl>` for every in-flight child `contract-impl` sub-issue landed on that branch) on a module or sliced single-module spec PR. Individual non-`contract-impl` child slice tickets were already closed under Tier 1 when pushed to the **Module integration branch**.
  - Put `Closes #<seam-skeleton>` on a prerequisite seam-skeleton PR, `Closes #<contract-impl>` on a standalone contract-implementation PR, and `Closes #<composition>` plus a separate `Closes #<feature-spec>` line on the mandatory closing composition PR of a multi-module **Feature spec** (`composition` is the only PR that closes a multi-module `feature-spec`).
- **Draft -> Ready lifecycle**:
  - While child slice tickets of a **Module spec** (or sliced single-module spec) are still in flight on the **Module integration branch**, keep the PR in **Draft** (`gh pr create --draft` / `glab mr create --draft`).
  - Before marking a module PR ready, check the parent spec's open sub-issues on the tracker to verify every open `contract-impl` sub-issue attached to that module has been implemented on the branch and has its own `Closes #<contract-impl>` line in the PR body.
  - Once `/test-module` and `/code-review` pass for the completed module (or standalone gate issue), update the PR body (`gh pr edit <pr> --body ...` / `glab mr update <mr> --description ...`) and mark it ready for review (`gh pr ready <pr>` / `glab mr update <mr> --ready`).
