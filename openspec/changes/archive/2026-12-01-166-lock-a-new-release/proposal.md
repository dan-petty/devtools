# Proposal: lock a tool release of any age

## Why
Renovate opens a tool update before `mise` accepts the release, `mise lock` fails, and the pull
request changes `mise.toml` but not `mise.lock` (#166). The image build then fails with "is not in
the lockfile". Renovate does not try the lock again by itself.

## What Changes
- A rule of `.github/renovate.json` sets `extractVersion` for each `github:` tool of `mise.toml`, so
  Renovate writes the exact pin, such as `4.27.0`, and not the release tag `v4.27.0`.
- The change has no spec delta and sets `skip_specs: true`: the image holds the same tools, and only
  the form of a pin that Renovate writes changes.

## Impact
- `mise lock` takes the release of a Renovate update as soon as it exists.
- mise holds no release back for an exact pin, so no new release of a tool of `mise.toml` waits for
  24 hours. `mise.lock` still holds the checksum of each download, and `mise install --locked` still
  refuses a tool with no locked URL.
- A pin that a person writes with a `v` still waits for 24 hours, until Renovate writes the next one.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-01 with the `mise.toml` and `mise.lock` of `main`.

mise 2026.11.16, `mise lock`, with `github:dlvhdr/gh-dash` 4.27.0 (published 2026-11-30 20:25 UTC):
- The pin `v4.27.0`, as the pull request #156 held it, fails with "refusing to install
  github:dlvhdr/gh-dash@4.27.0: minimum_release_age chose 4.27.0 by a release older than the cutoff".
- The pin `4.27.0` locks, also with `MISE_SAFE=1`. `trivy` 0.77.0 (published 2026-12-01 10:54 UTC)
  locks in the same command, and `mise install --locked` installs both.
- With `MISE_SAFE=1`, the pin `v4.27.0` fails also when `mise.toml` sets
  `minimum_release_age = "0s"` in `[settings]`. The setting
  [`safe`](https://mise.jdx.dev/configuration/settings.html#safe) ignores each project `[settings]`.
  Its text is the same in mise `v2026.12.0`.

Renovate 45.6.4:
- The mise manager runs `mise lock` with `MISE_SAFE=1` unless the global option
  `allowedUnsafeExecutions` holds `mise`. The default is empty
  (`lib/modules/manager/mise/artifacts.ts`).
- A lookup with `--platform=local --dry-run=lookup` and fixed release lists writes `v4.27.0` for the
  pin `4.26.3` without the rule, and `4.27.0` with it. With the rule, each of the five `github:`
  tools gets a version without a `v`, also `tuicr` from its pin `v0.30.0`. The rule matches no
  tool with a different name, such as `trivy`.

## Existing Tool Considered
The Renovate option `extractVersion` and the exact pin of mise cover the need. The variable
`MISE_MINIMUM_RELEASE_AGE` also turns the hold off in safe mode, but only the global config of the
Renovate installation can give it to `mise`, and this repository does not hold that config. The
change builds nothing and deletes no code.
