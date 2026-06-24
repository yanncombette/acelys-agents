---
description: "Fetch an Azure DevOps ticket and produce structured developer-ready story files (README, acceptance criteria, roadmap, notes, tasks)."
argument-hint: "<ticket-id>"
agent: acelys-po-ticket
model: opus
allowed-tools:
  - Bash
  - Read
  - Write
  - Glob
  - Grep
---

<objective>
Transform Azure DevOps ticket `$ARGUMENTS` into a complete story package ready for the development team.
</objective>

<execution_context>
@../../agents/po/acelys-po-ticket.md
@../../references/po/acelys-po-patterns.md
@../../shared/operating-model.md
</execution_context>

<process>
1. Fetch ticket and child items from Azure DevOps (read-only)
2. Strip HTML from description and acceptance criteria fields
3. Write story files to stories/{ID}-{slug}/
4. Print summary with open questions and next steps
5. End with structured handoff block
</process>
