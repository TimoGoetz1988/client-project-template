#!/usr/bin/env bash
# Lokaler Ersatz für .github/workflows/bruno-resilience.yml (bei GH startup_failure).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
export EXT_AGI_ROOT="${EXT_AGI_ROOT:-/Volumes/EXT_AGI}"
export PATH="${PATH}:${HOME}/.local/bin:/opt/homebrew/bin"
cd "$ROOT"
python3 <<'PY'
import json, glob
for p in glob.glob("02_workflows/n8n/*.json"):
    d = json.load(open(p, encoding="utf-8"))
    assert isinstance(d.get("nodes"), list), p
    assert d.get("id"), p
print("n8n exports OK:", len(glob.glob("02_workflows/n8n/*.json")))
PY
source "$ROOT/08_ops/lib/bruno_resilient.sh"
for a in lexoffice sevdesk hero; do
  echo -n "$a: "
  http_fallback_erp "$a"
done
BRUNO_LIVE="${BRUNO_LIVE:-1}" BRUNO_SKIP_PREFLIGHT="${BRUNO_SKIP_PREFLIGHT:-0}" \
  "$ROOT/08_ops/run_bruno_resilient.sh"
echo "local CI mirror: OK"