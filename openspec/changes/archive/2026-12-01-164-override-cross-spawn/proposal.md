# Proposal

## Why

The advisory GHSA-ghv9-86vm-4v8m (published on 2026-12-01) covers `cross-spawn` 7.0.x. `@fission-ai/openspec` 2.2.0 pins `cross-spawn` 7.0.6, so the image installs it, and the osv-scanner gate of the job "Build, test and scan" fails on each pull request and on `main` (#164).

## What Changes

- Add the npm override `"cross-spawn": "7.1.2"` to `npm/package.json`, and write the new entry to `npm/package-lock.json`.
- The change moves one transitive package of the image and keeps the behavior of each tool. It sets `skip_specs: true`.
- The change fits one pull request.

## Feasibility

- `osv-scanner scan source --lockfile npm/package-lock.json` (2.7.1) on `main` at c693975 reports one finding: GHSA-ghv9-86vm-4v8m, `cross-spawn` 7.0.6, fixed in 7.1.0.
- The npm registry (read on 2026-12-01) holds 7.1.0, 7.1.1 and 7.1.2 in the 7.x line. 7.1.2 is the newest.
- The release notes of 7.1.1 name a second command injection flaw (GHSA-w3gc-668g-rf8f) that 7.1.0 leaves open. The release notes of 7.1.2 fix a fault that 7.1.0 added for batch files in `PATH`.
- With the override, the same scan prints "No issues found". In a clean copy, `npm ci --ignore-scripts` succeeds, `npm ls cross-spawn` prints `cross-spawn@7.1.2 overridden`, and `openspec --version` prints 2.2.0.

## Existing Tool Considered

npm `overrides` (maintained) forces the release of a transitive package, and `npm/package.json` already uses it for `style-dictionary`. The change builds no code and deletes no internal code.
