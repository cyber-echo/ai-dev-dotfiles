---
name: OpenSpec: Proposal
description: Scaffold a new OpenSpec change and validate strictly.
category: OpenSpec
tags: [openspec, change]
---

<!-- OPENSPEC:START -->

**Guardrails**

- Favor straightforward, minimal implementations first and add complexity only when it is requested or clearly required.
- Keep changes tightly scoped to the requested outcome.
- Refer to `openspec/AGENTS.md` (located inside the `openspec/` directory—run `ls openspec` or `openspec update` if you don't see it) if you need additional OpenSpec conventions or clarifications.
- Identify any vague or ambiguous details and ask the necessary follow-up questions before editing files.
- Do not write any code during the proposal stage. Only create design documents (proposal.md, tasks.md, design.md, and spec deltas). Implementation happens in the apply stage after approval.
- If there are any points regarding the requirements that are unclear, please list them as well.

**Language**

Responses should be in Chinese whenever possible, except for technical terms or Markdown headings in spec.md (e.g., `#`, `##`), which must be in English.

**Steps**

1. **Clarify Requirements** (invoke `requirement-clarifier` subagent)
   - Use the Task tool to launch the `requirement-clarifier` agent with `subagent_type="requirement-clarifier"`
   - The agent will analyze the user's request and enumerate all unclear points
   - **Create clarification document**: Save all clarification questions to `openspec/drafts/clarification-<change-id>.md`
     - Use the template at `openspec/drafts/clarification-questions-template.md`
     - **Delete input draft**: If the proposal was started from a draft file (e.g., `@openspec/drafts/<draft-id>.md`), automatically delete that draft file after the clarification document is successfully created.
     - **Multiple Choice Questions**: For questions with clear, enumerable solutions (e.g., architecture patterns, API designs, directory structures), provide 2-3 options with pros/cons analysis and a recommended option
     - **Open-Ended Questions**: For complex questions or those requiring user-specific input (e.g., business logic, edge cases, preferences), let the user answer directly without predefined options
   - Wait for user to answer clarification questions before proceeding
   - **Default to Recommended**: If the user does not explicitly choose a solution for multiple choice questions, use the recommended option by default and proceed with the proposal
   - This step ensures requirements are fully understood before creating proposal documents

2. **Review Clarified Requirements** (invoke `requirement-reviewer` subagent)
   - After user answers all clarification questions, use the Task tool to launch the `requirement-reviewer` agent with `subagent_type="requirement-reviewer"`
   - The agent will review the clarified requirements for completeness, clarity, and feasibility
   - Address any critical or major issues identified before proceeding
   - **Delete clarification document**: If the proposal was started from a clarification file (e.g., `@openspec/drafts/clarification-<change-id>.md`) and all requirements are now clear and incorporated into `openspec/changes/<change-id>/`, automatically delete the clarification file after successful review.
   - This step ensures requirements meet quality standards before drafting the proposal

3. Review `openspec/project.md`, run `openspec list` and `openspec list --specs`, and inspect related code or docs (e.g., via `rg`/`ls`) to ground the proposal in current behaviour; note any gaps that require clarification.

4. Choose a unique verb-led `change-id` and scaffold `proposal.md`, `tasks.md`, and `design.md` (when needed) under `openspec/changes/<id>/`.

5. Map the change into concrete capabilities or requirements, breaking multi-scope efforts into distinct spec deltas with clear relationships and sequencing.

6. Capture architectural reasoning in `design.md` when the solution spans multiple systems, introduces new patterns, or demands trade-off discussion before committing to specs.

7. Draft spec deltas in `changes/<id>/specs/<capability>/spec.md` (one folder per capability) using `## ADDED|MODIFIED|REMOVED Requirements` with at least one `#### Scenario:` per requirement and cross-reference related capabilities when relevant.

8. Draft `tasks.md` as an ordered list of small, verifiable work items that deliver user-visible progress, include validation (tests, tooling), and highlight dependencies or parallelizable work.

9. Validate with `openspec validate <id> --strict` and resolve every issue before sharing the proposal.

**Reference**

- Use `openspec show <id> --json --deltas-only` or `openspec show <spec> --type spec` to inspect details when validation fails.
- Search existing requirements with `rg -n "Requirement:|Scenario:" openspec/specs` before writing new ones.
- Explore the codebase with `rg <keyword>`, `ls`, or direct file reads so proposals align with current implementation realities.
<!-- OPENSPEC:END -->
