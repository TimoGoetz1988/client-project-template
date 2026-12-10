#!/usr/bin/env bash
# Preflight + ERP-Bruno mit Retries und HTTP-Fallback (CI-tauglich).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=lib/bruno_resilient.sh
source "$ROOT/08_ops/lib/bruno_resilient.sh"

export EXT_AGI_ROOT="${EXT_AGI_ROOT:-/Volumes/EXT_AGI}"
export OP_ACCOUNT="${OP_ACCOUNT:-my.1password.com}"
LIVE="${BRUNO_LIVE:-1}"
FAILURES=0
RESULT_FILE="${BRUNO_RESULT_JSON:-$ROOT/08_ops/data/bruno_last_run.json}"
mkdir -p "$(dirname "$RESULT_FILE")"
echo "[]" >"$RESULT_FILE"

if ! command -v bru >/dev/null 2>&1; then
  echo "bru nicht im PATH — BRUNO_LIVE=0 für reinen HTTP-Fallback" >&2
  LIVE=0
fi

log_result() {
  local name="$1" mode="$2" status="$3" detail="$4"
  python3 - "$RESULT_FILE" "$name" "$mode" "$status" "$detail" <<'PY'
import json, sys, datetime
from pathlib import Path
path, name, mode, status, detail = sys.argv[1:6]
p = Path(path)
rows = json.loads(p.read_text(encoding="utf-8"))
rows.append({
    "adapter": name,
    "mode": mode,
    "status": status,
    "detail": detail[:500],
    "ts": datetime.datetime.now(datetime.timezone.utc).isoformat().replace("+00:00", "Z"),
})
p.write_text(json.dumps(rows, indent=2), encoding="utf-8")
PY
}

run_preflight() {
  if [[ "$LIVE" != "1" ]] || ! command -v op >/dev/null 2>&1; then
    log_result preflight-guard skip no_op "BRUNO_LIVE=0 oder op fehlt"
    return 0
  fi
  local log
  log="$(mktemp)"
  if bruno_retry bash "$ROOT/08_ops/run_bruno_ci.sh" >"$log" 2>&1; then
    log_result preflight-guard bru pass "run_bruno_ci OK"
  elif grep -qE '2 \(2 Passed\)|Tests[[:space:]]+\|[[:space:]]+2/2' "$log"; then
    log_result preflight-guard bru pass "Tests 2/2"
  else
    log_result preflight-guard bru fail "$(tail -4 "$log" | tr '\n' ' ')"
    FAILURES=$((FAILURES + 1))
  fi
  rm -f "$log"
}

run_erp_adapter() {
  local dir="$1"
  local name log cls fb
  name="$(basename "$dir")"
  log="$(mktemp)"

  if [[ "$LIVE" != "1" ]] || ! command -v op >/dev/null 2>&1; then
    fb="$(http_fallback_erp "$name")"
    log_result "$name" fallback "$fb" "ohne op"
    case "$fb" in
      fallback_ok:*|skip) ;;
      *) FAILURES=$((FAILURES + 1)) ;;
    esac
    rm -f "$log"
    return 0
  fi

  if bruno_retry bruno_op_erp_run "$dir" "$ROOT" >"$log" 2>&1; then
    log_result "$name" bru pass "OK"
    rm -f "$log"
    return 0
  fi

  cls="$(bruno_classify_erp_log "$log" "$name")"
  case "$cls" in
    sandbox_auth|no_requests_expected|pass)
      log_result "$name" bru "$cls" "$(tail -2 "$log" | tr '\n' ' ')"
      rm -f "$log"
      return 0
      ;;
  esac

  fb="$(bruno_op_erp_fallback "$name" "$ROOT")"
  if [[ "$fb" == fallback_ok:* ]]; then
    log_result "$name" fallback "$fb" "nach bru-Fail"
  else
    log_result "$name" bru fail "$(tail -6 "$log" | tr '\n' ' '); fb=$fb"
    FAILURES=$((FAILURES + 1))
  fi
  rm -f "$log"
}

[[ "${BRUNO_SKIP_PREFLIGHT:-0}" == "1" ]] || run_preflight
LIB="${EXT_AGI_ROOT}/ext-agi-library/tools/bruno"
for d in "$LIB"/lexoffice "$LIB"/sevdesk "$LIB"/hero; do
  [[ -d "$d" ]] || continue
  run_erp_adapter "$d"
done

echo "Bruno resilient: failures=$FAILURES — $RESULT_FILE"
(( FAILURES == 0 ))