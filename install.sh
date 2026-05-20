#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
skill_dir="$repo_root/skills/write-agents-md"
bin_dir="${AGENTS_MD_BIN_DIR:-$HOME/.local/bin}"
helper_dir="${AGENTS_MD_HELPER_DIR:-$HOME/.local/share/agents-md-skill/write-agents-md}"

usage() {
  cat <<'USAGE'
Usage:
  ./install.sh [options]

Install write-agents-md and optional helper commands.

Options:
  --scope user|project        Skill install scope (default: user)
  --agent codex|claude|gemini|all
                              Target agent skill directory (default: codex)
  --project-dir <path>        Project directory for --scope project (default: cwd)
  --with-bin                  Install agents-md-init and agents-md-skill into ~/.local/bin
  --bin-dir <path>            Install helper commands into a custom directory
  --helper-dir <path>         Store helper command backing files in a custom directory
  --force                     Overwrite existing skill/helper commands
  -h, --help                  Show help

Examples:
  ./install.sh --agent all --scope user --with-bin
  ./install.sh --agent codex --scope project --project-dir /path/to/repo
USAGE
}

scope="user"
agent="codex"
project_dir="$PWD"
with_bin=0
force=0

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
    --project-dir)
      project_dir="${2:-}"
      shift 2
      ;;
    --with-bin)
      with_bin=1
      shift
      ;;
    --bin-dir)
      bin_dir="${2:-}"
      shift 2
      ;;
    --helper-dir)
      helper_dir="${2:-}"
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
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

args=(install --scope "$scope" --agent "$agent")
if [ "$force" -eq 1 ]; then
  args+=(--force)
fi
if [ "$scope" = "project" ]; then
  args+=("$project_dir")
fi

"$skill_dir/scripts/install-skill.sh" "${args[@]}"

if [ "$with_bin" -eq 1 ]; then
  mkdir -p "$bin_dir"

  for command_name in agents-md-init agents-md-skill; do
    output="$bin_dir/$command_name"
    if [ -e "$output" ] && [ "$force" -ne 1 ]; then
      echo "Command already exists: $output" >&2
      echo "Use --force to overwrite." >&2
      exit 1
    fi
  done

  if [ -e "$helper_dir" ]; then
    if [ "$force" -ne 1 ]; then
      echo "Helper backing directory already exists: $helper_dir" >&2
      echo "Use --force to overwrite." >&2
      exit 1
    fi
    rm -rf "$helper_dir"
  fi

  mkdir -p "$helper_dir"
  cp -R "$skill_dir/." "$helper_dir/"

  cat > "$bin_dir/agents-md-init" <<EOF
#!/usr/bin/env bash
exec "$helper_dir/scripts/install-agents-md.sh" "\$@"
EOF
  cat > "$bin_dir/agents-md-skill" <<EOF
#!/usr/bin/env bash
exec "$helper_dir/scripts/install-skill.sh" "\$@"
EOF
  chmod +x "$bin_dir/agents-md-init" "$bin_dir/agents-md-skill"
  echo "Installed helper commands into: $bin_dir"
  echo "Installed helper backing files into: $helper_dir"
fi
