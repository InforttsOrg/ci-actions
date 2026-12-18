#!/usr/bin/env bash
# Runner-level cleanup for /Users/admin/actions-runner-infortts. Idempotent, dry-run capable.
# Usage: runner-cleanup.sh --mode hook|daily [--dry-run]
# hook : after a job, empty that job's _work/<repo> dir + _temp, then trim caches over their caps.
# daily: same cache trimming, plus empty idle _work dirs (only when no job is running).
# Always exits 0 so cleanup never fails a job.
set -u
MODE=hook; DRY=false
while [ $# -gt 0 ]; do
  case "$1" in
    --mode) MODE="${2:-hook}"; shift;;
    --dry-run) DRY=true;;
  esac; shift
done
[ "${CLEANUP_DRY_RUN:-}" = true ] && DRY=true

# ---- thresholds ----
NPM_CAP_MB=2048; YARN_CAP_MB=2048; PNPM_CAP_MB=4096
TMP_DAYS=3; CACHE_DAYS=7; DERIVED_DAYS=7; DIAG_DAYS=14
# ---- fixed locations ----
HOME_DIR=/Users/admin
RUNNER_DIR=/Users/admin/actions-runner-infortts
WORK="$RUNNER_DIR/_work"
LOG="$RUNNER_DIR/_diag/cleanup-hook.log"
# only these roots may ever be deleted from
ALLOW=("$WORK" "$RUNNER_DIR/_diag" "$HOME_DIR/.npm/_cacache" "$HOME_DIR/Library/Caches/Yarn" "$HOME_DIR/.cache"
       "$HOME_DIR/Library/Developer/Xcode/DerivedData" "$HOME_DIR/Library/pnpm/store" "$HOME_DIR/Library/Caches/pnpm"
       /tmp /private/tmp /var/folders /private/var/folders)
# never delete in or above these
DENY=("$HOME_DIR/dev" "$HOME_DIR/Documents" "$HOME_DIR/Library/Application Support" "$HOME_DIR/Library/Containers"
      "$HOME_DIR/Library/Preferences" "$HOME_DIR/Library/Keychains" "$HOME_DIR/Desktop" "$HOME_DIR/Downloads" "$HOME_DIR/.ssh"
      "$HOME_DIR/.agents" "$HOME_DIR/.kiro" "$HOME_DIR/.config" "$HOME_DIR/Obsidian" "$HOME_DIR/.obsidian"
      /Users/admin/actions-runner-artits /Users/admin/actions-runner-vendor /Users/admin/actions-runner-waptia
      /Users/admin/actions-runner-client /Users/admin/actions-runner-courtpulse /Users/admin/actions-runner-naibooking)
# ~/.cache children owned by the user's tools, not build caches
CACHE_KEEP=(huggingface torch whichllm cactus n8n opencode firebase gh codebase-memory-mcp pydantic-ai)

mkdir -p "$RUNNER_DIR/_diag" 2>/dev/null
log() { local m; m="$(date '+%F %T') [$MODE${DRY:+}] $*"; echo "$m"; echo "$m" >> "$LOG" 2>/dev/null; }
used_kb() { df -k / | awk 'NR==2{print $3}'; }
avail() { df -h / | awk 'NR==2{print $4}'; }
TOTAL_KB=0

real() { local d; d="$(cd "$(dirname "$1")" 2>/dev/null && pwd -P)" || return 1; echo "$d/$(basename "$1")"; }
is_obsidian() { case "$1" in *[Oo]bsidian*|*/Google/Chrome*|*/Chromium*) return 0;; esac; return 1; }

