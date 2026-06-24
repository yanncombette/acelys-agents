# ticket — Shared Command Definition (Source of Truth)

> **Note architecture :** Ce fichier est la source de vérité de la commande.
> Le wrapper Claude (`.claude/commands/po/ticket.md`) ajoute le frontmatter YAML et référence cet agent.

---

## Objectif

Transformer un ticket Azure DevOps en package story structuré et exploitable par l'équipe de développement.

## Agent

`acelys-po-ticket`

## Argument

`<ticket-id>` — identifiant numérique du work item Azure DevOps (ex: `12345`)

## Ce que la commande produit

```
stories/{ID}-{slug}/
├── README.md                   # Story + contexte + dépendances
├── acceptance-criteria.md      # Critères Given/When/Then
├── roadmap.md                  # Stages d'implémentation
├── notes.md                    # Questions ouvertes, décisions, risques
└── tasks/
    └── {TASK_ID}-{slug}.md    # Une fiche par sous-tâche Azure
```

## Prérequis

```bash
# Azure CLI installé
sudo apt install azure-cli   # ou brew install azure-cli

# Organisation et projet configurés
az devops configure -d organization=https://dev.azure.com/VOTRE_ORG project=VOTRE_PROJET

# Authentifié
az login
```

## Exemple d'utilisation

```
/acelys-agents:po:ticket 12345
```

## Règles

- Lecture seule sur Azure — jamais d'écriture
- Output en français
- Chemins résolus dynamiquement (pas de hardcode)
