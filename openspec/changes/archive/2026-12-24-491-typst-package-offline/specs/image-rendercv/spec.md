# Spec Delta

## ADDED Requirements

### Requirement: Pinned Typst package in the image

The image SHALL hold the Typst package `fontawesome` in the version that the template of RenderCV
imports, in `/usr/local/share/rendercv-cache/typst/packages/preview/fontawesome/<version>`. The build
SHALL check the SHA-256 of the package archive before it unpacks the archive.

#### Scenario: A wrong hash stops the build

- **WHEN** the archive of the package does not match the SHA-256 of the stage `typst-packages`, and
  `docker buildx build --target typst-packages .` runs
- **THEN** the build fails at the `ADD` step

### Requirement: Render with no download

The image SHALL render a PDF with RenderCV with no network and an empty `HOME`, when
`XDG_CACHE_HOME` is `/usr/local/share/rendercv-cache`. The image SHALL NOT set `XDG_CACHE_HOME`.

#### Scenario: The image test renders with no network

- **WHEN** `test/tools.Dockerfile` runs `test/tools.sh` in the built image with no network
- **THEN** the log holds the line `+ rendercv render cv.yaml` and then the line `%PDF-`, holds no
  `FAIL:` line, and the script exits 0
