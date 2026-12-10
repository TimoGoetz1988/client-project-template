#!/usr/bin/env bash
# malt-run via Mandanten-Compose (Profil finance). Secrets: Core + ERP .env.tpl
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HOST_ROOT="${MANDANT_HOST_ROOT:-$ROOT}"
export EXT_AGI_ROOT="${EXT_AGI_ROOT:-/Volumes/EXT_AGI}"
export MANDANT_HOST_ROOT="${MANDANT_HOST_ROOT:-$HOST_ROOT}"
export MANDANT_DATA_ROOT="${MANDANT_DATA_ROOT:-$HOST_ROOT/04_data/malt-runner}"
MANIFEST="${1:?Manifest z. B. 01_erechnung_validator_quarantaene.json}"
INPUT_ARG="${2:?Eingabe-JSON (Datei oder basename unter inbox/)}"
CONFIG_REL="${3:-configs/client.example.json}"

if [[ "$INPUT_ARG" == /* ]]; then
  INPUT_ABS="$(cd "$(dirname "$INPUT_ARG")" && pwd)/$(basename "$INPUT_ARG")"
else
  INPUT_ABS="$ROOT/04_data/malt-runner/inbox/$INPUT_ARG"
fi
[[ -f "$INPUT_ABS" ]] || { echo "Input fehlt: $INPUT_ABS" >&2; exit 1; }
if [[ "$INPUT_ABS" == "$ROOT"/* ]]; then
  INPUT_MOUNT="${HOST_ROOT}/${INPUT_ABS#$ROOT/}"
else
  INPUT_MOUNT="$INPUT_ABS"
fi
export MALT_REPO_ROOT="${MALT_REPO_ROOT:-$EXT_AGI_ROOT/06_automation/malt-workflows-boilerplate}"
export MALT_DATA_ROOT="${MALT_DATA_ROOT:-$ROOT/04_data/malt-runner}"
mkdir -p "$MALT_DATA_ROOT"/{audit,quarantine,drafts,state,inbox}

ENV_CORE="$ROOT/01_core/.env.tpl"
ENV_ERP="$ROOT/01_core/.env.erp.tpl"
ENV_LAB="$ROOT/01_core/.env.lab.tpl"
if [[ -f "$ENV_LAB" ]] && [[ "${MALT_USE_PILOT_VAULT:-}" != "1" ]]; then
  ENV_FILES=(--env-file="$ENV_LAB")
elif [[ -f "$ENV_ERP" ]]; then
  ENV_FILES=(--env-file="$ENV_CORE" --env-file="$ENV_ERP")
else
  ENV_FILES=(--env-file="$ENV_CORE")
fi

cd "$ROOT/01_core"
DC=(docker compose -p ext-agi-mandant --profile finance run --rm
  -v "${INPUT_MOUNT}:/input.json:ro"
  workflow-runner
  --manifest "$MANIFEST"
  --input /input.json
  --config "$CONFIG_REL")

if [[ -n "${MALT_SKIP_OP:-}" ]]; then
  exec "${DC[@]}"
fi
if command -v op >/dev/null 2>&1; then
  exec op run "${ENV_FILES[@]}" -- "${DC[@]}"
fi
exec "${DC[@]}"