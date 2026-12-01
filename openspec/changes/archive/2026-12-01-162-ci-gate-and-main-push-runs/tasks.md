# Tasks

## 1. One gate job reports each job of the workflow

Kind: other. Reads: `.github/workflows/image.yml`. Changes: `.github/workflows/image.yml`.

- [x] 1.1 Add the job `gate` (name `CI gate`) with re-actors/alls-green at the commit of `v1.3.0`. It needs each other job and runs with `if: always()`. It allows a skip of `push`, `verify` and `publish` only when `release` gives no version.
  - Verification: `$ actionlint`
  - Verification: `$ zizmor --offline .github/workflows`
  - Verification: on the pull request into `main`, the check `CI gate` ends with the conclusion `success`, its log lists `push`, `verify` and `publish` as skipped, and each check name that the ruleset requires reports

## 2. Each push run of main has its own concurrency group

Kind: other. Reads: `.github/workflows/image.yml`. Changes: `.github/workflows/image.yml`.

- [x] 2.1 Give a push run of `main` the group of its run id, and keep the group of the ref for each other run.
  - Verification: `$ actionlint`
  - Verification: `$ zizmor --offline .github/workflows`

## 3. The settings baseline declares the gate

Kind: other. Reads: `.copier-answers.yml`, `github/repository.yaml`. Changes: `.copier-answers.yml`, `github/repository.yaml`.

- [x] 3.1 Set the answer `required_checks` to `CI gate` with `uvx copier update --vcs-ref=:current: --defaults --data 'required_checks=CI gate'`.
  - Verification: `$ uvx check-jsonschema --schemafile https://raw.githubusercontent.com/dan-petty/github-workflows/v0.4.0/templates/github-repository.schema.json github/repository.yaml`

## 4. Documents

Kind: other. Reads: `README.md`. Changes: `README.md`.

- [x] 4.1 Describe the concurrency groups, the gate and the declared required checks in `README.md`, "CI".
  - Verification: `$ pre-commit run --all-files`

## Workflow follow-up

- Pending a person: after the merge, read the check `CI gate` of the push run of the merge commit. Give each open pull request a new head commit. When each one reports `CI gate`, set the required checks of ruleset 27755504 to `Analyze (actions)`, `CI gate`, `CodeQL` and `PR title / Semantic PR title`. Run `devops repos onboard` for this repository only after that point.
- Pending a person: after two pushes to `main` that come within 4 minutes, read the two runs of the workflow. Neither ends `cancelled`.
