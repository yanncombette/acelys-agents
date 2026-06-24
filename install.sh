#!/bin/bash
# =============================================================================
# install.sh — Acelys Agents installer
# =============================================================================
#
# Ce script :
#   1. Détecte le chemin absolu d'installation du plugin
#   2. Met à jour .claude/settings.json avec les bons chemins de hooks
#   3. Enregistre le plugin dans Claude Code
#
# Utilisation :
#   cd /chemin/vers/acelys-agents
#   bash install.sh
#
# =============================================================================

set -e

PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SETTINGS="$PLUGIN_DIR/.claude/settings.json"

echo "📦 Installation de acelys-agents depuis : $PLUGIN_DIR"
echo ""

# ─── Étape 1 : Mettre à jour les chemins de hooks dans settings.json ─────────
echo "🔧 Mise à jour des chemins de hooks..."

python3 -c "
import json, sys

settings_path = '$SETTINGS'
plugin_dir = '$PLUGIN_DIR'

with open(settings_path) as f:
    settings = json.load(f)

# Mettre à jour tous les chemins de hooks
hooks = settings.get('hooks', {})
for event in hooks:
    for rule in hooks[event]:
        for hook in rule.get('hooks', []):
            if hook.get('type') == 'command' and 'hooks/' in hook.get('command', ''):
                # Extraire le nom du script
                cmd = hook['command']
                script_name = cmd.split('hooks/')[-1]
                # Reconstruire avec le bon chemin
                hook['command'] = f'bash {plugin_dir}/hooks/{script_name}'

with open(settings_path, 'w') as f:
    json.dump(settings, f, indent=2)
    f.write('\n')

print('  ✅ settings.json mis à jour')
"

# ─── Étape 2 : Enregistrer le plugin dans Claude Code ────────────────────────
echo "🔌 Enregistrement du plugin..."

if command -v claude &> /dev/null; then
    claude plugins add "$PLUGIN_DIR"
    echo "  ✅ Plugin enregistré"
else
    echo "  ⚠️  Claude CLI non trouvé dans PATH."
    echo "     Lancer manuellement : claude plugins add $PLUGIN_DIR"
fi

# ─── Récap ───────────────────────────────────────────────────────────────────
echo ""
echo "✅ Installation terminée !"
echo ""
echo "Commandes disponibles :"
echo "  /acelys-agents:po:ticket <ID>            — Azure DevOps ou Jira"
echo "  /acelys-agents:data:fetch <url>          — Fetch données HTTP"
echo "  /acelys-agents:data:analyze <fichier>    — Analyser un fichier"
echo "  /acelys-agents:data:pipeline <url>       — Pipeline complet"
echo ""
echo "Prérequis selon votre usage :"
echo "  Azure DevOps : az cli + az extension add --name azure-devops"
echo "  Jira         : export JIRA_DOMAIN, JIRA_EMAIL, JIRA_API_TOKEN"
echo "  Data         : curl + python3 (pandas optionnel)"
