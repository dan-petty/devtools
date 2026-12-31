# Spec Delta

## MODIFIED Requirements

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
