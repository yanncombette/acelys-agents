# analyze — Shared Command Definition (Source of Truth)

## Objectif

Analyser un fichier de données local et produire un rapport markdown structuré.

## Agent

`acelys-data-analyst` (model: sonnet — raisonnement pour l'analyse, pas besoin d'opus)

## Argument

`<chemin-fichier> [question]` — chemin vers le fichier de données + question optionnelle

## Sortie

`data/reports/{YYYY-MM-DD}-{nom}-report.md`

## Exemples

```
/acelys-agents:data:analyze data/raw/2024-01-15-jsonplaceholder-posts.json
/acelys-agents:data:analyze data/raw/2024-01-15-jsonplaceholder-posts.json "quel utilisateur a le plus posté ?"
```

## Règles

- Travaille uniquement depuis le fichier fourni — ne fetche rien
- Produit toujours un rapport markdown (pas juste du terminal)
- Utilise pandas si disponible, sinon Python natif
