# Proposal: #255

## Why

The apt step of the `Dockerfile` installs `nodejs` and `npm` from Debian sid. The packages of sid move one at a time, so sid cannot always install its own `npm`, and then each image build fails (#255). The fault came back with a different package: on 2026-12-06 `node-glob` had no installable dependency, and on 2026-12-25 `node-amaro` 1.3.0+ds-1 breaks the `libnode137` that `nodejs` needs.

## What Changes

- The apt step has Debian testing as a second source at priority 100 and runs `apt-get install --no-strict-pinning`. apt takes each package from sid, and takes a package from testing only when the sid version cannot install.
- The same step removes the testing source and its priority, so a consumer image has sid only. `test/tools.sh` fails when an apt file of the image names testing.
- `README.md` describes the fallback in "Tool sources", and the new check in the description of `test/tools.sh`.
- The change alters no behavior that a consumer observes: the image has the same tools and the same package source. It has no spec delta and sets `skip_specs: true`.
- The change fits one pull request.

## Capabilities

None. No spec changes.

## Impact

- A build passes while a package of sid waits for another one. The image then has the testing version of that package, and the next build after the repair of sid has the sid version again.
- A build still fails when neither sid nor testing can install a package.

## Feasibility

`apt-get install -s` with the full package list of the apt step, in an empty package state:

| Package set | sid only | sid with testing as the fallback |
| --- | --- | --- |
| 2026-12-25, `amd64` | exit 100 | exit 0, 749 packages, `node-amaro` from testing |
| 2026-12-25, `arm64` | exit 100 | exit 0, 746 packages, `node-amaro` from testing |
| snapshot.debian.org of 2026-12-06, `amd64` | exit 100, the `node-glob` error of #255 | exit 0, `node-brace-expansion` and `node-glob` from testing |
| 2026-12-25 without `nodejs` and `npm`, `amd64` | exit 0, 372 packages | exit 0, 372 packages, none from testing |

On 2026-12-25, Debian had no date for the repair of sid. `nodejs` 24.24.0+dfsg+~cs24.19.4-3 has the fix, but its build needs `node-typescript`, which needs the `nodejs` that does not install.

## Existing Tool Considered

apt has the two parts of the fallback: the priorities of `apt_preferences(5)` and the option `--no-strict-pinning`. The change builds no code and deletes no internal code.
