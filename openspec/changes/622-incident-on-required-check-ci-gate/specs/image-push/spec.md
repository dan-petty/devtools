# Spec Delta

## Purpose

The push of each platform image by digest in the `Image` workflow, its time limit, its one retry after a stuck upload, the digest that the publish job reads, and the unchanged job limit and required check gate.

## ADDED Requirements

### Requirement: Push step has a short limit and tolerates a failure

The step `Push the image by digest` (`id: push`) in the `push` job of `.github/workflows/image.yml` SHALL set `timeout-minutes: 10` and `continue-on-error: true`, so that a stuck upload ends after 10 minutes and the job can run one retry.

#### Scenario: The workflow linters accept the first push step

- **WHEN** an agent runs `actionlint`, `zizmor --offline .github/workflows` and `pre-commit run --all-files` at the repository root
- **THEN** each command exits 0, and the workflow defines the step `Push the image by digest` with `timeout-minutes: 10` and `continue-on-error: true`

### Requirement: One retry reuses the builder layers

The workflow SHALL add the step `Push the image by digest again` (`id: push-again`) directly after `Push the image by digest`, with `if: ${{ steps.push.outcome == 'failure' }}`, `timeout-minutes: 10`, the same action and inputs as the first step except `pull` and `no-cache`, and no `continue-on-error`, so that it runs only after a failed first push, reuses the layers of the job's builder, and makes a second failure fail the job.

#### Scenario: The workflow linters accept the retry step

- **WHEN** an agent runs `actionlint`, `zizmor --offline .github/workflows` and `pre-commit run --all-files` at the repository root
- **THEN** each command exits 0, and the workflow defines the step `Push the image by digest again` with `if: ${{ steps.push.outcome == 'failure' }}`, `timeout-minutes: 10`, the same action as the first push step, no `pull` or `no-cache` input, and no `continue-on-error`

### Requirement: The digest comes from the push step that succeeded

The step `Keep the digest for the publish job` in `.github/workflows/image.yml` SHALL set `DIGEST` to `${{ steps.push.outputs.digest || steps.push-again.outputs.digest }}`, so that the publish job receives the digest of whichever push step succeeded.

#### Scenario: The workflow linters accept the digest fallback

- **WHEN** an agent runs `actionlint`, `zizmor --offline .github/workflows` and `pre-commit run --all-files` at the repository root
- **THEN** each command exits 0, and `Keep the digest for the publish job` sets `DIGEST` to the digest of the first push step or the retry step

### Requirement: The job limit and the gate stay unchanged

The `push` job of `.github/workflows/image.yml` SHALL keep `timeout-minutes: 30`, and the `gate` job SHALL keep its `allowed-skips` expression unchanged, so that a second push failure still fails the required check `CI gate` in a run that publishes.

#### Scenario: The workflow linters accept the unchanged limits

- **WHEN** an agent runs `actionlint`, `zizmor --offline .github/workflows` and `pre-commit run --all-files` at the repository root
- **THEN** each command exits 0, the `push` job keeps `timeout-minutes: 30`, and the `gate` job keeps its `allowed-skips` expression

### Requirement: The next publishing run on main succeeds

After the merge, the next publishing run of `.github/workflows/image.yml` on `main` SHALL pass both `Push by digest` jobs and the `CI gate` check.

#### Scenario: The next scheduled run on main after the merge succeeds

- **WHEN** an agent runs `devops gh run list --workflow image.yml --branch main --limit 100 --json conclusion,event,createdAt` and then `devops gh run view <run-id>` on the next run created after the merge that publishes (`event` `schedule`, `workflow_dispatch`, or a tag `push`)
- **THEN** the run is created after the merge, its `Push by digest` jobs and `CI gate` have conclusion `success`, and its overall conclusion is `success`
