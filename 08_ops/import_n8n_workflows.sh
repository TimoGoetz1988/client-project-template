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

imported=0
for wf in "$DST"/*.json; do
  [[ -f "$wf" ]] || continue
  if ! python3 -c "import json,sys; d=json.load(open(sys.argv[1])); sys.exit(0 if isinstance(d.get('nodes'), list) else 1)" "$wf"; then
    continue
  fi
  base="$(basename "$wf")"
  echo "Import n8n-Export $base …"
  docker exec "$N8N_C" n8n import:workflow --input="/import/workflows/$base"
  imported=$((imported + 1))
done

if [[ "$imported" -eq 0 ]]; then
  echo "Keine n8n-Exports unter $DST (nur Manifeste in $MAN)."
  echo "Boilerplate-Pakete sind Python-Runner — Export aus n8n UI nach 02_workflows/ legen."
  exit 0
fi

docker exec "$N8N_C" n8n publish:workflow --all 2>/dev/null || true
echo "Importiert: $imported Workflow(s)."