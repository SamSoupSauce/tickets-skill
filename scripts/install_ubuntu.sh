#!/usr/bin/env bash
# Ubuntu LTS installer & dependency bootstrap for the 'tickets' AI agent skill.

set -euo pipefail

REPO_URL="${TICKETS_SKILL_REPO:-https://github.com/SamSoupSauce/tickets-skill.git}"
TARGET_DIR="${HOME}/.agents/skills/tickets"
AUTO_YES=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target)
      TARGET_DIR="$2"
      shift 2
      ;;
    --claude)
      TARGET_DIR="${HOME}/.claude/skills/tickets"
      shift
      ;;
    --gemini)
      TARGET_DIR="${HOME}/.gemini/config/skills/tickets"
      shift
      ;;
    --local)
      TARGET_DIR="$(pwd)/.agents/skills/tickets"
      shift
      ;;
    --ssh)
      REPO_URL="git@github.com:SamSoupSauce/tickets-skill.git"
      shift
      ;;
    -y|--yes)
      AUTO_YES=1
      shift
      ;;
    -h|--help)
      echo "Usage: $(basename "$0") [--target <dir> | --claude | --gemini | --local] [--ssh] [-y|--yes]"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

missing_pkgs=""
command -v git >/dev/null 2>&1 || missing_pkgs="$missing_pkgs git"
command -v python3 >/dev/null 2>&1 || missing_pkgs="$missing_pkgs python3"

if [ -n "$missing_pkgs" ]; then
  if command -v apt-get >/dev/null 2>&1; then
    echo "Installing missing Ubuntu dependencies:$missing_pkgs"
    apt_flags=""
    if [ "$AUTO_YES" -eq 1 ]; then
      apt_flags="-y"
    fi
    if [ "$(id -u)" -eq 0 ]; then
      apt-get update && apt-get install $apt_flags $missing_pkgs
    elif command -v sudo >/dev/null 2>&1; then
      sudo apt-get update && sudo apt-get install $apt_flags $missing_pkgs
    else
      echo "Please install:$missing_pkgs" >&2
      exit 1
    fi
  else
    echo "Missing required tools:$missing_pkgs" >&2
    exit 1
  fi
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ -f "$SKILL_ROOT/SKILL.md" ]; then
  mkdir -p "$TARGET_DIR"
  cp -R "$SKILL_ROOT/." "$TARGET_DIR/"
else
  mkdir -p "$(dirname "$TARGET_DIR")"
  if [ -d "$TARGET_DIR/.git" ]; then
    git -C "$TARGET_DIR" pull --ff-only
  else
    git clone "$REPO_URL" "$TARGET_DIR"
  fi
fi

chmod +x "$TARGET_DIR"/scripts/*.sh "$TARGET_DIR"/scripts/*.py 2>/dev/null || true

echo "Installed 'tickets' skill to: $TARGET_DIR"
echo "Test with: $TARGET_DIR/scripts/list_tickets.sh"
