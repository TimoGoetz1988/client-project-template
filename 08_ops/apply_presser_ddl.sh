#!/usr/bin/env bash
# Wendet presser_dlq-DDL auf Mandanten-Postgres an (Container ext-agi-mandant-postgres-1).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DDL="${EXT_AGI_ROOT:-/Volumes/EXT_AGI}/06_automation/universal-schema-presser/schemas/ddl/001_dlq_and_audit.sql"
PG_C="${PRESSER_PG_CONTAINER:-ext-agi-mandant-postgres-1}"
ENV_TPL="$ROOT/01_core/.env.lab.tpl"
[[ -f "$ENV_TPL" ]] || ENV_TPL="$ROOT/01_core/.env.tpl"

if ! docker ps --format '{{.Names}}' | grep -qx "$PG_C"; then
  echo "Postgres-Container $PG_C läuft nicht — zuerst core-Profil starten." >&2
  exit 1
fi

op run --env-file="$ENV_TPL" -- bash -c '
  docker exec -i "'"$PG_C"'" psql -U "${POSTGRES_USER:-n8n}" -d "${POSTGRES_DB:-n8n}"' < "$DDL"
echo "presser_dlq DDL angewendet auf $PG_C"