# ai-dev-dotfiles

A collection of common AI configurations for Claude Code and Cursor, including agents, skills, commands, and rules.

## Installation

Install all configurations with one command:

```bash
git clone --depth 1 git@github.com:cyber-echo/ai-dev-dotfiles.git .tmp-ai-dev-dotfiles && \
  .tmp-ai-dev-dotfiles/install.sh --all && \
  rm -rf .tmp-ai-dev-dotfiles
```

Interactively choose configurations to install:

```bash
git clone --depth 1 git@github.com:cyber-echo/ai-dev-dotfiles.git .tmp-ai-dev-dotfiles && \
  .tmp-ai-dev-dotfiles/install.sh && \
  rm -rf .tmp-ai-dev-dotfiles
```

## Features

### Claude Code Configuration

- **Agents** - Custom AI agents
  - `code-auditor` - Code auditing
  - `code-reviewer` - Code review
  - `requirement-clarifier` - Requirement clarification
  - `requirement-reviewer` - Requirement review

- **Skills** - Custom skills

- **Commands** - Custom commands
  - `commit` - Git commit
  - `merge-request` - Merge request
  - `rebase` - Git rebase
  - `openspec/*` - OpenSpec specification related commands

### Cursor Configuration

- **Commands** - Custom commands (mapped to Claude Code commands)
- **Rules** - Custom rules
  - `git-commit-rules.mdc` - Git commit conventions

## Command Line Arguments

```
install.sh [OPTIONS]

Installation Options:
  --all, -a              Install all configurations
  --claude-agents        Install Claude Code agents
  --claude-skills        Install Claude Code skills
  --claude-commands      Install Claude Code commands
  --claude-settings      Install Claude Code settings.json
  --cursor-commands      Install Cursor commands
  --cursor-rules         Install Cursor rules
  --claude               Install all Claude Code configurations
  --cursor               Install all Cursor configurations

Behavioral Options:
  --force, -f            Overwrite existing files
  --dry-run, -n          Dry run mode (preview changes without executing)
  --non-interactive      Non-interactive mode

Path Options:
  --target, -t <dir>     Target directory (default: current directory)
  --source, -s <url>     Custom source repository URL
  --branch, -b <branch>  Specify branch or tag (default: main)

Output Options:
  --quiet, -q            Quiet mode
  --verbose, -v          Verbose mode
  --no-color             Disable color output

Other:
  --help, -h             Display help information
  --version              Display version information
```

## Usage Examples

### Preview Installation (Dry Run)

```bash
./install.sh --all --dry-run
```

### Force Overwrite Existing Files

```bash
./install.sh --all --force
```

### Install to Specified Directory

```bash
./install.sh --claude-agents --cursor-rules --target ~/my-project
```

### Quiet Mode (CI/CD)

```bash
./install.sh --all --non-interactive --quiet
```

## Directory Structure

```
ai-dev-dotfiles/
├── .claude/
│   ├── agents/              # Claude Code agents
│   │   ├── code-auditor.md
│   │   ├── code-reviewer.md
│   │   ├── requirement-clarifier.md
│   │   └── requirement-reviewer.md
│   ├── commands/            # Claude Code commands
│   │   ├── commit.md
│   │   ├── merge-request.md
│   │   ├── rebase.md
│   │   └── openspec/
│   │       ├── apply.md
│   │       ├── approve.md
│   │       ├── archive.md
│   │       ├── draft.md
│   │       └── proposal.md
│   ├── skills/              # Claude Code skills
│   └── settings.json
├── .cursor/
│   ├── commands/            # Cursor commands
│   │   ├── commit.md
│   │   ├── merge-request.md
│   │   ├── rebase.md
│   │   └── openspec-*.md
│   └── rules/               # Cursor rules
│   │   └── git-commit-rules.mdc
├── install.sh               # Installation script
└── README.md
```

## Updating Configuration

Re-run the installation script with the `--force` flag to overwrite existing files:

```bash
git clone --depth 1 git@github.com:cyber-echo/ai-dev-dotfiles.git .tmp-ai-dev-dotfiles && \
  .tmp-ai-dev-dotfiles/install.sh --all --force && \
  rm -rf .tmp-ai-dev-dotfiles
```

## Customization

After installation, you can modify the configuration files according to your project needs:

1. **Modify Rules** - Edit files in `.cursor/rules/*.mdc`
2. **Adjust Settings** - Edit `.claude/settings.json`
3. **Customize Commands** - Modify files in `.claude/commands/` or `.cursor/commands/`

## FAQ

### Q: "Non-interactive terminal" prompt during installation?

When running in CI/CD or scripts, please provide the `--all` or other installation flags, or use `--non-interactive`:

```bash
./install.sh --all --non-interactive
```

### Q: How to update specific configurations only?

Use selective installation flags along with `--force`:

```bash
./install.sh --claude-agents --force
```

## Dependencies

- `bash` (4.0+)
- `git` (Required for remote installation)
- `curl` (Required for Token-based installation)

## License

MIT
