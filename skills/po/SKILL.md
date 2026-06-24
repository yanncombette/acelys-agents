---
name: acelys-po-ticket-skill
description: Référence du flux ticket → story. Explique les étapes de la commande /po:ticket et la structure des fichiers produits.
user-invocable: true
paths: []
---

# Flux ticket → story (acelys-po-ticket)

Ce skill explique ce que fait `/acelys-agents:po:ticket <ID>` étape par étape.

---

## Les 9 étapes

| Étape | Action |
|-------|--------|
| 1 | Parse l'ID du ticket depuis les arguments |
| 2 | Vérifie que `az devops` est configuré |
| 3 | Fetch le work item principal (`az boards work-item show --id {ID} --expand all`) |
| 4 | Nettoie le HTML des champs `Description` et `AcceptanceCriteria` |
| 5 | Extrait les IDs des sous-tâches (relations `Hierarchy-Forward`) |
| 6 | Fetch chaque sous-tâche |
| 7 | Localise ou crée le répertoire `stories/` |
| 8 | Écrit les fichiers de story |
| 9 | Affiche le résumé + handoff |

---

## Structure de fichiers produite

```
stories/{ID}-{slug}/
├── README.md                   # Story + contexte métier + dépendances
├── acceptance-criteria.md      # Critères Given/When/Then (BDD)
├── roadmap.md                  # Stages d'implémentation avec checklist
├── notes.md                    # Questions ouvertes, décisions, risques
├── tasks/
│   ├── {TASK_ID}-{slug}.md    # Une fiche par sous-tâche Azure
│   └── ...
└── assets/                     # Screenshots, ERDs, maquettes
```

---

## Pourquoi cette structure ?

- **README** — point d'entrée pour tout le monde (dev, PO, reviewer)
- **acceptance-criteria** — séparé pour être reviewé indépendamment par le PO
- **roadmap** — suivi de progression par stages, pas par tâches individuelles
- **notes** — zone de travail : questions en cours, décisions prises, inconnues
- **tasks/** — miroir des sous-tâches Azure, enrichi avec le contexte technique

---

## Comment étendre ce flux

Pour ajouter une étape (ex: estimation, analyse d'équipe, activation d'architectes), créez un nouvel agent dans `agents/po/` et chaînez-le depuis `acelys-po-ticket` via le bloc `<architect_activation>` ou un appel Agent explicite.

Voir `agents/po/acelys-po-ticket.md` pour le code complet de l'agent.
