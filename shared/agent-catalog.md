# Acelys Agents — Catalogue

Index de tous les agents disponibles dans ce plugin.

---

## Agents actifs

| Agent | Famille | Rôle | Commande |
|-------|---------|------|---------|
| `acelys-po-ticket` | PO | Transforme un ticket Azure DevOps en package story structuré | `/acelys-agents:po:ticket <ID>` |

---

## Comment ajouter un agent

1. Créer la définition source dans `agents/<famille>/<nom>.md`
2. Créer le wrapper Claude dans `.claude/agents/<nom>.md` (même contenu + frontmatter)
3. Créer la commande source dans `commands/<famille>/<nom>.md`
4. Créer le wrapper commande dans `.claude/commands/<famille>/<nom>.md`
5. Ajouter une entrée dans ce catalogue

**Convention de nommage :** `acelys-<famille>-<rôle>` (ex: `acelys-po-ticket`, `acelys-be-architect`)

---

## Familles prévues (à construire)

| Famille | Préfixe | Exemple d'agents à créer |
|---------|---------|--------------------------|
| Product Owner | `po` | ticket ✅, refine, estimate |
| Backend | `be` | architect, ddd-specialist, cqrs-specialist |
| Frontend | `fe` | architect, component-specialist |
| DevOps | `devops` | cicd-engineer, infra-architect |
| Documentation | `doc` | adr-writer, doc-maintainer |

Clonez `agents/po/acelys-po-ticket.md` comme point de départ pour chaque nouvel agent.
