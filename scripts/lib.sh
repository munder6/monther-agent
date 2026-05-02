#!/usr/bin/env bash
set -euo pipefail

: "${DRY_RUN:=0}"

MONTHER_MARKER_START="<!-- MONTHER_AGENT_START -->"
MONTHER_MARKER_END="<!-- MONTHER_AGENT_END -->"
MONTHER_HASH_MARKER_START="# MONTHER_AGENT_START"
MONTHER_HASH_MARKER_END="# MONTHER_AGENT_END"

timestamp() {
  date +"%Y%m%d%H%M%S"
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

print_step() {
  printf '🚀 %s\n' "$*"
}

print_success() {
  printf '✅ %s\n' "$*"
}

print_warn() {
  printf '⚠️  %s\n' "$*"
}

ensure_dir() {
  local dir="$1"
  if [ "$DRY_RUN" = "1" ]; then
    print_step "Would create directory: $dir"
    return 0
  fi
  mkdir -p "$dir"
}

backup_file() {
  local path="$1"
  [ -e "$path" ] || return 0

  local backup="${path}.backup.$(timestamp)"
  if [ "$DRY_RUN" = "1" ]; then
    print_step "Would backup: $path -> $backup"
    return 0
  fi

  cp -pR "$path" "$backup"
  print_success "Backed up: $backup"
}

install_file() {
  local source="$1"
  local target="$2"
  local parent
  parent="$(dirname "$target")"

  ensure_dir "$parent"

  if [ -f "$target" ] && cmp -s "$source" "$target"; then
    print_success "Already up to date: $target"
    return 0
  fi

  if [ -e "$target" ]; then
    backup_file "$target"
  fi

  if [ "$DRY_RUN" = "1" ]; then
    print_step "Would copy: $source -> $target"
    return 0
  fi

  cp -p "$source" "$target"
  print_success "Installed: $target"
}

copy_dir() {
  local source="$1"
  local target="$2"
  local parent
  parent="$(dirname "$target")"

  ensure_dir "$parent"

  if [ -d "$target" ] && diff -qr "$source" "$target" >/dev/null 2>&1; then
    print_success "Already up to date: $target"
    return 0
  fi

  if [ -e "$target" ]; then
    backup_file "$target"
  fi

  if [ "$DRY_RUN" = "1" ]; then
    print_step "Would copy directory: $source -> $target"
    return 0
  fi

  rm -rf "$target"
  cp -R "$source" "$target"
  print_success "Installed directory: $target"
}

install_marker_block() {
  local target="$1"
  local block_file="$2"
  local parent temp
  parent="$(dirname "$target")"

  ensure_dir "$parent"
  temp="$(mktemp)"

  if [ -f "$target" ]; then
    awk \
      -v start="$MONTHER_MARKER_START" \
      -v end="$MONTHER_MARKER_END" \
      -v block_file="$block_file" '
        BEGIN {
          while ((getline line < block_file) > 0) {
            block = block line ORS
          }
          close(block_file)
        }
        $0 == start {
          print start
          printf "%s", block
          print end
          skipping = 1
          replaced = 1
          next
        }
        $0 == end && skipping {
          skipping = 0
          next
        }
        !skipping {
          print
        }
        END {
          if (!replaced) {
            if (NR > 0) {
              print ""
            }
            print start
            printf "%s", block
            print end
          }
        }
      ' "$target" >"$temp"
  else
    {
      printf '%s\n' "$MONTHER_MARKER_START"
      cat "$block_file"
      printf '%s\n' "$MONTHER_MARKER_END"
    } >"$temp"
  fi

  if [ -f "$target" ] && cmp -s "$target" "$temp"; then
    rm -f "$temp"
    print_success "Marker block already up to date: $target"
    return 0
  fi

  if [ -e "$target" ]; then
    backup_file "$target"
  fi

  if [ "$DRY_RUN" = "1" ]; then
    rm -f "$temp"
    print_step "Would install Monther marker block in: $target"
    return 0
  fi

  mv "$temp" "$target"
  print_success "Installed Monther marker block: $target"
}

remove_marker_block() {
  local target="$1"
  local temp

  if [ ! -f "$target" ]; then
    print_warn "No file to update: $target"
    return 0
  fi

  if ! grep -Fq "$MONTHER_MARKER_START" "$target" && ! grep -Fq "$MONTHER_HASH_MARKER_START" "$target"; then
    print_warn "No Monther marker block found: $target"
    return 0
  fi

  temp="$(mktemp)"
  awk \
    -v html_start="$MONTHER_MARKER_START" \
    -v html_end="$MONTHER_MARKER_END" \
    -v hash_start="$MONTHER_HASH_MARKER_START" \
    -v hash_end="$MONTHER_HASH_MARKER_END" '
      $0 == html_start || $0 == hash_start {
        skipping = 1
        next
      }
      ($0 == html_end || $0 == hash_end) && skipping {
        skipping = 0
        next
      }
      !skipping {
        print
      }
    ' "$target" >"$temp"

  if cmp -s "$target" "$temp"; then
    rm -f "$temp"
    print_success "No marker block changes needed: $target"
    return 0
  fi

  backup_file "$target"

  if [ "$DRY_RUN" = "1" ]; then
    rm -f "$temp"
    print_step "Would remove Monther marker block from: $target"
    return 0
  fi

  mv "$temp" "$target"
  print_success "Removed Monther marker block: $target"
}
