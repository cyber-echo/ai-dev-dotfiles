---
name: OpenSpec: Draft
description: Create a draft document for a new feature.
category: OpenSpec
tags: [openspec, draft]
---

<!-- OPENSPEC:START -->

**Guardrails**

- Favor straightforward, minimal implementations first and add complexity only when it is requested or clearly required.
- Keep changes tightly scoped to the requested outcome.
- Refer to `openspec/AGENTS.md` (located inside the `openspec/` directory—run `ls openspec` or `openspec update` if you don't see it) if you need additional OpenSpec conventions or clarifications.

**Language**

Responses should be in Chinese whenever possible, except for technical terms or Markdown headings in spec.md (e.g., `#`, `##`), which must be in English.

**Steps**

1. Parse the input argument to determine the draft identifier (priority order):
   1. **User-provided identifier** (highest priority):
      - If the argument is provided, treat it as a `<FEATURE-NAME>` and use it as the draft ID.
   2. **Auto-generate** (fallback):
      - If no argument in branch name, auto-generate using pattern `draft-<N>` where `<N>` is the next available number (e.g., `draft-1`, `draft-2`).
      - Check existing files in `openspec/drafts/` to determine the next number.

2. Ensure the `openspec/drafts/` directory exists:
   - Create the directory if it does not exist.

3. Create the draft file at `openspec/drafts/<draft-id>.md` with the following template:

```markdown
# Background

# Why

# What Changes

# Goals

# Non-Goals

# Related Resources
```

4. Confirm the draft file creation to the user and provide the file path.

**Reference**

- Draft files are stored in `openspec/drafts/` directory
- Use `ls openspec/drafts` to list existing drafts
<!-- OPENSPEC:END -->
