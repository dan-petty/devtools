# image-rendercv Specification

## Purpose

The `rendercv` command that the devtools image puts on `PATH`, for the workflows of a repository
that builds a resume as a PDF and a Markdown page from one YAML file. The image holds the compiler
and the fonts. A render with an empty Typst cache downloads the Typst package `fontawesome` from
`packages.typst.org`, so it needs the network.

## Requirements

### Requirement: Hashed RenderCV requirement

The image SHALL install RenderCV 2.8 with its extra `full` from the hashed requirement file
`python/rendercv.txt`, which `uv pip compile --universal --generate-hashes` generates from
`python/rendercv.in`.

#### Scenario: The hashed install provides the rendercv command

- **WHEN** `uv pip sync --require-hashes python/rendercv.txt` builds an environment with
  `UV_NO_BUILD=1` and `rendercv --version` runs
- **THEN** the sync and the command exit 0, and the command prints `RenderCV v2.8`

### Requirement: rendercv is on PATH and tested offline

The image SHALL link `rendercv` into `/usr/local/bin`, and `test/tools.sh` SHALL run
`rendercv --version`.

#### Scenario: The image test runs rendercv with no network

- **WHEN** `test/tools.Dockerfile` runs `test/tools.sh` in the built image with no network
- **THEN** the log holds the line `+ rendercv --version`, holds no `FAIL:` line, and the script
  exits 0

### Requirement: The osv-scanner gate scans the RenderCV lock file

`.github/actions/test-image/action.yml` SHALL pass `python/rendercv.txt` to osv-scanner as a lock
file.

#### Scenario: The gate names the RenderCV file

- **WHEN** `grep -c 'python/rendercv.txt' .github/actions/test-image/action.yml` runs
- **THEN** it prints `1`
