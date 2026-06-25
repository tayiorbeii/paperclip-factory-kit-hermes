#!/usr/bin/env bash
set -euo pipefail

SOURCE_DIR="/home/ubuntu/workspace/paperclip-factory-kit/skills"
DRY_RUN=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --source)
      SOURCE_DIR="${2:-}"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      cat <<'USAGE'
Usage: scripts/sync-paperclip-skills.sh [--source /path/to/paperclip-factory-kit/skills] [--dry-run]

Copies Paperclip source skills into this Hermes port repo under skills/paperclip/.
This vendors the source skill text so profile installation does not depend on a
separate local checkout later.
USAGE
      exit 0
      ;;
    *)
      echo "unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST_DIR="$ROOT/skills/paperclip"

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "source skills directory not found: $SOURCE_DIR" >&2
  exit 1
fi

count="$(find "$SOURCE_DIR" -mindepth 2 -maxdepth 2 -name SKILL.md | wc -l | tr -d ' ')"
if [[ "$count" == "0" ]]; then
  echo "no SKILL.md files found under $SOURCE_DIR" >&2
  exit 1
fi

if [[ "$DRY_RUN" == "1" ]]; then
  echo "DRY-RUN: would sync $count skill(s) from $SOURCE_DIR to $DEST_DIR"
  find "$SOURCE_DIR" -mindepth 2 -maxdepth 2 -name SKILL.md -printf '%h\n' | sort | sed "s#$SOURCE_DIR/##" | head -200
  exit 0
fi

rm -rf "$DEST_DIR"
mkdir -p "$DEST_DIR"

while IFS= read -r skill_dir; do
  skill_name="$(basename "$skill_dir")"
  mkdir -p "$DEST_DIR/$skill_name"
  cp -R "$skill_dir"/. "$DEST_DIR/$skill_name/"
done < <(find "$SOURCE_DIR" -mindepth 2 -maxdepth 2 -name SKILL.md -printf '%h\n' | sort)

echo "synced $count Paperclip skill(s) into $DEST_DIR"
