#!/usr/bin/env bash
# macOS (OSX) installer & dependency bootstrap for the 'tickets' AI agent skill.
# Compatible with macOS default Bash 3.2+.

set -euo pipefail

REPO_URL="${TICKETS_SKILL_REPO:-https://github.com/SamSoupSauce/tickets-skill.git}"
TARGET_DIR="${HOME}/.agents/skills/tickets"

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
    -h|--help)
      echo "Usage: $(basename "$0") [--target <dir> | --claude | --gemini | --local] [--ssh]"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

if ! command -v git >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    echo "Installing git via Homebrew..."
    brew install git
  else
    echo "git is required. Install Xcode Command Line Tools (xcode-select --install) or Homebrew." >&2
    exit 1
  fi
fi

if ! command -v python3 >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    echo "Installing python3 via Homebrew..."
    brew install python
  else
    echo "Note: python3 not found; scripts/list_tickets.sh works without Python."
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
