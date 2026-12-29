# Design

## Context

See `proposal.md` "Why" for the incident. The `push` job of `.github/workflows/image.yml` builds each platform image on a native runner and pushes it by digest with `docker/build-push-action`. The job has `timeout-minutes: 30`. On 2026-12-29 the arm64 step stopped at `#44 pushing layers` and held until its 20-minute limit. Attempt 2 of the same run pushed the same image in 4.4 minutes, and 13 successful push steps in the 6 newest publishing runs took 4.3 to 6.5 minutes. The cause of the stuck upload is outside this repository and is not known.

## Goals / Non-Goals

**Goals:**

- Bound a stuck push to 10 minutes instead of 20.
- Give a failed push one retry that reuses the layers of the first try and pushes them within 10 minutes.
- Keep a second failure fatal to the `push` job and to the required check `CI gate`.
- Keep the digest of whichever push step succeeds.

**Non-Goals:**

- Diagnose or fix the stuck upload in the registry or network outside this repository.
- Change `CI gate`, its `allowed-skips`, the job names or the 30-minute `push` job timeout.
- Test the two step paths offline: a stuck push cannot be made on demand.

## Decisions

- **First step: `timeout-minutes: 10` and `continue-on-error: true` on `Push the image by digest` (`id: push`).** The short limit ends a stuck push after 10 minutes, and `continue-on-error` lets the job run the retry step while leaving `steps.push.outcome` as `failure`.
- **Retry step: `Push the image by digest again` (`id: push-again`) directly after the first step, with `if: ${{ steps.push.outcome == 'failure' }}` and `timeout-minutes: 10`.** It uses the same action and inputs as the first step except `pull` and `no-cache`, so the builder of the job reuses the layers from the first try and only pushes them. It has no `continue-on-error`, so a second failure fails the job and `CI gate`. It does not run after a successful first push.
- **Digest fallback:** `DIGEST: ${{ steps.push.outputs.digest || steps.push-again.outputs.digest }}` in `Keep the digest for the publish job`. A step that timed out writes no digest, so the expression reads the digest of the step that succeeded.
- **Keep the `push` job timeout at 30 minutes and `gate` unchanged.** Two 10-minute limits leave 10 minutes for checkout, setup, metadata, login and the remaining steps. `README.md` says each job must succeed in a run that publishes, so `CI gate` must still fail on a failed push job.
- **Rejected: raise the step limit to 60 minutes and the job limit to 90 minutes.** The incident evidence shows a stuck push, not a slow one: attempt 1 made no progress for about 16 minutes after `pushing layers`, attempt 2 took 4.4 minutes, and normal pushes take 4.3 to 6.5 minutes. A longer limit would hold a release for 60 minutes and still fail.
- **Rejected: move the arm64 push to a native arm64 runner.** The `push` job already uses `ubuntu-24.04-arm` for the arm64 leg.
- **Rejected: keep `pull` and `no-cache` in the retry step.** The retry would rebuild the image instead of pushing the layers already in the builder.
- **Rejected: add `push` to `allowed-skips`.** Then the required check would pass when the image push failed, and `README.md` says each job must succeed in a run that publishes.

## Risks / Trade-offs

- A stuck push still takes up to 10 minutes before the retry, and a second stuck push up to 10 more; the 20 minutes of push time fit inside the 30-minute job limit.
- The cause of the stuck upload remains unknown, so it can recur; the short limit and one retry bound each occurrence without hiding a persistent failure.
- If the first step fails after writing a partial digest, the `||` expression prefers it over the retry digest; the first step writes its digest only when the push completes.

## Open Questions

- The cause of the stuck upload is outside this repository and is not known. This change bounds its effect and does not investigate it.
