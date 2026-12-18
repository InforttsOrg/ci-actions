# ci-actions

Shared GitHub Actions for the Infortts self-hosted Mac runner. Holds no secrets.

`cleanup/` is a composite action. Use it as the last step of every job:

```yaml
- name: Cleanup
  if: always()
  uses: InforttsOrg/ci-actions/cleanup@v1
  # with: { docker: "true", extra-paths: "out", dry-run: "false" }
```

It only touches `$GITHUB_WORKSPACE` (must be under a runner `_work/` directory), `$RUNNER_TEMP`, and docker containers/images labelled `ci-job=$GITHUB_RUN_ID`. It refuses paths under `~/dev`, `~/Documents` and `~/Library`. Idempotent, supports `dry-run`, and never fails the job.
