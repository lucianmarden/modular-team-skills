---
"modular-team-skills": minor
---

The local markdown tracker is now for one developer, and its rules are shorter. It no longer records claims: an existing `Claimed by:` line in a `.scratch/` file is ignored, so you can leave it. Instead, a skill checks that the issue is open and unblocked, and asks once if its branch is open in another worktree. Blockers, module branches, contract versions and the question before a merge into your base branch work as before. Teams should use the GitHub tracker.

If you use the local tracker, re-run `/setup-matt-pocock-skills` to refresh `docs/agents/issue-tracker.md`. When you switch from local to GitHub, setup now says that your `.scratch/` issues stay where they are, and offers to publish the open ones.
