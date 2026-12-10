#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BRU_DIR="$ROOT/06_tests/bruno"
REF="${EXT_AGI_ROOT:-/Volumes/EXT_AGI}/ext-agi-library/tools/bruno"
ENV_TPL="$ROOT/01_core/.env.lab.tpl"
if [[ ! -f "$ENV_TPL" ]]; then
  ENV_TPL="$ROOT/01_core/.env.tpl"
fi
export OP_ACCOUNT="${OP_ACCOUNT:-my.1password.com}"
if command -v bru >/dev/null 2>&1; then
  cd "$BRU_DIR"
  op run --env-file="$ENV_TPL" -- bash -c '
    bru run --env sandbox --sandbox=developer --env-var "HMAC_SECRET=$HMAC_SHARED_SECRET"
  '
else
  echo "bru nicht im PATH — Referenz-Runner: $REF/run-bruno-sandbox.sh" >&2
  exit 0
fi