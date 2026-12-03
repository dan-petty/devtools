# Proposal: drop the extractVersion rule for github tools

## Why
dan-petty/homelab#762 asks that Renovate lock a new mise release in every repository, with no rule
in each repository. The rule that #173 added to `.github/renovate.json` fixes only this repository.
The Renovate job now sets `MISE_MINIMUM_RELEASE_AGE=0s` for each command it runs, so the rule has no
use here.

## What Changes
- Remove the `extractVersion` rule for the `github:` tools of `mise.toml` from
  `.github/renovate.json`.
- Add one sentence to the `description` field: the Renovate job sets the variable, and this file
  holds no rule for it.
- The change has no spec delta and sets `skip_specs: true`: the image holds the same tools, and only
  the form of a pin that Renovate writes changes.

## Impact
- Renovate writes the release tag, such as `v4.27.0`, for a `github:` tool. mise locks it because the
  variable turns the 24-hour hold off.
- The same config of the Renovate job covers each repository, for example the `github:` pin of
  dan-petty/infra.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-03.

- The ConfigMap `renovate-config` of the cluster holds `customEnvVariables: { MISE_MINIMUM_RELEASE_AGE: '0s' }`
  (dan-petty/homelab, `k8s/renovate/values.yaml`). Renovate passes `customEnvVariables` to each
  command it runs.
- mise 2026.12.0, `mise lock --platform linux-x64`, `MISE_SAFE=1`, pin `github:utkuozdemir/pv-migrate`
  `v3.8.1` (published 2026-12-02 23:09 UTC, less than 24 hours before the test):
  - Without the variable, it fails with "refusing to install github:utkuozdemir/pv-migrate@3.8.1:
    minimum_release_age chose 3.8.1 by a release older than the cutoff".
  - With `MISE_MINIMUM_RELEASE_AGE=0s`, it writes the lock entry and exits 0.
- `renovate-config-validator --strict --no-global` of Renovate 45.6.4 accepts the edited file.
  `renovate --platform=local --dry-run=lookup` loads it and extracts the six `github:` tools.
  The lookup of versions needs a GitHub token, so the check of a real update waits for the next
  Renovate run (the second item of "Done when" of #762).

## Existing Tool Considered
The Renovate option `customEnvVariables` and the mise setting `minimum_release_age` cover the need.
The change builds nothing and deletes one rule of the config.
