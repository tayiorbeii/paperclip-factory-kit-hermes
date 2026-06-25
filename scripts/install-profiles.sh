#!/usr/bin/env bash
set -euo pipefail

DRY_RUN=0
PROFILE_SET="five"
PROJECT_CWD=""
INSTALL_SKILLS=1
SKILL_MODE="mapped"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --profile-set)
      PROFILE_SET="${2:-}"
      shift 2
      ;;
    --project-cwd)
      PROJECT_CWD="${2:-}"
      shift 2
      ;;
    --skip-skills)
      INSTALL_SKILLS=0
      shift
      ;;
    --skill-mode)
      SKILL_MODE="${2:-}"
      shift 2
      ;;
    -h|--help)
      cat <<'USAGE'
Usage: scripts/install-profiles.sh [--dry-run] [--profile-set five] [--project-cwd /absolute/project/path] [--skip-skills] [--skill-mode mapped|all]

Installs Paperclip Factory Kit Hermes profile templates into ~/.hermes/profiles/.
Existing SOUL.md and config.yaml files are backed up before replacement.
By default, also installs copied Paperclip skills from skills/paperclip/.

Options:
  --dry-run              Print actions without changing profiles.
  --profile-set five     Install the initial five-profile factory set. Currently the only supported set.
  --project-cwd PATH     Set terminal.cwd in installed config.yaml files.
  --skip-skills          Install/update profiles only; do not install Paperclip skills.
  --skill-mode mapped    Install role-mapped skill subsets (default).
  --skill-mode all       Install every copied Paperclip skill into every factory profile.
USAGE
      exit 0
      ;;
    *)
      echo "unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

if [[ "$PROFILE_SET" != "five" ]]; then
  echo "only --profile-set five is currently implemented" >&2
  exit 2
fi
if [[ "$SKILL_MODE" != "mapped" && "$SKILL_MODE" != "all" ]]; then
  echo "--skill-mode must be mapped or all" >&2
  exit 2
fi

if ! command -v hermes >/dev/null 2>&1; then
  echo "hermes CLI not found on PATH" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILES=(
  factory-orchestrator
  factory-planner
  factory-builder
  factory-reviewer
  factory-release-retro
)

declare -A DESCRIPTIONS
DESCRIPTIONS[factory-orchestrator]="Orchestrates Paperclip Factory Kit workflows through Hermes Kanban, role skills, and external implementation lanes."
DESCRIPTIONS[factory-planner]="Plans Paperclip factory runs: thesis, product spec, technical plan, DevEx, and build queue."
DESCRIPTIONS[factory-builder]="Executes approved build tasks using Hermes direct tools, Claude Code, Codex, or Pi lanes."
DESCRIPTIONS[factory-reviewer]="Reviews code, security, and QA evidence for Paperclip factory runs."
DESCRIPTIONS[factory-release-retro]="Handles release readiness, release records, and retrospectives for Paperclip factory runs."

run() {
  if [[ "$DRY_RUN" == "1" ]]; then
    printf 'DRY-RUN: '
    printf '%q ' "$@"
    printf '\n'
  else
    "$@"
  fi
}

copy_file_with_backup() {
  local src="$1"
  local dst="$2"
  if [[ ! -f "$src" ]]; then
    echo "missing template: $src" >&2
    exit 1
  fi
  if [[ "$DRY_RUN" == "1" ]]; then
    echo "DRY-RUN: install $src -> $dst"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  if [[ -f "$dst" ]]; then
    local backup="$dst.backup.$(date -u +%Y%m%d%H%M%S)"
    cp "$dst" "$backup"
    echo "backed up $dst -> $backup"
  fi
  cp "$src" "$dst"
}

install_config() {
  local src="$1"
  local dst="$2"
  local tmp
  tmp="$(mktemp)"
  cp "$src" "$tmp"
  if [[ -n "$PROJECT_CWD" ]]; then
    python3 - "$tmp" "$PROJECT_CWD" <<'PY'
import sys, yaml
path, cwd = sys.argv[1:]
data = yaml.safe_load(open(path)) or {}
data.setdefault('terminal', {})['cwd'] = cwd
with open(path, 'w') as f:
    yaml.safe_dump(data, f, sort_keys=False)
PY
  fi
  copy_file_with_backup "$tmp" "$dst"
  rm -f "$tmp"
}

for profile in "${PROFILES[@]}"; do
  template_dir="$ROOT/profiles/$profile"
  if [[ ! -d "$template_dir" ]]; then
    echo "missing profile template directory: $template_dir" >&2
    exit 1
  fi

  if hermes profile show "$profile" >/dev/null 2>&1; then
    echo "profile exists: $profile"
  else
    run hermes profile create "$profile" --description "${DESCRIPTIONS[$profile]}"
  fi

  profile_home="$HOME/.hermes/profiles/$profile"
  copy_file_with_backup "$template_dir/SOUL.md" "$profile_home/SOUL.md"
  install_config "$template_dir/config.yaml" "$profile_home/config.yaml"
done

echo "installed profile templates: ${PROFILES[*]}"
if [[ -n "$PROJECT_CWD" ]]; then
  echo "terminal.cwd set to: $PROJECT_CWD"
fi

if [[ "$INSTALL_SKILLS" == "1" ]]; then
  skill_args=(--profile-set "$PROFILE_SET" --mode "$SKILL_MODE")
  if [[ "$DRY_RUN" == "1" ]]; then
    skill_args=(--dry-run "${skill_args[@]}")
  fi
  run "$ROOT/scripts/install-paperclip-skills.sh" "${skill_args[@]}"
fi
