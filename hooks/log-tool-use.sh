#!/bin/bash
# =============================================================================
# log-tool-use.sh — PostToolUse hook
# =============================================================================
#
# RÔLE : Journalise les appels Azure CLI dans hooks/.tool-log
#
# COMMENT ÇA MARCHE :
#   Claude Code appelle ce script APRÈS chaque outil "Bash".
#   Les informations de l'outil (commande + output) sont passées en JSON sur stdin.
#   Ce hook ne bloque jamais — il log et exit 0.
#
# POURQUOI CE PATTERN :
#   Un PostToolUse hook est parfait pour l'observabilité. Vous pouvez voir
#   exactement quelles commandes l'agent a exécutées et dans quel ordre.
#   C'est aussi utile pour auditer ce que l'agent fait avec Azure.
#
# ACTIVATION :
#   Configuré dans .claude/settings.json :
#   {
#     "hooks": {
#       "PostToolUse": [{
#         "matcher": "Bash",
#         "hooks": [{ "type": "command", "command": "bash /chemin/vers/log-tool-use.sh" }]
#       }]
#     }
#   }
#
# POUR CONSULTER LE LOG :
#   cat hooks/.tool-log
#   tail -f hooks/.tool-log    # live
#
# =============================================================================

# Lire le JSON passé par Claude Code sur stdin
INPUT=$(cat)

# Extraire la commande Bash exécutée
COMMAND=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    print(d.get('tool_input', {}).get('command', ''))
except Exception:
    print('')
" 2>/dev/null)

# Fichier de log (dans le répertoire du hook)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$SCRIPT_DIR/.tool-log"

# Logger seulement les appels Azure CLI (pour ne pas spammer le log)
if [[ "$COMMAND" == *"az boards"* ]] || [[ "$COMMAND" == *"az devops"* ]]; then
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] AZURE CLI: $COMMAND" >> "$LOG_FILE"
fi

# Toujours exit 0 — un PostToolUse hook ne doit pas bloquer
exit 0
