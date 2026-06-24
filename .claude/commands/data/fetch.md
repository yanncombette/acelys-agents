---
description: "Fetch data from an HTTP URL and save it locally as JSON. Uses haiku (fast, cheap) — no analysis."
argument-hint: "<url> [output-name]"
agent: acelys-data-fetcher
model: haiku
allowed-tools:
  - Bash
  - Read
  - Write
---

<objective>
Fetch data from `$ARGUMENTS` and save it to `data/raw/`.
</objective>

<execution_context>
@../../agents/data/acelys-data-fetcher.md
@../../references/data/acelys-data-patterns.md
</execution_context>

<process>
1. Parse URL and optional name from arguments
2. Validate HTTP response (200 only)
3. Save raw data to data/raw/{YYYY-MM-DD}-{name}.json
4. Print file path and data summary
</process>
