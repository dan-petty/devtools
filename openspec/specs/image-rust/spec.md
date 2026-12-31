# image-rust Specification

## Purpose

The image devtools/rust: the base image with one pinned Rust toolchain and a C and C++ compiler, for the dev
container and the CI jobs of a Rust project.

## Requirements

### Requirement: A Rust project builds with the toolchain of the image

The package `ghcr.io/dan-petty/devtools/rust` SHALL hold the tools of `devtools/base`, rustup, one version of
the Rust toolchain with clippy, rustfmt, rust-src and rust-analyzer, gcc, g++ and pkg-config. A project whose
`rust-toolchain.toml` selects the channel `stable` SHALL use that toolchain with no download. The user
`vscode` SHALL run the Rust commands of `/usr/local/bin` with `sudo`.

#### Scenario: A project on the stable channel builds with no network

- **WHEN** `test/tools.Dockerfile` runs `test/rust.sh` in the image with no network, and the script runs
  `cargo fmt`, `cargo clippy` and `cargo test` in a new project on the channel `stable`, as root and as
  `vscode`
- **THEN** each command exits 0

#### Scenario: The image has a size limit

- **WHEN** the test job of a pull request adds the sizes of the uncompressed layers
- **THEN** the job fails when the sum is more than the `max-size-mb` of the image

#### Scenario: The user runs cargo with sudo

- **WHEN** `test/rust.sh` runs `as_user sudo --non-interactive cargo --version` in the image with no network
- **THEN** the command exits 0 and prints the version of cargo

### Requirement: A project can change the toolchain

The user `vscode` SHALL be able to add and remove the components, the targets and the toolchains of rustup.

#### Scenario: The user removes a component of the image

- **WHEN** `test/rust.sh` runs `rustup component remove rust-src` as `vscode`
- **THEN** it exits 0
