# Design

## Context

See proposal.md for the motivation. The state that shapes the approach, from `.github/workflows/image.yml` on `origin/main` at commit e226547:

- `release` outputs `version`, which is empty in every run that publishes nothing: a pull request, a push to `main`, and a manual run on a branch.
- `test` runs for each event on `ubuntu-26.04` (`linux/amd64`) through the composite action `.github/actions/test-image/action.yml`.
- `test-arm64` has the same steps on `ubuntu-26.04-arm` and `if: ${{ needs.release.outputs.version != '' }}`, so only a publishing run runs it.
- `push`, `verify` and `publish` are skipped in every run that publishes nothing, and the `gate` job allows their skip with `allowed-skips: ${{ needs.release.outputs.version == '' && 'test-arm64, push, verify, publish' || '' }}`.
- The `release` and `publish` jobs already call `gh api` with `GH_TOKEN: ${{ github.token }}`.
- The workflow lints itself: the `linux/amd64` leg of `test-image` runs `zizmor --offline .github/workflows` and `actionlint`, so a new job must satisfy both.

The output shape that the workflow reads from the GitHub REST API is documented at the files endpoint of a pull request, so the read uses no assumption of its own.

Sample source: https://docs.github.com/en/rest/pulls/pulls#list-pull-requests-files

## Goals / Non-Goals

**Goals:**

- A pull request that changes a file of the image runs the `linux/arm64` test, and `CI gate` fails when that job does not succeed.
- Every other run keeps the current cost: one extra job of about 2 minutes, and the `linux/arm64` test skipped outside the image pull requests and the publishing runs.
- The gate expression stays one expression with no job of its own.

**Non-Goals:**

- No new third-party action, no change to the image, its platforms, the `linux/amd64` test, or the jobs `push`, `verify` and `publish`.
- No change of the timeout of any job: the issue asks to measure the arm64 job before the change, and the measurement is a task, not a new limit.

## Decisions

### A job `changes` reads the file list of the pull request

A job of the workflow computes `outputs.image`, a string `true` or `false`, and every job that needs it reads it with `needs.changes.outputs.image`. A job `if` cannot read the output of a step of the same job, so the computation cannot live inside `test-arm64`.

The job runs on `ubuntu-26.04` for every event, with `timeout-minutes: 5`, `permissions: pull-requests: read` and one step of `timeout-minutes: 2`:

```yaml
  changes:
    name: Find the changed files
    runs-on: ubuntu-26.04
    timeout-minutes: 5
    permissions:
      pull-requests: read # List the files of the pull request.
    outputs:
      image: ${{ steps.files.outputs.image }}
    steps:
      - id: files
        timeout-minutes: 2
        env:
          GH_TOKEN: ${{ github.token }}
          PR: ${{ github.event.pull_request.number }}
        run: |
          if [ -z "$PR" ]; then
            echo "This run is not a pull request, so it changes no file of the image."
            echo "image=false" >> "$GITHUB_OUTPUT"
            exit 0
          fi
          files=$(gh api --paginate "repos/$GITHUB_REPOSITORY/pulls/$PR/files" \
            --jq '.[].filename')
          image=false
          while IFS= read -r file; do
            case "$file" in
              Dockerfile | .dockerignore | mise.toml | mise.lock | npm/* | python/* | test/* | \
                .github/workflows/image.yml | .github/actions/*)
                image=true
                break
                ;;
            esac
          done <<< "$files"
          echo "The pull request changes $(grep -c . <<< "$files") files; image=$image." | tee -a "$GITHUB_STEP_SUMMARY"
          echo "image=$image" >> "$GITHUB_OUTPUT"
```

The step reads every page: `gh` applies the filter `.[].filename` to each page and prints one name on each line. The step does not use `--slurp`, because `gh` refuses that flag together with `--jq`. The step has no `|| true`, so `gh api` exits non-zero on an API error and stops the step: the job fails and so does `CI gate`. That is deliberate. A default of `false` on an error would output no image change, and a broken arm64 image could merge during an API outage.

Alternatives:

- **`dorny/paths-filter` or another action that filters paths.** It adds a third-party action that the repository must pin by commit and update with Renovate, and its configuration duplicates the path list of the workflow. The workflow already reads the API with `gh`, so the `gh api` form adds no dependency. Rejected.
- **`on.pull_request.paths` in the trigger of the workflow.** A pull request that changes no file of the image would then run no workflow at all, so the required check `CI gate` of the ruleset would never report on it and the pull request could not merge. Rejected.
- **`github.event.pull_request.changed_files`, a count.** It gives no file names, so it cannot tell an image change from a documentation change. Rejected.

