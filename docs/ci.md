# CI pipelines

Generated from `.github/workflows/` on `main`; the workflow files are the source of truth. Standards: `~/projects/docs/standards/ci-pipelines.md` and `runners.md`.

## Workflows

| File | Triggers | Notes |
|---|---|---|
| `ci.yml` | pull_request (main), push (main), workflow_dispatch | Unit tests and every workshop's dry run (RV13). |
| `image-scan.yml` | schedule, workflow_dispatch | Weekly vulnerability report for every external image the lab pins by digest |

## Jobs

| Workflow | Job | Runner | Timeout (min) |
|---|---|---|---|
| `ci.yml` | unit-tests | hosted (`ubuntu-24.04`) | 20 |
| `ci.yml` | dry-runs | hosted (`ubuntu-24.04`) | 20 |
| `ci.yml` | lint | hosted (`ubuntu-24.04`) | 10 |
| `ci.yml` | python-lint | hosted (`ubuntu-24.04`) | 5 |
| `ci.yml` | python-types | hosted (`ubuntu-24.04`) | 5 |
| `image-scan.yml` | list | hosted (`ubuntu-latest`) | 30 |
| `image-scan.yml` | scan | hosted (`ubuntu-latest`) | 30 |

## Runners

This repository is public: every job runs on GitHub-hosted runners. The homelab pools never run public repositories.

## Rules

- Every action is pinned by commit SHA (version in a comment); Dependabot keeps them current.
- Token permissions are restricted (workflow-level or per job).
- Every job has `timeout-minutes`.
- Every workflow has a `concurrency` group (PR runs cancel when superseded; publishing is never cancelled).
