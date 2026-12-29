# Proposal: #622

## Why

The required check `CI gate` failed on `main` (1490f11) because the step `Push the image by digest` of `Push by digest (linux/arm64)` timed out after 20 minutes while the image upload was stuck. The push was not slow: a normal push takes 4 to 7 minutes, and a retry of the same run pushed the image in 4.4 minutes. A longer limit would hold the release longer and still fail, so the step needs a short limit and one more try (#622).

## What Changes

- In `.github/workflows/image.yml`, set `timeout-minutes: 10` and `continue-on-error: true` on the step `Push the image by digest` (`id: push`) in the `push` job.
- Add the step `Push the image by digest again` (`id: push-again`) directly after it, with `if: ${{ steps.push.outcome == 'failure' }}`, `timeout-minutes: 10`, the same action and inputs as the first step except `pull` and `no-cache`, and no `continue-on-error`, so a second failure fails the job and `CI gate`.
- Set `DIGEST: ${{ steps.push.outputs.digest || steps.push-again.outputs.digest }}` in the step `Keep the digest for the publish job`.
- Keep `timeout-minutes: 30` on the `push` job and keep the `gate` job and its `allowed-skips` expression unchanged.
- Add the capability `image-push` to record the short step limit, the one retry, the digest fallback and the unchanged job and gate limits. The change fits one pull request.

## Capabilities

### New Capabilities

- `image-push`: the bounded push step and its one retry by digest in the image workflow.

### Modified Capabilities

None.

## Impact

- Code: `.github/workflows/image.yml` only.
- Checks: the workflow linters `actionlint`, `zizmor --offline .github/workflows` and `pre-commit run --all-files` must pass. A stuck push cannot be made on demand, so the two paths of the push step get a post-merge read of the next publishing run on `main`.
- Runs: a normal push keeps one step. A stuck push ends after 10 minutes and gets one retry of at most 10 minutes, which fits inside the 30-minute job limit. A second failure fails the job and `CI gate`.
- The `gate` job, its `allowed-skips` expression and the job names do not change.

## Feasibility

Confirmed on 2026-12-29 against the repository and the incident log of #622:

- `.github/workflows/image.yml` on this branch sets `timeout-minutes: 20` on `Push the image by digest` (`id: push`), has no retry step, reads `DIGEST: ${{ steps.push.outputs.digest }}`, sets `timeout-minutes: 30` on the `push` job, and keeps `allowed-skips: ${{ needs.release.outputs.version == '' && 'test-arm64, push, verify, publish' || '' }}` in the `gate` job.
- The incident on #622 records attempt 1 of run 52419029725 stuck at `#44 pushing layers` with no progress until the 20-minute limit, attempt 2 pushing the same image in 4.4 minutes, and 13 successful push steps in the 6 newest publishing runs taking 4.3 to 6.5 minutes. The cause of the stuck upload is outside this repository and is not known.
- `actionlint` 1.17.1, `zizmor` 1.33.1 and `pre-commit run check-yaml --all-files` exit 0 on the current workflow.
- The branch `fix/622-incident-on-required-check-ci-gate` is based on `origin/main` at commit 58e1c23 and holds only the scaffold commit of this change.

**Premise verdict:** holds

## Existing Tool Considered

The alternatives block of #622 records verdict `none` (`Tool: none found`): this is a CI incident about a stuck Docker push step, and no search result covers it. The change uses the existing `docker/build-push-action`, the GitHub Actions step keys `continue-on-error` and `if`, and the job's existing builder cache. It builds no code of its own and deletes no internal code.
