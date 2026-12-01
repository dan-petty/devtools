# Proposal: #162

## Why

`.github/workflows/image.yml` gives no one check that a ruleset can require, and a push to `main` can lose its run (#162).

- The ruleset `main` of the repository requires jobs of the workflow by their own names: `Find the release`, `Build, test and scan (linux/amd64)` and `Build, test and scan (linux/arm64)`. A changed job name or matrix value leaves a required check that no job reports. A job that the list does not name is not required.
- `github/repository.yaml` declares only `PR title / Semantic PR title` as a required check.
- A push to `main` shares the concurrency group `image-refs/heads/main` with the scheduled run and with each other push to `main`. GitHub keeps one waiting run in a group, so a newer run cancels it, and its commit gets no check of the workflow.

## What Changes

- Add the job `gate`, with the check name `CI gate`, to `.github/workflows/image.yml`. It needs each other job of the workflow, runs with `if: always()`, has no permission, and judges the results with re-actors/alls-green. The jobs `push`, `verify` and `publish` can be skipped only in a run that publishes nothing.
- Give each push run of `main` a concurrency group of its own. Each other run keeps the group of its ref.
- Set the Copier answer `required_checks` to `CI gate`. Copier then writes `CI gate` into the ruleset `main` of `github/repository.yaml`.
- `README.md`, "CI", describes the groups, the gate and the declared required checks.
- Carry no spec delta: the repository holds no living spec, and the change alters a CI workflow, the declared settings and a document.
- The change fits one pull request. The two parts change one workflow for one result, a check for each commit, and #162 asks for both.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Code: `.github/workflows/image.yml`, `.copier-answers.yml` and `github/repository.yaml`.
- Documents: `README.md`.
- Checks: `CI gate` is new. No job name changes, so each check that the ruleset requires today still reports, and the change needs no ruleset step before it merges.
- Ruleset: a change of `github/repository.yaml` changes no live setting. `devops repos onboard` adds a declared check and keeps each live one, so a person removes the three job names and `Trivy`, and keeps `Analyze (actions)` and `CodeQL` beside `CI gate` and the title check ("Workflow follow-up" of the tasks).
- Runs: each run of the workflow gets one more short job. A cancelled run also runs it, and it fails on the commit of that run. Push runs of `main` can run at the same time.
- Trivy databases: two runs on `main` can save the same cache key. `actions/cache` reports the second reservation as information, and the step does not fail.
- Code scanning: a slow push run of an older commit can upload its Trivy SARIF after the run of a newer commit. The scan is report-only.

## Feasibility

Confirmed on 2026-12-01:

- `GET /repos/dan-petty/devtools/rulesets/27755504` gives seven required checks: `Analyze (actions)`, `Build, test and scan (linux/amd64)`, `Build, test and scan (linux/arm64)`, `CodeQL`, `Find the release`, `PR title / Semantic PR title` and `Trivy`.
- `GET /repos/dan-petty/devtools/actions/workflows/image.yml/runs?branch=main` gave 120 push runs from 2026-11-19 to 2026-12-01. 8 ended `cancelled`, each with 0 jobs. 7 waited behind a push run, and a newer push run replaced each of them. Run 45111947635 waited behind the scheduled run 45111852926, and a newer push run replaced it.
- GitHub documents that a group with the default `queue: single` holds at most one waiting run, and that a newer run cancels it ([concurrency](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-workflow-concurrency)).
- GitHub documents that a job that its condition skips reports a success ([required status checks](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/collaborating-on-repositories-with-code-quality-features/troubleshooting-required-status-checks)). So the gate must also run after a failure.
- A skipped matrix job reports its name with the expression: commit `e78bceca` of the pull request #161 has the check `Push by digest (${{ matrix.platform }})`. So a ruleset cannot require a leg of `push` or `verify` on a run that publishes nothing.
- The job `release` gives no version for a push to `main`, and `push`, `verify` and `publish` need a version. So such a run publishes nothing.
- GitHub documents three cases in which the rule `code_scanning` blocks a merge: an alert of a set severity, an analysis in progress, and a tool that is not configured ([rules](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)).
- Check runs of commit `e78bceca`: the app of GitHub Actions (15368) reports `Analyze (actions)`, and the app of code scanning (57789) reports `CodeQL` and `Trivy`.
- The tag `v1.3.0` of [re-actors/alls-green](https://github.com/re-actors/alls-green) is the commit b5b5b37504aa4183270bd3d855c52a67f212be35. At that commit, `action.yml` runs one Python module of the action with `python` and calls no other action. With the default `allowed-failures`, which is empty, `src/job_outcome.py` accepts `success` for each job, and `skipped` only for a job of `allowed-skips`.
- The runner image `ubuntu-26.04` has the package `python-is-python3` ([image readme](https://github.com/actions/runner-images/blob/main/images/ubuntu/Ubuntu2604-Readme.md)), so the command `python` exists.
- A local run of the module of that commit gave the expected exit code in 2048 of 2048 cases: each result (success, failure, cancel and skip) of each of the five needed jobs, in a run that publishes and in a run that publishes nothing. Each run set `allowed-skips` to the value that the expression of the workflow gives for its run type.

## Existing Tool Considered

re-actors/alls-green (BSD-3-Clause, v1.3.0 of 2026-08-22) covers the gate: it fails when a needed job failed or was cancelled, and it accepts named skips. The concurrency groups of GitHub Actions cover the push runs, and Copier writes the declared check. The change builds no code of its own and deletes no code.
