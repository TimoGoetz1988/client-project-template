#!/usr/bin/env bash
# Kopiert Boilerplate-Manifeste; importiert nur echte n8n-Exports (top-level "nodes").
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="${EXT_AGI_ROOT:-/Volumes/EXT_AGI}/06_automation/malt-workflows-boilerplate"
DST="$ROOT/02_workflows"
MAN="$DST/manifests"
N8N_C="${N8N_CONTAINER:-ext-agi-mandant-n8n-1}"

mkdir -p "$MAN"
for f in "$SRC"/0[1-5]_*.json; do
  [[ -f "$f" ]] && cp -f "$f" "$MAN/"
done

if ! docker ps --format '{{.Names}}' | grep -qx "$N8N_C"; then
  echo "n8n-Container $N8N_C läuft nicht." >&2
  exit 1
fi

N8N_DIR="$DST/n8n"
mkdir -p "$N8N_DIR"
imported=0
for wf in "$N8N_DIR"/*.json; do
  [[ -f "$wf" ]] || continue
  if ! python3 -c "import json,sys; d=json.load(open(sys.argv[1])); sys.exit(0 if isinstance(d.get('nodes'), list) else 1)" "$wf"; then
    continue
  fi
  base="$(basename "$wf")"
  echo "Import n8n-Export $base …"
  docker exec "$N8N_C" n8n import:workflow --input="/import/workflows/n8n/$base"
  imported=$((imported + 1))
done

if [[ "$imported" -eq 0 ]]; then
  echo "Keine n8n-Exports unter $N8N_DIR (Manifeste in $MAN)."
  exit 0
fi

for wf in "$N8N_DIR"/*.json; do
  [[ -f "$wf" ]] || continue
  wid="$(python3 -c "import json,sys; print(json.load(open(sys.argv[1])).get('id',''))" "$wf")"
  [[ -n "$wid" ]] || continue
  docker exec "$N8N_C" n8n publish:workflow --id="$wid" 2>/dev/null || true
done
echo "Importiert: $imported Workflow(s)."