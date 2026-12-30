#!/usr/bin/env bash
# Re-copy every upstream skill and agent listed in sources.tsv, with its license.
# Records the upstream commit for each repo in sources.lock. Review the diff before committing.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fetch() {
  local repo="$1" ref="${2:-HEAD}" sha
  local dir="$TMP/${1//\//_}-$ref"
  if [ ! -d "$dir" ]; then
    mkdir -p "$dir"
    sha="$ref"
    if [ "$ref" = HEAD ]; then
      sha="$(gh api "repos/$repo/commits/HEAD" -q .sha)" || return 1
      printf '%s\t%s\n' "$repo" "$sha" >> "$TMP/lock"
    fi
    gh api "repos/$repo/tarball/$sha" | tar xz -C "$dir" --strip-components=1 || return 1
  fi
  echo "$dir"
}

# Nearest LICENSE at or above the upstream path, so monorepo subfolders keep theirs.
license_for() {
  local root="$1" dir="$1/$2"
  [ -d "$dir" ] || dir="$(dirname "$dir")"
  while :; do
    for f in LICENSE LICENSE.md LICENSE.txt; do
      [ -f "$dir/$f" ] && { echo "$dir/$f"; return; }
    done
    [ "$dir" = "$root" ] && return 1
    dir="$(dirname "$dir")"
  done
}

while IFS=$'\t' read -r kind name repo path ref; do
  case "$kind" in ''|\#*) continue ;; esac
  src="$(fetch "$repo" "$ref")"
  # Some skills declare their license only in SKILL.md frontmatter; keep that declaration instead of a file.
  lic="$(license_for "$src" "$path")" || grep -qm1 '^license:' "$src/$path/SKILL.md" 2>/dev/null || { echo "no license found for $repo/$path" >&2; exit 1; }
  case "$kind" in
    skill)
      rm -rf "$REPO/skills/$name"
      cp -R "$src/$path" "$REPO/skills/$name"
      [ -e "$REPO/skills/$name/LICENSE" ] || [ -z "$lic" ] || cp "$lic" "$REPO/skills/$name/LICENSE"
      [ -f "$src/NOTICE.md" ] && cp "$src/NOTICE.md" "$REPO/skills/$name/NOTICE.md"
      ;;
    agent)
      mkdir -p "$REPO/agents"
      cp "$src/$path" "$REPO/agents/$name.md"
      cp "$lic" "$REPO/agents/LICENSE.${repo//\//_}"
      ;;
  esac
  echo "synced $kind $name from $repo"
done < "$REPO/sources.tsv"

sort -u "$TMP/lock" > "$REPO/sources.lock"

# Upstream points these at mattpocock's code-review, which isn't installed here.
for name in implement tdd; do
  file="$REPO/skills/$name/SKILL.md"
  sed 's/code-review/ponytail-review/g' "$file" > "$TMP/skill" && cat "$TMP/skill" > "$file"
done

# Upstream sends agents to pick-ui-library, which isn't installed here.
file="$REPO/skills/animate/SKILL.md"
sed 's#stop and read `../pick-ui-library/SKILL.md` to pick one#stop and pick an established library that fits the project#' "$file" > "$TMP/skill" && cat "$TMP/skill" > "$file"
