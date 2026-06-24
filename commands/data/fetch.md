# fetch — Shared Command Definition (Source of Truth)

## Objectif

Récupérer des données depuis une URL HTTP et les sauvegarder localement.

## Agent

`acelys-data-fetcher` (model: haiku — rapide et économique pour les tâches répétables)

## Argument

`<url> [nom]` — URL à fetcher + nom optionnel pour le fichier de sortie

## Sortie

`data/raw/{YYYY-MM-DD}-{nom}.json`

## Exemples

```
/acelys-agents:data:fetch https://jsonplaceholder.typicode.com/posts
/acelys-agents:data:fetch https://jsonplaceholder.typicode.com/users utilisateurs
```

## Règles

- Lecture seule sur la source HTTP (uniquement GET)
- Validation du code HTTP avant sauvegarde
- Pas d'interprétation ni de transformation des données