safe_target() {
  local r a d; r="$(real "$1")" || return 1
  [ -n "$r" ] && [ "$r" != / ] || return 1
  is_obsidian "$r" && return 1
  for d in "${DENY[@]}"; do
    case "$r" in "$d"|"$d"/*) return 1;; esac
    case "$d" in "$r"/*) return 1;; esac   # r is an ancestor of a protected dir
  done
  for a in "${ALLOW[@]}"; do
    case "$r" in "$a"/*) return 0;; esac    # strictly inside an allowed root
  done
  return 1
}

rm_path() {
  local p="$1" kb
  [ -e "$p" ] || [ -L "$p" ] || return 0
  if ! safe_target "$p"; then log "REFUSED (outside allowed scope): $p"; return 0; fi
  kb="$(du -sk "$p" 2>/dev/null | awk '{print $1}')"; kb="${kb:-0}"
  if [ "$DRY" = true ]; then log "would remove $p (${kb} KB)"
  else rm -rf -- "$p" 2>/dev/null; log "removed $p (${kb} KB)"; fi
  TOTAL_KB=$((TOTAL_KB + kb))
}

size_mb() { [ -d "$1" ] && du -sm "$1" 2>/dev/null | awk '{print $1}' || echo 0; }

job_running() { pgrep -f "Runner.Worker" >/dev/null 2>&1; }

clean_workdir_contents() { # remove children of a _work/<repo> dir
  local d="$1" p
  [ -d "$d" ] || return 0
  while IFS= read -r p; do rm_path "$p"; done < <(find "$d" -mindepth 1 -maxdepth 1 2>/dev/null)
}

clean_job() {
  local ws="${GITHUB_WORKSPACE:-}" repo_dir
  if [ -n "$ws" ] && [ -d "$ws" ]; then
    repo_dir="$(cd "$ws/.." && pwd -P)"
    case "$repo_dir" in
      "$WORK"/*) case "$(basename "$repo_dir")" in _tool|_actions|_temp|_PipelineMapping) ;; *) clean_workdir_contents "$repo_dir";; esac;;
      *) log "REFUSED: workspace $ws not under $WORK";;
    esac
  else
    log "no GITHUB_WORKSPACE; skipping job dir"
  fi
  [ -d "$WORK/_temp" ] && clean_workdir_contents "$WORK/_temp"
}

clean_idle_work() { # daily only
  local d
  if job_running; then log "runner job active; skipping _work sweep"; return 0; fi
  for d in "$WORK"/*/; do
    d="${d%/}"
    case "$(basename "$d")" in _tool|_actions|_PipelineMapping|_temp) continue;; esac
    clean_workdir_contents "$d"
  done
  [ -d "$WORK/_temp" ] && clean_workdir_contents "$WORK/_temp"
}

trim_old() { # trim_old <dir> <days> [keep-names...]  : children older than N days
  local dir="$1" days="$2" p n k skip; shift 2
  [ -d "$dir" ] || return 0
  while IFS= read -r p; do
    n="$(basename "$p")"; skip=false
    for k in "$@"; do [ "$n" = "$k" ] && skip=true; done
    $skip || rm_path "$p"
  done < <(find "$dir" -mindepth 1 -maxdepth 1 -mtime +"$days" 2>/dev/null)
}

trim_caches() {
  local mb
  mb="$(size_mb "$HOME_DIR/.npm/_cacache")"
  if [ "$mb" -gt "$NPM_CAP_MB" ]; then log "npm cache ${mb}MB > ${NPM_CAP_MB}MB"; rm_path "$HOME_DIR/.npm/_cacache/content-v2"; rm_path "$HOME_DIR/.npm/_cacache/index-v5"; fi
  mb="$(size_mb "$HOME_DIR/Library/Caches/Yarn")"
  if [ "$mb" -gt "$YARN_CAP_MB" ]; then log "yarn cache ${mb}MB > ${YARN_CAP_MB}MB"; clean_workdir_contents "$HOME_DIR/Library/Caches/Yarn"; fi
  mb=0
  for s in "$HOME_DIR/Library/pnpm/store" "$HOME_DIR/Library/Caches/pnpm"; do mb=$((mb + $(size_mb "$s"))); done
  if [ "$mb" -gt "$PNPM_CAP_MB" ]; then
    log "pnpm store ${mb}MB > ${PNPM_CAP_MB}MB"
    if [ "$DRY" = true ]; then log "would run: pnpm store prune"; else command -v pnpm >/dev/null 2>&1 && pnpm store prune 2>&1 | sed 's/^/  pnpm: /' | while IFS= read -r l; do log "$l"; done; fi
  fi
  trim_old "$HOME_DIR/.cache" "$CACHE_DAYS" "${CACHE_KEEP[@]}"
  trim_old "$HOME_DIR/Library/Developer/Xcode/DerivedData" "$DERIVED_DAYS"
  local t p n
  for t in /tmp /var/folders/*/*/T; do
    [ -d "$t" ] || continue
    while IFS= read -r p; do
      n="$(basename "$p")"
      case "$n" in TemporaryItems|com.apple.*|*.sock|*.lock|.*|powerlog|cvmsCodeSignObjects|agent-browser-*|clr-debug-pipe-*) continue;; esac
      [ -S "$p" ] && continue
      rm_path "$p"
    done < <(find "$t" -mindepth 1 -maxdepth 1 -user "$(id -un)" -mtime +"$TMP_DAYS" 2>/dev/null)
  done
  if [ -d "$RUNNER_DIR/_diag" ]; then
    while IFS= read -r p; do rm_path "$p"; done < <(find "$RUNNER_DIR/_diag" -maxdepth 1 -type f \( -name '*.log' \) ! -name cleanup-hook.log -mtime +"$DIAG_DAYS" 2>/dev/null)
  fi
}

BEFORE="$(used_kb)"
log "start dry-run=$DRY host-free=$(avail)"
log "_work size before: $(size_mb "$WORK")MB"
clean_job
[ "$MODE" = daily ] && clean_idle_work
trim_caches
AFTER="$(used_kb)"
log "_work size after: $(size_mb "$WORK")MB"
log "done host-free=$(avail) removed-size=$((TOTAL_KB / 1024))MB df-delta=$(( (BEFORE - AFTER) / 1024 ))MB"
exit 0
