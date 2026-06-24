# Agents — Acelys Agents

## PO (Product Owner)

| Agent | Commande | Modèle | Rôle |
|-------|---------|--------|------|
| `acelys-po-ticket` | `/acelys-agents:po:ticket <ID>` | opus | Fetch ticket Azure/Jira → story files structurés |

## Data (Science des données)

| Agent | Commande | Modèle | Rôle |
|-------|---------|--------|------|
| `acelys-data-fetcher` | `/acelys-agents:data:fetch <url>` | **haiku** | Fetch HTTP → sauvegarde locale. Tâche mécanique = modèle économique. |
| `acelys-data-analyst` | `/acelys-agents:data:analyze <file>` | **sonnet** | Analyse Python + rapport markdown. Raisonnement = modèle intermédiaire. |
| *(pipeline)* | `/acelys-agents:data:pipeline <url>` | haiku→sonnet | Enchaîne fetcher + analyst automatiquement via sous-agents. |

---

## Pourquoi ces modèles ?

```
haiku  — tâche mécanique et répétable (fetch, format, extract)
sonnet — analyse et raisonnement modéré
opus   — décisions complexes, architecture, multi-step planning
```

Le pipeline `/data:pipeline` démontre que vous pouvez utiliser **des modèles différents pour chaque étape** d'un même workflow.

---

## Ajouter un agent

1. Créer `agents/<famille>/<acelys-nom>.md` (source de vérité)
2. Créer `.claude/agents/<acelys-nom>.md` (même contenu + frontmatter YAML)
3. Créer `commands/<famille>/<nom>.md` (source de vérité commande)
4. Créer `.claude/commands/<famille>/<nom>.md` (wrapper commande)
5. Mettre à jour ce tableau + `shared/agent-catalog.md`

## Familles existantes

| Famille | Dossier | Agents |
|---------|---------|--------|
| Product Owner | `agents/po/` | ticket |
| Data | `agents/data/` | fetcher, analyst |
