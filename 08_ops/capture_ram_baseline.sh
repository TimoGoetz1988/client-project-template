#!/usr/bin/env bash
# STEP-34: docker stats Snapshot + Host-Kurzinfo (kein Dauerbetrieb-Monitoring).
set -euo pipefail
OUT="${1:-/Volumes/EXT_AGI/08_ops/reports/2026-12-10_step34_docker_stats.txt}"
mkdir -p "$(dirname "$OUT")"
{
  echo "# STEP-34 RAM/Container Snapshot"
  echo "ts: $(date -Iseconds)"
  echo ""
  echo "## docker ps (mandant + acp Kurz)"
  docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' 2>/dev/null || true
  echo ""
  echo "## docker stats --no-stream"
  docker stats --no-stream 2>/dev/null || true
  echo ""
  echo "## Host"
  sysctl -n hw.memsize 2>/dev/null | awk '{printf "hw.memsize_bytes: %s\n", $0}'
  vm_stat 2>/dev/null | head -8
  pgrep -fl ollama 2>/dev/null || echo "ollama: nicht aktiv"
} > "$OUT"
echo "Geschrieben: $OUT"