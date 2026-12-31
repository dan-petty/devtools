# image-layer-reuse Specification

## Purpose

What a consumer of one release of the devtools image downloads for the next release: only the layers
whose content changed, with the newest security fixes of Debian sid in each release.

## Requirements

### Requirement: A layer with the same content keeps its digest

The push job SHALL build the image with a constant `SOURCE_DATE_EPOCH` and with the BuildKit option
`rewrite-timestamp=true`, so that two builds of the same content give layers with the same digest.

#### Scenario: A release that changes one Python tool

- **WHEN** a release changes only the lock file of one tool of `python/`, no package of sid changes,
  and `bash test/layer-reuse.sh OLD NEW linux/amd64` compares it with the release before it
- **THEN** the report counts only the layer of that tool and the last layer as layers to download

### Requirement: Bytecode is valid after the new file times

The image SHALL hold no Python bytecode that Python validates by file time.

#### Scenario: The tool test reads the bytecode of the image

- **WHEN** `test/tools.Dockerfile` runs `test/tools.sh` in the image with no network
- **THEN** the script finds no `.pyc` file below `/usr` whose flags are 0, and exits 0

### Requirement: Each release has the newest packages of sid

The apt step SHALL run `apt-get update` and `apt-get upgrade` in each build of a release, with no
cache and no dated snapshot of Debian.

#### Scenario: A security fix comes to sid before a release

- **WHEN** a package of the image has a new version in sid, and a release is built after it
- **THEN** `dpkg-query --show` of that package in the image of the release prints the new version

### Requirement: Each release reports its layer reuse

The verify job SHALL write the number and the compressed size of the layers that the previous image
has already, and of the layers to download, to the job summary for each platform.

#### Scenario: The report of two releases

- **WHEN** `bash test/layer-reuse.sh ghcr.io/dan-petty/devtools:1.20.10
  ghcr.io/dan-petty/devtools:1.20.11 linux/amd64` runs
- **THEN** it exits 0 and prints 1 of 12 layers with 53 MB as present, and 11 layers with 2441 MB to
  download

### Requirement: The images of a release share the layers of base

Two builds of the stage `base` with the same packages SHALL give the same layers. The image `base` and
each image on top of it SHALL thus have no machine ID, and one process SHALL compile all files of a Python tool in
sorted order.

#### Scenario: The test compiles the bytecode again

- **WHEN** `test/tools.Dockerfile` runs `test/base.sh` in the image with no network
- **THEN** the script finds no `/etc/machine-id`, a second compilation of pre-commit gives the same bytes, and
  the script exits 0

#### Scenario: A project uses two images of one release

- **WHEN** a release is published, and `skopeo inspect` reads the layers of `devtools/base` and `devtools/java`
- **THEN** all layers of `devtools/base` are also layers of `devtools/java`
