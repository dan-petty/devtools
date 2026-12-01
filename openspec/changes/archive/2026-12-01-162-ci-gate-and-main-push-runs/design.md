# Design

## Context

A ruleset requires a check by its name. GitHub gives a job that its condition skips the status of a success, and it names a skipped matrix job with the expression of its name. One job that needs the other jobs and always runs gives one stable name for the whole workflow.

## Decisions

- **One job `gate`, name `CI gate`, with re-actors/alls-green.** It gets `jobs: ${{ toJSON(needs) }}` and `permissions: {}`. It needs `release`, `test`, `push`, `verify` and `publish`.
- **`if: always()`.** A failed or cancelled job must make the gate fail. A skipped gate passes a required check.
- **A skip passes only in a run that publishes nothing.** `allowed-skips` names `push`, `verify` and `publish` when the job `release` gives no version, and it is empty when the job gives one. `release` and `test` have no condition, so a skip of one of them is a failure.
- **A push run of `main` gets the group `image-<run id>`.** Such a run publishes nothing, so it needs no order: `push`, `verify` and `publish` need a release version, and the token of `test` cannot write packages. So push runs that overlap move no image tag. A pull request, a release tag, the scheduled run and a manual run keep the group `image-<ref>`, so the scheduled run and a manual run on `main`, which publish, still run one at a time.
- **No job changes its name.** The ruleset of the repository requires three of the names.
- **`required_checks` names `CI gate` only.** The template adds `PR title / Semantic PR title`. The answer is for the checks of the workflows of the repository, and the template gives each declared check the integration of GitHub Actions.
- **The live ruleset keeps `Analyze (actions)` and `CodeQL` required beside `CI gate`.** `CI gate` cannot need them, because they are not jobs of `image.yml`. The rule `code_scanning` of the same ruleset blocks a pull request on an alert of CodeQL, during an analysis and when CodeQL is not configured ([rules](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)). That list names no failed analysis, so the two checks stay required. `devops repos onboard` keeps each of them.
- **`Trivy` leaves the live ruleset.** The scan is report-only (owner decision of 2026-11-19 in #1), but the check of a code scanning tool fails on a result of severity `error`, `critical` or `high` ([pull request checks](https://docs.github.com/en/code-security/code-scanning/managing-code-scanning-alerts/triaging-code-scanning-alerts-in-pull-requests)). As a required check, `Trivy` can then block a merge for a finding that no change here can fix. The job `test` fails when the scan or the upload of its result fails, and `CI gate` reports that failure.

## Rejected alternatives

- **A step with Bash code that reads the results.** The open tool covers the need, and own code needs its own tests.
- **`if: ${{ !cancelled() }}`.** A cancelled run would skip the gate, and a skipped job passes a required check.
- **`allowed-skips: push, verify, publish` on each run.** A run that publishes would pass with a skipped `publish`.
- **One group for all push runs of `main`.** 7 of the 8 cancelled runs waited behind a push run, so this group would cancel them in the same way.
- **`queue: max`.** It runs one push at a time, so each push run waits for the run before it, and no push run needs that order. The block also sets `cancel-in-progress` for pull requests, and GitHub refuses `queue: max` with `cancel-in-progress: true`.
- **`Analyze (actions)` or `CodeQL` in `required_checks`.** The template gives each declared check the integration of GitHub Actions. The app of code scanning reports `CodeQL`, so that entry would never report. `Analyze (actions)` is a job of the CodeQL default setup, not of a workflow of the repository.
- **Only `CI gate` and the title check in the live ruleset.** The documents of the rule `code_scanning` do not say that it blocks a pull request whose CodeQL analysis failed.
- **A test that compares `needs` of `gate` with the jobs of the workflow.** `openspec/config.yaml` does not take a test that reads a value of a workflow as a proof.

## Risks

- A new job that is not in `needs` of `gate` is not required. The comment of the job and `README.md`, "CI", tell the author to add it.
- A pull request that removes a job from the workflow and from `needs` of `gate` passes the gate. With a ruleset that names each check, the missing check blocked the pull request. The diff of the workflow shows the removal to the person who merges.
- A pull request whose newest run of the workflow started before the merge has no `CI gate`. A ruleset that requires `CI gate` blocks it until it gets a new head commit. `devops repos onboard` adds `CI gate` to the live ruleset, so a run of that command before then blocks the pull request too.
- `github/repository.yaml` does not name `Analyze (actions)` and `CodeQL`. A ruleset that is made new from that file requires them only after a person adds them.
