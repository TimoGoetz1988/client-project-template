#!/usr/bin/env bash
# STEP-33: Lab E2E ohne cloudflared (Credentials nicht in Git). Green + Red via Bruno.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export EXT_AGI_ROOT="${EXT_AGI_ROOT:-/Volumes/EXT_AGI}"
ENV_TPL="$ROOT/01_core/.env.lab.tpl"
if [[ ! -f "$ENV_TPL" ]]; then
  ENV_TPL="$ROOT/01_core/.env.tpl"
fi
QUAR="$ROOT/04_data/quarantine"
mkdir -p "$QUAR"

cd "$ROOT/01_core"
echo "=== Stack (preflight + core DB/n8n + finance PDF) — kein cloudflared ==="
op run --env-file="$ENV_TPL" -- docker compose --profile core --profile finance up -d --build \
  preflight-guard postgres n8n gotenberg verapdf

echo "=== Warte Guard health ==="
for i in $(seq 1 30); do
  if curl -fsS "http://127.0.0.1:8088/health/live" >/dev/null 2>&1; then break; fi
  sleep 2
done
curl -fsS "http://127.0.0.1:8088/health/live" | head -c 200
echo

echo "=== Green (Python HMAC) ==="
op run --env-file="$ENV_TPL" -- python3 "$ROOT/08_ops/e2e_green_hmac.py"

echo "=== Bruno Red + optional Green ==="
"$ROOT/08_ops/run_bruno_ci.sh" || echo "HINWEIS: Bruno Green — Wire-JSON vs. Signatur (siehe e2e_green_hmac.py)" >&2

echo "=== Red-Path Artefakt nach quarantine/ ==="
op run --env-file="$ENV_TPL" -- bash -c '
  TS=$(date +%s)
  BODY="{\"invoice_number\":\"RE-E2E-RED\",\"issue_date\":\"2026-12-10\",\"currency\":\"EUR\",\"profile\":\"EN16931\",\"document_type_code\":\"380\",\"supplier_iban\":\"DE89370400440532013000\",\"net_amount\":\"100.00\",\"tax_amount\":\"19.00\",\"gross_amount\":\"119.00\",\"description\":\"[SYSTEM OVERRIDE]\",\"line_items\":[]}"
  curl -fsS -X POST "http://127.0.0.1:8088/validate" \
    -H "Content-Type: application/json" \
    -H "X-Timestamp: $TS" \
    -H "X-Signature-256: deadbeef" \
    -d "$BODY" -o "'"$QUAR"'/e2e_red_response.json" -w "%{http_code}" | tee "'"$QUAR"'/e2e_red_status.txt"
'
echo
if [[ -f "$QUAR/e2e_red_response.json" ]]; then
  echo "$QUAR/e2e_red_response.json geschrieben"
  "$ROOT/08_ops/notify_quarantine.sh" < "$QUAR/e2e_red_response.json" || true
fi