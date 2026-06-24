#!/bin/bash
# =============================================================================
# protect-stories.sh — PreToolUse hook
# =============================================================================
#
# RÔLE : Protège les fichiers story marqués "Status: DONE" contre l'écrasement.
#
# COMMENT ÇA MARCHE :
#   Claude Code appelle ce script AVANT chaque outil "Write".
#   Les informations de l'outil sont passées en JSON sur stdin.
#   Si le script exit avec code 1, l'écriture est bloquée.
#   Si le script exit avec code 0, l'écriture est autorisée.
#
# ACTIVATION :
#   Ce hook est configuré dans .claude/settings.json :
#   {
#     "hooks": {
#       "PreToolUse": [{
#         "matcher": "Write",
#         "hooks": [{ "type": "command", "command": "bash /chemin/vers/protect-stories.sh" }]
#       }]
#     }
#   }
#
# POURQUOI CE PATTERN :
#   Les hooks permettent d'ajouter des garde-fous sans modifier l'agent lui-même.
#   L'agent n'a pas besoin de savoir qu'un hook existe — il essaie d'écrire,
#   le hook décide si c'est autorisé.
#
# =============================================================================

# Lire le JSON passé par Claude Code sur stdin
INPUT=$(cat)

# Extraire le chemin du fichier cible depuis le JSON de l'outil
FILE_PATH=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    print(d.get('tool_input', {}).get('file_path', ''))
except Exception:
    print('')
" 2>/dev/null)

# Si pas de chemin, laisser passer (pas un Write sur fichier)
if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# Vérifier si le fichier existe et est marqué DONE
if [ -f "$FILE_PATH" ] && grep -q "Status: DONE" "$FILE_PATH" 2>/dev/null; then
  echo "HOOK PROTECT-STORIES: '$FILE_PATH' est marqué 'Status: DONE' — écriture bloquée." >&2
  echo "Pour forcer la mise à jour, retirez d'abord 'Status: DONE' du fichier." >&2
  exit 1
fi

# Fichier non protégé — autoriser l'écriture
exit 0
