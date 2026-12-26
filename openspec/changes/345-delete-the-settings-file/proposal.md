# Proposal: dan-petty/github-workflows#345

## Why

`github/repository.yaml` holds a copy of the settings of this repository on GitHub, and no tool reads it (dan-petty/github-workflows#345). `devops repos onboard` reads no settings file, and the OpenTofu root `tf/github/dan-petty` of dan-petty/homelab holds the live settings. The copy and `README.md` name 2 required checks, but the live ruleset `main` requires 8. `README.md` also says not to require `Trivy`, which the ruleset requires.

## What Changes

- `github/repository.yaml` is gone.
- `README.md` names the root that holds the ruleset `main`, and says why the list of required checks has `Analyze (actions)`, `CodeQL` and `Trivy`.
- The comment of the job `CI gate` in `.github/workflows/image.yml` names no settings file.
- The change alters no behavior that a consumer observes, so it has no spec delta and sets `skip_specs: true`.
- The change fits one pull request.

## Capabilities

None. No spec changes.

## Impact

- A change of a setting of this repository has one place: the entry `devtools` of the root in dan-petty/homelab. No setting on GitHub changes.

## Feasibility

- devops-cli 0.430.0 has no read of the file: `git grep 'github/repository\.ya\?ml' v0.430.0 -- src` in dan-petty/devops-cli prints nothing. `devops repos onboard dan-petty/devtools --plan` of that release gives the same rows with the file and without it.
- This repository has no `.copier-answers.yml`, so no update of the template writes the file again.
- `devops gh api repos/dan-petty/devtools/rulesets/27755504` lists `Analyze (actions)`, `Build, test and scan (linux/amd64)`, `Build, test and scan (linux/arm64)`, `CI gate`, `CodeQL`, `Find the release`, `PR title / Semantic PR title` and `Trivy`. The entry `devtools` of the root lists the same 8 checks.
- The app `github-advanced-security` reports the check `Trivy`. On each of the last 12 merged pull requests its conclusion was `neutral`, which GitHub accepts for a required check.

## Existing Tool Considered

OpenTofu with the GitHub provider holds the settings already. This change builds no code. It deletes the 111 lines of the copy.
