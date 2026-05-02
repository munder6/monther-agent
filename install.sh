#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "$ROOT_DIR/scripts/lib.sh"

MODE="${1:-all}"
TARGET_PATH="${2:-}"

if [ "$MODE" = "dry-run" ] || [ "$MODE" = "--dry-run" ]; then
  DRY_RUN=1
  export DRY_RUN
  MODE="${2:-all}"
  TARGET_PATH="${3:-}"
  print_warn "Dry run enabled. No files will be written."
fi

usage() {
  cat <<'USAGE'
Usage:
  ./install.sh
  ./install.sh codex
  ./install.sh claude
  ./install.sh cursor
  ./install.sh gemini
  ./install.sh project /path/to/project
  ./install.sh dry-run

No sudo, package installation, or destructive commands are used.
USAGE
}

install_codex_voice() {
  local codex_dir="$HOME/.codex"
  local hooks_dir="$codex_dir/hooks"

  if [ ! -x /usr/bin/python3 ]; then
    print_warn "Skipping Codex voice hook: /usr/bin/python3 was not found."
    return 0
  fi

  if [ ! -x /usr/bin/say ]; then
    print_warn "Skipping Codex voice hook: /usr/bin/say is not available on this machine."
    return 0
  fi

  ensure_dir "$hooks_dir"
  install_file "$ROOT_DIR/templates/codex/hooks/monther_voice.py" "$hooks_dir/monther_voice.py"

  if [ "$DRY_RUN" != "1" ]; then
    chmod +x "$hooks_dir/monther_voice.py"
  else
    print_step "Would chmod +x: $hooks_dir/monther_voice.py"
  fi

  if [ ! -e "$codex_dir/hooks.json" ] || cmp -s "$ROOT_DIR/templates/codex/hooks.json" "$codex_dir/hooks.json"; then
    install_file "$ROOT_DIR/templates/codex/hooks.json" "$codex_dir/hooks.json"
  else
    install_file "$ROOT_DIR/templates/codex/hooks.json" "$codex_dir/hooks.monther.example.json"
    print_warn "Existing ~/.codex/hooks.json was left unchanged. Merge hooks.monther.example.json manually if your Codex build uses hooks.json."
  fi

  if [ ! -e "$codex_dir/config.toml" ] || cmp -s "$ROOT_DIR/templates/codex/config.monther.toml" "$codex_dir/config.toml"; then
    install_file "$ROOT_DIR/templates/codex/config.monther.toml" "$codex_dir/config.toml"
  else
    install_file "$ROOT_DIR/templates/codex/config.monther.toml" "$codex_dir/config.monther.toml"
    print_warn "Existing ~/.codex/config.toml was left unchanged. Review config.monther.toml before merging voice settings."
  fi

  if [ "$DRY_RUN" = "1" ]; then
    print_step "Would initialize Codex voice mode: $codex_dir/monther_voice_mode"
  elif [ ! -e "$codex_dir/monther_voice_mode" ]; then
    printf 'quiet\n' >"$codex_dir/monther_voice_mode"
    print_success "Initialized Codex voice mode: quiet"
  fi
}

install_codex() {
  local codex_dir="$HOME/.codex"
  local skills_dir="$HOME/.agents/skills"

  print_step "Installing OpenAI Codex integration"
  ensure_dir "$skills_dir"
  ensure_dir "$codex_dir/prompts"

  copy_dir "$ROOT_DIR/templates/monther-agent" "$skills_dir/monther-agent"
  copy_dir "$ROOT_DIR/templates/skills/flutter-professional" "$skills_dir/flutter-professional"
  copy_dir "$ROOT_DIR/templates/skills/mobile-automation-appium" "$skills_dir/mobile-automation-appium"
  copy_dir "$ROOT_DIR/templates/skills/nextjs-professional" "$skills_dir/nextjs-professional"
  copy_dir "$ROOT_DIR/templates/skills/laravel-backend-professional" "$skills_dir/laravel-backend-professional"

  install_marker_block "$codex_dir/AGENTS.md" "$ROOT_DIR/templates/codex/AGENTS.md"
  install_file "$ROOT_DIR/templates/codex/prompts/monther.md" "$codex_dir/prompts/monther.md"
  install_codex_voice

  print_success "Codex integration installed. Preferred invocation: \$monther-agent. Convenience slash prompt: /monther."
}

