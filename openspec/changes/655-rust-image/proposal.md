# Proposal: #655

## Why

No image of this repository holds a Rust toolchain (#655), and `devtools` must not hold one, because each
implement job pulls that image. The dev container of a Rust project thus installs its compiler and its
packages each time it is created.

## What Changes

- The new stage `rust` of the `Dockerfile` makes the image `ghcr.io/dan-petty/devtools/rust` on top of
  `base`: rustup with one Rust version, clippy, rustfmt, rust-src, rust-analyzer, gcc, g++ and pkg-config.
- The toolchain comes from the Docker official image `rust` at a pinned digest.
- A project that selects the channel `stable` uses the toolchain of the image with no download.
- The test, push, verify and publish jobs run for the image too.
- The image `base` gets `zstd`, which the GitHub cache action uses when it is there.
- Renovate gives the Rust image a pull request of its own.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-rust`: the contents and the use of the image `devtools/rust`.

### Modified Capabilities

- `image-base`: `base` holds zstd, and each release publishes all images with one version.

## Impact

- Code: `Dockerfile`, `.github/workflows/image.yml`, `.github/actions/test-stack/action.yml`,
  `.github/renovate.json`, `test/rust.sh`, `test/base.sh`, `test/lib.sh`, `README.md`.
- Registry: one new package. A package that a workflow creates gets the visibility of its repository.

## Feasibility

Confirmed on 2026-12-30 with rust 1.101.0-slim and rustup 1.29.4:

- The binaries of the official image start on Debian sid. They need glibc 2.17 or later, and sid has 2.44.
- With no link `stable`, a project on that channel downloads a second toolchain (666 MB), and `cargo clippy`
  then fails, because the second toolchain has the profile `minimal`.
- With the link, the same project builds, tests and lints with no network, as root and as `vscode`.

## Existing Tool Considered

`mcr.microsoft.com/devcontainers/rust` is maintained, but it is on Debian stable and does not hold the
pinned tools of this repository. The change takes the toolchain from the Docker official image and uses the
build, test and publish steps that the repository has. It writes no installer code, builds one test script of
40 lines, and deletes no internal code.
