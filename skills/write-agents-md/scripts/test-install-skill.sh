#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
installer="$script_dir/install-skill.sh"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

home_dir="$tmp/home"
project_dir="$tmp/project"
mkdir -p "$home_dir" "$project_dir"

assert_file() {
  if [ ! -f "$1" ]; then
    echo "Expected file missing: $1" >&2
    exit 1
  fi
}

assert_dir() {
  if [ ! -d "$1" ]; then
    echo "Expected directory missing: $1" >&2
    exit 1
  fi
}

HOME="$home_dir" "$installer" install --agent codex --scope user
assert_file "$home_dir/.agents/skills/write-agents-md/SKILL.md"
assert_file "$home_dir/.agents/skills/write-agents-md/references/principles.md"

HOME="$home_dir" "$installer" install --agent claude --scope project "$project_dir"
assert_file "$project_dir/.claude/skills/write-agents-md/SKILL.md"

HOME="$home_dir" "$installer" install --agent gemini --scope project "$project_dir"
assert_file "$project_dir/.gemini/skills/write-agents-md/SKILL.md"

HOME="$home_dir" "$installer" install --agent all --scope project "$project_dir" --force
assert_file "$project_dir/.agents/skills/write-agents-md/SKILL.md"
assert_file "$project_dir/.claude/skills/write-agents-md/SKILL.md"
assert_file "$project_dir/.gemini/skills/write-agents-md/SKILL.md"

HOME="$home_dir" "$installer" install --agent codex --scope user >/tmp/agents-md-skill-existing.out 2>&1 && {
  echo "Expected existing install to fail without --force" >&2
  exit 1
}

grep -q "already exists" /tmp/agents-md-skill-existing.out
rm -f /tmp/agents-md-skill-existing.out

HOME="$home_dir" "$installer" install --agent codex --scope user --force
assert_dir "$home_dir/.agents/skills/write-agents-md/assets"

echo "install-skill tests passed"
