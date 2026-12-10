#!/usr/bin/env bash
# STEP-31: 1Password + op run für Mandanten-Lab (keine Secret-Ausgabe).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
EXT_AGI_ROOT="${EXT_AGI_ROOT:-/Volumes/EXT_AGI}"
SIGNIN="${EXT_AGI_ROOT}/08_ops/cli_hub/signin_1password.py"
ENV_TPL="$ROOT/01_core/.env.tpl"
OPREFS="${EXT_AGI_ROOT}/08_ops/env-refs/local.oprefs"

echo "=== STEP-31: 1Password CLI ==="
python3 "$SIGNIN"

echo "=== EXT_AGI local.oprefs (vorhanden?) ==="
test -f "$OPREFS" && echo "OK $OPREFS" || echo "HINWEIS: $OPREFS fehlt — Template nutzt 01_core/.env.tpl"

LAB_TPL="$ROOT/01_core/.env.lab.tpl"
resolve_tpl() {
  local f="$1"
  local label="$2"
  echo "=== op run: $label ==="
  if ! op run --env-file="$f" -- bash -c '
    ok=1
    for v in HMAC_SHARED_SECRET POSTGRES_PASSWORD N8N_ENCRYPTION_KEY; do
      if [[ -z "${!v:-}" ]]; then echo "FEHLT: $v"; ok=0; fi
    done
    [[ -n "${EXT_AGI_ROOT:-}" ]] || { echo "FEHLT: EXT_AGI_ROOT"; ok=0; }
    [[ $ok -eq 1 ]] && echo "op-run: OK"
    exit $((1 - ok))
  '; then
  return 1
  fi
}

if [[ -f "$LAB_TPL" ]]; then
  resolve_tpl "$LAB_TPL" "Lab .env.lab.tpl (EXT_AGI)"
fi
echo "=== op run: Pilot .env.tpl (Malt-Prod-KMU) ==="
if resolve_tpl "$ENV_TPL" "Pilot-Template"; then
  echo "Pilot-Vault erreichbar."
else
  echo "HINWEIS: Malt-Prod-KMU noch nicht im Account — Pilot nutzt .env.tpl nach Vault-Anlage."
fi

ERP_TPL="$ROOT/01_core/.env.erp.tpl"
if [[ -f "$ERP_TPL" ]]; then
  echo "=== op run: Pilot .env.tpl + .env.erp.tpl ==="
  op run --env-file="$ENV_TPL" --env-file="$ERP_TPL" -- bash -c '
    ok=1
    for v in LEXWARE_API_TOKEN HERO_API_TOKEN SEVDESK_API_TOKEN; do
      [[ -n "${!v:-}" ]] || { echo "FEHLT: $v"; ok=0; }
    done
    [[ $ok -eq 1 ]] && echo "ERP-op-run: OK"
    exit $((1 - ok))
  ' || true
fi