#!/usr/bin/env bash
# Runner hook (ACTIONS_RUNNER_HOOK_JOB_COMPLETED). Must never fail the job.
exec bash "$(dirname "$0")/runner-cleanup.sh" --mode hook "$@" || exit 0
