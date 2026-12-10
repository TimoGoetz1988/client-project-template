# shellcheck shell=bash
# Retry + Auswertung für Bruno/ERP-Smoke (source, nicht direkt ausführen).
BRUNO_MAX_ATTEMPTS="${BRUNO_MAX_ATTEMPTS:-3}"
BRUNO_RETRY_DELAY_SEC="${BRUNO_RETRY_DELAY_SEC:-5}"

bruno_retry() {
  local attempt=1
  local out rc
  out="$(mktemp)"
  while (( attempt <= BRUNO_MAX_ATTEMPTS )); do
    if "$@" >"$out" 2>&1; then
      cat "$out"
      rm -f "$out"
      return 0
    fi
    rc=$?
    echo "bruno_retry: Versuch $attempt/$BRUNO_MAX_ATTEMPTS exit=$rc" >&2
    cat "$out" >&2
    if (( attempt < BRUNO_MAX_ATTEMPTS )); then
      sleep "$BRUNO_RETRY_DELAY_SEC"
    fi
    attempt=$((attempt + 1))
  done
  cat "$out"
  rm -f "$out"
  return "$rc"
}

bruno_classify_erp_log() {
  local log="$1"
  local name="$2"
  if grep -qE '401 Unauthorized|403 Forbidden' "$log"; then
    echo "sandbox_auth"
    return 0
  fi
  if [[ "$name" == "hero" ]] && grep -qE 'Requests[[:space:]]+\|[[:space:]]+0' "$log"; then
    echo "no_requests_expected"
    return 0
  fi
  if grep -qE 'Status[[:space:]]+\|[[:space:]]+✓ PASS' "$log"; then
    echo "pass"
    return 0
  fi
  echo "fail"
}

http_fallback_erp() {
  local adapter="$1"
  local code
  case "$adapter" in
    lexoffice)
      code="$(curl -sS -o /dev/null -w '%{http_code}' \
        -H "Authorization: Bearer ${LEXOFFICE_API_TOKEN:-${LEXWARE_API_TOKEN:-}}" \
        -H "Accept: application/json" \
        "https://api.lexware.io/v1/countries" || echo "000")"
      ;;
    sevdesk)
      code="$(curl -sS -o /dev/null -w '%{http_code}' \
        -H "Authorization: ${SEVDESK_API_TOKEN:-}" \
        "https://my.sevdesk.de/api/v1/Tools/bookkeepingSystemVersion" || echo "000")"
      ;;
    hero)
      code="$(curl -sS -o /dev/null -w '%{http_code}' \
        -X POST \
        -H "Authorization: Bearer ${HERO_API_TOKEN:-}" \
        -H "Content-Type: application/json" \
        -d '{"query":"{ __typename }"}' \
        "https://login.hero-software.de/api/external/v7/graphql" || echo "000")"
      ;;
    *)
      echo "skip"
      return 0
      ;;
  esac
  case "$code" in
    200|401|403|404) echo "fallback_ok:$code" ;;
    000) echo "fallback_net_fail" ;;
    *) echo "fallback_http:$code" ;;
  esac
}

bruno_op_erp_run() {
  local dir="$1"
  local root="$2"
  local env_core="$root/01_core/.env.tpl"
  local env_erp="$root/01_core/.env.erp.tpl"
  (
    cd "$dir"
    op run --env-file="$env_core" --env-file="$env_erp" -- bash -c '
      export LEXOFFICE_API_TOKEN="${LEXWARE_API_TOKEN:-${LEXOFFICE_API_TOKEN:-}}"
      exec bru run --env sandbox --sandbox=developer
    '
  )
}

bruno_op_erp_fallback() {
  local adapter="$1"
  local root="$2"
  local env_core="$root/01_core/.env.tpl"
  local env_erp="$root/01_core/.env.erp.tpl"
  local lib="$root/08_ops/lib/bruno_resilient.sh"
  op run --env-file="$env_core" --env-file="$env_erp" -- bash -c "
    export LEXOFFICE_API_TOKEN=\"\${LEXWARE_API_TOKEN:-}\"
    # shellcheck source=lib/bruno_resilient.sh
    source \"$lib\"
    http_fallback_erp \"$adapter\"
  "
}