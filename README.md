<p align="center">
  <img src="assets/banner.jpg" alt="Infortts CI Actions" width="100%" />
</p>

<h1 align="center">Infortts CI Actions</h1>

<p align="center"><strong>Safe, idempotent composite GitHub Actions for spotless self-hosted macOS runner cleanup.</strong></p>

<!-- github-badges:start -->
[![Stars](https://img.shields.io/github/stars/InforttsOrg/ci-actions?style=flat-square&logo=github)](https://github.com/InforttsOrg/ci-actions/stargazers) [![Forks](https://img.shields.io/github/forks/InforttsOrg/ci-actions?style=flat-square&logo=github)](https://github.com/InforttsOrg/ci-actions/network/members) [![Issues](https://img.shields.io/github/issues/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions/issues) [![PRs](https://img.shields.io/github/issues-pr/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions/pulls) [![Contributors](https://img.shields.io/github/contributors/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions/graphs/contributors) [![Last Commit](https://img.shields.io/github/last-commit/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions/commits)

[![Top Language](https://img.shields.io/github/languages/top/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions) [![Repo Size](https://img.shields.io/github/repo-size/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions) [![License](https://img.shields.io/github/license/InforttsOrg/ci-actions?style=flat-square)](https://github.com/InforttsOrg/ci-actions) [![Release](https://img.shields.io/github/v/release/InforttsOrg/ci-actions?include_prereleases&style=flat-square)](https://github.com/InforttsOrg/ci-actions/releases) [![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg?style=flat-square)](https://github.com/InforttsOrg/ci-actions/pulls)

[![CI: Proof](https://github.com/InforttsOrg/ci-actions/actions/workflows/proof.yml/badge.svg)](https://github.com/InforttsOrg/ci-actions/actions/workflows/proof.yml)
<!-- github-badges:end -->

---

## Why Use This

Self-hosted macOS runners accumulate temp files, build caches, and orphaned containers fast. **`InforttsOrg/ci-actions/cleanup@v1`** keeps runners spotless without risking developer directories or breaking CI jobs.

## Highlights

- **Zero Secrets Required** — Safe to reuse across public and internal repositories.
- **Strict Safety Guardrails** — Only touches `$GITHUB_WORKSPACE` (verified under `_work/`), `$RUNNER_TEMP`, and Docker assets labelled `ci-job=$GITHUB_RUN_ID`. Explicitly refuses `~/dev`, `~/Documents`, and `~/Library`.
- **Idempotent & Non-Blocking** — Supports `dry-run` previews and never fails your workflow.

## Usage

Add as the final step of any workflow job:

```yaml
- name: Cleanup runner workspace
  if: always()
  uses: InforttsOrg/ci-actions/cleanup@v1
  with:
    docker: "true"
    extra-paths: "out"
    dry-run: "false"
```

## Contributing

Test new cleanup rules with `dry-run: "true"` first and open a focused PR.

<!-- github-insights:start -->

---

## Star History

<a href="https://star-history.com/#InforttsOrg/ci-actions&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=inforttsorg/ci-actions&type=Date&theme=dark" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=inforttsorg/ci-actions&type=Date" />
    <img alt="Star History" src="https://api.star-history.com/svg?repos=inforttsorg/ci-actions&type=Date" />
  </picture>
</a>

## Contributors & Activity

<a href="https://github.com/InforttsOrg/ci-actions/graphs/contributors">
  <img alt="Contributors" src="https://contrib.rocks/image?repo=InforttsOrg/ci-actions" />
</a>

[Pulse](https://github.com/InforttsOrg/ci-actions/pulse) · [Commit Activity](https://github.com/InforttsOrg/ci-actions/graphs/commit-activity) · [Contributors](https://github.com/InforttsOrg/ci-actions/graphs/contributors) · [Network](https://github.com/InforttsOrg/ci-actions/network) · [Issues](https://github.com/InforttsOrg/ci-actions/issues) · [Pull Requests](https://github.com/InforttsOrg/ci-actions/pulls)

<!-- github-insights:end -->
