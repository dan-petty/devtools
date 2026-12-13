# image-check-jsonschema Specification

## Purpose

The `check-jsonschema` command that the devtools image puts on `PATH`, for the reusable workflows of
dan-petty/github-workflows that validate files against a JSON Schema.

## Requirements

### Requirement: Hashed check-jsonschema requirement

The image SHALL install check-jsonschema 0.40.0 from the hashed requirement file
`python/check-jsonschema.txt`, which `uv pip compile --universal --generate-hashes` generates from
`python/check-jsonschema.in`.

#### Scenario: The hashed install provides the check-jsonschema command

- **WHEN** `uv pip sync --require-hashes python/check-jsonschema.txt` builds an environment with
  `UV_NO_BUILD=1` and `check-jsonschema --version` runs
- **THEN** the sync and the command exit 0, and the command prints `0.40.0`

### Requirement: check-jsonschema is on PATH and tested offline

The image SHALL link `check-jsonschema` into `/usr/local/bin`, and `test/tools.sh` SHALL run
`check-jsonschema --version`.

#### Scenario: The image test runs check-jsonschema with no network

- **WHEN** `test/tools.Dockerfile` runs `test/tools.sh` in the built image with no network
- **THEN** the log holds the line `+ check-jsonschema --version`, holds no `FAIL:` line, and the script
  exits 0

### Requirement: The osv-scanner gate scans the lock file

`.github/actions/test-image/action.yml` SHALL pass `python/check-jsonschema.txt` to osv-scanner as a
lock file.

#### Scenario: The gate names the file

- **WHEN** `grep -c 'python/check-jsonschema.txt' .github/actions/test-image/action.yml` runs
- **THEN** it prints `1`
