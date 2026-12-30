# Tasks

## 1. Measure the arm64 test job before the change

Kind: workflows. Reads: the run history of `.github/workflows/image.yml` on GitHub. Changes: none.

- [ ] 1.1 Read the duration of the job `Build, test and scan (linux/arm64)` in the newest runs of `image.yml` that publish a release, record the longest in the body of the pull request, and check that it is below the 30-minute limit of the job.
  - Verification: `$ devops gh api "repos/dan-petty/devtools/actions/workflows/image.yml/runs?per_page=30" -q '.workflow_runs[] | select(.event == "schedule" or .event == "workflow_dispatch" or .event == "push") | "\(.id) \(.event) \(.conclusion) \(.created_at)"'`
  - Verification: `$ devops gh api repos/dan-petty/devtools/actions/runs/<run-id>/jobs -q '.jobs[] | select(.name == "Build, test and scan (linux/arm64)") | "\(.name) \(.conclusion) \(.started_at) \(.completed_at)"'`
  - A job longer than 30 minutes is an open question for the owner of the repository in the pull request; do not raise `timeout-minutes` here.

## 2. Run the arm64 test for a pull request that changes a file of the image

Kind: workflows. Reads: `.github/workflows/image.yml`. Changes: `.github/workflows/image.yml`.

- [ ] 2.1 Add the job `changes`, named `Find the changed files`, as written in design.md: `runs-on: ubuntu-26.04`, `timeout-minutes: 5`, `permissions: pull-requests: read`, `outputs: image: ${{ steps.files.outputs.image }}`, and the step `files` that outputs `false` for an event that is not a pull request and otherwise reads `repos/$GITHUB_REPOSITORY/pulls/$PR/files` with `gh api --paginate` and the jq filter `.[].filename`. Put it directly after the `release` job.
  - Verification: `$ devops gh api --paginate repos/dan-petty/devtools/pulls/662/files --jq '.[].filename'` exits 0 and prints file names
  - Verification: `$ actionlint`
  - Verification: `$ zizmor --offline .github/workflows`
  - Verification: `$ pre-commit run check-yaml --all-files`
  - Verification: `$ grep -n 'pulls/\$PR/files' .github/workflows/image.yml` prints the endpoint line
  - Verification: `$ grep -n 'filename' .github/workflows/image.yml` prints the jq filter of the step
- [ ] 2.2 Set `needs: [release, changes]` and `if: ${{ needs.release.outputs.version != '' || needs.changes.outputs.image == 'true' }}` on the job `test-arm64`.
  - Verification: `$ actionlint`
  - Verification: `$ grep -n -A 3 '^  test-arm64:' .github/workflows/image.yml` prints the two lines
- [ ] 2.3 Add `changes` to `needs` of the job `gate` and set its `allowed-skips` to `${{ needs.release.outputs.version == '' && (needs.changes.outputs.image == 'true' && 'push, verify, publish' || 'test-arm64, push, verify, publish') || '' }}`.
  - Verification: `$ actionlint`
  - Verification: `$ grep -n 'allowed-skips' .github/workflows/image.yml` prints the expression with `push, verify, publish` in both branches
- [ ] 2.4 Rewrite the comment above the job `test` so that it states that a pull request which changes a file of the image runs both platforms, and that each other run that publishes nothing runs `linux/amd64` only.
  - Verification: `$ zizmor --offline .github/workflows`
  - Verification: `$ pre-commit run --all-files`

## 3. State the arm64 condition in the README

Kind: documents. Reads: `README.md`. Changes: `README.md`.

- [ ] 3.1 Replace the sentence `The test job runs for each event, once for each platform, on a runner of that architecture.` in the section `CI` with the two platforms: `Build, test and scan (linux/amd64)` runs for each event; `Build, test and scan (linux/arm64)` runs for each event that publishes a release and for a pull request that changes `Dockerfile`, `mise.toml`, `mise.lock`, a file under `npm/`, `python/` or `test/`, `.github/workflows/image.yml` or a file under `.github/actions/test-image/`; each runs on a runner of its architecture. Name the job `Find the changed files` and its output in the list of jobs that follow the `release` job.
  - Verification: `$ pre-commit run --all-files`
  - Verification: `$ grep -n 'linux/arm64' README.md` prints the new sentence and the existing platform lines
- [ ] 3.2 Amend the paragraph about the check `CI gate` so that it states that a pull request which changes a file of the image must pass the `linux/arm64` test, and that each other run which publishes nothing passes with the push, verify and publish jobs skipped.
  - Verification: `$ pre-commit run trailing-whitespace --all-files`
  - Verification: `$ grep -n 'allowed-skips' README.md` prints the paragraph

## Workflow follow-up

- Pending an agent: after the merge, read the first run of `image.yml` of a pull request that changes a file of the image, the pull request of this change itself, with `devops gh api "repos/dan-petty/devtools/actions/workflows/image.yml/runs?event=pull_request&per_page=10" -q '.workflow_runs[] | "\(.id) \(.head_branch) \(.conclusion)"'`, then its jobs with `devops gh api repos/dan-petty/devtools/actions/runs/<run-id>/jobs -q '.jobs[] | "\(.name) \(.conclusion) \(.started_at) \(.completed_at)"'`; post one comment on #651 giving the result: the job `Find the changed files` of the conclusion `success`, the job `Build, test and scan (linux/arm64)` not skipped and of the conclusion `success`, `CI gate` of the conclusion `success`, and the duration of the arm64 job below 30 minutes.
- Pending an agent: after the merge, read the first run of `image.yml` of a pull request that changes no file of the image, such as a pull request that changes only `openspec/`, with `devops gh api "repos/dan-petty/devtools/actions/workflows/image.yml/runs?event=pull_request&per_page=10" -q '.workflow_runs[] | "\(.id) \(.head_branch) \(.conclusion)"'` and then its jobs as above; post one comment on #651 giving the result: the job `Build, test and scan (linux/arm64)` skipped and `CI gate` of the conclusion `success`.
- Pending an agent: after the merge, read the next run of `image.yml` that publishes a release, from a tag `vX.Y.Z` or the weekly rebuild, with `devops gh api "repos/dan-petty/devtools/actions/workflows/image.yml/runs?per_page=30" -q '.workflow_runs[] | select(.event == "schedule" or .event == "push") | "\(.id) \(.event) \(.conclusion) \(.created_at)"'` and its jobs as above; post one comment on #651 giving the result: the job `Build, test and scan (linux/arm64)` not skipped and of the conclusion `success`, and `CI gate` of the conclusion `success`.
