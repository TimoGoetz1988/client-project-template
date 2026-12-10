#!/usr/bin/env bash
# ERP-Sandbox: delegiert an resilienten Runner (Retries + HTTP-Fallback).
set -euo pipefail
export BRUNO_SKIP_PREFLIGHT=1
exec "$(dirname "$0")/run_bruno_resilient.sh" "$@"