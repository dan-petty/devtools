# Design

## Context

See the proposal's Why. The matrix of the image jobs takes one more image as one more entry.

## Goals / Non-Goals

Goals: a project on the channel `stable` works with no download; root and `vscode` can both use the
toolchain; Renovate proposes each new Rust version.

Non-Goals:

- No target and no library of one project, such as `wasm32-unknown-unknown` (85 MB) or the X11 packages.
- No clang and no lld. They are 316 MB. On linux/amd64, stable Rust links with its own LLD through gcc.

## Decisions

1. **The toolchain comes from the Docker official image.** One digest pins rustup, its checksum and the
   toolchain for both platforms, and the Renovate manager `dockerfile` updates it.
   - Rejected: `rustup-init` with `rust-toolchain.toml`. No Renovate manager updates the checksums of
     `rustup-init`, so the repository would need a custom manager and code for each platform.
   - Rejected: the `rustc` of sid. It cannot add a target or a second toolchain.
   - Cost: the official image came 0 to 4.3 days after each of the last 5 Rust releases.
2. **`stable` is a link to the toolchain, whose name is its version.** rustup compares names only.
   - Rejected: `RUSTUP_TOOLCHAIN` in the image. It overrides the `rust-toolchain.toml` of each project.
   - Rejected: `rustup toolchain install stable` in the build. The digest then does not pin the version.
   - Cost: an update of `stable` replaces the toolchain of the image, also under the name of its version.
   - rustup does not document the link, so `test/rust.sh` builds a project on `stable` with no network.
3. **The image sets no `CARGO_HOME`, and the commands are in `/usr/local/bin`.** Each user has `~/.cargo`.
   - Rejected: `/usr/local/cargo` for all users, as in the official image. After `cargo install` as root,
     cargo as `vscode` fails with "Permission denied" for each new crate. A login bash also does not find
     cargo, because `/etc/profile` sets `PATH` again.
4. **All users can write to `RUSTUP_HOME`, as in the official image.**
   - Rejected: the owner `vscode`. A dev container tool changes the UID of this user on a host with a
     different UID, and changes the owner of the home folder only.
5. **`RUSTUP_PERMIT_COPY_RENAME=1` is set.** Without it, rustup cannot change a component of the image: a
   rename of a folder of a lower layer fails on OverlayFS with "Invalid cross-device link".
6. **rustup downloads one component at a time.** With more, it writes the list of the components in the order
   in which the downloads end, and the layer gets a new digest in each build.
7. **rustup does not update itself.** A tool of the image gets a new version only with a new image. With the
   self-update on, `rustup update` as root exits 1: rustup is in `/usr/local/bin`, and it looks for itself in
   `~/.cargo`.
