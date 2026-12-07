#!/usr/bin/env bash
# Link fleet's skills and agents into the agent config dirs on this machine.
# Global instructions live in ~/.agents/AGENTS.md (private, not in this public repo);
# ~/.claude/CLAUDE.md, ~/.codex/AGENTS.md and ~/.gemini/GEMINI.md (Antigravity CLI) link to it.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Backups live outside the skill/agent dirs so agents don't load them as duplicates.
BACKUP="$HOME/.fleet-backups/$(date +%Y%m%d%H%M%S)"

link() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    return
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    local saved="$BACKUP${dest#"$HOME"}"
    mkdir -p "$(dirname "$saved")"
    mv "$dest" "$saved"
    echo "backed up $dest -> $saved"
  fi
  ln -s "$src" "$dest"
  echo "linked $dest"
}

if [ -f "$HOME/.agents/AGENTS.md" ]; then
  link "$HOME/.agents/AGENTS.md" "$HOME/.claude/CLAUDE.md"
  link "$HOME/.agents/AGENTS.md" "$HOME/.codex/AGENTS.md"
  link "$HOME/.agents/AGENTS.md" "$HOME/.gemini/GEMINI.md"
else
  echo "no ~/.agents/AGENTS.md on this machine: global instructions not linked" >&2
fi

for skill in "$REPO"/skills/*/; do
  name="$(basename "$skill")"
  link "$REPO/skills/$name" "$HOME/.claude/skills/$name"
  link "$REPO/skills/$name" "$HOME/.agents/skills/$name"
  link "$REPO/skills/$name" "$HOME/.gemini/config/skills/$name"
done

for agent in "$REPO"/agents/*.md; do
  [ -e "$agent" ] || continue
  link "$agent" "$HOME/.claude/agents/$(basename "$agent")"
done

# CLIs that ~/.agents/AGENTS.md tells agents to use. Installed once; update them with npm.
if ! command -v agent-desktop >/dev/null 2>&1; then
  if command -v npm >/dev/null 2>&1; then
    npm install -g agent-desktop
  else
    echo "npm not found: install agent-desktop with 'npm install -g agent-desktop' or 'brew install agent-desktop'" >&2
  fi
fi

# Antigravity CLI (agy): Google's Gemini coding agent. Single binary in ~/.local/bin.
if ! command -v agy >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/agy" ]; then
  curl -fsSL https://antigravity.google/cli/install.sh | bash
fi
