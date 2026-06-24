---
description: "Full data pipeline: fetch from URL then analyze — two chained subagents (haiku fetch → sonnet analysis). Pass a URL and optional analysis question."
argument-hint: "<url> [question]"
model: sonnet
allowed-tools:
  - Bash
  - Read
  - Write
  - Glob
  - Grep
  - Agent
---

<objective>
Run the complete data pipeline for `$ARGUMENTS`:
1. Spawn `acelys-data-fetcher` (haiku) to fetch the data
2. Pass the output file to `acelys-data-analyst` (sonnet) for analysis
3. Return both the raw file path and the report path
</objective>

<execution_context>
@../../agents/data/acelys-data-fetcher.md
@../../agents/data/acelys-data-analyst.md
@../../references/data/acelys-data-patterns.md
@../../shared/operating-model.md
</execution_context>

<subagent_chain>
This command demonstrates synchronous subagent chaining — one agent's output becomes the next agent's input.

Step 1 — Parse arguments:
- Extract URL (required) from $ARGUMENTS
- Extract optional question (everything after the URL)

Step 2 — Spawn the fetcher subagent:
Use the Agent tool with subagent_type "acelys-data-fetcher":
- Prompt: "Fetch data from {URL} and save locally"
- This runs with haiku model (as defined in the agent frontmatter)
- Parse the output to extract the FICHIER path

Step 3 — Spawn the analyst subagent:
Use the Agent tool with subagent_type "acelys-data-analyst":
- Prompt: "Analyze {FILE_PATH}{optional: and answer: QUESTION}"
- This runs with sonnet model (as defined in the agent frontmatter)
- Parse the output to extract the RAPPORT path

Step 4 — Print final summary (see output_contract below)
</subagent_chain>

<output_contract>
Print on completion:

**PIPELINE TERMINÉ**
**Données brutes :** {data/raw/... path}
**Rapport :** {data/reports/... path}
**Insights clés :** {1-line summary from analyst output}
**Modèles utilisés :** haiku (fetch) → sonnet (analyse)
**Coût optimisé :** tâche mécanique = haiku, raisonnement = sonnet
</output_contract>

<why_this_pattern>
This pipeline demonstrates three key architectural decisions:

1. MODEL SELECTION BY TASK COMPLEXITY
   - Fetch = mechanical + repeatable → haiku (fast, cheap)
   - Analysis = requires reasoning → sonnet (balanced)
   - Architecture decisions = use opus (not needed here)

2. SYNCHRONOUS SUBAGENT CHAINING
   - Agent A runs completely, produces an artifact (file)
   - Agent B receives that artifact as input
   - No parallel execution — strict dependency chain

3. SEPARATION OF CONCERNS
   - Fetcher has no knowledge of analysis
   - Analyst has no knowledge of data sources
   - Each agent can be used independently or in the pipeline
</why_this_pattern>
