#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

fail=0

check_forbidden_tracked_paths() {
  local forbidden_regex='(^|/)(\.env($|\.)|auth\.json$|state\.db$|.*\.pem$|.*\.key$|.*\.p12$|.*\.pfx$|.*\.sqlite$|.*\.db$|.*\.log$)'
  local matches
  matches="$(git ls-files | grep -E "$forbidden_regex" || true)"
  if [[ -n "$matches" ]]; then
    echo "Forbidden tracked path(s):"
    echo "$matches"
    fail=1
  fi
}

check_secret_patterns() {
  local files
  mapfile -t files < <(git ls-files)
  if [[ ${#files[@]} -eq 0 ]]; then
    return
  fi

  local patterns=(
    'gh[pousr]_[A-Za-z0-9_]{30,}'
    'github_pat_[A-Za-z0-9_]{20,}'
    'sk-[A-Za-z0-9]{20,}'
    'xox[baprs]-[A-Za-z0-9-]{20,}'
    'AKIA[0-9A-Z]{16}'
    '-----BEGIN (RSA |DSA |EC |OPENSSH |PGP )?PRIVATE KEY-----'
    'Bearer[[:space:]]+[A-Za-z0-9._-]{20,}'
  )

  for pattern in "${patterns[@]}"; do
    local out
    out="$(grep -InE "$pattern" -- "${files[@]}" 2>/dev/null || true)"
    if [[ -n "$out" ]]; then
      echo "Potential secret pattern matched: $pattern"
      echo "$out"
      fail=1
    fi
  done
}

check_abs_local_sensitive_paths() {
  local files
  mapfile -t files < <(git ls-files)
  if [[ ${#files[@]} -eq 0 ]]; then
    return
  fi
  # Allow documentation that mentions the working repo path; block likely private auth/session paths.
  local out
  out="$(grep -InE '/home/[^[:space:]]+/(\.hermes/(auth\.json|state\.db|sessions|logs|profiles/.*/\.env)|\.config/gh|\.codex|\.claude|\.pi)' -- "${files[@]}" 2>/dev/null || true)"
  if [[ -n "$out" ]]; then
    echo "Potential private local path matched:"
    echo "$out"
    fail=1
  fi
}

check_forbidden_tracked_paths
check_secret_patterns
check_abs_local_sensitive_paths

if [[ "$fail" == "1" ]]; then
  echo "Secret/public-safety scan FAILED" >&2
  exit 1
fi

echo "Secret/public-safety scan passed"