install_claude() {
  local monther_dir="$HOME/.monther-agent/claude"

  print_step "Installing Claude Code guidance"
  ensure_dir "$monther_dir"
  install_file "$ROOT_DIR/templates/claude/CLAUDE.md" "$monther_dir/CLAUDE.md"

  if [ -d "$HOME/.claude" ]; then
    install_marker_block "$HOME/.claude/CLAUDE.md" "$ROOT_DIR/templates/claude/CLAUDE.md"
    print_success "Claude global file updated with a Monther marker block."
  else
    print_warn "~/.claude does not exist. Manual Claude Code instructions were written to $monther_dir/CLAUDE.md."
  fi
}

install_cursor() {
  local monther_dir="$HOME/.monther-agent/cursor"

  print_step "Installing Cursor guidance"
  ensure_dir "$monther_dir"
  install_file "$ROOT_DIR/templates/cursor/monther-agent-rule.md" "$monther_dir/monther-agent-rule.md"

  if [ -d "$HOME/.cursor" ]; then
    install_file "$ROOT_DIR/templates/cursor/monther-agent-rule.md" "$HOME/.cursor/monther-agent-rule.md"
    print_success "Cursor convenience rule file created. Paste or import it into Cursor User Rules."
  else
    print_warn "~/.cursor does not exist. Cursor rule template was written to $monther_dir/monther-agent-rule.md."
  fi
}

install_gemini() {
  local monther_dir="$HOME/.monther-agent/gemini"

  print_step "Installing Gemini CLI guidance"
  ensure_dir "$monther_dir"
  ensure_dir "$HOME/.gemini"
  install_file "$ROOT_DIR/templates/gemini/GEMINI.md" "$monther_dir/GEMINI.md"
  install_marker_block "$HOME/.gemini/GEMINI.md" "$ROOT_DIR/templates/gemini/GEMINI.md"
}

install_universal() {
  print_step "Installing universal fallback guidance"
  ensure_dir "$HOME/.monther-agent"
  install_file "$ROOT_DIR/templates/universal/AGENTS.md" "$HOME/.monther-agent/AGENTS.md"
}

install_project() {
  local project="$1"
  local project_abs

  if [ -z "$project" ]; then
    print_warn "Project path is required."
    usage
    exit 1
  fi

  if [ ! -d "$project" ]; then
    print_warn "Project path does not exist: $project"
    exit 1
  fi

  project_abs="$(cd "$project" && pwd)"
  print_step "Installing project-local Monther instructions into $project_abs"

  install_marker_block "$project_abs/AGENTS.md" "$ROOT_DIR/templates/universal/AGENTS.md"
  install_marker_block "$project_abs/GEMINI.md" "$ROOT_DIR/templates/gemini/GEMINI.md"
  install_marker_block "$project_abs/CLAUDE.md" "$ROOT_DIR/templates/claude/CLAUDE.md"
  ensure_dir "$project_abs/.cursor/rules"
  install_file "$ROOT_DIR/templates/cursor/monther-agent.mdc" "$project_abs/.cursor/rules/monther-agent.mdc"

  print_success "Project-local Monther instructions installed."
}

print_summary() {
  cat <<'SUMMARY'

✅ Monther Agent installer finished.

Next steps:
- Restart Codex if /monther does not appear immediately.
- Preferred Codex invocation: $monther-agent
- Convenience Codex slash prompt: /monther
- Try: /monther, /skill 1, /skill 2, /monther status

For Cursor, paste/import ~/.monther-agent/cursor/monther-agent-rule.md into User Rules.
For Claude Code, review ~/.monther-agent/claude/CLAUDE.md if ~/.claude was not present.
SUMMARY
}

case "$MODE" in
  all)
    install_codex
    install_claude
    install_cursor
    install_gemini
    install_universal
    print_summary
    ;;
  codex)
    install_codex
    print_summary
    ;;
  claude)
    install_claude
    ;;
  cursor)
    install_cursor
    ;;
  gemini)
    install_gemini
    ;;
  project)
    install_project "$TARGET_PATH"
    ;;
  help|-h|--help)
    usage
    ;;
  *)
    print_warn "Unknown install mode: $MODE"
    usage
    exit 1
    ;;
esac
