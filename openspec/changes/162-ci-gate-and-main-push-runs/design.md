# Design

## Context

A ruleset requires a check by its name. GitHub gives a job that its condition skips the status of a success, and it names a skipped matrix job with the expression of its name. One job that needs the other jobs and always runs gives one stable name for the whole workflow.

## Decisions

- **One job `gate`, name `CI gate`, with re-actors/alls-green.** It gets `jobs: ${{ toJSON(needs) }}` and `permissions: {}`. It needs `release`, `test`, `push`, `verify` and `publish`.
- **`if: always()`.** A failed or cancelled job must make the gate fail. A skipped gate passes a required check.
- **A skip passes only in a run that publishes nothing.** `allowed-skips` names `push`, `verify` and `publish` when the job `release` gives no version, and it is empty when the job gives one. `release` and `test` have no condition, so a skip of one of them is a failure.
- **A push run of `main` gets the group `image-<run id>`.** Such a run publishes nothing, so it needs no order. A pull request, a release tag, the scheduled run and a manual run keep the group `image-<ref>`, so the two runs that publish from `main` still run one at a time.
- **No job changes its name.** The ruleset of the repository requires three of the names.
- **`required_checks` names `CI gate` only.** The template adds `PR title / Semantic PR title`. The rule `code_scanning` of the same ruleset blocks a pull request on an alert of CodeQL and while the analysis is in progress ([rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)). The Trivy scan is report-only, and the job `test` fails when it cannot upload the result.

## Rejected alternatives

- **A step with Bash code that reads the results.** The open tool covers the need, and own code needs its own tests.
- **`if: ${{ !cancelled() }}`.** A cancelled run would skip the gate, and a skipped job passes a required check.
- **`allowed-skips: push, verify, publish` on each run.** A run that publishes would pass with a skipped `publish`.
- **One group for all push runs of `main`.** 7 of the 8 cancelled runs waited behind a push run, so this group would cancel them in the same way.
- **`queue: max`.** It runs one push at a time, so each push run waits for the run before it, and no push run needs that order. The block also sets `cancel-in-progress` for pull requests, and GitHub refuses `queue: max` with `cancel-in-progress: true`.
- **`Analyze (actions)` or `CodeQL` in `required_checks`.** The template gives each declared check the integration of GitHub Actions. The app of code scanning reports `CodeQL`, so that entry would never report. `Analyze (actions)` is a job of the CodeQL default setup, not of a workflow of the repository.
- **A test that compares `needs` of `gate` with the jobs of the workflow.** `openspec/config.yaml` does not take a test that reads a value of a workflow as a proof.

## Risks

- A new job that is not in `needs` of `gate` is not required. The comment of the job and `README.md`, "CI", tell the author to add it.
- A pull request that removes a job from the workflow and from `needs` of `gate` passes the gate. With a ruleset that names each check, the missing check blocked the pull request. The diff of the workflow shows the removal to the person who merges.
- A pull request whose newest run of the workflow started before the merge has no `CI gate`. A ruleset that requires `CI gate` blocks it until it gets a new head commit.
