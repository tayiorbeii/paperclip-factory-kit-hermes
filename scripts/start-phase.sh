#!/usr/bin/env bash
set -euo pipefail

PHASE_ID="${1:-}"
if [[ -z "$PHASE_ID" ]]; then
  echo "usage: scripts/start-phase.sh <phase-id>" >&2
  echo "example: scripts/start-phase.sh 02" >&2
  exit 2
fi

REPO_ROOT="$(git rev-parse --show-toplevel)"
STATUS_FILE="$REPO_ROOT/tracking/phase-status.yaml"

if [[ ! -f "$STATUS_FILE" ]]; then
  echo "missing $STATUS_FILE" >&2
  exit 1
fi

BRANCH="$(python3 - "$STATUS_FILE" "$PHASE_ID" <<'PY'
import sys, yaml
path, phase_id = sys.argv[1:]
data = yaml.safe_load(open(path))
for phase in data.get('phases', []):
    if str(phase.get('id')).zfill(2) == str(phase_id).zfill(2):
        print(phase['branch'])
        raise SystemExit(0)
raise SystemExit(f"unknown phase id: {phase_id}")
PY
)"

cd "$REPO_ROOT"

if [[ -n "$(git status --porcelain)" ]]; then
  echo "working tree is not clean; commit or stash before switching phases" >&2
  git status --short
  exit 1
fi

git fetch origin --prune 2>/dev/null || true

if git show-ref --verify --quiet "refs/heads/$BRANCH"; then
  git checkout "$BRANCH"
else
  CURRENT="$(git branch --show-current)"
  git checkout -b "$BRANCH"
  echo "created $BRANCH from $CURRENT"
fi

echo "active phase: $PHASE_ID"
echo "branch: $BRANCH"
git status --short --branch
