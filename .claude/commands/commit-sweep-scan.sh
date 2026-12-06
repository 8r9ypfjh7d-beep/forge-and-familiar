#!/bin/bash
# Discovery/diff pass for /commit-sweep. Read-only: never stages or commits.
# Usage: commit-sweep-scan.sh [prog-root] [report-path]
set -euo pipefail

PROG_ROOT="$(cd "${1:-.}" && pwd)"
REPORT="${2:-/tmp/commit-sweep-report.txt}"
DIFF_LINE_THRESHOLD=100

cd "$PROG_ROOT"
: > "$REPORT"

log() { printf '%s\n' "$*" >> "$REPORT"; }

scan_project() {
  local dir="$1"
  local is_nested=0
  if [ -d "$dir/.git" ]; then is_nested=1; fi

  local status_out
  if [ "$is_nested" -eq 1 ]; then
    status_out="$(cd "$dir" && git status --porcelain)"
  else
    status_out="$(git status --porcelain -- "$dir")"
  fi

  if [ -z "$status_out" ]; then return 0; fi

  log "=================================================================="
  log "PROJECT: $dir"
  log "REPO TYPE: $([ "$is_nested" -eq 1 ] && echo "nested (own .git)" || echo "top-level tracked content")"
  log ""
  log "-- git status --porcelain --"
  log "$status_out"
  log ""

  local diff_stat diff_full shortstat changed_lines
  if [ "$is_nested" -eq 1 ]; then
    diff_stat="$(cd "$dir" && git diff --stat)"
    shortstat="$(cd "$dir" && git diff --shortstat)"
  else
    diff_stat="$(git diff --stat -- "$dir")"
    shortstat="$(git diff --shortstat -- "$dir")"
  fi

  log "-- git diff --stat --"
  log "$diff_stat"
  log ""

  changed_lines="$(printf '%s' "$shortstat" | { grep -oE '[0-9]+ insertion|[0-9]+ deletion' || true; } | { grep -oE '[0-9]+' || true; } | awk '{s+=$1} END {print s+0}')"

  if [ "${changed_lines:-0}" -le "$DIFF_LINE_THRESHOLD" ]; then
    log "-- git diff (full, ${changed_lines:-0} lines changed <= ${DIFF_LINE_THRESHOLD}) --"
    if [ "$is_nested" -eq 1 ]; then
      log "$(cd "$dir" && git diff)"
    else
      log "$(git diff -- "$dir")"
    fi
  else
    log "-- git diff: ${changed_lines} lines changed, over ${DIFF_LINE_THRESHOLD}-line threshold — inspect manually, full diff omitted --"
  fi
  log ""

  if [ -d "$dir/plans/done" ]; then
    log "-- plans/done/ files (most recent first) --"
    log "$(cd "$dir/plans/done" && ls -t 2>/dev/null | head -10)"
    log ""
  fi

  local secret_hits
  secret_hits="$(printf '%s' "$status_out" | awk '{print $2}' | while read -r f; do
    [ -f "$PROG_ROOT/$f" ] || continue
    grep -lIE "BEGIN (RSA|EC|OPENSSH|DSA) PRIVATE KEY|api[_-]?key|secret[_-]?key|password\s*=|token\s*=" "$PROG_ROOT/$f" 2>/dev/null || true
  done)"
  if [ -n "$secret_hits" ]; then
    log "-- ADVISORY: possible secret-shaped content (not a hard gate, review before staging) --"
    log "$secret_hits"
    log ""
  fi
}

log "commit-sweep scan — $(cd "$PROG_ROOT" && git rev-parse --short HEAD 2>/dev/null || echo 'no HEAD')"
log ""

for dir in projects/* modules/* games/*; do
  [ -d "$dir" ] || continue
  scan_project "$dir"
done

log "=================================================================="
log "LOOSE FILES (outside any projects/*, modules/*, games/* directory)"
log ""
log "$(git status --porcelain | grep -vE '^.. "?(projects|modules|games)/' || true)"

echo "Report written to $REPORT"
