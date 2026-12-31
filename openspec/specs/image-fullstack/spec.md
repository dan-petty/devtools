# image-fullstack Specification

## Purpose

The image devtools/fullstack: the Python image with Node and npm, for the dev container and the CI jobs of a project
with a Python back end and a web front end.

## Requirements

### Requirement: A project uses Python and Node from one image

The package `ghcr.io/dan-petty/devtools/fullstack` SHALL hold all of `devtools/python`, and Node of an LTS line with
npm from the Docker official image. It SHALL hold no JDK and no Rust toolchain.

#### Scenario: The tests of a project run with no network

- **WHEN** `test/tools.Dockerfile` runs `test/fullstack.sh` in the image with no network, and the script runs
  `test/python.sh`, and `npm test` with one module for `node --test`, as root and as `vscode`
- **THEN** each command exits 0

#### Scenario: Node is not of an LTS line

- **WHEN** an update puts a version of Node in the image that has no LTS line, and `test/fullstack.sh` runs
- **THEN** the script exits with a status that is not 0

#### Scenario: The image has a size limit

- **WHEN** the test job of a pull request adds the sizes of the uncompressed layers
- **THEN** the job fails when the sum is more than the `max-size-mb` of the image

### Requirement: The full stack image shares the layers of the Python image

The stage `fullstack` SHALL start from the stage `python`.

#### Scenario: A project uses the two images of one release

- **WHEN** a release is published, and `skopeo inspect` reads the layers of `devtools/python` and
  `devtools/fullstack`
- **THEN** all layers of `devtools/python` are also layers of `devtools/fullstack`
