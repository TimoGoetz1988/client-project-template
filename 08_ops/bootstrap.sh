#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export EXT_AGI_ROOT="${EXT_AGI_ROOT:-/Volumes/EXT_AGI}"
ENV_TPL="$ROOT/01_core/.env.tpl"
cd "$ROOT/01_core"
op run --env-file="$ENV_TPL" -- docker compose --profile core up -d --build
echo "Guard: curl -sS http://127.0.0.1:8088/health/live (wenn Port gemappt)"