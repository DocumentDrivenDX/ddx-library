#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
resolved_repo_root="$(cd "$repo_root" && pwd -P)"
codex_skills_dir="${CODEX_HOME:-$HOME/.codex}/skills"
claude_skills_dir="${CLAUDE_HOME:-$HOME/.claude}/skills"
local_bin_dir="$HOME/.local/bin"

mkdir -p "$codex_skills_dir" "$claude_skills_dir" "$local_bin_dir"

# Resolve symlinked directories (of the path, or of its parent for files and
# missing paths) so the same checkout reached through a symlink compares equal.
canonicalize_path() {
  local path="$1" parent base
  if [[ -d "$path" ]]; then
    (cd "$path" && pwd -P)
    return
  fi
  parent="$(dirname "$path")"
  base="$(basename "$path")"
  if [[ -d "$parent" ]]; then
    printf '%s/%s\n' "$(cd "$parent" && pwd -P)" "$base"
  else
    printf '%s\n' "$path"
  fi
}

# True when a symlink/link target belongs to us: this repository (via any
# path spelling) or the upstream beads module cache the installer manages.
target_is_ours() {
  local target="$1"
  local canon
  canon="$(canonicalize_path "$target")"
  case "$canon" in
    "$resolved_repo_root"|"$resolved_repo_root"/*) return 0 ;;
  esac
  case "$target" in
    "$repo_root"|"$repo_root"/*) return 0 ;;
    */go/pkg/mod/github.com/steveyegge/beads@*/claude-plugin/skills/beads) return 0 ;;
  esac
  return 1
}

install_link() {
  local src="$1"
  local dest="$2"

  if [[ -L "$dest" ]]; then
    local current
    current="$(readlink "$dest" 2>/dev/null || true)"
    # Dangling links are safe to replace: whatever they pointed at is gone,
    # so a rerun can repair a moved or renamed checkout.
    if [[ ! -e "$dest" ]]; then
      ln -sfn "$src" "$dest"
      return
    fi
    # Never silently repoint a foreign symlink (another tool or checkout);
    # links that belong to us (this repo, or our beads module source) are
    # refreshed so upgrades land.
    if target_is_ours "$current" || [[ "$current" == "$src" ]]; then
      ln -sfn "$src" "$dest"
      return
    fi
    echo "skip foreign symlink: $dest -> $current (not from $resolved_repo_root); remove it manually to replace" >&2
    return
  fi

  if [[ -e "$dest" ]]; then
    echo "skip existing non-symlink: $dest" >&2
    return
  fi

  ln -s "$src" "$dest"
}

install_pair() {
  local name="$1"
  local src="$2"
  install_link "$src" "$codex_skills_dir/$name"
  install_link "$src" "$claude_skills_dir/$name"
}

# True when $1 looks like one of our generated launchers (it execs a
# <root>/scripts/helix script).
launcher_is_ours_shape() {
  local line="$1"
  [[ "$line" == 'exec bash "'*'/scripts/helix"'* ]]
}

install_helix_cli() {
  local dest="$local_bin_dir/helix"
  local installed=0

  if [[ -e "$dest" || -L "$dest" ]]; then
    local exec_target=""
    if [[ -f "$dest" ]]; then
      local line
      line="$(grep -m1 '^exec bash "' "$dest" 2>/dev/null || true)"
      if launcher_is_ours_shape "$line"; then
        exec_target="${line#'exec bash "'}"
        exec_target="${exec_target%%\"*}"
      fi
    fi

    local canonical_exec=""
    if [[ -n "$exec_target" ]]; then
      canonical_exec="$(canonicalize_path "$exec_target")"
    fi

    if [[ -L "$dest" && ! -e "$dest" ]]; then
      # Dangling symlink: whatever it pointed at is gone; rerun repairs it.
      installed=1
    elif [[ -n "$canonical_exec" && "$canonical_exec" == "$resolved_repo_root/scripts/helix" ]]; then
      # Our own launcher for this checkout (any path spelling): refresh it.
      installed=1
    elif [[ -n "$exec_target" && ! -e "$exec_target" ]]; then
      # Our launcher shape whose exec target no longer exists (moved or
      # renamed checkout): repair it instead of leaving a broken command.
      installed=1
    fi

    if [[ "$installed" != 1 ]]; then
      echo "skip existing helix command: $dest (not installed from $resolved_repo_root);" >&2
      echo "  remove or repoint it manually if you want this checkout's helix on PATH" >&2
      return 1
    fi
  fi

  cat >"$dest" <<EOF
#!/usr/bin/env bash
exec bash "$repo_root/scripts/helix" "\$@"
EOF

  chmod +x "$dest"
}

install_pair "helix-workflow" "$repo_root/skills/helix"
install_pair "helix-alignment-review" "$repo_root/skills/helix-alignment-review"

beads_skill_src="$(ls -d "$HOME"/go/pkg/mod/github.com/steveyegge/beads@*/claude-plugin/skills/beads 2>/dev/null | sort -V | tail -1 || true)"
if [[ -n "$beads_skill_src" ]]; then
  install_pair "beads" "$beads_skill_src"
else
  echo "warning: upstream beads skill not found under ~/go/pkg/mod; skipping beads install" >&2
fi

echo "Installed skills into:"
echo "  Codex:  $codex_skills_dir"
echo "  Claude: $claude_skills_dir"

chmod +x "$repo_root/scripts/helix"
if install_helix_cli; then
  echo "Installed HELIX CLI into:"
  echo "  $local_bin_dir/helix"
fi
