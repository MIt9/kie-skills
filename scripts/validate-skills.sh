#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EXPECTED_VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
ERRORS=0

for skill_dir in "$ROOT"/kie-*; do
  [ -d "$skill_dir" ] || continue
  skill_file="$skill_dir/SKILL.md"
  skill_name="$(basename "$skill_dir")"

  if [ ! -f "$skill_file" ]; then
    echo "FAIL: missing $skill_file"
    ERRORS=$((ERRORS + 1))
    continue
  fi

  # Check version matches VERSION
  skill_version="$(grep -m1 '^version:' "$skill_file" | awk '{print $2}' | tr -d '[:space:]')"
  if [ "$skill_version" != "$EXPECTED_VERSION" ]; then
    echo "FAIL: $skill_name version '$skill_version' != VERSION '$EXPECTED_VERSION'"
    ERRORS=$((ERRORS + 1))
  fi

  # Check all referenced local files exist
  while IFS= read -r ref; do
    if [ ! -f "$skill_dir/$ref" ]; then
      echo "FAIL: $skill_name references missing file: $ref"
      ERRORS=$((ERRORS + 1))
    fi
  done < <(grep -oE 'references/[A-Za-z0-9_.-]+\.md' "$skill_file" | sort -u)
done

# Check no leftover higgsfield CLI commands in references
if grep -rn "higgsfield" "$ROOT"/kie-*/references/ >/dev/null 2>&1; then
  echo "FAIL: leftover 'higgsfield' mentions in references/:"
  grep -rn "higgsfield" "$ROOT"/kie-*/references/
  ERRORS=$((ERRORS + 1))
fi

if [ "$ERRORS" -gt 0 ]; then
  echo "Validation failed with $ERRORS error(s)."
  exit 1
fi

echo "OK: all skills valid (version $EXPECTED_VERSION)."
