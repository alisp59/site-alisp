#!/usr/bin/env bash

set -uo pipefail

ignored_paths=(
  ":!README.md"
  ":!.agents/**"
  ":!AGENTS.md"
  ":!CLAUDE.md"
)

if [[ -z "${CACHED_COMMIT_REF:-}" ]]; then
  exit 1
fi

if [[ "$CACHED_COMMIT_REF" == "$COMMIT_REF" ]]; then
  exit 1
fi

if ! git cat-file -e "${CACHED_COMMIT_REF}^{commit}" 2>/dev/null; then
  exit 1
fi

if git diff --quiet "$CACHED_COMMIT_REF" "$COMMIT_REF" -- . "${ignored_paths[@]}"; then
  exit 0
fi

exit 1
