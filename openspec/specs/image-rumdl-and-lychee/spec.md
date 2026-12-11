# image-rumdl-and-lychee Specification

## Purpose

The `rumdl` and `lychee` commands that the devtools image puts on `PATH` for the devcontainer and the
runner image of dan-petty/devops-cli, whose `docs-audit` and `pages-health` steps run them.

## Requirements

### Requirement: rumdl and lychee are locked for both platforms

`mise.toml` SHALL pin the tools `rumdl` and `lychee`, and `mise.lock` SHALL record the download URL
and sha256 checksum of each for `linux-x64` and `linux-arm64`, so that the image installs one release
of each from a verified download.

#### Scenario: The locked install provides both commands

- **WHEN** `mise install --locked rumdl lychee` runs, and then `mise which rumdl` and `mise which lychee`
  run, on `linux-x64` and on `linux-arm64`
- **THEN** each run exits 0, and each printed path ends in the name of its command

### Requirement: The copy loop names rumdl and lychee

The copy loop of the `mise-tools` stage of the `Dockerfile` SHALL name `rumdl` and `lychee`, so that
the image holds `/usr/local/bin/rumdl` and `/usr/local/bin/lychee` as real files.

#### Scenario: The manifest check names every tool of mise.toml

- **WHEN** `bash test/manifests.sh` runs at the repository root
- **THEN** the command exits 0 and prints no `FAIL:` line

### Requirement: The tool test runs rumdl and lychee offline

`test/tools.sh` SHALL run `rumdl --version` and `lychee --version` among the tools of `mise.lock`, so
that a build that ships no working command fails the image test.

#### Scenario: The image test runs both commands with no network

- **WHEN** `test/tools.Dockerfile` runs `test/tools.sh` in the built image with no network
- **THEN** the log holds the lines `+ rumdl --version` and `+ lychee --version`, each with a version
  line, holds no `FAIL:` line, and the script exits 0

### Requirement: Both commands are on PATH

A shell with only the image `PATH` SHALL find the `rumdl` and `lychee` commands.

#### Scenario: PATH lookup in the built image

- **WHEN** a shell with the image `PATH` and no mise activation runs `command -v rumdl` and
  `command -v lychee` in the built image
- **THEN** both commands exit 0 and print the path of the command
