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
#   3. Documented docker runs must respect the image ENTRYPOINT: the image
#      entrypoint runs demo.sh, so a shell passed as a plain argument starts
#      the demo instead of a shell — shells require --entrypoint, and any
#      run that overrides the entrypoint must still mount the repo at
#      /ddx-library because demo.sh reads it from that path.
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

# --- 4. Documented docker runs must override the entrypoint correctly -------
# A shell passed as a trailing argument runs through the demo ENTRYPOINT,
# starting the demo instead of a shell.
arg_form_hits="$(git grep -nE 'helix-demo[[:space:]]+/bin/(ba)?sh' -- 'docs/demos' || true)"
if [ -n "$arg_form_hits" ]; then
  report "shell passed as entrypoint argument (starts the demo, not a shell); use --entrypoint instead:" "$arg_form_hits"
fi

# Any fenced block documenting a docker run that overrides the entrypoint
# must still mount the repo at /ddx-library:ro (demo.sh reads it from there).
block_violations=""
while IFS= read -r f; do
  v="$(awk -v file="$f" '
    /^[[:space:]]*```/ {
      if (in_block) {
        if (has_run && has_ep && !has_mount) {
          print file ": documented docker run block overrides the entrypoint without mounting /ddx-library"
        }
        in_block = 0
      } else {
        in_block = 1
        has_run = 0; has_ep = 0; has_mount = 0
      }
      next
    }
    in_block {
      if (index($0, "docker run")) has_run = 1
      if (index($0, "--entrypoint")) has_ep = 1
      if (index($0, ":/ddx-library:ro")) has_mount = 1
    }
  ' "$f")"
  if [ -n "$v" ]; then
    block_violations="${block_violations}${v}"$'\n'
  fi
done < <(git ls-files 'docs/demos' | grep -E '\.md$' || true)
if [ -n "$block_violations" ]; then
  report "documented docker run blocks must mount /ddx-library when overriding the entrypoint:" "$block_violations"
fi

if [ "$status" -eq 0 ]; then
  echo "OK: beads_rust installs are pinned to a tagged release, the demo mounts no host Claude credentials, and documented docker runs respect the image entrypoint."
fi
exit "$status"