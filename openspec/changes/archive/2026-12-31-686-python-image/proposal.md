# Proposal: #686

## Why

`devtools/base` has Python 3.15 and uv, but `python3` is not a command, `venv` fails and no extension builds
(#686). A Python project that needs one of these installs packages in each job or in an image of its own.

## What Changes

- The new stage `python` of the `Dockerfile` makes the image `ghcr.io/dan-petty/devtools/python` on top of
  `base`.
- The compilers of the Rust image move to the stage `compilers`. The Python and the Rust image use it.
- The test, push, verify and publish jobs run for the image too.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-python`: the contents and the use of the image `devtools/python`.

### Modified Capabilities

- `image-layer-reuse`: the rule for the machine ID applies to each image on top of `base`, so also to `python`. The
  contents of `devtools/rust` stay the same.

## Impact

- Code: `Dockerfile`, `.github/workflows/image.yml`, `test/python.sh`, `README.md`.
- Registry: one new package. A package that a workflow creates gets the visibility of its repository.
- Size: 1,039 MB of layers on linux/amd64. `base` has 675 MB.

## Feasibility

Confirmed on 2026-12-31 on linux/amd64, with the new stages on the published image `devtools/base` 1.24.2:

- `test/python.sh` fails on `base` and passes on the new image, with no network.
- Two builds with no cache give the same image ID, so the layers have the same digests.
- `test/rust.sh` passes on the Rust image, and its size stays 1,768 MB. The two images share 8 layers: the 7 of
  `base` and the one of the compilers.

## Existing Tool Considered

uv stays the tool for environments and for other Python versions. The Docker official image `python` compiles
Python on Debian stable, and `mcr.microsoft.com/devcontainers/python` is on Debian stable too. The change
installs packages of Debian and uses the build, test and publish steps that the repository has. It adds one test
script of 55 lines and no installer code.
