#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage:
  agents-md-init [project-dir]
  agents-md-init --print
  agents-md-init --force [project-dir]

Creates a lean Korean AGENTS.md starter template.

Options:
  --force   Overwrite an existing AGENTS.md
  --print   Print the template to stdout instead of writing a file
  -h, --help
USAGE
}

force=0
print_only=0
target_dir="$PWD"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --force)
      force=1
      shift
      ;;
    --print)
      print_only=1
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
      target_dir="$1"
      shift
      ;;
  esac
done

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
template="$script_dir/../assets/AGENTS.md.template"

if [ ! -f "$template" ]; then
  echo "Template not found: $template" >&2
  exit 1
fi

if [ "$print_only" -eq 1 ]; then
  cat "$template"
  exit 0
fi

if [ ! -d "$target_dir" ]; then
  echo "Project directory not found: $target_dir" >&2
  exit 1
fi

output="$target_dir/AGENTS.md"

if [ -e "$output" ] && [ "$force" -ne 1 ]; then
  echo "AGENTS.md already exists: $output" >&2
  echo "Use --force to overwrite, or --print to review the template." >&2
  exit 1
fi

cp "$template" "$output"
echo "Created: $output"
