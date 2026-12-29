# Tasks

## 1. Short limit and one retry for the image push

Kind: other. Reads: `.github/workflows/image.yml`. Changes: `.github/workflows/image.yml`.

- [ ] 1.1 Set `timeout-minutes: 10` and `continue-on-error: true` on the step `Push the image by digest` (`id: push`) in the `push` job of `.github/workflows/image.yml`.
  - Verification: `$ actionlint`
  - Verification: `$ zizmor --offline .github/workflows`
  - Verification: `$ pre-commit run check-yaml --all-files`
- [ ] 1.2 Add the step `Push the image by digest again` (`id: push-again`) directly after `Push the image by digest`, with `if: ${{ steps.push.outcome == 'failure' }}`, `timeout-minutes: 10`, the same `uses` line and inputs as the first step except `pull` and `no-cache`, and no `continue-on-error`.
  - Verification: `$ actionlint`
  - Verification: `$ zizmor --offline .github/workflows`
  - Verification: `$ pre-commit run check-yaml --all-files`
- [ ] 1.3 Set `DIGEST: ${{ steps.push.outputs.digest || steps.push-again.outputs.digest }}` in the step `Keep the digest for the publish job`, and keep `timeout-minutes: 30` on the `push` job and the `gate` job with its `allowed-skips` expression unchanged.
  - Verification: `$ actionlint`
  - Verification: `$ zizmor --offline .github/workflows`
  - Verification: `$ pre-commit run --all-files`

The two paths of the push step are not tested offline: a stuck push cannot be made on demand. The post-merge read below checks the next publishing run on `main`.

## Workflow follow-up

- Pending an agent: after the merge, read the next publishing run of `image.yml` on `main` with `devops gh run list --workflow image.yml --branch main --limit 100 --json conclusion,event,createdAt`, then read its `Push by digest` jobs and `CI gate` with `devops gh run view <run-id>`; post one comment on #622 giving the result: a run created after the merge that publishes (event `schedule`, `workflow_dispatch`, or a tag `push`) with every `Push by digest` job and `CI gate` of conclusion `success`.
