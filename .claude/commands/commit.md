# Smart Commit: /commit

Generate intelligent git commit messages by analyzing code changes and OpenSpec documentation.

## Overview

This command automatically generates meaningful commit messages by combining:

- Git diff analysis of staged/unstaged changes
- OpenSpec change documentation (proposal, tasks, design)

## Steps

### 1. Analyze Git Changes

1. Run `git status` to check the current state of the repository
2. Run `git diff --staged` to get staged changes (or `git diff` for unstaged changes)
3. Identify the files modified and the nature of changes:
   - New features added
   - Bug fixes
   - Refactoring
   - Documentation updates
   - Test additions/modifications

### 2. Scan OpenSpec Documentation

Search for related documentation in `openspec/changes/`:

1. Run `ls openspec/changes/` to list active changes
2. For each change directory, check if it relates to the current work by:
   - Matching references in `proposal.md`
   - Comparing file paths in `tasks.md` with modified files
3. If a related change is found, read:
   - `proposal.md` - Understanding the change scope
   - `tasks.md` - Current task status
   - `design.md` (if exists) - Technical approach

### 3. Generate Commit Message

**Follow the rules defined in [.cursor/rules/git-commit-rules.mdc](.cursor/rules/git-commit-rules.mdc)**

Format: ` <CHANGE-TYPE>: <message>`

- **CHANGE-TYPE**: Required, one of `feat`/`fix`/`refactor`/`styles`/`docs`, default `feat`
- **Length**: Maximum 30 words

### 4. Execute Git Commit

1. If there are unstaged changes, automatically stage all changes (`git add -A`)
2. Execute the commit directly without asking for confirmation:
   ```bash
   git commit -m "<generated message>"
   ```
3. Show the commit result to the user

## Example Output

```
feat: Make a maximum height for the CBS_SDK renderer
```

```
fix: resolve incoming call notification issue
```

```
refactor: extract common hooks to shared package
```

```
docs: add /commit and /openspec:draft commands
```

## Notes

- Always show `git status` before committing
- If no changes are staged, prompt user to stage changes first
- **Keep messages concise** - avoid verbose descriptions
- For multi-file changes, summarize with a single clear phrase
- **NEVER add Claude Code signature** - Do NOT include any of the following in commit messages:
  - `🤖 Generated with [Claude Code]`
  - `Co-Authored-By: Claude`
  - Any AI attribution or signature
  - Keep commit messages clean and professional
