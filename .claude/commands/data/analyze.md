---
description: "Analyze a local data file with Python and produce a structured markdown report. Uses sonnet."
argument-hint: "<file-path> [question]"
agent: acelys-data-analyst
model: sonnet
allowed-tools:
  - Bash
  - Read
  - Write
  - Glob
  - Grep
---

<objective>
Analyze the data file at `$ARGUMENTS` and write a report to `data/reports/`.
</objective>

<execution_context>
@../../agents/data/acelys-data-analyst.md
@../../references/data/acelys-data-patterns.md
</execution_context>

<process>
1. Parse file path and optional question from arguments
2. Load and inspect data structure
3. Run quality check, statistics, grouping analysis
4. Answer specific question if provided
5. Write markdown report
6. Print report path and key insight
</process>
