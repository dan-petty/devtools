# Proposal: lock a tool release of any age

## Why
Renovate opens a tool update before `mise` accepts the release, `mise lock` fails, and the pull
request changes `mise.toml` but not `mise.lock` (#166). The image build then fails with "is not in
the lockfile". Renovate does not try the lock again by itself.

## What Changes
- `mise.toml` sets `minimum_release_age = "0s"` in `[settings]`, with the reason in a comment.
- The change has no spec delta and sets `skip_specs: true`: the image holds the same tools, and only
  the time at which an update can be locked changes.

## Impact
- `mise lock` takes a release as soon as it exists.
- mise no longer holds a release back for 24 hours. The hold already did not apply to an exact pin,
  such as `4.27.0`. `mise.lock` still holds the checksum of each download, and `mise install --locked`
  still refuses a tool with no locked URL.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-01 with mise 2026.11.16, the `mise.toml` and `mise.lock` of `main`, and
`github:dlvhdr/gh-dash` 4.27.0 (published 2026-11-30 20:25 UTC), with `mise lock github:dlvhdr/gh-dash`:
- The pin `4.27.0` locks with the default setting.
- The pin `v4.27.0`, as the pull request #156 holds it, fails with "refusing to install
  github:dlvhdr/gh-dash@4.27.0: minimum_release_age chose 4.27.0 by a release older than the cutoff".
- The pin `v4.27.0` locks with `minimum_release_age = "0s"`.
- `src/backend/github.rs` of mise `v2026.11.16` exempts only a version from the lockfile and a request
  that names the version exactly. No line about the cutoff differs in `v2026.12.0`.
- The [mise settings](https://mise.jdx.dev/configuration/settings.html#minimum_release_age) say that
  `24h` is the default and that `0s` turns the delay off.

## Existing Tool Considered
The mise setting `minimum_release_age` covers the need. A Renovate `extractVersion` rule that removes
the `v` would be a rule of this repository for one form of a version. The change builds nothing and
deletes no code.
