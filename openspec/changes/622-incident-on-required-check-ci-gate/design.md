# Design: #622

## Context

The `push` job of `.github/workflows/image.yml` builds each platform image again and pushes it by digest. Its `Push the image by digest` step takes 20 minutes at most and the whole `push` job takes 30 minutes at most. In the incident at `1490f11` the arm64 leg timed out in that step after 20 minutes while it was exporting the image, and the `push` job failed, which failed the required `CI gate`. The `push` job already runs the arm64 leg on `ubuntu-24.04-arm`. See `proposal.md` - Why.

## Goals / Non-Goals

**Goals:**

- Give the `Push the image by digest` step 60 minutes and the enclosing `push` job 90 minutes, so the step can use its whole timeout and the job still covers the other steps of the job.
- Keep `CI gate` failing when a `Push by digest` job fails in a run that publishes.

**Non-Goals:**

- Change the build, the pushed digests, the publish job or the `allowed-skips` list of `CI gate`.
- Change the weekly schedule or add a native runner (the arm64 leg already uses one).

## Decisions

- **Step timeout 60 minutes, job timeout 90 minutes.** The failing step timed out at 20 minutes after reaching `exporting to image`. 60 minutes gives three times the observed cap, and 90 minutes leaves 30 minutes above the step timeout for checkout, buildx setup, metadata, login, digest upload and teardown. Only the step timeout would leave the 30-minute job timeout as the effective cap.
- **Keep `CI gate` and `allowed-skips` unchanged.** `README.md` says that in a run that publishes each job must succeed, and `CI gate` reported the real failure of the publishing run. Naming `push` in `allowed-skips` unconditionally, or skipping it regardless of the release version, would let a failed image push pass the required check.

## Rejected alternatives

- **Raise only the step timeout to 60 minutes.** Rejected: the `push` job still sets `timeout-minutes: 30` at `.github/workflows/image.yml:127`, so the job would stop after 30 minutes and the step could never use 60 minutes.
- **Move the arm64 push to a native arm64 runner.** Rejected: the matrix already sets `runner: ubuntu-24.04-arm` for `linux/arm64` at `.github/workflows/image.yml:136`.
- **Add `push` to `allowed-skips` for every run.** Rejected: that would let a failed `Push by digest` job pass the required `CI gate` in a run that publishes, contrary to `README.md`.

## Risks / Trade-offs

- [A genuinely stuck push holds a runner longer before failing] → The job still has a finite 30-minute envelope above the 60-minute step, a failing push still fails `CI gate`, and the change does not alter retries or caching.
- [A run that still exceeds 60 minutes] → The failure is visible in the `push` job log and still fails `CI gate`; the post-merge scheduled run confirms the new limit is sufficient.
