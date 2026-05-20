# write-agents-md

`AGENTS.md`를 README처럼 길게 쓰지 않고, AI 코딩 에이전트가 실제로 놓치기 쉬운 지점만 담도록 돕는 Agent Skill입니다.

핵심 원칙:

- 코드에서 바로 알 수 있는 폴더 구조, 기술 스택, README 중복 설명은 빼기
- 필수 명령, 대체 금지 규칙, 반복 실수, 레거시/운영 지뢰, 검증 기준은 남기기
- 큰 repo에서는 root 하나에 다 넣지 말고 nested `AGENTS.md`로 나누기
- `AGENTS.md`를 영구 설정이 아니라 아직 코드/스크립트로 흡수하지 못한 지뢰 목록으로 다루기

## Install with GitHub CLI

GitHub CLI의 `gh skill install`은 Claude Code, Codex, Gemini CLI 등 여러 agent를 지원합니다.

```bash
# Codex user scope
gh skill install sdhong0609/agents-md-skill write-agents-md --agent codex --scope user

# Claude Code user scope
gh skill install sdhong0609/agents-md-skill write-agents-md --agent claude-code --scope user

# Gemini CLI user scope
gh skill install sdhong0609/agents-md-skill write-agents-md --agent gemini-cli --scope user

# Project scope, cross-agent standard path
gh skill install sdhong0609/agents-md-skill write-agents-md --agent codex --scope project
```

Preview before installing:

```bash
gh skill preview sdhong0609/agents-md-skill write-agents-md
```

## Install from Shell

Helper command까지 같이 쓰고 싶다면 repo를 받아서 `install.sh`를 실행하세요.

```bash
git clone https://github.com/sdhong0609/agents-md-skill
cd agents-md-skill

# Install for Codex globally and add helper commands to ~/.local/bin
./install.sh --agent codex --scope user --with-bin

# Install for Codex, Claude Code, and Gemini CLI globally
./install.sh --agent all --scope user --with-bin

# Install into a specific project
./install.sh --agent all --scope project --project-dir /path/to/project
```

## Install with Codex Plugin Marketplace

Codex can install this as a plugin marketplace source:

```bash
codex plugin marketplace add sdhong0609/agents-md-skill
```

Then open the Codex plugin directory and install **Write AGENTS.md**.

## Install with Gemini CLI

Gemini CLI can install a skill directly from a Git source:

```bash
gemini skills install https://github.com/sdhong0609/agents-md-skill
gemini skills list
```

## Manual Install

For Claude Code:

```bash
git clone https://github.com/sdhong0609/agents-md-skill /tmp/agents-md-skill
mkdir -p ~/.claude/skills/write-agents-md
cp -R /tmp/agents-md-skill/skills/write-agents-md/. ~/.claude/skills/write-agents-md/
```

For Codex:

```bash
git clone https://github.com/sdhong0609/agents-md-skill /tmp/agents-md-skill
mkdir -p ~/.agents/skills/write-agents-md
cp -R /tmp/agents-md-skill/skills/write-agents-md/. ~/.agents/skills/write-agents-md/
```

For Gemini CLI:

```bash
git clone https://github.com/sdhong0609/agents-md-skill /tmp/agents-md-skill
mkdir -p ~/.gemini/skills/write-agents-md
cp -R /tmp/agents-md-skill/skills/write-agents-md/. ~/.gemini/skills/write-agents-md/
```

## Usage

Ask your coding agent:

```text
Use write-agents-md to create a lean AGENTS.md for this repo.
```

Or:

```text
Use write-agents-md to audit this AGENTS.md and remove redundant context.
```

The skill also includes local helper commands:

```bash
# Create a starter AGENTS.md in the current project
agents-md-init

# Install this skill globally or into a project for Codex/Claude/Gemini
agents-md-skill install --agent all --scope user
agents-md-skill install --agent all --scope project
```

## Repository Layout

```text
skills/write-agents-md/
  SKILL.md
  references/principles.md
  assets/AGENTS.md.template
  scripts/

plugins/write-agents-md/
  .codex-plugin/plugin.json
  skills/write-agents-md/

.agents/plugins/marketplace.json
```

## License

MIT
