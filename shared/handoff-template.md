# Handoff Template

Chaque agent termine son output avec ce bloc structuré. Il permet à l'agent suivant (ou à l'humain) de savoir exactement où on en est, ce qui a été décidé, et quoi faire ensuite.

---

## Format du handoff

```markdown
## Handoff

### Scope Completed
<!-- Ce que cet agent a produit / analysé / décidé. -->
- [x] Tâche A accomplie
- [x] Tâche B accomplie

### Confirmed Decisions
<!-- Décisions prises pendant cette session. Ne pas les rouvrir. -->
| Décision | Justification |
|----------|--------------|
| ... | ... |

### Recommendations
<!-- Ce que l'agent recommande pour la suite, mais ne décide pas. -->
- Recommandation 1
- Recommandation 2

### Open Questions
<!-- Questions ouvertes — manques d'info qui bloquent ou changent la décision. -->
- [ ] Question 1 (bloquante ?)
- [ ] Question 2

### Risks
<!-- Risques identifiés. Impact + probabilité si pertinent. -->
| Risque | Impact | Probabilité |
|--------|--------|-------------|
| ... | H/M/L | H/M/L |

### Required Inputs For Next Agent
<!-- Ce dont l'agent suivant a besoin pour démarrer. -->
- Input 1
- Input 2

### Recommended Next Agent
<!-- Nom de l'agent à activer ensuite, et pourquoi. -->
`acelys-po-ticket` → si le ticket doit être rechargé  
`<votre-agent>` → si vous avez ajouté des agents
```

---

## Pourquoi ce format ?

Sans handoff structuré, chaque agent repart de zéro et réinvente les mêmes décisions. Ce format force la **séparation faits / recommandations / questions** et rend les chaînes d'agents prévisibles.

Dans oracle-agents, ce format est utilisé par 30+ agents. Ici, on commence avec un seul — mais la structure est la même.
