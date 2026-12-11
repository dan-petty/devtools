# image-konmon Specification

## Purpose

The `konmon` command that the devtools image puts on `PATH` for the devcontainer and the runner
image of dan-petty/devops-cli, whose `devops k8s doctor` runs it to find the workloads that no
Argo CD Application manages.

## Requirements

### Requirement: konmon is locked for both platforms

`mise.toml` SHALL pin the tool `github:guettli/konmon`, and `mise.lock` SHALL record its download
URL and sha256 checksum for `linux-x64` and `linux-arm64`, so that the image installs one release
from a verified download.

#### Scenario: The locked install provides the konmon command

- **WHEN** `mise install --locked github:guettli/konmon` runs, and then `mise which konmon` runs, on
  `linux-x64` and on `linux-arm64`
- **THEN** each run exits 0, and the printed path ends in `/konmon`

### Requirement: The copy loop names konmon

The copy loop of the `mise-tools` stage of the `Dockerfile` SHALL name `konmon`, so that the image
holds `/usr/local/bin/konmon` as a real file that a consumer can copy into another image.

#### Scenario: The manifest check names every tool of mise.toml

- **WHEN** `bash test/manifests.sh` runs at the repository root
- **THEN** the command exits 0, prints no `FAIL:` line, and prints the line `The copy loop of the
  Dockerfile names the` followed by the number of tools of `mise.toml`

### Requirement: The tool test runs konmon offline

`test/tools.sh` SHALL run `konmon version` among the tools of `mise.lock`, so that a build that
ships no working `konmon` fails the image test.

#### Scenario: The image test runs konmon with no network

- **WHEN** the image workflow builds the image and `test/tools.Dockerfile` runs `test/tools.sh` in
  it with no network
- **THEN** the log holds the line `+ konmon version`, holds no `FAIL:` line, and the script exits 0

### Requirement: The published image answers konmon

The published image SHALL hold `konmon` on `PATH`, and the command SHALL run the version and the
orphaned check that `devops k8s doctor` of dan-petty/devops-cli calls.

#### Scenario: The published image runs konmon

- **WHEN** `docker run --rm ghcr.io/dan-petty/devtools:latest konmon version` and
  `docker run --rm ghcr.io/dan-petty/devtools:latest konmon check orphaned --help` run after the
  release that holds this change
- **THEN** both commands exit 0, and the first prints a version line that starts with `v`
