# Tasks

## 1. Delete the workflow

Kind: other. Reads: `.github/workflows/clear-status.yml`. Changes: `.github/workflows/clear-status.yml`.

- [x] 1.1 Prove that the Service removes a `status/*` label and an `owner/*` label of a closed issue. The events of #4 hold the removal of `status/new` and `owner/agent` by `devops-cli-service[bot]`.
  - Verification: `$ devops gh api repos/dan-petty/devtools/issues/4/timeline --jq '.[] | select(.event=="unlabeled") | [.created_at, .actor.login, .label.name] | @tsv'`
- [x] 1.2 Delete `.github/workflows/clear-status.yml`.
  - Verification: `$ test ! -e .github/workflows/clear-status.yml`
- [x] 1.3 Prove that the other workflows pass actionlint.
  - Verification: `$ actionlint`
- [x] 1.4 Prove that the other workflows pass zizmor.
  - Verification: `$ zizmor --offline .github/workflows`

## Workflow follow-up

- dan-petty/devops-cli#7944: no `issues` delivery reaches the Service.
- dan-petty/devops-cli#7945: a cached issue delays the clear of a closed issue.
- Pending a person: after the merge, read the events of one closed issue that held a `status/*` label and an `owner/*` label at its close. The merge closes #147, which can serve. `devops-cli-service[bot]` removes the two labels within 90 minutes of the close. If `github-actions[bot]` removes them, use a different issue. If the Service halts in that time, clear the halt first, then count the 90 minutes again. If a running Service does not remove them, revert the change.
