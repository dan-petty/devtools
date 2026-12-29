# Tasks

## 1. Raise the push timeouts

Kind: workflows. Changes: `.github/workflows/image.yml`.

- [ ] 1.1 Set `timeout-minutes: 60` on the `Push the image by digest` step of the `push` job.
  - Verification: `$ grep -n -A3 'name: Push the image by digest' .github/workflows/image.yml` prints `timeout-minutes: 60`.
- [ ] 1.2 Set `timeout-minutes: 90` on the `push` job.
  - Verification: `$ grep -n -A12 '^  push:' .github/workflows/image.yml` prints `timeout-minutes: 90` in the `push` job.
- [ ] 1.3 Check that the workflow YAML still parses.
  - Verification: `$ pre-commit run check-yaml --all-files` exits 0.

## Workflow follow-up

- Pending an agent: after the merge, wait for the next weekly scheduled run of `image.yml` on `main` (cron `17 4 * * 1`), then run `devops gh run list --workflow image.yml --branch main --limit 100 --json conclusion,event,createdAt` and post in one comment whether a run with `event` `schedule` and `conclusion` `success` was created after the merge (latest start 90 days after the merge).
