# ci-actions

<!-- github-badges:start -->
[![Stars](https://img.shields.io/github/stars/InforttsOrg/ci-actions?style=flat-square&logo=github)](https://github.com/InforttsOrg/ci-actions/stargazers) [![Forks](https://img.shields.io/github/forks/InforttsOrg/ci-actions?style=flat-square&logo=github)](https://github.com/InforttsOrg/ci-actions/network/members) [![Watchers](https://img.shields.io/github/watchers/InforttsOrg/ci-actions?style=flat-square&logo=github)](https://github.com/InforttsOrg/ci-actions/watchers) [![Issues](https://img.shields.io/github/issues/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions/issues) [![Pull Requests](https://img.shields.io/github/issues-pr/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions/pulls) [![Contributors](https://img.shields.io/github/contributors/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions/graphs/contributors)

[![Last Commit](https://img.shields.io/github/last-commit/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions/commits) [![Commit Activity](https://img.shields.io/github/commit-activity/m/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions/pulse) [![Top Language](https://img.shields.io/github/languages/top/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions) [![Repo Size](https://img.shields.io/github/repo-size/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions) [![License](https://img.shields.io/github/license/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions) [![Release](https://img.shields.io/github/v/release/InforttsOrg/ci-actions?include_prereleases&style=flat-square)](https://github.com/InforttsOrg/ci-actions/releases) [![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg?style=flat-square)](https://github.com/InforttsOrg/ci-actions/pulls)

[![CI: Proof](https://github.com/InforttsOrg/ci-actions/actions/workflows/proof.yml/badge.svg)](https://github.com/InforttsOrg/ci-actions/actions/workflows/proof.yml)
<!-- github-badges:end -->

Shared GitHub Actions for the Infortts self-hosted Mac runner. Holds no secrets.

`cleanup/` is a composite action. Use it as the last step of every job:

```yaml
- name: Cleanup
  if: always()
  uses: InforttsOrg/ci-actions/cleanup@v1
  # with: { docker: "true", extra-paths: "out", dry-run: "false" }
```

It only touches `$GITHUB_WORKSPACE` (must be under a runner `_work/` directory), `$RUNNER_TEMP`, and docker containers/images labelled `ci-job=$GITHUB_RUN_ID`. It refuses paths under `~/dev`, `~/Documents` and `~/Library`. Idempotent, supports `dry-run`, and never fails the job.

<!-- github-insights:start -->

---

## Star History

<a href="https://star-history.com/#InforttsOrg/ci-actions&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=InforttsOrg/ci-actions&type=Date&theme=dark" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=InforttsOrg/ci-actions&type=Date" />
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=InforttsOrg/ci-actions&type=Date" />
  </picture>
</a>

## Contributors & Activity

<a href="https://github.com/InforttsOrg/ci-actions/graphs/contributors">
  <img alt="Contributors" src="https://contrib.rocks/image?repo=InforttsOrg/ci-actions" />
</a>

- [Pulse & Summary](https://github.com/InforttsOrg/ci-actions/pulse) · [Commit Activity](https://github.com/InforttsOrg/ci-actions/graphs/commit-activity) · [Contributors Graph](https://github.com/InforttsOrg/ci-actions/graphs/contributors) · [Network Graph](https://github.com/InforttsOrg/ci-actions/network) · [Issues](https://github.com/InforttsOrg/ci-actions/issues) · [Pull Requests](https://github.com/InforttsOrg/ci-actions/pulls)

<!-- github-insights:end -->
