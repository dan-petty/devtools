# Proposal: #651

## Why

A pull request does not test the `linux/arm64` image: the job `test-arm64` of `.github/workflows/image.yml` runs only when the run publishes a release, and the job `CI gate` of every other run allows its skip. A change that breaks `linux/arm64` therefore merges with green checks, and the release then fails after its tag exists (#651). #276 (closed by #277) took `linux/arm64` out of every pull request to trim the CI time, and the workflow still does that.

## What Changes

- Add the job `changes` to `.github/workflows/image.yml`: it lists the file names of the pull request with `gh api`, and outputs `image=true` when one of them is `Dockerfile`, `mise.toml`, `mise.lock`, a file under `npm/`, `python/` or `test/`, `.github/workflows/image.yml` or a file under `.github/actions/test-image/`. Each other event outputs `image=false`. The job needs `pull-requests: read`, lists each page of the file list, and fails when the API call fails.
- Run `test-arm64` also for a pull request that changes such a file: `needs: [release, changes]` and `if: ${{ needs.release.outputs.version != '' || needs.changes.outputs.image == 'true' }}`. A release tag, the weekly rebuild and a manual run on `main` still run it as before.
- Add `changes` to `needs` of the `gate` job and set its `allowed-skips` to `${{ needs.release.outputs.version == '' && (needs.changes.outputs.image == 'true' && 'push, verify, publish' || 'test-arm64, push, verify, publish') || '' }}`. So a pull request that changes a file of the image must pass `test-arm64`, a run that publishes still requires each job, and every other run still allows the skip of `test-arm64`, `push`, `verify` and `publish`.
- Correct the comment above the `test` job and the CI section of `README.md`: the `linux/amd64` test runs for each event, the `linux/arm64` test runs for each event that publishes a release and for a pull request that changes a file of the image, and `CI gate` requires it for that pull request.
- Add the capability `image-ci` to record the behavior of the image workflow that this change alters. The workflow, the gate and the README text are the behavior of the repository that a pull request relies on before a release, so the requirements live in a spec; each scenario names a validator command or a live check as its proof, because the workflow runs on GitHub.
- Keep the job timeout `timeout-minutes: 30` of `test-arm64`: the issue asks to measure the job first, and the measurement is a task of this change, not a new limit.
- The change fits one pull request.

## Capabilities

### New Capabilities

- `image-ci`: what the image workflow of this repository tests on each event, and what the check `CI gate` requires of a run.

### Modified Capabilities

None. No existing capability in `openspec/specs/` describes the CI workflow or the image check.

## Impact

- Code: `.github/workflows/image.yml` and `README.md`. No image layer, tool or script changes.
- Checks: `actionlint`, `zizmor --offline .github/workflows` and `pre-commit run --all-files` must pass. The run of the workflow on GitHub cannot be made offline, so the behavior of the new job on a pull request gets a live read after the merge.
- Runs: a pull request that changes a file of the image adds one job of about 2 minutes (`changes`) and the `linux/arm64` test job, which the workflow limits to 30 minutes. Every other run adds the `changes` job only.
- The job names, the required check `CI gate` and the jobs `push`, `verify` and `publish` do not change.

## Feasibility

Confirmed on 2026-12-30 against the checkout of `origin/main` at commit e226547 and the tools of the repository:

- `.github/workflows/image.yml` holds `test-arm64` with `if: ${{ needs.release.outputs.version != '' }}` (line 101), and `gate` with `allowed-skips: ${{ needs.release.outputs.version == '' && 'test-arm64, push, verify, publish' || '' }}` (line 506). So a pull request runs no `linux/arm64` test and the gate allows its skip. The premise holds.
- `README.md` line 178 says that the test job runs for each event, once for each platform, while the comment above the `test` job of the workflow says that pull requests build `linux/amd64` only. The README is already wrong, and the workflow comment says what the workflow does.
- The workflow already calls `gh api` with `GH_TOKEN: ${{ github.token }}` in the `release` and `publish` jobs (lines 56 and 359), and `test/manifests.sh` and the composite action `.github/actions/test-image/action.yml` are the files a change of the arm64 test touches.
- `actionlint` 1.17.1, `zizmor` 1.34.0 (`--offline .github/workflows`) and `pre-commit run check-yaml --all-files` exit 0 on the current workflow, so the checks that verify this change work today.
- The time of `test-arm64` is not in the repository: it is in the run history of `image.yml` on GitHub, which the implement agent reads with `devops gh` and records in task 1.1 before it edits the workflow. The job keeps `timeout-minutes: 30`, and the post-merge read checks the duration of the first pull request run that executes it.

**Premise verdict:** holds

## Existing Tool Considered

The alternatives block of #651 records the verdict `none` (`Tool: none found`), because the need is an edit to the `if` condition and the `allowed-skips` of the existing workflow `image.yml`. The change builds no tool and adds no action: the file list comes from `gh api`, which the workflow already calls with the token of the run, and the gate keeps `re-actors/alls-green`. It deletes no internal code.
