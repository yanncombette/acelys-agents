# Acelys PO — Patterns de référence

Ce document décrit les patterns utilisés par l'agent `acelys-po-ticket`. Il est chargé automatiquement quand la commande `/acelys-agents:po:ticket` s'exécute.

Systèmes supportés : **Azure DevOps** (ID numérique) et **Jira** (format `PROJECT-123`).

---

## Pattern 1 — Fetch Azure DevOps

**Principe :** lecture seule via Azure CLI. Jamais d'écriture dans Azure.

```bash
# Fetch le work item complet avec toutes les relations
az boards work-item show --id {ID} --expand all --output json

# Lister l'organisation configurée
az devops configure --list

# Configurer l'organisation (à faire une seule fois)
az devops configure -d organization=https://dev.azure.com/ORG project=PROJECT
```

**Champs importants :**

| Champ JSON | Valeur |
|-----------|--------|
| `fields['System.Title']` | Titre du ticket |
| `fields['System.Description']` | Description (peut être HTML) |
| `fields['Microsoft.VSTS.Common.AcceptanceCriteria']` | Critères (peut être HTML) |
| `fields['System.WorkItemType']` | User Story / Task / Bug / Feature |
| `fields['System.State']` | New / Active / Resolved / Closed |
| `fields['System.IterationPath']` | Sprint |
| `fields['System.AreaPath']` | Module / domaine |
| `relations` | Sous-tâches (type `Hierarchy-Forward`) |

---

## Pattern 2 — Extraction des sous-tâches

Les sous-tâches sont dans les `relations` du work item parent, avec le type `System.LinkTypes.Hierarchy-Forward`.

```bash
echo "$RESULT" | python3 -c "
import json, sys
data = json.load(sys.stdin)
for r in data.get('relations', []):
    if r.get('rel') == 'System.LinkTypes.Hierarchy-Forward':
        print(r['url'].split('/')[-1])
"
```

---

## Pattern 3 — Strip HTML

Azure stocke les descriptions en HTML. Avant d'écrire en markdown, nettoyer avec python3 :

```bash
python3 -c "
import sys
from html.parser import HTMLParser
class S(HTMLParser):
    def __init__(self): super().__init__(); self.r=[]
    def handle_data(self, d): self.r.append(d)
p=S(); p.feed(sys.stdin.read()); print(' '.join(p.r))
" <<< "$HTML_CONTENT"
```

---

## Pattern 4 — Localisation dynamique de stories/

Ne jamais hardcoder le chemin. Algorithme :

1. Chercher `stories/.gitignore` dans le workspace courant
2. Tester `../stories/`, `../../stories/`
3. `glob **/stories/.gitignore`
4. Créer `stories/` + `.gitignore` contenant `*` si introuvable

---

## Pattern 5 — Slugification du titre

```
"Mon ticket #123 — Ajout d'un champ Date"
→ "mon-ticket-123-ajout-dun-champ-date"   (max 40 chars)
```

Règles : lowercase, espaces → `-`, caractères spéciaux supprimés, max 40 chars.

---

## Pattern 6 — Structure de story

Chaque story = un répertoire avec 5 fichiers minimum :

| Fichier | Rôle | Audience |
|---------|------|---------|
| `README.md` | Vue d'ensemble, contexte, dépendances | Tout le monde |
| `acceptance-criteria.md` | Critères BDD Given/When/Then | PO + QA + Dev |
| `roadmap.md` | Stages avec checklist de progression | Dev + Tech Lead |
| `notes.md` | Questions ouvertes, décisions, risques | PO + Dev |
| `tasks/{ID}-{slug}.md` | Fiche par sous-tâche Azure | Dev |

---

## Pattern 7 — Handoff structuré

Chaque agent termine avec un bloc Handoff (voir `shared/handoff-template.md`).

Ce pattern permet de chaîner des agents : la sortie d'un agent est lisible par le suivant sans contexte supplémentaire.

---

## Pattern 8 — Fetch Jira

**Principe :** lecture seule via l'API REST Jira v3. Uniquement des GET.

