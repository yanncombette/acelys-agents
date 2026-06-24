#!/bin/bash
# =============================================================================
# no-board-writes.sh — PreToolUse Bash hook
# =============================================================================
#
# RÔLE : Bloque toute tentative d'écriture vers Azure DevOps ou Jira.
#
# POURQUOI CE HOOK ET PAS JUSTE UNE RÈGLE DANS L'AGENT :
#   Une règle dans <guardrails> est une instruction — Claude peut la rater si
#   le prompt est complexe ou si un autre outil l'écrase. Ce hook est un
#   garde-fou au niveau shell : si Claude essaie d'écrire, le script retourne
#   exit 1 et Claude Code bloque la commande AVANT qu'elle s'exécute.
#   C'est une garantie forte, pas une recommandation.
#
# COMMENT ÇA MARCHE :
#   Claude Code passe le JSON de l'outil Bash sur stdin AVANT l'exécution.
#   On extrait la commande et on vérifie si elle contient des patterns d'écriture.
#   exit 1 → commande bloquée + message d'erreur visible dans Claude
#   exit 0 → commande autorisée
#
# ACTIVATION :
#   Configuré dans .claude/settings.json sous PreToolUse avec matcher "Bash".
#
# =============================================================================

# Lire le JSON de l'outil Bash depuis stdin
INPUT=$(cat)

# Extraire la commande
COMMAND=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    print(d.get('tool_input', {}).get('command', ''))
except Exception:
    print('')
" 2>/dev/null)

if [ -z "$COMMAND" ]; then
  exit 0
fi

# ─────────────────────────────────────────────────────────────
# AZURE DEVOPS — patterns d'écriture interdits
# ─────────────────────────────────────────────────────────────
AZURE_WRITE_PATTERNS=(
  "az boards work-item update"
  "az boards work-item create"
  "az boards work-item delete"
  "az boards work-item relation add"
  "az boards work-item relation remove"
  "az devops invoke"
  "az repos pr create"
  "az repos pr update"
)

for pattern in "${AZURE_WRITE_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qi "$pattern"; then
    echo "HOOK NO-BOARD-WRITES: Commande bloquée — écriture Azure DevOps interdite." >&2
    echo "  Commande : $COMMAND" >&2
    echo "  L'agent est en lecture seule. Aucune mutation de work items autorisée." >&2
    exit 1
  fi
done

# ─────────────────────────────────────────────────────────────
# JIRA — patterns d'écriture interdits (API REST via curl)
# ─────────────────────────────────────────────────────────────
# Bloque les appels curl qui écrivent vers Jira (POST/PUT/PATCH/DELETE)
if echo "$COMMAND" | grep -qi "atlassian.net"; then
  if echo "$COMMAND" | grep -qiE '(-X (POST|PUT|PATCH|DELETE)|--request (POST|PUT|PATCH|DELETE))'; then
    echo "HOOK NO-BOARD-WRITES: Commande bloquée — écriture Jira interdite." >&2
    echo "  Commande : $COMMAND" >&2
    echo "  L'agent est en lecture seule. Seuls les GET vers Jira sont autorisés." >&2
    exit 1
  fi
fi

# ─────────────────────────────────────────────────────────────
# JIRA CLI — si le dev utilise atlassian/jira-cli
# ─────────────────────────────────────────────────────────────
JIRA_CLI_WRITE_PATTERNS=(
  "jira issue create"
  "jira issue edit"
  "jira issue delete"
  "jira issue move"
  "jira issue comment add"
  "jira issue link"
  "jira issue assign"
  "jira sprint add"
)

for pattern in "${JIRA_CLI_WRITE_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qi "$pattern"; then
    echo "HOOK NO-BOARD-WRITES: Commande bloquée — écriture Jira CLI interdite." >&2
    echo "  Commande : $COMMAND" >&2
    echo "  L'agent est en lecture seule." >&2
    exit 1
  fi
done

# Tout est OK — autoriser la commande
exit 0
