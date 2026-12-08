# Proposal: #240

## Why

The `devtools` image has `promtool`, and it has no `pint` or `sloth` (#240). Pre-commit hooks and CI workflows in downstream repositories (`dan-petty/devops-cli#5011`, `dan-petty/devops-cli#7504`, `dan-petty/homelab#289`) require `pint` to lint Prometheus alert rules and `sloth` to render SLO rules, and tools needed by workflows belong in this image rather than in individual workflow definitions.

## What Changes

- Add `pint = "0.90.0"` and `sloth = "0.16.0"` to `mise.toml` in alphabetical order.
- Lock `pint` and `sloth` for `linux-x64` and `linux-arm64` in `mise.lock` with download URLs and sha256 checksums.
- Add `pint` and `sloth` to the `for command in` copy loop in the `mise-tools` stage of `Dockerfile`.
- Add `run pint version` and `run sloth version` to the `mise.lock` section of `test/tools.sh`.
- Add the `image-pint-and-sloth` capability spec.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-pint-and-sloth`: `pint` and `sloth` binaries installed from `mise.toml`/`mise.lock` onto `PATH` in `/usr/local/bin` and verified offline in `test/tools.sh`.

### Modified Capabilities

None.

## Impact

- Code: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`.
- Image: adds `pint` (`0.90.0`) and `sloth` (`0.16.0`) to `/usr/local/bin/`.

## Feasibility

- `mise ls-remote pint` and `mise ls-remote sloth` (mise 2026.12.5) list `0.90.0` and `0.16.0` as the newest releases.
- `mise lock pint sloth --platform linux-x64,linux-arm64` resolved `aqua:cloudflare/pint` (`0.90.0`) and `aqua:slok/sloth` (`0.16.0`) for both `linux-x64` and `linux-arm64` with sha256 checksums while keeping `lockfile_version = 4`.
- `bash test/manifests.sh` confirms the copy loop in `Dockerfile` matches `mise.toml`.

## Existing Tool Considered

`pint` (`https://github.com/cloudflare/pint`, Apache-2.0) lints Prometheus alerting and recording rules, and `sloth` (`https://github.com/slok/sloth`, Apache-2.0) generates Prometheus SLO rules. Both are installed as prebuilt binaries via `mise` (`mise.toml`), building no custom code and deleting no code.
