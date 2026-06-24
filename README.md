# acelys-agents

Plugin Claude Code minimal et éducatif. Une seule fonctionnalité : transformer un ticket Azure DevOps en package story structuré.

**Objectif pédagogique :** comprendre comment fonctionne un plugin Claude Code — agents, commandes, skills, hooks, MCP — en lisant des fichiers réels et fonctionnels.

---

## Installation

```bash
# Installer le plugin dans Claude Code
claude plugins add /home/yann.combette@acelys.local/dev/acelys-agents

# Vérifier l'installation
claude plugins list
```

## Utilisation

```bash
# Prérequis Azure CLI (une seule fois)
az devops configure -d organization=https://dev.azure.com/VOTRE_ORG project=VOTRE_PROJET
az login

# Lancer la commande
/acelys-agents:po:ticket 12345
```

Résultat : un répertoire `stories/12345-{slug}/` avec README, critères d'acceptance, roadmap, notes et tâches.

---

## Architecture du plugin

```
acelys-agents/
│
│  ── Sources de vérité (éditez ces fichiers) ──
├── agents/po/                    # Définitions d'agents (source de vérité)
├── commands/po/                  # Définitions de commandes (source de vérité)
├── skills/po/                    # Skills (context auto-activé ou invocable)
├── shared/                       # Règles + catalogue + format handoff
├── references/po/                # Docs de patterns (chargées par les agents)
├── hooks/                        # Scripts pré/post tool-use
│
│  ── Projections Claude Code (générées depuis les sources de vérité) ──
├── .claude/agents/               # Wrappers agents pour Claude Code
├── .claude/commands/             # Wrappers commandes pour Claude Code
├── .claude/settings.json         # Permissions + hooks
│
│  ── Manifeste ──
├── .claude-plugin/plugin.json    # Enregistrement du plugin
│
│  ── Config ──
└── .mcp.json                     # Exemple de serveurs MCP
```

---

## Tour de l'architecture — concept par concept

### 1. Le Plugin

**Fichier :** [`.claude-plugin/plugin.json`](.claude-plugin/plugin.json)

Le manifeste qui enregistre ce répertoire comme plugin Claude Code.

```json
{
  "name": "acelys-agents",
  "version": "1.0.0",
  "skills": ["./skills/po/"]
}
```

`claude plugins add /path/to/acelys-agents` lit ce fichier et rend les agents, commandes et skills disponibles dans Claude Code.

**Pour créer votre propre plugin :** copiez ce répertoire, changez le `name`, et commencez à modifier les agents.

---

### 2. Un Agent

**Source de vérité :** [`agents/po/acelys-po-ticket.md`](agents/po/acelys-po-ticket.md)  
**Wrapper Claude :** [`.claude/agents/acelys-po-ticket.md`](.claude/agents/acelys-po-ticket.md)

Un agent = un fichier markdown avec des sections XML (`<role>`, `<process>`, `<guardrails>`, `<handoff>`).

```
┌─────────────────────────────────┐
│  agents/po/acelys-po-ticket.md  │  ← Source de vérité (sans frontmatter)
└─────────────────┬───────────────┘
                  │ même contenu +
                  ▼ frontmatter YAML
┌─────────────────────────────────┐
│ .claude/agents/acelys-po-ticket │  ← Wrapper Claude Code
│  ---                            │
│  name: acelys-po-ticket         │
│  model: opus                    │
│  tools: Bash, Read, Write...    │
│  ---                            │
│  <role>...</role>               │
└─────────────────────────────────┘
```

**Anatomie d'un agent :**
- `<role>` — ce que l'agent est et sa mission principale
- `<shared_rules>` — règles communes à tous les agents (lire depuis `shared/operating-model.md`)
- `<process>` — étapes numérotées à exécuter dans l'ordre
- `<guardrails>` — ce que l'agent ne doit jamais faire
- `<output_contract>` — format exact de l'output final
- `<handoff>` — bloc structuré pour passer la main à l'agent suivant

**Pour créer votre propre agent :**
1. Copiez `agents/po/acelys-po-ticket.md` dans `agents/<votre-famille>/acelys-<nom>.md`
2. Copiez `.claude/agents/acelys-po-ticket.md` dans `.claude/agents/acelys-<nom>.md`
3. Modifiez le rôle, le process, et les guardrails
4. Mettez à jour `AGENTS.md` et `shared/agent-catalog.md`

---

### 3. Une Commande

**Source de vérité :** [`commands/po/ticket.md`](commands/po/ticket.md)  
**Wrapper Claude :** [`.claude/commands/po/ticket.md`](.claude/commands/po/ticket.md)

Une commande = un point d'entrée utilisateur qui instancie un agent.

