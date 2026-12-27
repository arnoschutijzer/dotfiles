#!/bin/zsh
# Link shared agent config (global instructions + settings) into every harness home.
# Local config lives under configuration/agents/.

set -eu

REPO="${0:A:h}"
AGENTS_DIR="$REPO/configuration/agents"

install_link() {
  local target="$1"
  local destination="$2"
  local managed_root="$3"

  if [[ ! -e "$destination" && ! -L "$destination" ]]; then
    ln -s "$target" "$destination"
    return
  fi

  [[ -L "$destination" ]] || {
    print -u2 -- "Skipping user-owned path: $destination"
    return
  }

  local existing_target="$(readlink "$destination")"
  [[ "$existing_target" == "$target" ]] && return

  # A link outside managed_root is normally someone else's file. But if it's
  # also dangling, it can't be user content either — most likely it's ours
  # from before the repo moved, so heal it instead of leaving it broken.
  # Test the link itself: a relative target resolves from the link's directory.
  if [[ "$existing_target" != "$managed_root"/* ]] && [[ -e "$destination" ]]; then
    print -u2 -- "Skipping unmanaged link: $destination"
    return
  fi

  unlink "$destination"
  ln -s "$target" "$destination"
}

mkdir -p ~/.claude ~/.codex

# Global instructions: read by Claude as CLAUDE.md and by Codex as AGENTS.md.
install_link "$AGENTS_DIR/AGENTS.md" ~/.claude/CLAUDE.md "$AGENTS_DIR"
install_link "$AGENTS_DIR/AGENTS.md" ~/.codex/AGENTS.md "$AGENTS_DIR"

# Claude-specific settings.
install_link "$REPO/configuration/.claude/settings.json" ~/.claude/settings.json "$REPO/configuration/.claude"

# Vibe-specific settings. Vibe saves settings (e.g. "Always allow") through
# this symlink into the repo working tree; commit them deliberately.
mkdir -p ~/.vibe
install_link "$REPO/configuration/.vibe/config.toml" ~/.vibe/config.toml "$REPO/configuration/.vibe"

# Install shared skills. ~/.agents/skills is the cross-harness standard:
# Codex and Vibe read it directly, Claude Code keeps its own links.
mkdir -p ~/.claude/skills ~/.agents/skills
for harness in ~/.claude ~/.agents; do
  install_link "$AGENTS_DIR/skills/untangle-codebase" "$harness/skills/untangle-codebase" "$AGENTS_DIR"
  install_link "$AGENTS_DIR/skills/clarity" "$harness/skills/clarity" "$AGENTS_DIR"
  for skill in simplify-diff incremental-commits api-docs-pass handoff-prompt shift-left; do
    install_link "$AGENTS_DIR/skills/$skill" "$harness/skills/$skill" "$AGENTS_DIR"
  done
done

# Let the plugin managers keep their own caches and local settings.
if command -v claude >/dev/null && [[ ~/.claude/settings.json -ef "$REPO/configuration/.claude/settings.json" ]]; then
  claude_plugins=$(claude plugin list --json)
  if ! jq -e 'any(.[]; .id == "ponytail@ponytail" and .scope == "user")' <<< "$claude_plugins" >/dev/null; then
    claude plugin install ponytail --marketplace DietrichGebert/ponytail
  fi
fi

if command -v codex >/dev/null; then
  codex_plugins=$(codex plugin list --marketplace ponytail --json)
  if ! jq -e 'any(.installed[]; .pluginId == "ponytail@ponytail")' <<< "$codex_plugins" >/dev/null; then
    codex_marketplaces=$(codex plugin marketplace list --json)
    if ! jq -e 'any(.marketplaces[]; .name == "ponytail")' <<< "$codex_marketplaces" >/dev/null; then
      codex plugin marketplace add DietrichGebert/ponytail
    fi
    codex plugin add ponytail@ponytail
  fi
fi
