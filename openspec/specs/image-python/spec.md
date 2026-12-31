# image-python Specification

## Purpose

The image devtools/python: the base image with the parts of Python that a project needs to make an environment
and to build an extension, for the dev container and the CI jobs of a Python project.

## Requirements

### Requirement: A Python project builds with the Python of the image

The package `ghcr.io/dan-petty/devtools/python` SHALL hold the tools of `devtools/base`, gcc, g++, pkg-config,
and the headers and the module `venv` of the Python version of `base`. It SHALL hold no ruff, no type checker
and no pytest.

#### Scenario: A project makes an environment and builds an extension with no network

- **WHEN** `test/tools.Dockerfile` runs `test/python.sh` in the image with no network, and the script makes an
  environment with `python3 -m venv` and with `uv venv`, and installs a package with a C++ extension from its
  source, as root and as `vscode`
- **THEN** each command exits 0, and the extension gives its result

#### Scenario: The image has a size limit

- **WHEN** the test job of a pull request adds the sizes of the uncompressed layers
- **THEN** the job fails when the sum is more than the `max-size-mb` of the image

### Requirement: The image has one Python version

The commands `python` and `python3` SHALL start the Python version of `base`. The image SHALL NOT hold the package
`python3` of Debian, which can install an older version.

#### Scenario: The short names start the version of the image

- **WHEN** `test/python.sh` runs `python` and `python3` in a login shell
- **THEN** each one reports the version 3.15, and `/usr/bin/python3` does not exist

### Requirement: The images with a compiler share its layer

The stages `python` and `rust` of the `Dockerfile` SHALL take the compilers from the stage `compilers`.

#### Scenario: A project uses the two images of one release

- **WHEN** a release is published, and `skopeo inspect` reads the layers of `devtools/python` and `devtools/rust`
- **THEN** the two images share all layers of `devtools/base` and the layer of the compilers
