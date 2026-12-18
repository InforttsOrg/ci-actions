#!/usr/bin/env bash
# Daily safety net, run by launchd (com.infortts.runner-cleanup).
exec bash "$(dirname "$0")/runner-cleanup.sh" --mode daily "$@" || exit 0
