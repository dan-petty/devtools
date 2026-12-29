# Proposal: #622

## Why

The required check `CI gate` failed on `main` at commit `1490f11` because the `Push by digest (linux/arm64)` job hit the 20-minute timeout of its `Push the image by digest` step while it was setting up packages and exporting the image. The `push` job has a 30-minute timeout, so `CI gate` reported the real failure of a publishing run (#622).

## What Changes

- `.github/workflows/image.yml`: raise `timeout-minutes` on the `Push the image by digest` step in the `push` job from `20` to `60`.
- `.github/workflows/image.yml`: raise `timeout-minutes` on the `push` job from `30` to `90`, so the job does not stop before the step can use its 60 minutes.
- Keep `CI gate` and its `allowed-skips` unchanged: in a run that publishes, a failed `Push by digest` job must still fail the required check.
- The change alters no behavior that a consumer observes: it changes only CI timeouts and not the image, its tags or the gate logic, so it has no spec delta and sets `skip_specs: true`.
- The change fits one pull request.

## Capabilities

None. No spec changes.

## Impact

- Workflow: `.github/workflows/image.yml` (two timeout values).
- The image, the published digests, the release and publish jobs, and `CI gate` behavior are unchanged.

## Feasibility

**Premise verdict:** holds

- In the checkout at commit `2e07fb0`, `grep -n -A3 'name: Push the image by digest' .github/workflows/image.yml` prints `.github/workflows/image.yml:179: timeout-minutes: 20`, and `grep -n -A6 '^  push:' .github/workflows/image.yml` prints `.github/workflows/image.yml:127: timeout-minutes: 30` in the `push` job.
- The issue timeline shows the `Push by digest (linux/arm64)` job of commit `1490f11` failing with `The action 'Push the image by digest' has timed out after 20 minutes.`, and `CI gate` failing with `push` required to succeed.
- `pre-commit` 4.7.0 runs `pre-commit run check-yaml --all-files` successfully on the workflow before the change.
- The `push` job already runs the arm64 leg on `ubuntu-24.04-arm` (`.github/workflows/image.yml:136`), and `CI gate` already has `push` in `needs` (`.github/workflows/image.yml:480`) with `allowed-skips` naming `push` only when `version == ''` (`.github/workflows/image.yml:490`), which matches `README.md`.

## Existing Tool Considered

GitHub Actions timeouts are built into the workflow syntax already used by `.github/workflows/image.yml`; no additional tool or library is needed. The change builds no code and deletes none.