```yaml
# .claude/commands/po/ticket.md
---
description: "Fetch un ticket Azure et produit les fichiers story"
argument-hint: "<ticket-id>"
agent: acelys-po-ticket
model: opus
allowed-tools: [Bash, Read, Write, Glob, Grep]
---

<execution_context>
@../../agents/po/acelys-po-ticket.md    ← charge l'agent
@../../references/po/acelys-po-patterns.md  ← charge le contexte
</execution_context>
```

Quand vous tapez `/acelys-agents:po:ticket 12345` dans Claude Code :
1. Le fichier `.claude/commands/po/ticket.md` est lu
2. L'agent `acelys-po-ticket` est instancié avec le modèle `opus`
3. Les fichiers référencés par `@../../` sont chargés en contexte
4. L'agent reçoit `12345` comme argument et s'exécute

**Pour créer votre propre commande :**
1. Copiez `commands/po/ticket.md` dans `commands/<famille>/<nom>.md`
2. Copiez `.claude/commands/po/ticket.md` dans `.claude/commands/<famille>/<nom>.md`
3. Changez `agent:` pour pointer vers votre agent

---

### 4. Un Skill

**Fichier :** [`skills/po/SKILL.md`](skills/po/SKILL.md)

Un skill = du contexte chargé automatiquement (ou manuellement) dans les conversations Claude.

```yaml
---
name: acelys-po-ticket-skill
user-invocable: true    # apparaît dans la liste des commandes /
paths: []               # [] = pas d'auto-activation, invocation manuelle seulement
---

# Contenu du skill (markdown libre)
```

**Deux modes d'activation :**

| Mode | Comment | Quand utiliser |
|------|---------|----------------|
| `user-invocable: true` | Slash command `/skill-name` | Référence, aide, documentation |
| `paths: ["**/src/**"]` | Auto-chargé quand Claude travaille sur ces fichiers | Conventions, patterns spécifiques à un module |

**Pour créer votre propre skill :**
1. Créez `skills/<famille>/SKILL.md`
2. Définissez `paths:` pour l'auto-activation (ex: `["**/votre-module/**"]`)
3. Écrivez le contexte que vous voulez injecter

---

### 5. Les Hooks

**Scripts :** [`hooks/protect-stories.sh`](hooks/protect-stories.sh) · [`hooks/log-tool-use.sh`](hooks/log-tool-use.sh)  
**Configuration :** [`.claude/settings.json`](.claude/settings.json)

Les hooks sont des scripts shell exécutés **avant** (PreToolUse) ou **après** (PostToolUse) chaque appel d'outil par Claude.

```json
// .claude/settings.json
{
  "hooks": {
    "PreToolUse": [{
      "matcher": "Write",
      "hooks": [{ "type": "command", "command": "bash /chemin/protect-stories.sh" }]
    }],
    "PostToolUse": [{
      "matcher": "Bash",
      "hooks": [{ "type": "command", "command": "bash /chemin/log-tool-use.sh" }]
    }]
  }
}
```

**protect-stories.sh (PreToolUse) :**
- Reçoit le JSON de l'outil `Write` sur stdin
- Si le fichier cible contient `Status: DONE`, exit 1 → écriture bloquée
- Sinon exit 0 → écriture autorisée

**log-tool-use.sh (PostToolUse) :**
- Reçoit le JSON de l'outil `Bash` sur stdin
- Log les appels `az boards` et `az devops` dans `hooks/.tool-log`
- Toujours exit 0 (un PostToolUse ne bloque pas)

**Pour créer votre propre hook :**
1. Créez un script bash dans `hooks/`
2. Ajoutez un bloc dans `.claude/settings.json` sous `PreToolUse` ou `PostToolUse`
3. Utilisez `"matcher": "Write|Edit|Bash"` pour cibler les outils voulus

**Cas d'usage courants :**
- PreToolUse `Edit` → vérifier que le fichier n'est pas protégé
- PreToolUse `Bash` → bloquer les commandes dangereuses
- PostToolUse `Write` → formater automatiquement les fichiers écrits
- PostToolUse `Bash` → logger les commandes pour audit

---

### 6. MCP (Model Context Protocol)

**Fichier :** [`.mcp.json`](.mcp.json)

MCP = protocole standard pour connecter des outils externes à Claude.

```json
// .mcp.json
{
  "mcpServers": {
    "notion": {
      "command": "npx",
      "args": ["-y", "@notionhq/notion-mcp-server"],
      "env": {
        "OPENAPI_MCP_HEADERS": "{\"Authorization\": \"Bearer VOTRE_TOKEN\"}"
      }
    }
  }
}
```

