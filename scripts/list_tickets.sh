#!/usr/bin/env bash
# Portable Bash (3.2+) helper for the 'tickets' workflow skill.
# Compatible with both Ubuntu LTS (GNU) and macOS / OSX (BSD).

set -euo pipefail

INIT_DIR=0
for arg in "$@"; do
  case "$arg" in
    --init|-init)
      INIT_DIR=1
      ;;
    --help|-h)
      echo "Usage: $(basename "$0") [--init]"
      echo "Lists completed and pending tickets in the repository's tickets/ directory."
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

find_tickets_dir() {
  local current
  current="$(pwd)"
  while [ "$current" != "/" ]; do
    if [ -d "$current/tickets" ]; then
      printf '%s\n' "$current/tickets"
      return 0
    fi
    if [ -e "$current/.git" ]; then
      printf '%s\n' "$current/tickets"
      return 0
    fi
    current="$(dirname "$current")"
  done
  printf '%s\n' "$(pwd)/tickets"
}

TICKETS_DIR="$(find_tickets_dir)"

if [ "$INIT_DIR" -eq 1 ] && [ ! -d "$TICKETS_DIR" ]; then
  mkdir -p "$TICKETS_DIR"
  echo "Created $TICKETS_DIR"
fi

if [ ! -d "$TICKETS_DIR" ]; then
  echo "Directory not found: $TICKETS_DIR"
  echo "Run with --init to create the tickets/ directory."
  exit 1
fi

completed_lines=""
pending_lines=""
completed_count=0
pending_count=0

for item in "$TICKETS_DIR"/*.md; do
  [ -f "$item" ] || continue
  base="$(basename "$item")"

  if [[ "$base" =~ ^([0-9]{4})-([a-z0-9-]+)\.complete\.md$ ]]; then
    num="${BASH_REMATCH[1]}"
    slug="${BASH_REMATCH[2]}"
    num_dec=$((10#$num))
    completed_lines="${completed_lines}${num_dec}|${num}|${slug}|${base}
"
    completed_count=$((completed_count + 1))
  elif [[ "$base" =~ ^([0-9]{4})-([a-z0-9-]+)\.md$ ]]; then
    num="${BASH_REMATCH[1]}"
    slug="${BASH_REMATCH[2]}"
    num_dec=$((10#$num))
    pending_lines="${pending_lines}${num_dec}|${num}|${slug}|${base}
"
    pending_count=$((pending_count + 1))
  fi
done

total_count=$((completed_count + pending_count))
echo "=== Tickets in $TICKETS_DIR ==="
echo "Total: $total_count (Pending: $pending_count, Completed: $completed_count)"
echo

if [ "$completed_count" -gt 0 ]; then
  echo "[Completed Tickets]"
  while IFS='|' read -r _num_dec num slug fname; do
    [ -n "$num" ] || continue
    printf '  [x] %s-%s (%s)\n' "$num" "$slug" "$fname"
  done < <(printf '%s' "$completed_lines" | sort -n -t'|' -k1,1)
  echo
fi

if [ "$pending_count" -gt 0 ]; then
  echo "[Pending Tickets]"
  first_slug=""
  first_num=""
  idx=0
  while IFS='|' read -r _num_dec num slug fname; do
    [ -n "$num" ] || continue
    if [ "$idx" -eq 0 ]; then
      marker="-->"
      first_num="$num"
      first_slug="$slug"
    else
      marker="   "
    fi
    printf '  %s %s-%s (%s)\n' "$marker" "$num" "$slug" "$fname"
    idx=$((idx + 1))
  done < <(printf '%s' "$pending_lines" | sort -n -t'|' -k1,1)
  echo
  echo "Next ticket up: ${first_num}-${first_slug}"
else
  echo "No pending tickets remaining! All tickets complete."
fi
