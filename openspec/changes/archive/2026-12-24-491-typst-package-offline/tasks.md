# Tasks

## 1. Test the render first

Kind: behavior. Changes: `test/tools.sh`.

- [x] 1.1 Render one PDF in `test/tools.sh` with an empty `HOME` and `XDG_CACHE_HOME=/usr/local/share/rendercv-cache`. With no network, it fails on an image without the package: `TypstError: failed to download package`.
  - Verification: `$ grep -c 'run rendercv render' test/tools.sh`

## 2. Put the package in the image

Kind: build edits. Changes: `Dockerfile`.

- [x] 2.1 Add the stage `typst-packages` with the pinned SHA-256, and copy its folder into the last stage.
  - Verification: `$ docker buildx build --target typst-packages .`
- [x] 2.2 Run the image test with no network.
  - Verification: `$ docker buildx build --builder default --no-cache --output type=cacheonly --build-arg DEVTOOLS=devtools:test --file test/tools.Dockerfile test`

## 3. Document the folder

Kind: documents. Changes: `README.md`, `openspec/specs/image-rendercv/spec.md`.

- [x] 3.1 Name the folder, the variable and the steps to change the package in `README.md`, and correct the purpose of the spec.
  - Verification: `$ grep -c 'rendercv-cache' README.md`

## Workflow follow-up

- dan-petty/resume#56: the step of its workflow that renders sets `XDG_CACHE_HOME=/usr/local/share/rendercv-cache`, after its image pin has a release with the package.

## Criteria

- Group 1: the render fails with no network on an image without the package.
- Group 2: a wrong SHA-256 stops the build, and the log of the image test holds `+ rendercv render cv.yaml` and `%PDF-` and no `FAIL:` line.
- Group 3: the README and the spec name no download for a render that sets the variable.
