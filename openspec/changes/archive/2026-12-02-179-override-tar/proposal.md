# Proposal

## Why

The advisory GHSA-25mm-r35j-6hgm (published on 2026-12-01) covers `tar` 7.5.24. The package `skills` of `@fission-ai/openspec` 2.2.0 asks for `tar` `^7.5.22`, so the image installs 7.5.24, and the osv-scanner gate of the job "Build, test and scan" fails on each pull request (#179).

## What Changes

- Add the npm override `"tar": "8.0.4"` to `npm/package.json`, and write the new entry to `npm/package-lock.json`. The lock file also loses the four packages that only `tar` 7 needed.
- The change moves one transitive package of the image and keeps the behavior of each tool. It sets `skip_specs: true`.
- The change fits one pull request.

## Feasibility

- `osv-scanner scan source --lockfile npm/package-lock.json` (2.7.1) on `main` at 7b2b60a reports one finding: GHSA-25mm-r35j-6hgm, `tar` 7.5.24, fixed in 8.0.0.
- With the override, the same scan prints "No issues found". In a clean copy, `npm ci --ignore-scripts` succeeds, `npm ls tar` prints `tar@8.0.4 overridden`, and `openspec --version` prints 2.2.0.
- dan-petty/devops-cli made the same override in its pull request #8063.

## Existing Tool Considered

npm `overrides` (maintained) forces the release of a transitive package, and `npm/package.json` already uses it for `cross-spawn` and `style-dictionary`. The change builds no code and deletes no internal code.
