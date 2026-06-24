#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
STATUS_FILE="$REPO_ROOT/tracking/phase-status.yaml"
cd "$REPO_ROOT"

CURRENT_BRANCH="$(git branch --show-current)"

echo "repo: $REPO_ROOT"
echo "branch: $CURRENT_BRANCH"

echo
python3 - "$STATUS_FILE" "$CURRENT_BRANCH" <<'PY'
import sys, yaml
path, branch = sys.argv[1:]
data = yaml.safe_load(open(path))
match = None
for phase in data.get('phases', []):
    if phase.get('branch') == branch:
        match = phase
        break
if match:
    print(f"phase: {match['id']} {match['slug']}")
    print(f"title: {match['title']}")
    print(f"status: {match['status']}")
    print(f"owner_profile: {match['owner_profile']}")
    print("primary_artifacts:")
    for item in match.get('primary_artifacts', []):
        print(f"  - {item}")
    print("verification:")
    for item in match.get('verification', []):
        print(f"  - {item}")
else:
    print("phase: none mapped for current branch")
PY

echo
git status --short --branch

echo
if git rev-parse --verify HEAD >/dev/null 2>&1; then
  echo "latest_commit: $(git rev-parse --short HEAD)"
  git log --oneline -1
fi
