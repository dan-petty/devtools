# Proposal: #654

## Why

The repository publishes one image of 7.18 GB unpacked (#654). A project that needs one language gets each
Kubernetes, OpenTofu and security tool with it, and still installs its own toolchain. A small base image
gives each project the common tools, and gives the images for one language a set of shared layers.

## What Changes

- The new stage `base` of the `Dockerfile` makes the image `ghcr.io/dan-petty/devtools/base`, on Debian
  sid, with the newest packages of sid in each build.
- The image has the user `vscode` with UID 1000, and the label `devcontainer.metadata` names it. It starts
  as root.
- The push, verify and publish jobs run for each image. Each image gets the same version tags, the same
  attestations and its own description.
- The local action `test-stack` builds one stage, checks the size limit, runs the test script of the image
  and scans its Debian packages.
- `test/lib.sh` holds the functions that the test scripts share.
- The stage `base`, which has the apt packages of `devtools`, gets the name `apt-tools`.
- The image `devtools` keeps its name, its tags, its tools and its lack of a login user.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-base`: the contents, the user and the version of the image `devtools/base`.

### Modified Capabilities

None.

## Impact

- Code: `Dockerfile`, `.github/workflows/image.yml`, `.github/actions/test-stack/action.yml`,
  `.github/actions/test-image/action.yml`, `test/base.sh`, `test/lib.sh`, `test/tools.sh`,
  `test/tools.Dockerfile`, `README.md`.
- Registry: one new package. GitHub makes a new package private, so the owner sets its visibility to public
  one time after the first release.

## Feasibility

Confirmed on 2026-12-30:

- A local build of the stage, with the ready tools of devtools 1.20.0, passes `test/base.sh` with no
  network.
- BuildKit resolves the default of a global `ARG` in `FROM`, and the pattern `${DEBIAN%@*}` in a label.

## Existing Tool Considered

`mcr.microsoft.com/devcontainers/base` is maintained, but it is on Debian stable and does not hold the
pinned tools of this repository. Dev Container Features install at build time in each project, and the
`container:` of a GitHub job cannot use them. The change uses the build, test and publish steps that the
repository has, and builds one test script of 55 lines. It deletes no internal code.