**Prérequis (variables d'environnement) :**
```bash
export JIRA_DOMAIN="votre-org.atlassian.net"
export JIRA_EMAIL="votre@email.com"
export JIRA_API_TOKEN="votre-token"
# Créer un token : https://id.atlassian.com/manage-profile/security/api-tokens
```

**Fetch d'une issue :**
```bash
curl -s \
  -u "$JIRA_EMAIL:$JIRA_API_TOKEN" \
  -H "Accept: application/json" \
  "https://$JIRA_DOMAIN/rest/api/3/issue/ACCE-456?expand=renderedFields,names"
```

**Champs importants :**

| Champ JSON | Valeur |
|-----------|--------|
| `fields.summary` | Titre |
| `fields.description` | Description ADF (JSON) |
| `fields.status.name` | Statut |
| `fields.issuetype.name` | Type (Story/Task/Bug) |
| `fields.assignee.displayName` | Assigné |
| `fields.labels` | Tags (array) |
| `fields.components[0].name` | Module/Composant |
| `fields.customfield_10020[0].name` | Sprint |
| `fields.subtasks` | Sous-tâches |

**Détection automatique du système :**

```bash
if [[ "$TICKET_ID" =~ ^[0-9]+$ ]]; then
  TICKET_SYSTEM="azure"
elif [[ "$TICKET_ID" =~ ^[A-Z]+-[0-9]+$ ]]; then
  TICKET_SYSTEM="jira"
fi
```

---

## Pattern 9 — Strip ADF (Jira)

Jira stocke les descriptions en ADF (Atlassian Document Format), un JSON hiérarchique. Parser avec python3 :

```bash
echo "$RESULT" | python3 -c "
import json, sys
def extract(node):
    if not isinstance(node, dict): return ''
    if node.get('type') == 'text': return node.get('text', '')
    parts = [extract(c) for c in node.get('content', [])]
    sep = '\n' if node.get('type') in ('paragraph','heading','listItem') else ' '
    return sep.join(p for p in parts if p)
data = json.load(sys.stdin)
desc = data.get('fields', {}).get('description') or {}
print(extract(desc))
"
```

**Différence Azure vs Jira :**
| | Azure DevOps | Jira |
|--|---|---|
| Format description | HTML | ADF (JSON) |
| Parser | HTMLParser python3 | Récursion JSON |
| Critères d'acceptance | Champ standard | Custom field (`customfield_10XXX`) |
| Sous-tâches | `relations[Hierarchy-Forward]` | `fields.subtasks` |
| Sprint | `fields['System.IterationPath']` | `fields.customfield_10020[0].name` |

---

## Pattern 10 — Protection contre les écritures (hook)

**`hooks/no-board-writes.sh`** — PreToolUse Bash hook.

Ce hook tourne AVANT chaque commande Bash. Si la commande contient un pattern d'écriture vers Azure ou Jira, il retourne exit 1 et bloque l'exécution.

```bash
# Patterns bloqués côté Azure
az boards work-item update
az boards work-item create
az boards work-item delete

# Patterns bloqués côté Jira REST
curl -X POST/PUT/PATCH/DELETE *.atlassian.net

# Patterns bloqués côté Jira CLI
jira issue create / edit / delete
```

C'est une double protection : l'agent a aussi `<guardrails>` qui lui interdit les écritures, mais le hook garantit que même si l'agent ignore la règle, la commande ne s'exécute pas.

---

## Étendre ces patterns

### Ajouter une estimation

Créer `agents/po/acelys-po-estimate.md` avec un tableau de sizing par couche :

| Couche | XS | S | M | L | XL |
|--------|----|---|---|---|-----|
| Backend | <0.5j | ~1j | 2-3j | 4-6j | 7-10j |
| Frontend | <0.5j | ~1j | 2-3j | 4-6j | 7-10j |

### Ajouter une analyse de raffinement

Créer `agents/po/acelys-po-refine.md` pour analyser les gaps du ticket avant la session de raffinement avec le PO.

### Ajouter un architecte

Créer `agents/be/acelys-be-architect.md` et l'activer depuis `acelys-po-ticket` après l'écriture des fichiers story.
