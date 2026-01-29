# ai-dev-dotfiles

Claude Code 和 Cursor 的通用 AI 配置集合，包括 agents、skills、commands 和 rules。

[English Document](/README.en-US.md)

## 安装

一键安装所有配置

```bash
git clone --depth 1 git@github.com:cyber-echo/ai-dev-dotfiles.git .tmp-ai-dev-dotfiles && \
  .tmp-ai-dev-dotfiles/install.sh --all && \
  rm -rf .tmp-ai-dev-dotfiles
```

自主选择需要安装配置

```bash
git clone --depth 1 git@github.com:cyber-echo/ai-dev-dotfiles.git .tmp-ai-dev-dotfiles && \
  .tmp-ai-dev-dotfiles/install.sh && \
  rm -rf .tmp-ai-dev-dotfiles
```

## 功能特性

### Claude Code 配置

- **Agents** - 自定义 AI 代理
  - `code-auditor` - 代码审计
  - `code-reviewer` - 代码评审
  - `requirement-clarifier` - 需求澄清
  - `requirement-reviewer` - 需求评审

- **Skills** - 自定义技能

- **Commands** - 自定义命令
  - `commit` - Git 提交
  - `merge-request` - 合并请求
  - `rebase` - Git rebase
  - `openspec/*` - OpenSpec 规范相关命令

### Cursor 配置

- **Commands** - 自定义命令（与 Claude Code 命令对应）
- **Rules** - 自定义规则
  - `git-commit-rules.mdc` - Git 提交规范

## 命令行参数

```
install.sh [OPTIONS]

安装选项:
  --all, -a              安装所有配置
  --claude-agents        安装 Claude Code agents
  --claude-skills        安装 Claude Code skills
  --claude-commands      安装 Claude Code commands
  --claude-settings      安装 Claude Code settings.json
  --cursor-commands      安装 Cursor commands
  --cursor-rules         安装 Cursor rules
  --claude               安装所有 Claude Code 配置
  --cursor               安装所有 Cursor 配置

行为选项:
  --force, -f            覆盖已存在的文件
  --dry-run, -n          预览模式（不实际执行）
  --non-interactive      非交互模式

路径选项:
  --target, -t <dir>     目标目录（默认: 当前目录）
  --source, -s <url>     自定义源仓库 URL
  --branch, -b <branch>  指定分支或标签（默认: main）

输出选项:
  --quiet, -q            静默模式
  --verbose, -v          详细模式
  --no-color             禁用彩色输出

其他:
  --help, -h             显示帮助信息
  --version              显示版本信息
```

## 使用示例

### 预览安装（不实际执行）

```bash
./install.sh --all --dry-run
```

### 强制覆盖已存在的文件

```bash
./install.sh --all --force
```

### 安装到指定目录

```bash
./install.sh --claude-agents --cursor-rules --target ~/my-project
```

### 静默模式（CI/CD）

```bash
./install.sh --all --non-interactive --quiet
```

## 目录结构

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
│       └── git-commit-rules.mdc
├── install.sh               # 安装脚本
└── README.md
```

## 更新配置

重新运行安装脚本并使用 `--force` 参数覆盖现有文件：

```bash
git clone --depth 1 git@github.com:cyber-echo/ai-dev-dotfiles.git .tmp-ai-dev-dotfiles && \
  .tmp-ai-dev-dotfiles/install.sh --all --force && \
  rm -rf .tmp-ai-dev-dotfiles
```

## 自定义

安装后，你可以根据项目需求修改配置文件：

1. **修改 rules** - 编辑 `.cursor/rules/*.mdc` 文件
2. **调整 settings** - 编辑 `.claude/settings.json`
3. **自定义 commands** - 修改 `.claude/commands/` 或 `.cursor/commands/` 中的文件

## 常见问题

### Q: 安装时提示"非交互式终端"？

在 CI/CD 或脚本中运行时，请使用 `--all` 或其他安装参数，或使用 `--non-interactive`：

```bash
./install.sh --all --non-interactive
```

### Q: 如何只更新特定配置？

使用选择性安装参数配合 `--force`：

```bash
./install.sh --claude-agents --force
```

## 依赖

- `bash` (4.0+)
- `git` (远程安装时需要)
- `curl` (使用 Token 安装时需要)

## License

MIT
