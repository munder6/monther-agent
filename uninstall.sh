#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "$ROOT_DIR/scripts/lib.sh"

MODE="${1:-all}"
if [ "$MODE" = "dry-run" ] || [ "$MODE" = "--dry-run" ]; then
  DRY_RUN=1
  export DRY_RUN
  print_warn "Dry run enabled. No files will be removed."
fi

remove_file_if_matches() {
  local source="$1"
  local target="$2"

  if [ ! -e "$target" ]; then
    print_warn "No file to remove: $target"
    return 0
  fi

  if [ -f "$target" ] && cmp -s "$source" "$target"; then
    backup_file "$target"
    if [ "$DRY_RUN" = "1" ]; then
      print_step "Would remove generated file: $target"
      return 0
    fi
    rm -f "$target"
    print_success "Removed generated file: $target"
  else
    print_warn "Left unchanged because it differs from installer template: $target"
  fi
}

remove_dir_if_matches() {
  local source="$1"
  local target="$2"

  if [ ! -d "$target" ]; then
    print_warn "No directory to remove: $target"
    return 0
  fi

  if diff -qr "$source" "$target" >/dev/null 2>&1; then
    backup_file "$target"
    if [ "$DRY_RUN" = "1" ]; then
      print_step "Would remove generated directory: $target"
      return 0
    fi
    rm -rf "$target"
    print_success "Removed generated directory: $target"
  else
    print_warn "Left unchanged because it differs from installer template: $target"
  fi
}

remove_simple_generated_file() {
  local target="$1"

  if [ ! -f "$target" ]; then
    return 0
  fi

  backup_file "$target"
  if [ "$DRY_RUN" = "1" ]; then
    print_step "Would remove generated file: $target"
    return 0
  fi
  rm -f "$target"
  print_success "Removed generated file: $target"
}

cleanup_empty_dir() {
  local dir="$1"
  if [ "$DRY_RUN" = "1" ]; then
    print_step "Would remove directory if empty: $dir"
    return 0
  fi
  rmdir "$dir" 2>/dev/null || true
}

print_step "Removing Monther Agent global integrations where safe"

remove_dir_if_matches "$ROOT_DIR/templates/monther-agent" "$HOME/.agents/skills/monther-agent"
remove_dir_if_matches "$ROOT_DIR/templates/skills/flutter-professional" "$HOME/.agents/skills/flutter-professional"
remove_dir_if_matches "$ROOT_DIR/templates/skills/mobile-automation-appium" "$HOME/.agents/skills/mobile-automation-appium"
remove_dir_if_matches "$ROOT_DIR/templates/skills/nextjs-professional" "$HOME/.agents/skills/nextjs-professional"
remove_dir_if_matches "$ROOT_DIR/templates/skills/laravel-backend-professional" "$HOME/.agents/skills/laravel-backend-professional"

remove_marker_block "$HOME/.codex/AGENTS.md"
remove_file_if_matches "$ROOT_DIR/templates/codex/prompts/monther.md" "$HOME/.codex/prompts/monther.md"
remove_file_if_matches "$ROOT_DIR/templates/codex/hooks/monther_voice.py" "$HOME/.codex/hooks/monther_voice.py"
remove_file_if_matches "$ROOT_DIR/templates/codex/hooks.json" "$HOME/.codex/hooks.json"
remove_file_if_matches "$ROOT_DIR/templates/codex/hooks.json" "$HOME/.codex/hooks.monther.example.json"
remove_file_if_matches "$ROOT_DIR/templates/codex/config.monther.toml" "$HOME/.codex/config.monther.toml"
remove_marker_block "$HOME/.codex/config.toml"

if [ -f "$HOME/.codex/monther_voice_mode" ] && grep -Eq '^(off|quiet|full)$' "$HOME/.codex/monther_voice_mode"; then
  remove_simple_generated_file "$HOME/.codex/monther_voice_mode"
fi
remove_simple_generated_file "$HOME/.codex/monther_voice_state.json"

remove_file_if_matches "$ROOT_DIR/templates/claude/CLAUDE.md" "$HOME/.monther-agent/claude/CLAUDE.md"
remove_marker_block "$HOME/.claude/CLAUDE.md"

remove_file_if_matches "$ROOT_DIR/templates/cursor/monther-agent-rule.md" "$HOME/.monther-agent/cursor/monther-agent-rule.md"
remove_file_if_matches "$ROOT_DIR/templates/cursor/monther-agent-rule.md" "$HOME/.cursor/monther-agent-rule.md"

remove_file_if_matches "$ROOT_DIR/templates/gemini/GEMINI.md" "$HOME/.monther-agent/gemini/GEMINI.md"
remove_marker_block "$HOME/.gemini/GEMINI.md"

remove_file_if_matches "$ROOT_DIR/templates/universal/AGENTS.md" "$HOME/.monther-agent/AGENTS.md"

cleanup_empty_dir "$HOME/.monther-agent/claude"
cleanup_empty_dir "$HOME/.monther-agent/cursor"
cleanup_empty_dir "$HOME/.monther-agent/gemini"
cleanup_empty_dir "$HOME/.monther-agent"

print_success "Uninstall complete. User-edited files and non-matching configs were left unchanged."
