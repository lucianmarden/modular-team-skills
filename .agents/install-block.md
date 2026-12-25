# The canonical install block

One install story, one wording. `README.md`, `.changeset/*`, and install instructions must say **this** and nothing else. Change it here first, then propagate.

## Managed installs first

Lead with installs that update themselves. Fall back to skills.sh, labelled "manual updates", only for agents that have no such install. Call a route managed only if it updates without the user running a command. Put any one-time opt-in beside its install command. Never promise "instant".

Every managed route installs from this repo's own marketplace, `.claude-plugin/marketplace.json` and `plugin.json`. Those routes reinstall only when the `version` in `plugin.json` changes. The Release workflow runs `npm run version`, which copies that field from `package.json`.

| Agent         | Route                            | Updates itself?                                                  |
| ------------- | -------------------------------- | ---------------------------------------------------------------- |
| Claude Code   | `@lucianmarden` marketplace      | Yes, when auto-update is enabled for the marketplace             |
| Codex         | `@lucianmarden` marketplace      | Yes, at startup, by default                                      |
| Copilot CLI   | `@lucianmarden` marketplace      | Yes, after a one-time `autoUpdate: true`                         |
| VS Code       | Chat: Install Plugin From Source | Yes, daily, by default                                           |
| Gemini CLI    | `gemini skills install` (copies) | No. A Gemini extension would need a flat `skills/<name>/` layout |
| Antigravity   | `agy plugin install` (copies)    | No. Re-run the install command                                   |
| Everyone else | skills.sh                        | No. Run `npx skills update`, and re-run `add` for new skills     |

## Claude Code

<canonical-block name="claude-code">

```bash
claude plugin marketplace add lucianmarden/modular-team-skills
claude plugin install modular-team-skills@lucianmarden
```

</canonical-block>

## Codex

<canonical-block name="codex">

```bash
codex plugin marketplace add lucianmarden/modular-team-skills
codex plugin add modular-team-skills@lucianmarden
```

Updates itself at startup.

</canonical-block>

## GitHub Copilot (CLI and VS Code)

<canonical-block name="copilot">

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

</canonical-block>

## Gemini CLI

Gemini doesn't read `.claude-plugin`, and `--path` takes one bucket. One install per promoted bucket gives the promoted set (30 skills).

<canonical-block name="gemini">

```bash
gemini skills install https://github.com/lucianmarden/modular-team-skills.git --path skills/engineering
gemini skills install https://github.com/lucianmarden/modular-team-skills.git --path skills/productivity
```

Re-run both commands to update.

</canonical-block>

## Antigravity

`agy plugin install` converts the Claude Code plugin and keeps to the `skills` list in `plugin.json`, so it gives the promoted set (30 skills).

<canonical-block name="antigravity">

```bash
agy plugin install https://github.com/lucianmarden/modular-team-skills
```

Re-run the command to update.

</canonical-block>

## Every other agent, or editable files (skills.sh)

<canonical-block name="other-agents">

```bash
npx skills@latest add lucianmarden/modular-team-skills -a <agent>  # cursor, opencode, devin, windsurf, amp, pi; omit -a to choose
```

When the installer asks which skills to take, include `setup-matt-pocock-skills`. To update, run `npx skills@latest update`, and re-run `add` to pick up new skills.

</canonical-block>

<canonical-block name="skills-sh-one-skill">

```bash
npx skills@latest add lucianmarden/modular-team-skills --skill=<name>
```

```bash
npx skills@latest update <name>
```

</canonical-block>

`skills@latest` is the pinned spelling everywhere.

## The two routes are exclusive

The plugin is a managed, read-only bundle you subscribe to. skills.sh writes files you own and edit. Installing both leaves the user with every skill twice: always say "pick one".