Une fois configuré, Claude peut utiliser l'outil `notion-search`, `notion-create-page`, etc. directement dans ses réponses.

**Deux niveaux de configuration :**

| Niveau | Fichier | Portée |
|--------|---------|--------|
| Global | `~/.claude/settings.json` | Tous vos projets |
| Projet | `<projet>/.mcp.json` | Ce projet uniquement |

**Ajouter un serveur MCP via CLI :**
```bash
claude mcp add notion npx -- -y @notionhq/notion-mcp-server
```

**Serveurs MCP populaires :**
- `@notionhq/notion-mcp-server` — Notion
- `@modelcontextprotocol/server-github` — GitHub
- `@modelcontextprotocol/server-filesystem` — Système de fichiers étendu
- Votre propre serveur MCP (voir `mcp.example.json` pour le template)

---

### 7. La Couche Shared

**Fichiers :** [`shared/`](shared/)

Trois fichiers que tous les agents partagent :

| Fichier | Rôle |
|---------|------|
| [`operating-model.md`](shared/operating-model.md) | Règles communes (lecture seule Azure, handoff, langue) |
| [`agent-catalog.md`](shared/agent-catalog.md) | Index de tous les agents |
| [`handoff-template.md`](shared/handoff-template.md) | Format du bloc Handoff en fin d'agent |

Les agents chargent ces fichiers via `@../../shared/operating-model.md` dans leur `<execution_context>`.

---

### 8. Les References

**Fichier :** [`references/po/acelys-po-patterns.md`](references/po/acelys-po-patterns.md)

Les références sont des documents de patterns chargés en contexte par les commandes (via `@../../references/...`).

Elles contiennent les patterns réutilisables que l'agent doit connaître :
- Comment appeler Azure CLI
- Comment extraire les sous-tâches
- Comment nettoyer le HTML
- Comment structurer les fichiers story

Quand vous ajoutez une famille d'agents, créez un fichier `references/<famille>/acelys-<famille>-patterns.md`.

---

## Flux complet — de la commande au fichier

```
Utilisateur : /acelys-agents:po:ticket 12345
        │
        ▼
.claude/commands/po/ticket.md
  - instancie acelys-po-ticket (opus)
  - charge agents/po/acelys-po-ticket.md
  - charge references/po/acelys-po-patterns.md
        │
        ▼
acelys-po-ticket s'exécute :
  1. az boards work-item show --id 12345 --expand all
  2. strip HTML description + criteria
  3. fetch sous-tâches (relations Hierarchy-Forward)
  4. localise stories/ dans le workspace
  5. crée stories/12345-{slug}/
  6. écrit README.md, acceptance-criteria.md, roadmap.md, notes.md, tasks/
  7. print résumé + handoff
        │
        ▼ (pendant l'écriture)
hooks/protect-stories.sh (PreToolUse Write)
  - bloque si Status: DONE dans le fichier existant
        │
        ▼ (après chaque Bash)
hooks/log-tool-use.sh (PostToolUse Bash)
  - log les appels az dans hooks/.tool-log
        │
        ▼
Résultat : stories/12345-mon-ticket/ créé
```

---

## Étendre ce plugin

### Ajouter un agent de raffinement

```bash
cp agents/po/acelys-po-ticket.md agents/po/acelys-po-refine.md
cp .claude/agents/acelys-po-ticket.md .claude/agents/acelys-po-refine.md
# Modifier le rôle : analyser les gaps du ticket avant la session PO
# Modifier le process : questions ciblées au lieu de fichiers story
```

### Ajouter un agent de backend

```bash
mkdir -p agents/be .claude/agents
# Créer agents/be/acelys-be-architect.md
# Créer .claude/agents/acelys-be-architect.md
# Ajouter la commande dans commands/be/ + .claude/commands/be/
```

### Chaîner des agents

Dans `acelys-po-ticket`, après l'écriture des fichiers, ajouter :

```xml
<architect_activation>
Après l'écriture des fichiers story, activer acelys-be-architect :
- Passer le README de la story en contexte
- Demander : analyse les couches impactées + patterns à appliquer
</architect_activation>
```

---

## Différences avec oracle-agents

| Fonctionnalité | oracle-agents | acelys-agents |
|---------------|---------------|---------------|
| Agents | 30+ | 1 |
| Skills | 47 | 1 |
| Commandes | 64 | 1 |
| Ownership VAL-SOL | ✅ | ❌ (générique) |
| Raffinement intégré | ✅ | ❌ |
| Estimation intégrée | ✅ | ❌ |
| Activation architectes | ✅ | ❌ |
| Éducatif / commenté | ❌ | ✅ |

`oracle-agents` est le plugin complet pour la production. `acelys-agents` est le squelette pour comprendre et construire.
