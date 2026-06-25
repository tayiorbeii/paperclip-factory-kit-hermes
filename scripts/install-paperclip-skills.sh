#!/usr/bin/env bash
set -euo pipefail

DRY_RUN=0
PROFILE_SET="five"
INSTALL_MODE="mapped"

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
    --mode)
      INSTALL_MODE="${2:-}"
      shift 2
      ;;
    -h|--help)
      cat <<'USAGE'
Usage: scripts/install-paperclip-skills.sh [--dry-run] [--profile-set five] [--mode mapped|all]

Installs copied Paperclip skills from this repo's skills/paperclip/ directory
into the Paperclip Hermes profile skill directories under ~/.hermes/profiles/.

Options:
  --dry-run              Print actions without changing profiles.
  --profile-set five     Install for the initial five-profile factory set.
  --mode mapped          Install role-mapped subsets (default).
  --mode all             Install every Paperclip skill into every factory profile.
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
if [[ "$INSTALL_MODE" != "mapped" && "$INSTALL_MODE" != "all" ]]; then
  echo "--mode must be mapped or all" >&2
  exit 2
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE_DIR="$ROOT/skills/paperclip"
if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "missing copied Paperclip skills dir: $SOURCE_DIR" >&2
  echo "expected skills copied from tayiorbeii/paperclip-factory-kit/skills" >&2
  exit 1
fi

PROFILES=(
  factory-orchestrator
  factory-planner
  factory-builder
  factory-reviewer
  factory-release-retro
)

all_skills() {
  find "$SOURCE_DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort
}

mapped_skills_for() {
  local profile="$1"
  case "$profile" in
    factory-orchestrator)
      cat <<'EOF'
gstack-autoplan
gstack-context-save
gstack-context-restore
gstack-freeze
gstack-unfreeze
gstack-guard
gstack-health
gstack-sync-gbrain
gstack-pair-agent
gstack-office-hours
gstack-cso
gstack-plan-ceo-review
gstack-careful
gstack-learn
EOF
      ;;
    factory-planner)
      cat <<'EOF'
inspired-product
jobs-to-be-done
mom-test
lean-startup
lean-ux
continuous-discovery
design-sprint
domain-driven-design
system-design
ddia-systems
blue-ocean-strategy
crossing-the-chasm
obviously-awesome
storybrand-messaging
one-page-marketing
scorecard-marketing
predictable-revenue
traction-eos
hundred-million-offers
influence-psychology
made-to-stick
contagious
drive-motivation
improve-retention
negotiation
gstack-plan-ceo-review
gstack-plan-design-review
gstack-plan-devex-review
gstack-plan-eng-review
gstack-plan-tune
gstack-investigate
gstack-browse
gstack-scrape
gstack-benchmark-models
EOF
      ;;
    factory-builder)
      cat <<'EOF'
clean-code
clean-architecture
pragmatic-programmer
refactoring-patterns
software-design-philosophy
domain-driven-design
system-design
ddia-systems
high-perf-browser
web-typography
microinteractions
ios-hig-design
refactoring-ui
top-design
ux-heuristics
gstack-codex
gstack-setup-deploy
gstack-design-html
gstack-design-shotgun
gstack-document-generate
gstack-make-pdf
EOF
      ;;
    factory-reviewer)
      cat <<'EOF'
gstack-review
gstack-qa
gstack-qa-only
gstack-canary
gstack-benchmark
gstack-devex-review
gstack-design-review
gstack-plan-design-review
gstack-plan-devex-review
gstack-plan-eng-review
gstack-plan-ceo-review
gstack-landing-report
clean-code
clean-architecture
pragmatic-programmer
refactoring-patterns
software-design-philosophy
release-it
high-perf-browser
ux-heuristics
EOF
      ;;
    factory-release-retro)
      cat <<'EOF'
gstack-ship
gstack-retro
gstack-document-release
gstack-document-generate
gstack-landing-report
gstack-land-and-deploy
gstack-setup-deploy
gstack-health
release-it
traction-eos
predictable-revenue
storybrand-messaging
one-page-marketing
scorecard-marketing
EOF
      ;;
    *)
      return 1
      ;;
  esac
}

install_one() {
  local profile="$1"
  local skill="$2"
  local src="$SOURCE_DIR/$skill"
  local dst="$HOME/.hermes/profiles/$profile/skills/paperclip/$skill"
  if [[ ! -f "$src/SKILL.md" ]]; then
    echo "missing skill template: $src/SKILL.md" >&2
    return 1
  fi
  if [[ "$DRY_RUN" == "1" ]]; then
    echo "DRY-RUN: install $skill -> $dst"
    return 0
  fi
  mkdir -p "$(dirname "$dst")"
  rm -rf "$dst"
  cp -R "$src" "$dst"
}

for profile in "${PROFILES[@]}"; do
  profile_home="$HOME/.hermes/profiles/$profile"
  if [[ ! -d "$profile_home" ]]; then
    echo "missing profile: $profile_home" >&2
    echo "run scripts/install-profiles.sh first" >&2
    exit 1
  fi

  if [[ "$INSTALL_MODE" == "all" ]]; then
    mapfile -t skills < <(all_skills)
  else
    mapfile -t skills < <(mapped_skills_for "$profile" | awk 'NF' | sort -u)
  fi

  count=0
  for skill in "${skills[@]}"; do
    install_one "$profile" "$skill"
    count=$((count + 1))
  done
  echo "installed $count Paperclip skill(s) for $profile ($INSTALL_MODE mode)"
done
