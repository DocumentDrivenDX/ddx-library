#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

base="${1:-}"
if [ -z "$base" ]; then
  if git rev-parse --verify --quiet origin/main >/dev/null; then
    base=origin/main
  elif git rev-parse --verify --quiet main >/dev/null; then
    base=main
  else
    echo "check-comments: no base revision available; pass one as the first argument" >&2
    exit 2
  fi
fi

exec uv run --script skills/helix/scripts/check-comments.py --base "$base"