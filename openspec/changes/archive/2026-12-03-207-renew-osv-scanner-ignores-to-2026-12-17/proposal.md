# Proposal

## Why

The 6 dated ignores of `python/osv-scanner.toml` expired on 2026-12-03 00:00 UTC, so the osv-scanner gate of the job "Build, test and scan" fails on each pull request and on the next push to `main` (#207). No released semgrep allows the fixed versions of mcp and wcmatch. The 14-day limit of the rule "A Finding with No Fix" is used up, so the owner decided on 2026-12-03 to renew the exception for 14 more days.

## What Changes

- Set `effectiveUntil = 2026-12-17T00:00:00Z` on the 6 ignores of `python/osv-scanner.toml`.
- Bump semgrep from 1.187.0 to 1.188.0 in `python/semgrep.in` and `python/semgrep.txt`. The release requires `opentelemetry-api~=1.45.2`, which holds the fix, so the 2 ignores of opentelemetry-api end.
- The change alters no behavior that a consumer observes: it edits the data file of a CI gate. It sets `skip_specs: true`.
- The change fits one pull request.

## Feasibility

- `https://pypi.org/pypi/semgrep/json` (read on 2026-12-03) gives the newest version 1.188.0. Its `requires_dist` lines are `mcp==1.29.0`, `opentelemetry-api~=1.45.2` and `wcmatch~=8.3`. The fixed versions are opentelemetry-api 1.45.1 and 1.45.2, mcp 1.30.0 and wcmatch 11.2. So semgrep 1.188.0 allows the fix for opentelemetry-api only, and no released semgrep allows a fix for mcp and wcmatch.
- The `develop` branch of semgrep (`cli/pyproject.toml:66,84`, read on 2026-12-03) still holds `mcp==1.29.0` and `wcmatch~=8.3`. The fix PR semgrep/semgrep#12057 is open and not merged.
- The first ignores started on 2026-11-19. The owner lifts the 14-day limit and names the new date, 2026-12-17.

## Existing Tool Considered

osv-scanner (Apache-2.0, maintained) is the gate, and its `[[IgnoredVulns]]` entries with `effectiveUntil` are the tool's own form of a dated ignore. The change builds no code and deletes no internal code.
