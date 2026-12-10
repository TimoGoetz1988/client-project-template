#!/usr/bin/env bash
# Dry-run je ERP-Adapter (Library-Collections), Secrets: Malt-Prod-KMU (.env.erp.tpl)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LIB="${EXT_AGI_ROOT:-/Volumes/EXT_AGI}/ext-agi-library/tools/bruno"
ENV_CORE="$ROOT/01_core/.env.tpl"
ENV_ERP="$ROOT/01_core/.env.erp.tpl"
export OP_ACCOUNT="${OP_ACCOUNT:-my.1password.com}"

if ! command -v bru >/dev/null 2>&1; then
  echo "bru nicht im PATH — siehe $LIB/install-bru-cli.sh" >&2
  exit 0
fi
if ! command -v op >/dev/null 2>&1; then
  echo "op nicht im PATH" >&2
  exit 1
fi
[[ -f "$ENV_ERP" ]] || { echo "fehlt: $ENV_ERP" >&2; exit 1; }

run_one() {
  local dir="$1"
  local name
  name="$(basename "$dir")"
  [[ -d "$dir" ]] || { echo "skip $name (kein Ordner)"; return 0; }
  echo "=== Bruno ERP: $name ==="
  (
    cd "$dir"
    op run --env-file="$ENV_CORE" --env-file="$ENV_ERP" -- \
      bru run --env sandbox --sandbox=developer || true
  )
}

for d in "$LIB"/lexoffice "$LIB"/sevdesk "$LIB"/hero; do
  run_one "$d"
done
echo "ERP-Sandbox-Lauf beendet (Fehlercodes 401/403 ohne Live-Kunde OK)."