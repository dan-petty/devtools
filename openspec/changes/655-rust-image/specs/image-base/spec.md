# Spec Delta

## MODIFIED Requirements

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

### Requirement: The images of a release have one version

Each release SHALL publish `devtools` and each image `devtools/<name>` from one commit, with the same version
tags and a build provenance attestation for each one.

#### Scenario: A consumer verifies the base image

- **WHEN** a release is published, and the attestation command of README.md runs for
  `ghcr.io/dan-petty/devtools/base:latest`
- **THEN** it exits 0
