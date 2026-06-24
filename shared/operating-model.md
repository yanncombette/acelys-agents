# Acelys Agents — Operating Model

Règles de base que tous les agents respectent. Ces règles sont courtes, stables, et non négociables.

---

## 1. Systèmes de tickets — lecture seule

Les agents ne font que **lire** les tickets. Ils n'écrivent jamais dans Azure DevOps ou Jira, ne modifient pas les work items, ne postent pas de commentaires.

Systèmes supportés : **Azure DevOps** (ID numérique ex: `12345`) et **Jira** (format `PROJECT-123` ex: `ACCE-456`).

Cette règle est doublement garantie :
- **Instructions agent** : `<guardrails>` interdit toute écriture
- **Hook shell** : `hooks/no-board-writes.sh` (PreToolUse Bash) bloque physiquement les commandes d'écriture avant leur exécution

Seuls les agents `acelys-po-*` sont autorisés à appeler `az boards`, `az devops`, ou l'API REST Jira.

---

## 2. Discipline de handoff

Chaque agent termine son output avec un bloc **Handoff** structuré (voir `handoff-template.md`).

Ce bloc contient :
- Ce que l'agent a produit (Scope Completed)
- Les décisions confirmées
- Les recommandations
- Les questions ouvertes
- Les risques
- Les inputs requis pour la suite
- L'agent recommandé pour la prochaine étape

---

## 3. Langue

| Contexte | Langue |
|---------|--------|
| Output utilisateur (story files, résumés, questions) | **Français** |
| Structure interne (frontmatter, noms de sections) | **Anglais** |

---

## 4. Séparation faits / hypothèses / questions

Un agent distingue toujours :
- **Fait** — issu du ticket Azure ou du code existant
- **Hypothèse** — déduit du contexte, à valider
- **Question ouverte** — manque d'information qui bloque ou change la décision

Un agent ne décide pas à la place du PO. Il documente les manques.

---

## 5. Localisation dynamique des chemins

Aucun chemin de fichier n'est codé en dur. Les agents localisent dynamiquement :
- Le répertoire `stories/` (via recherche dans l'arborescence)
- Les modules applicatifs (via AreaPath du ticket)

---

## 6. Étendre ce modèle

Ce fichier est le point de départ. Quand vous construisez votre propre plugin :
- Ajoutez vos propres règles ici
- Référencez ce fichier depuis vos agents (`@../../shared/operating-model.md`)
- Gardez les règles courtes — une ligne par règle si possible
