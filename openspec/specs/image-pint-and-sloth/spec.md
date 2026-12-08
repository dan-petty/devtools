# image-pint-and-sloth Specification

## Purpose

The `pint` Prometheus rule linter and `sloth` SLO generator binaries provided on `PATH` by the `devtools` image for downstream devcontainers, pre-commit hooks, and CI workflows.

## Requirements

### Requirement: pint and sloth pinned and locked in mise

`mise.toml` SHALL pin `pint` (`0.90.0`) and `sloth` (`0.16.0`) in `[tools]`, and `mise.lock` SHALL record download URLs and sha256 checksums for `linux-x64` and `linux-arm64`.

#### Scenario: Locked install resolves both tools

- **WHEN** `mise install --locked` runs on `linux-x64` or `linux-arm64`
- **THEN** both `pint` and `sloth` install from `mise.lock` with verified sha256 checksums and exit 0

### Requirement: Copy loop names pint and sloth

The `for command in` loop in `Dockerfile` SHALL name `pint` and `sloth` so both real binaries are installed into `/usr/local/bin`.

#### Scenario: Manifest check matches all tools

- **WHEN** `bash test/manifests.sh` runs at the repository root
- **THEN** the command exits 0 and prints no `FAIL:` line

### Requirement: pint and sloth run offline in the image

`test/tools.sh` SHALL execute `pint version` and `sloth version` in the built image with no network access.

#### Scenario: Offline version checks pass

- **WHEN** `test/tools.Dockerfile` runs `test/tools.sh` against the built image with `--network=none`
- **THEN** `pint version` and `sloth version` both exit 0 and print their versions without timing out
