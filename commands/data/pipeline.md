# pipeline — Shared Command Definition (Source of Truth)

## Objectif

Orchestrer le pipeline complet : fetch → analyze en une seule commande.
Démontre le pattern de sous-agents synchrones (un agent en appelle un autre).

## Pattern architectural

```
/acelys-agents:data:pipeline <url>
    │
    ▼ Claude reçoit le contexte des deux agents
    │
    ├─ Sous-agent 1 : acelys-data-fetcher (haiku)
    │   → Fetch les données depuis l'URL
    │   → Sauvegarde dans data/raw/{date}-{nom}.json
    │   → Retourne le chemin du fichier
    │
    └─ Sous-agent 2 : acelys-data-analyst (sonnet)
        → Reçoit le chemin du fichier
        → Analyse les données
        → Produit data/reports/{date}-{nom}-report.md
        → Retourne le chemin du rapport
```

## Pourquoi des sous-agents et pas un seul agent ?

| Approche | Avantage | Inconvénient |
|----------|----------|-------------|
| Un seul agent (opus) | Simple | Coûteux pour la partie fetch qui est mécanique |
| Deux agents chaînés | Haiku pour le fetch (économique), Sonnet pour l'analyse | Légèrement plus complexe |
| Deux commandes séparées | Contrôle total à chaque étape | L'utilisateur doit copier le chemin manuellement |

Le pipeline est le bon compromis pour les workflows répétables.

## Agent

`oracle-orchestrator` — Claude lui-même orchestre en appelant les deux sous-agents via le tool Agent

## Argument

`<url> [question]` — URL à fetcher + question optionnelle pour l'analyse

## Exemples

```
/acelys-agents:data:pipeline https://jsonplaceholder.typicode.com/posts
/acelys-agents:data:pipeline https://jsonplaceholder.typicode.com/posts "quel userId est le plus actif ?"
```
