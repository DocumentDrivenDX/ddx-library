#!/usr/bin/env bash
# Covering check for the Beads Rust (br) install hardening:
#
#   1. No tracked file may stream the beads_rust installer from the mutable
#      `main` branch. Installs must pin a tagged release (BR_VERSION plus
#      --version) so the installer verifies the downloaded binary against the
#      release's published SHA256 checksum before installing.
#   2. The quickstart demo must not reference host Claude credential/config
#      mount targets (/root/.claude...). Demo authentication is supplied at
#      runtime (env var or ephemeral login), per docs/demos/helix-quickstart/README.md.
#
# Usage: bash scripts/check-beads-rust-pin.sh
# Exits 0 when clean, 1 on any violation. No network access required.

set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

status=0

report() {
  echo "FAIL: $1" >&2
  if [ -n "${2:-}" ]; then
    echo "$2" >&2
  fi
  status=1
}

# --- 1. No unpinned installer streaming from main ----------------------------
hits="$(git grep -n 'beads_rust/main/install\.sh' || true)"
if [ -n "$hits" ]; then
  report "beads_rust installer streamed from the mutable 'main' branch; pin a tagged release instead:" "$hits"
fi

# --- 2. Documented install paths pin a version ------------------------------
for f in workflows/helix/BEADS.md docs/demos/helix-quickstart/Dockerfile; do
  if ! grep -q 'BR_VERSION=' "$f"; then
    report "$f does not define a pinned BR_VERSION"
  fi
  if ! grep -q -- '--version' "$f"; then
    report "$f does not pass --version to install.sh"
  fi
done

# --- 3. Demo must not mount host Claude credentials -------------------------
mounts="$(git grep -n -F '/root/.claude' -- \
  'docs/demos/helix-quickstart' \
  ':(exclude)docs/demos/helix-quickstart/recordings' || true)"
if [ -n "$mounts" ]; then
  report "demo references host Claude credential/config mount targets; authenticate at runtime instead:" "$mounts"
fi

if [ "$status" -eq 0 ]; then
  echo "OK: beads_rust installs are pinned to a tagged release and the demo mounts no host Claude credentials."
fi
exit "$status"