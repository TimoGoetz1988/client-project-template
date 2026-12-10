#!/usr/bin/env bash
# STEP-32: HITL/Quarantäne-Benachrichtigung (Webhook). ntfy bewusst nicht aktiv.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_TPL="$ROOT/01_core/.env.tpl"
PAYLOAD="$(cat)"
TS="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
LOG="$ROOT/04_data/quarantine/alert.log"
mkdir -p "$(dirname "$LOG")"

export PAYLOAD TS LOG
op run --env-file="$ENV_TPL" -- bash -c '
  URL="${QUARANTINE_ALERT_WEBHOOK:-}"
  if [[ -z "$URL" ]]; then
    echo "QUARANTINE_ALERT_WEBHOOK leer — nur alert.log" >&2
    printf "%s %s\n" "$TS" "$PAYLOAD" >> "$LOG"
    exit 0
  fi
  if ! curl -fsS -X POST "$URL" -H "Content-Type: application/json" \
    -d "{\"source\":\"mandant-preflight\",\"ts\":\"$TS\",\"body\":$PAYLOAD}" 2>/dev/null; then
    echo "Webhook fehlgeschlagen — fallback alert.log" >&2
    printf "%s %s\n" "$TS" "$PAYLOAD" >> "$LOG"
  fi
'