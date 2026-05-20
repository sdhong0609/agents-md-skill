#!/usr/bin/env bash
set -euo pipefail

skill_name="write-agents-md"

usage() {
  cat <<'USAGE'
Usage:
  agents-md-skill install [project-dir] [options]

Install the write-agents-md skill globally or into a project.

Options:
  --scope user|project        Install globally or into a project (default: user)
  --agent codex|claude|gemini|all
                              Target agent skill directory (default: codex)
  --force                     Overwrite an existing installed skill
  -h, --help                  Show help

Examples:
  agents-md-skill install
  agents-md-skill install --scope project
  agents-md-skill install --agent all --scope user
  agents-md-skill install /path/to/project --agent claude --scope project
USAGE
}

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source_dir="$(cd "$script_dir/.." && pwd)"

command="${1:-}"
if [ -z "$command" ] || [ "$command" = "-h" ] || [ "$command" = "--help" ]; then
  usage
  exit 0
fi

if [ "$command" != "install" ]; then
  echo "Unknown command: $command" >&2
  usage >&2
  exit 2
fi
shift

scope="user"
agent="codex"
force=0
project_dir="$PWD"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --scope)
      scope="${2:-}"
      shift 2
      ;;
    --agent)
      agent="${2:-}"
      shift 2
      ;;
    --force)
      force=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
    *)
      project_dir="$1"
      shift
      ;;
  esac
done

case "$scope" in
  user|project) ;;
  *)
    echo "Invalid --scope: $scope" >&2
    echo "Use: user or project" >&2
    exit 2
    ;;
esac

case "$agent" in
  codex|claude|gemini|all) ;;
  *)
    echo "Invalid --agent: $agent" >&2
    echo "Use: codex, claude, gemini, or all" >&2
    exit 2
    ;;
esac

if [ "$scope" = "project" ] && [ ! -d "$project_dir" ]; then
  echo "Project directory not found: $project_dir" >&2
  exit 1
fi

target_base() {
  local target_agent="$1"

  if [ "$scope" = "user" ]; then
    case "$target_agent" in
      codex) printf '%s\n' "$HOME/.agents/skills" ;;
      claude) printf '%s\n' "$HOME/.claude/skills" ;;
      gemini) printf '%s\n' "$HOME/.gemini/skills" ;;
    esac
    return
  fi

  case "$target_agent" in
    codex) printf '%s\n' "$project_dir/.agents/skills" ;;
    claude) printf '%s\n' "$project_dir/.claude/skills" ;;
    gemini) printf '%s\n' "$project_dir/.gemini/skills" ;;
  esac
}

install_for_agent() {
  local target_agent="$1"
  local base
  local dest

  base="$(target_base "$target_agent")"
  dest="$base/$skill_name"

  if [ -e "$dest" ]; then
    if [ "$force" -ne 1 ]; then
      echo "Skill already exists for $target_agent: $dest" >&2
      echo "Use --force to overwrite." >&2
      exit 1
    fi
    rm -rf "$dest"
  fi

  mkdir -p "$dest"
  cp -R "$source_dir/." "$dest/"
  echo "Installed for $target_agent ($scope): $dest"
}

if [ "$agent" = "all" ]; then
  install_for_agent codex
  install_for_agent claude
  install_for_agent gemini
else
  install_for_agent "$agent"
fi
