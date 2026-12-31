# image-base Specification

## Purpose

The image devtools/base: the small set of tools that each project needs, on Debian sid, for a dev
container with a login user and for a CI job container.

## Requirements

### Requirement: A project gets the common tools without the tools of devtools

The package `ghcr.io/dan-petty/devtools/base` SHALL hold curl, git, jq, less, make, the SSH client, sudo,
unzip, zsh, zstd, Python 3.15, uv, mise, the GitHub CLI, gitleaks and pre-commit. It SHALL hold no Kubernetes,
OpenTofu or agent tool.

#### Scenario: Each tool starts

- **WHEN** `test/tools.Dockerfile` runs `test/base.sh` in the image with no network
- **THEN** each tool prints its version and the script exits 0

#### Scenario: The image stays small

- **WHEN** the test job of a pull request adds the sizes of the uncompressed layers
- **THEN** the job fails when the sum is more than the `max-size-mb` of the image

### Requirement: The login user can work in a dev container

The image SHALL have the user `vscode` with UID 1000, and its label `devcontainer.metadata` SHALL name that
user. The image SHALL start as root, because the `container:` of a GitHub job needs root. `sudo` SHALL find
each command on the `PATH` of the image, including `/usr/local/bin`, and the build SHALL validate
`/etc/sudoers.d/vscode` with `visudo`.

#### Scenario: The user makes a commit and a virtual environment

- **WHEN** `test/base.sh` runs `git commit`, `uv venv` and `sudo --non-interactive true` as `vscode` in the
  home folder of that user
- **THEN** each command exits 0 with no question

#### Scenario: The user runs a tool of /usr/local/bin with sudo

- **WHEN** `test/base.sh` runs `as_user sudo --non-interactive uv --version` in the image with no network
- **THEN** the command exits 0 and prints the version of uv

#### Scenario: The build validates the sudoers drop-in

- **WHEN** the build of the stage `base` runs `visudo --check -f /etc/sudoers.d/vscode`
- **THEN** the build succeeds only when the drop-in has valid sudo syntax

### Requirement: The images of a release have one version

Each release SHALL publish `devtools` and each image `devtools/<name>` from one commit, with the same version
tags and a build provenance attestation for each one.

#### Scenario: A consumer verifies the base image

- **WHEN** a release is published, and the attestation command of README.md runs for
  `ghcr.io/dan-petty/devtools/base:latest`
- **THEN** it exits 0

### Requirement: The SSH agent keeps its protection

The image SHALL have the group bit on `/usr/bin/ssh-agent` that Debian gives it.

#### Scenario: The test reads the mode of the agent

- **WHEN** `test/base.sh` runs in the image
- **THEN** `test -g /usr/bin/ssh-agent` exits 0
