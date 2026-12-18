# ci-actions

Cleanup for the InforttsOrg self-hosted Mac runner. Holds no secrets.

- `cleanup/` composite action. Last step of every workflow:
  ```yaml
  - name: Cleanup
    if: always()
    uses: InforttsOrg/ci-actions/cleanup@main
    # with: { docker: "true", extra-paths: "out", dry-run: "false" }
  ```
  Only touches `$GITHUB_WORKSPACE` (must be under `/actions-runner-infortts/_work/`), `$RUNNER_TEMP`, and docker containers/images labelled `ci-job=$GITHUB_RUN_ID`.
- `runner/` runner-level scripts, installed to `/Users/admin/actions-runner-infortts/hooks/`:
  `job-completed.sh` (set as `ACTIONS_RUNNER_HOOK_JOB_COMPLETED` in the runner `.env`) and `daily-cleanup.sh` (launchd `com.infortts.runner-cleanup`, 04:30). Both accept `--dry-run`.
