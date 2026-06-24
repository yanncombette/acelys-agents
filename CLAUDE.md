# Acelys Agents — Claude Guide

Ce repository est un plugin Claude Code éducatif.

## Lire en premier

1. `README.md` — architecture complète + getting started
2. `AGENTS.md` — catalogue des agents
3. `shared/operating-model.md` — règles de base
4. `agents/po/acelys-po-ticket.md` — l'agent source de vérité
5. `references/po/acelys-po-patterns.md` — patterns Azure + story

## Règles

- Ne jamais écrire dans Azure DevOps
- Output utilisateur en français
- Chemins résolus dynamiquement — jamais de hardcode
- Toujours terminer avec le bloc Handoff (voir `shared/handoff-template.md`)

## Commandes disponibles

| Commande | Usage |
|---------|-------|
| `/acelys-agents:po:ticket <ID>` | Fetch + story files depuis Azure |

## Pour les contributeurs

Quand vous modifiez un agent dans `agents/`, répercutez les changements dans `.claude/agents/`.
La source de vérité est toujours dans `agents/` — les fichiers `.claude/` sont des projections.
