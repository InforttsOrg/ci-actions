#!/usr/bin/env bash
# Job-scoped cleanup for the org Mac runner. Idempotent. Never exits non-zero.
# Env: GITHUB_WORKSPACE, RUNNER_TEMP, GITHUB_RUN_ID, CLEANUP_DOCKER, CLEANUP_EXTRA, CLEANUP_DRY_RUN
# Flag: --dry-run
set -u
DRY="${CLEANUP_DRY_RUN:-false}"
[ "${1:-}" = "--dry-run" ] && DRY=true
WS="${GITHUB_WORKSPACE:-}"
RT="${RUNNER_TEMP:-}"
RUNNER_WORK_MARK="/_work/"
NAMES=(node_modules dist build .next .wrangler .turbo target Pods DerivedData .gradle .dart_tool .pnpm-store coverage)
# Never descend into or remove these even if matched by name
DENY_PREFIXES=("${HOME:-/nonexistent}/dev" "${HOME:-/nonexistent}/Documents" "${HOME:-/nonexistent}/Library")

used_kb() { df -k / | awk 'NR==2{print $3}'; }
avail() { df -h / | awk 'NR==2{print $4}'; }
log() { echo "[cleanup] $*"; }

real() { # resolve parent dir, keep final component
  local d b
  d="$(cd "$(dirname "$1")" 2>/dev/null && pwd -P)" || return 1
  b="$(basename "$1")"
  echo "$d/$b"
}

# a path is removable only if strictly inside the workspace or runner temp, and not on the denylist
safe_target() {
  local p="$1" r root
  r="$(real "$p")" || return 1
  for d in "${DENY_PREFIXES[@]}"; do
    case "$r" in "$d"|"$d"/*) return 1;; esac
  done
  for root in "$WS_REAL" "$RT_REAL"; do
    [ -n "$root" ] || continue
    case "$r" in "$root"/*) return 0;; esac
  done
  return 1
}

rm_path() {
  local p="$1" kb
  [ -e "$p" ] || [ -L "$p" ] || return 0
  if ! safe_target "$p"; then log "REFUSED (outside scope): $p"; return 0; fi
  kb="$(du -sk "$p" 2>/dev/null | awk '{print $1}')"; kb="${kb:-0}"
  if [ "$DRY" = true ]; then log "would remove $p (${kb} KB)"
  else rm -rf -- "$p" 2>/dev/null; log "removed $p (${kb} KB)"; fi
  TOTAL_KB=$((TOTAL_KB + kb))
}

TOTAL_KB=0
if [ -z "$WS" ] || [ ! -d "$WS" ]; then log "GITHUB_WORKSPACE unset or missing; nothing to do"; exit 0; fi
WS_REAL="$(cd "$WS" && pwd -P)"
case "$WS_REAL/" in
  *"$RUNNER_WORK_MARK"*) ;;
  *) log "REFUSED: workspace $WS_REAL is not under $RUNNER_WORK_MARK"; exit 0;;
esac
RT_REAL=""
if [ -n "$RT" ] && [ -d "$RT" ]; then
  RT_REAL="$(cd "$RT" && pwd -P)"
  case "$RT_REAL/" in *"$RUNNER_WORK_MARK"*) ;; *) RT_REAL="";; esac
fi

BEFORE="$(used_kb)"
log "dry-run=$DRY workspace=$WS_REAL"
log "df before: avail=$(avail)"

# build outputs (match by directory name, not descending into matches or .git)
expr_args=()
for n in "${NAMES[@]}"; do expr_args+=(-o -name "$n"); done
while IFS= read -r p; do rm_path "$p"; done < <(
  find "$WS_REAL" \( -name .git -prune \) -o \( -type d \( -name __none__ "${expr_args[@]}" \) -prune -print \) 2>/dev/null)

# extra paths (relative to workspace only)
for x in ${CLEANUP_EXTRA:-}; do
  case "$x" in /*|*..*) log "REFUSED extra path: $x"; continue;; esac
  rm_path "$WS_REAL/$x"
done

# job temp contents
if [ -n "$RT_REAL" ]; then
  while IFS= read -r p; do rm_path "$p"; done < <(find "$RT_REAL" -mindepth 1 -maxdepth 1 2>/dev/null)
fi

# docker leftovers belonging to this run only
if [ "${CLEANUP_DOCKER:-false}" = true ] && command -v docker >/dev/null 2>&1 && [ -n "${GITHUB_RUN_ID:-}" ]; then
  F="label=ci-job=$GITHUB_RUN_ID"
  if [ "$DRY" = true ]; then
    log "would remove containers/images with $F:"
    docker ps -a --filter "$F" --format '  {{.ID}} {{.Names}}' 2>/dev/null
    docker images --filter "$F" --format '  {{.ID}} {{.Repository}}:{{.Tag}}' 2>/dev/null
  else
    docker container prune -f --filter "$F" 2>&1 | sed 's/^/[cleanup] docker: /'
    docker image prune -a -f --filter "$F" 2>&1 | sed 's/^/[cleanup] docker: /'
  fi
else
  log "docker step skipped"
fi

AFTER="$(used_kb)"
log "df after: avail=$(avail)"
log "freed: removed-size=$((TOTAL_KB / 1024)) MB, df-delta=$(( (BEFORE - AFTER) / 1024 )) MB (dry-run=$DRY)"
exit 0
