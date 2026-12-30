# image-debian-base Specification

## Purpose

The Debian image that the devtools image starts from: Debian sid for the newest security fixes, without the
files that a container does not use.

## Requirements

### Requirement: The image starts from the slim variant of Debian sid

The `Dockerfile` SHALL start from `debian:sid-slim` at a pinned digest of a manifest list, so that the image
holds no manuals and no translations of its Debian packages.

#### Scenario: The image holds no manuals

- **WHEN** `find /usr/share/man /usr/share/info -type f` runs in the built image
- **THEN** it prints no file

#### Scenario: The packages stay on sid

- **WHEN** `cat /etc/debian_version` runs in the built image
- **THEN** it prints a version that ends in `/sid`
