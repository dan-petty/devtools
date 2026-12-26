# image-restic Specification

## Purpose

The `restic` command that the devtools image puts on `PATH` for the devcontainer image of
dan-petty/devops-cli, whose `devops devcontainer backup-state` and `restore-state` make and read
the snapshots of the agent state with it.

## Requirements

### Requirement: restic is locked for both platforms

`mise.toml` SHALL pin the tool `restic`, and `mise.lock` SHALL record its download URL and sha256
checksum for `linux-x64` and `linux-arm64`.

#### Scenario: The locked install provides the restic command

- **WHEN** `mise install --locked restic` runs, and then `mise which restic` runs, on `linux-x64`
  and on `linux-arm64`
- **THEN** each run exits 0, and the printed path ends in `/restic`

### Requirement: The copy loop names restic

The copy loop of the `Dockerfile` SHALL name `restic`, so that the image holds
`/usr/local/bin/restic` as a real file.

#### Scenario: The manifest check names every tool of mise.toml

- **WHEN** `bash test/manifests.sh` runs at the repository root
- **THEN** the command exits 0 and prints no `FAIL:` line

### Requirement: The tool test runs restic offline

`test/tools.sh` SHALL run `restic version` in the built image with no network.

#### Scenario: The image test runs restic with no network

- **WHEN** the image workflow runs `test/tools.sh` in the image that it built for each platform
- **THEN** the log holds the line `+ restic version` and no `FAIL:` line, and the script exits 0
