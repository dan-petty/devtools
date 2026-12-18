# Proposal

## Why

semgrep requires `mcp==1.29.0` and `wcmatch~=8.3` in each release, so each new advisory of these 2 packages needed an osv-scanner ignore. The ignores expired on 2026-12-17 00:00 UTC, and the osv-scanner gate of the job "Build, test and scan" fails on each pull request, Renovate pull requests too (#2).

## What Changes

- Add `python/semgrep.override.txt`. `uv pip compile --override` uses it to replace the 2 pins: `mcp>=1.30.0,<2` and `wcmatch>=11.2`.
- Compile `python/semgrep.txt` with the override. It locks mcp 1.30.0 and wcmatch 13.0.1.
- Delete the 6 expired ignores of `python/osv-scanner.toml`. osv-scanner fails on an ignore that no finding uses.
- The change alters no behavior that a consumer observes: it edits the lock of one tool and a data file of a CI gate. It sets `skip_specs: true`.
- The change fits one pull request.

## Feasibility

- `https://pypi.org/pypi/semgrep/json` (read on 2026-12-18) gives the newest version 1.190.0. Its `requires_dist` lines still hold `mcp==1.29.0` and `wcmatch~=8.3`.
- The fixed versions are mcp 1.30.0 and wcmatch 11.2. The job "Build, test and scan" runs `test/tools.sh` against the image with the new lock.

## Existing Tool Considered

uv (the tool that compiles the lock) has the `--override` option for this case, and Renovate's `pip-compile` manager reads the command from the header of the lock file. The change builds no code and deletes no internal code.
