# Proposal: #688

## Why

A project with a Python back end and a web front end needs Python, uv and Node (#688). `devtools/python` has no
Node, and `devtools` has it with all Kubernetes, OpenTofu and agent tools.

## What Changes

- The new stage `fullstack` of the `Dockerfile` makes the image `ghcr.io/dan-petty/devtools/fullstack` on top of
  `python`, with Node of the active LTS line and npm.
- The test, push, verify and publish jobs run for the image too, with a size limit of 1,400 MB.
- Renovate updates Node in a pull request of its own, as Rust.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-fullstack`: the contents and the use of the image `devtools/fullstack`.

### Modified Capabilities

None.

## Impact

- Code: `Dockerfile`, `.github/workflows/image.yml`, `.github/renovate.json`, `test/fullstack.sh`, `README.md`.
- Registry: one new package. A package that a workflow creates gets the visibility of its repository.
- Size: Node and npm add 166 MB to the Python image. The limit of 1,200 MB in the design of the issue is too low,
  because the Python image has 1,067 MB in the CI.

## Feasibility

Confirmed on 2026-12-31 on linux/amd64, with the new stage on the published image `devtools/python` 1.25.3:

- `test/fullstack.sh` fails on the Python image and passes on the new image, with no network.
- Two builds with no cache give the same image ID. The image has the 9 layers of the Python image and 3 more.
- As `vscode` and with a network, `npm install --build-from-source bufferutil` compiles the add-on and Node loads it.

## Existing Tool Considered

The Docker official image `node` supplies Node and npm, at a digest that Renovate updates.
`mcr.microsoft.com/devcontainers/universal` has many toolchains on a stable distribution, without the pinned tools
of this repository. The change adds one test script and no installer code.
