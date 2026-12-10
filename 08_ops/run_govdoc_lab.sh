#!/usr/bin/env bash
# Phase 7 Lab: GovDoc Gateway (+ Worker-Scaffold), Presser optional.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export EXT_AGI_ROOT="${EXT_AGI_ROOT:-/Volumes/EXT_AGI}"
ENV_TPL="$ROOT/01_core/.env.lab.tpl"
[[ -f "$ENV_TPL" ]] || ENV_TPL="$ROOT/01_core/.env.tpl"
cd "$ROOT/01_core"
DC=(docker compose -p ext-agi-mandant --profile core --profile govdoc)
run_op() {
  if command -v op >/dev/null 2>&1; then
    op run --env-file="$ENV_TPL" -- "$@"
  else
    HMAC_SHARED_SECRET=lab-hmac-dev-only POSTGRES_PASSWORD=labpgdev \
    N8N_ENCRYPTION_KEY=lab-n8n-key-dev-only-32chars!! "$@"
  fi
}
run_op "${DC[@]}" up -d --build postgres govdoc-gateway govdoc-worker
run_op "${DC[@]}" exec -T postgres pg_isready -U "${POSTGRES_USER:-n8n}" >/dev/null
for i in $(seq 1 30); do
  if curl -fsS http://127.0.0.1:8092/health/live | grep -q alive; then
  echo "govdoc-gateway: alive"
  break
  fi
  sleep 1
  [[ "$i" -eq 30 ]] && { echo "govdoc health timeout"; exit 1; }
done
docker ps --filter name=ext-agi-mandant-govdoc --format '{{.Names}} {{.Status}}'
echo "GovDoc-Lab OK — down: ${DC[*]} down"