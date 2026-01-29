# Rebase & Squash: /rebase

Squash all unpushed commits into a single commit with an auto-generated message.

## Steps

### 1. Check Unpushed Commits

1. Run `git log origin/$(git branch --show-current)..HEAD --oneline` to list unpushed commits
2. If no unpushed commits exist, notify the user and stop
3. Count the number of unpushed commits for the rebase

### 2. Analyze Changes

1. Run `git diff origin/$(git branch --show-current)..HEAD` to get all changes
2. Identify the nature of changes:
   - New features added
   - Bug fixes
   - Refactoring
   - Documentation updates
   - Test additions/modifications

### 3. Generate Commit Message

**Follow the rules defined in [.cursor/rules/git-commit-rules.mdc](.cursor/rules/git-commit-rules.mdc)**

Format: `<CHANGE-TYPE>: <message>`

- **CHANGE-TYPE**: Required, one of `feat`/`fix`/`refactor`/`styles`/`docs`, default `feat`
- **Length**: Maximum 30 words
- Summarize all squashed commits into one clear message

### 4. Execute Rebase

1. Run interactive rebase to squash commits:

   ```bash
   git rebase -i HEAD~<n>
   ```

   Where `<n>` is the number of unpushed commits

2. In the rebase editor, mark all commits except the first as `squash` (or `s`)

3. Replace all commit messages with the generated single message

4. Alternative approach using soft reset (simpler):
   ```bash
   git reset --soft origin/$(git branch --show-current)
   git commit -m "<generated message>"
   ```

### 5. Show Result

Display the new commit hash and message to confirm success.

## Example

Before:

```
abc1234 feat: add component A
def5678 fix: bug in component A
ghi9012 refactor: cleanup code
```

After:

```
feat: add component A with bug fixes and cleanup
```

## Notes

- This command only affects unpushed commits
- Use with caution - this rewrites git history
- If rebase fails, use `git rebase --abort` to recover
