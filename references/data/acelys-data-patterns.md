# Acelys Data — Patterns de référence

Patterns utilisés par les agents `acelys-data-fetcher` et `acelys-data-analyst`.

---

## Pattern 1 — Fetch HTTP avec validation

```bash
HTTP_CODE=$(curl -s -o /tmp/acelys_fetch_tmp.json -w "%{http_code}" \
  -H "Accept: application/json" \
  "$URL")

case "$HTTP_CODE" in
  200) echo "OK" ;;
  401|403) echo "❌ Auth requise" && exit 1 ;;
  404) echo "❌ URL introuvable" && exit 1 ;;
  5*) echo "❌ Erreur serveur $HTTP_CODE" && exit 1 ;;
  *) echo "❌ HTTP $HTTP_CODE inattendu" && exit 1 ;;
esac
```

**Pourquoi `-o file -w "%{http_code}"` ?**
`curl` sans ces flags mélange le corps de la réponse et le code HTTP dans stdout.
Séparer via `-o` (corps vers fichier) et `-w` (code HTTP vers stdout) permet de les traiter indépendamment.

---

## Pattern 2 — Détection de structure JSON

```bash
python3 -c "
import json, sys
with open('$FILE') as f:
    data = json.load(f)

if isinstance(data, list):
    print(f'ARRAY:{len(data)}')
    if data and isinstance(data[0], dict):
        print(f'KEYS:{list(data[0].keys())}')
elif isinstance(data, dict):
    print(f'OBJECT:{len(data)}')
    print(f'KEYS:{list(data.keys())}')
else:
    print(f'SCALAR:{type(data).__name__}')
"
```

---

## Pattern 3 — Analyse pandas avec fallback Python natif

```bash
python3 -c "
import json
from pathlib import Path
from collections import Counter

# Tenter pandas, fallback natif
try:
    import pandas as pd
    USE_PANDAS = True
except ImportError:
    USE_PANDAS = False

with open('$FILE') as f:
    data = json.load(f)

if USE_PANDAS:
    df = pd.DataFrame(data)
    print(df.describe())
    print(df.isnull().sum())
else:
    # Pure Python fallback
    if isinstance(data, list) and data:
        keys = data[0].keys() if isinstance(data[0], dict) else []
        for k in keys:
            vals = [r.get(k) for r in data if isinstance(r, dict)]
            non_null = [v for v in vals if v is not None]
            print(f'{k}: {len(non_null)}/{len(vals)} non-null')
            if non_null and isinstance(non_null[0], (int, float)):
                print(f'  min={min(non_null)}, max={max(non_null)}, mean={sum(non_null)/len(non_null):.2f}')
            elif non_null and isinstance(non_null[0], str):
                counter = Counter(non_null)
                print(f'  unique={len(counter)}, most_common={counter.most_common(3)}')
"
```

---

## Pattern 4 — Chemin de sortie avec date

```bash
DATE=$(date '+%Y-%m-%d')
NAME=$(echo "$URL" | python3 -c "
import sys, re
from urllib.parse import urlparse
url = sys.stdin.read().strip()
parsed = urlparse(url)
path = parsed.path.strip('/').replace('/', '-') or parsed.netloc.split('.')[0]
slug = re.sub(r'[^a-z0-9-]', '', path.lower())[:40]
print(slug or 'data')
")

OUTPUT="data/raw/${DATE}-${NAME}.json"
mkdir -p data/raw
mv /tmp/acelys_fetch_tmp.json "$OUTPUT"
echo "Sauvegardé : $OUTPUT"
```

---

## Pattern 5 — Chaining synchrone (le pipeline)

```
Agent A (haiku)          Agent B (sonnet)
     │                        │
     │  fetch URL             │
     │ ──────────────►        │
     │  save to file          │
     │ ◄──────────────        │
     │  return file path      │
     │                        │
     └──── file path ────────►│
                              │  read file
                              │  analyze
                              │  write report
                              │ ◄──────────
                              │  return report path
```

Le résultat d'un agent (le chemin du fichier) devient l'input du suivant.
Aucune communication directe entre agents — ils passent par des fichiers.

**Règle :** les agents ne se connaissent pas. Ils communiquent via des artefacts sur disque.

---

## Pattern 6 — Sélection de modèle par complexité de tâche

| Tâche | Modèle | Raison |
|-------|--------|--------|
| Fetch HTTP | haiku | Mécanique, répétable, pas de raisonnement |
| Validation format | haiku | Règles simples |
| Statistiques basiques | haiku | Calculs déterministes |
| Analyse exploratoire | sonnet | Nécessite de l'interprétation |
| Détection d'anomalies | sonnet | Patterns non triviaux |
| Décisions architecturales | opus | Raisonnement complexe et nuancé |

**Heuristique :** si la tâche peut être décrite comme un algorithme précis → haiku.
Si elle nécessite du jugement → sonnet. Si elle nécessite de la sagesse → opus.

---

## Étendre ces patterns

### Ajouter une source SQL

Créer `agents/data/acelys-data-db-fetcher.md` avec :
- Connexion via `psql`, `mysql`, ou `sqlite3`
- Export CSV via `COPY TO` ou `SELECT ... INTO OUTFILE`
- Même interface de sortie que `acelys-data-fetcher` (chemin de fichier)

### Ajouter une transformation

Créer `agents/data/acelys-data-transformer.md` avec :
- Input : fichier brut depuis le fetcher
- Process : normalisation, jointures, enrichissement
- Output : fichier transformé prêt pour l'analyst

### Pipeline étendu

```
fetcher (haiku) → transformer (haiku) → analyst (sonnet) → reporter (sonnet)
```

Chaque agent reste indépendant. Le pipeline les enchaîne.
