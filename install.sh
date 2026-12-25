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

# Drop links to skills this repo no longer has. Only dangling links into this repo are removed.
for dir in "$HOME/.claude/skills" "$HOME/.agents/skills" "$HOME/.gemini/config/skills"; do
  for dest in "$dir"/*; do
    if [ -L "$dest" ] && [ ! -e "$dest" ] && [[ "$(readlink "$dest")" == "$REPO/skills/"* ]]; then
      rm "$dest"
      echo "removed old link $dest"
    fi
  done
done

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

# Keep agents going through outages. Claude Code gives up on a request after about three minutes without a
# connection, and the thread then waits for someone to type "continue". The retry watchdog keeps trying.
# It hands usage limits back after ten minutes, and T3 Code resumes those threads when the limit resets.
# A value already set here is left alone, so "0" or false switches either one off.
python3 - "$HOME" "$BACKUP" <<'EOF'
import json, os, shutil, sys
home, backup = sys.argv[1:]
for path, group, values, create in [
    (".claude/settings.json", "env", {"CLAUDE_CODE_RETRY_WATCHDOG": "1", "CLAUDE_CODE_RETRY_WATCHDOG_MAX_WAIT_MS": "600000"}, True),
    (".t3/userdata/settings.json", None, {"autoResumeLimitedThreads": True}, False),
]:
    full = os.path.join(home, path)
    exists = os.path.exists(full)
    if not exists and not create:
        continue
    data = json.load(open(full, encoding="utf-8")) if exists else {}
    target = data.setdefault(group, {}) if group else data
    missing = {key: value for key, value in values.items() if key not in target}
    if not missing:
        continue
    saved = os.path.join(backup, path)
    if exists and not os.path.exists(saved):
        os.makedirs(os.path.dirname(saved), exist_ok=True)
        shutil.copy2(full, saved)
    target.update(missing)
    text = json.dumps(data, indent=2, ensure_ascii=False) + "\n"
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"set {', '.join(missing)} in {full}")
EOF

# Keep at least six months of agent history. Claude Code deletes transcripts after 30 days by default,
# T3 Code drops usage history after 92, and Antigravity keeps 2,000 prompts (-1 keeps all).
# Codex has no such setting: it keeps every session. Longer periods already set here are left alone.
python3 - "$HOME" "$BACKUP" <<'EOF'
import json, os, shutil, sys
home, backup = sys.argv[1:]
DAYS = 200
def at_least(days):
    return lambda v: v == "unlimited" or (isinstance(v, int) and v >= days)
for path, key, value, ok, create in [
    (".claude/settings.json", "cleanupPeriodDays", DAYS, at_least(DAYS), True),
    (".gemini/antigravity-cli/settings.json", "historySize", -1, lambda v: v == -1, True),
    (".t3/userdata/settings.json", "usageHistoryRetentionDays", DAYS, at_least(DAYS), False),
]:
    full = os.path.join(home, path)
    exists = os.path.exists(full)
    if not exists and not create:
        continue
    data = json.load(open(full, encoding="utf-8")) if exists else {}
    if ok(data.get(key)):
        continue
    if exists:
        saved = os.path.join(backup, path)
        os.makedirs(os.path.dirname(saved), exist_ok=True)
        shutil.copy2(full, saved)
    data[key] = value
    text = json.dumps(data, indent=2, ensure_ascii=False) + "\n"
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"set {key} to {value} in {full}")
EOF

# Antigravity CLI (agy): Google's Gemini coding agent. Single binary in ~/.local/bin.
if ! command -v agy >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/agy" ]; then
  curl -fsSL https://antigravity.google/cli/install.sh | bash
fi

# Cua Driver (trycua): computer use on this machine's desktop apps, in the background.
# It serves its own version-matched skill and MCP server; update with `cua-driver update --apply`.
CUA="$HOME/.local/bin/cua-driver"
if [ ! -x "$CUA" ]; then
  # --no-connect: the steps below register it, so every harness is set up the same way.
  /bin/bash -c "$(curl -fsSL https://cua.ai/driver/install.sh)" -- --no-connect --no-test
fi
if [ -x "$CUA" ]; then
  "$CUA" skills install >/dev/null && echo "cua-driver skill linked"
  # Global CLIs here live in nvm or Homebrew, which non-interactive shells may not have on PATH.
  find_cli() {
    command -v "$1" 2>/dev/null && return
    for c in "$HOME"/.nvm/versions/node/*/bin/"$1" /opt/homebrew/bin/"$1" "$HOME/.local/bin/$1"; do
      if [ -x "$c" ]; then echo "$c"; return; fi
    done
  }
  claude_bin="$(find_cli claude)"
  if [ -n "$claude_bin" ] && ! "$claude_bin" mcp get cua-driver >/dev/null 2>&1; then
    "$claude_bin" mcp add-json --scope user cua-driver "{\"command\":\"$CUA\",\"args\":[\"mcp\"]}"
  fi
  codex_bin="$(find_cli codex)"
  if [ -n "$codex_bin" ] && ! "$codex_bin" mcp get cua-driver >/dev/null 2>&1; then
    "$codex_bin" mcp add cua-driver -- "$CUA" mcp
  fi
  agy_bin="$(find_cli agy)"
  if [ -n "$agy_bin" ] && ! "$agy_bin" mcp list 2>/dev/null | grep -q '^cua-driver '; then
    "$agy_bin" mcp add cua-driver "$CUA" mcp
  fi
  # agy -p silently denies MCP tools that aren't allow-listed, so allow Cua Driver's.
  python3 - "$HOME/.gemini/antigravity-cli/settings.json" <<'EOF'
import json, os, sys
path = sys.argv[1]
data = json.load(open(path)) if os.path.exists(path) else {}
allow = data.setdefault("permissions", {}).setdefault("allow", [])
if "mcp(cua-driver/*)" not in allow:
    allow.append("mcp(cua-driver/*)")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    json.dump(data, open(path, "w"), indent=2)
    print("allowed cua-driver tools in agy")
EOF
  if [ "$(uname)" = Darwin ]; then
    echo "If cua-driver can't see the screen, run: $CUA permissions grant"
  fi
fi
