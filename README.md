# Monther Agent Installer

Reusable installer repository for **Monther Agent**, a persistent engineering session router for AI coding tools.

Monther Agent routes work into practical specialist modes:

1. Coach Mode
2. `flutter-professional`
3. `mobile-automation-appium`
4. `nextjs-professional`
5. `laravel-backend-professional`

## Supported Tools

- OpenAI Codex
  - Global instructions: `~/.codex/AGENTS.md`
  - Global skills: `~/.agents/skills`
  - Compatibility slash prompt: `~/.codex/prompts/monther.md`
  - Best-effort voice hook: `~/.codex/hooks/monther_voice.py`
- Claude Code
  - Template: `~/.monther-agent/claude/CLAUDE.md`
  - Optional marker block in `~/.claude/CLAUDE.md` when `~/.claude` exists
- Cursor
  - Template: `~/.monther-agent/cursor/monther-agent-rule.md`
  - Convenience file: `~/.cursor/monther-agent-rule.md` when `~/.cursor` exists
- Gemini CLI
  - Global context: `~/.gemini/GEMINI.md`
  - Template: `~/.monther-agent/gemini/GEMINI.md`
- Universal fallback
  - Template: `~/.monther-agent/AGENTS.md`

## Installation

```bash
git clone <repo-url>
cd monther-agent-installer
./install.sh
```

Install only one integration:

```bash
./install.sh codex
./install.sh claude
./install.sh cursor
./install.sh gemini
```

Preview without writing:

```bash
./install.sh dry-run
```

The installer uses no `sudo`, installs no packages, and backs up existing files before changing them:

```text
filename.backup.YYYYMMDDHHMMSS
```

Where files are appended, Monther content is wrapped in a marker block and replaced idempotently:

```html
<!-- MONTHER_AGENT_START -->
...
<!-- MONTHER_AGENT_END -->
```

## Install Into A Project

```bash
./install.sh project /path/to/project
```

This creates or updates:

- `/path/to/project/AGENTS.md`
- `/path/to/project/GEMINI.md`
- `/path/to/project/CLAUDE.md`
- `/path/to/project/.cursor/rules/monther-agent.mdc`

## Invocation

Preferred official Codex skill invocation:

```text
$monther-agent
```

Compatibility slash prompt:

```text
/monther
```

Commands:

```text
/monther
/monther menu
/monther coach
/monther status
/monther off
/monther voice off
/monther voice quiet
/monther voice full
/skill 1
/skill 2
/skill 3
/skill 4
/skill 5
```

Skill mapping:

- `/skill 1`: Coach Mode
- `/skill 2`: `flutter-professional`
- `/skill 3`: `mobile-automation-appium`
- `/skill 4`: `nextjs-professional`
- `/skill 5`: `laravel-backend-professional`

## Why `/monther` Appears In Codex Slash Suggestions

Codex skills are the preferred mechanism, so `$monther-agent` is the official invocation.

This installer also installs:

```text
~/.codex/prompts/monther.md
```

That file is a compatibility convenience prompt intended to restore `/monther` slash suggestions/autocomplete where Codex still supports custom prompts.

Custom prompts are deprecated in favor of skills. If `/monther` does not appear:

1. Restart Codex.
2. Verify `~/.codex/prompts/monther.md` exists.
3. Verify `~/.agents/skills/monther-agent/SKILL.md` exists.
4. Use `$monther-agent`.

## Voice Hooks

On macOS, the Codex voice hook uses `/usr/bin/say` and `/usr/bin/python3` when both are available.

Voice events:

- `/monther` or `$monther-agent`: says `Monther Agent Activated`
- Real tasks after Monther is active in full mode: says `Monther Started the Task`
- Permission request: says `Monther Requires your permission`
- Stop/finish: says `Monther Finished the Task`

Voice modes:

- `/monther voice off`
- `/monther voice quiet`
- `/monther voice full`

If `say` or `/usr/bin/python3` is unavailable, voice setup is skipped without failing the install.

Existing `~/.codex/hooks.json` and `~/.codex/config.toml` files are not overwritten when they differ from the installer templates. Instead, the installer writes example files for manual review.

## Uninstallation

```bash
./uninstall.sh
```

The uninstaller:

- Removes generated skill directories only when they still match the installer templates.
- Removes only Monther marker blocks from global config files.
- Removes `~/.codex/prompts/monther.md` only when it matches the installer template.
- Leaves user-edited files untouched.

## Push To GitHub

After creating an empty GitHub repository:

```bash
git remote add origin <YOUR_GITHUB_REPO_URL>
git branch -M main
git push -u origin main
```

## Limitations

- Not every AI tool supports custom global instructions.
- `/monther` is a compatibility convenience prompt and may not behave as a native slash command in every environment.
- `$monther-agent` is the preferred official skill invocation.
- Custom prompts are deprecated in favor of skills.
- Some tools require manual paste/import into User Rules.
- Codex hook formats may vary by build, so voice hooks are best effort.

## Troubleshooting

If `/monther` does not appear in suggestions:

```bash
ls ~/.codex/prompts/monther.md
ls ~/.agents/skills/monther-agent/SKILL.md
```

Then restart Codex and try:

```text
$monther-agent
```

If voice does not work:

```bash
ls /usr/bin/say
ls /usr/bin/python3
cat ~/.codex/monther_voice_mode
```

Use `/monther voice quiet` or `/monther voice full` after activation.
