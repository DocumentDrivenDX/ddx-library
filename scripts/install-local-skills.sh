#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
resolved_repo_root="$(cd "$repo_root" && pwd -P)"
codex_skills_dir="${CODEX_HOME:-$HOME/.codex}/skills"
claude_skills_dir="${CLAUDE_HOME:-$HOME/.claude}/skills"
local_bin_dir="$HOME/.local/bin"

mkdir -p "$codex_skills_dir" "$claude_skills_dir" "$local_bin_dir"

# Expand a symlink target to an absolute path (single hop).
resolve_link_target() {
  local path="$1"
  local target
  target="$(readlink "$path" 2>/dev/null || printf '%s' "")"
  if [[ "$target" != /* ]]; then
    target="$(dirname "$path")/$target"
  fi
  printf '%s\n' "$target"
}

# True when the symlink at $1 points lexically into this repository.
points_into_this_repo() {
  local path="$1"
  local target
  target="$(resolve_link_target "$path")"
  case "$target" in
    "$repo_root"|"$repo_root"/*) return 0 ;;
    *) return 1 ;;
  esac
}

install_link() {
  local src="$1"
  local dest="$2"

  if [[ -L "$dest" ]]; then
    # Never silently repoint a foreign symlink (another tool or checkout);
    # only links that already point into this repo (or at this exact source)
    # are safe to refresh.
    local current
    current="$(readlink "$dest" 2>/dev/null || true)"
    if points_into_this_repo "$dest" || [[ "$current" == "$src" ]]; then
      ln -sfn "$src" "$dest"
      return
    fi
    echo "skip foreign symlink: $dest -> $(readlink "$dest") (not from $resolved_repo_root); remove it manually to replace" >&2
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

install_helix_cli() {
  local dest="$local_bin_dir/helix"

  # Preserve a foreign helix command (another ddx-library checkout, or an
  # unrelated binary). Only overwrite launchers that already exec this repo.
  if [[ -e "$dest" || -L "$dest" ]]; then
    local content=""
    if [[ -f "$dest" && ! -L "$dest" ]]; then
      content="$(cat "$dest" 2>/dev/null || true)"
    fi
    if [[ "$content" != *"$repo_root/scripts/helix"* ]]; then
      echo "skip existing helix command: $dest (not installed from $resolved_repo_root);" >&2
      echo "  remove or repoint it manually if you want this checkout's helix on PATH" >&2
      return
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
install_helix_cli

echo "Installed HELIX CLI into:"
echo "  $local_bin_dir/helix"