### The trigger paths include `.dockerignore`, the workflow and the actions

The paths of the issue are `Dockerfile`, `mise.toml`, `mise.lock`, `npm/`, `python/` and `test/`. The change adds `.dockerignore`, `.github/workflows/image.yml` and `.github/actions/*`, because an edit of each changes what the arm64 job builds and runs. The arm64 job uses the actions `test-image` and `test-stack`, and both use `scan-packages`; without them, the very change that adds the condition would not run the job it adds, and a later edit of the action would run on amd64 only. The list is the `case` patterns of the step, and `README.md` names the same paths.

Alternative: only the six paths of the issue body. A change to the workflow or to the composite action would then skip the arm64 test, so the test of the change itself could not pass its own pull request. Rejected.

### `changes` runs for every event and outputs `false` for a non-pull-request event

`test-arm64` and `gate` read the output in every run, so a `needs: changes` job that is skipped for a release event would skip its dependents too. One job that always runs and outputs `false` keeps the `needs` and the `if` of both dependents simple, and it costs about 5 seconds on the runner of the release, schedule and push runs.

Alternative: run `changes` only for `pull_request`, and give `test-arm64` an `if` with `always()`, so that a skipped dependency does not skip the job. That `if` must then repeat the release condition and the dependency status, and a mistake there would silently skip the arm64 test of a release. Rejected.

### `gate` requires the arm64 test of an image pull request and keeps allowing the other skips

```yaml
    needs: [release, changes, test, test-arm64, push, verify, publish]
    ...
          allowed-skips: ${{ needs.release.outputs.version == '' && (needs.changes.outputs.image == 'true' && 'push, verify, publish' || 'test-arm64, push, verify, publish') || '' }}
```

- A run that publishes (`version != ''`): the expression is `''`, so each job must succeed, as today.
- A pull request that changes a file of the image: `allowed-skips` is `push, verify, publish`. Those three are skipped because `version` is empty, and `test-arm64` must succeed.
- Each other run: `allowed-skips` is `test-arm64, push, verify, publish`, the current value.

`needs` of `gate` gains `changes`, as the comment of the gate requires for each new job. `needs` of `push` does not gain it: `push` runs only when `version` is not empty, and `changes` outputs `false` there.

Alternative: give `gate` a condition of its own that fails when the arm64 test was skipped for an image pull request. `re-actors/alls-green` already does that with `allowed-skips`, and a second check duplicates the list of jobs. Rejected.

### The timeout of `test-arm64` stays 30 minutes

The issue asks to measure the job before the change. The history of the runs is on GitHub, so task 1.1 reads the duration of the newest publishing runs with `devops gh` and records the longest in the pull request. If the measured job is longer than 30 minutes, then `timeout-minutes` is a value to raise in the same pull request; that is a question for the owner, recorded below, not a change of this plan.

## Risks / Trade-offs

- **The files endpoint is capped at 3000 files of one pull request.** A pull request that changes more than 3000 files would miss an image file beyond the cap, and the gate would allow the skip of `test-arm64`. → Such a pull request is not a change of this repository's workflow, and the publishing run still tests `linux/arm64`; the limit is documented in the step comment. The owner can raise it by requiring the job in the ruleset.
- **A failure of `gh api` fails the pull request check.** A rate limit or an API outage of the `pull-requests` endpoint would fail `Find the changed files` and `CI gate`, and a re-run recovers. → This is the safe direction: the alternative, a default of `false`, would let a broken arm64 change merge during an API outage.
- **A pull request of this repository adds one arm64 run per push.** → The concurrency group of the pull request ref cancels the older run, and the job runs only when a file of the image changed.
- **The checks of the repository do not run the read of the file list.** `actionlint` and `zizmor` pass with a command that `gh` refuses. → Task 2.1 runs the command against an open pull request before the push, and the first pull request run proves the job.
- **A pull request from a fork reads the API with the token of the workflow.** → The permission `pull-requests: read` is enough for a public repository, and the job checks out no code, so the run runs no code of the fork.

## Open Questions

- The measured duration of `Build, test and scan (linux/arm64)` in the newest publishing runs is recorded in the pull request. If it is close to 30 minutes, the owner decides whether `timeout-minutes` of the job rises, which is a change of this same workflow.

## Migration Plan

One pull request into `main`: the workflow and the README in one commit, then the change is archived. Nothing to undo: a revert of the commit returns the job `test-arm64` to `if: needs.release.outputs.version != ''` and the gate to its current `allowed-skips`, and the ruleset needs no edit.
