#!/usr/bin/env bash
# Tests the image devtools/rust: the toolchain of the image builds a project, for root and for the user
# of a dev container. test/tools.Dockerfile runs this script in the image as root, with no network, so a
# command fails when rustup wants to download a different toolchain.
set -euo pipefail

# shellcheck source=test/lib.sh
. "$(dirname "$0")/lib.sh"

check_bytecode
check_no_machine_id

run g++ --version
run pkg-config --version
run rust-analyzer --version
# rust-analyzer reads the source of the standard library.
run test -f "$(rustc --print sysroot)/lib/rustlib/src/rust/library/std/src/lib.rs"
# With the self-update on, `rustup update` as root does its work and then exits 1.
run grep 'auto_self_update = "disable"' "$RUSTUP_HOME/settings.toml"
# A login bash sets PATH again.
run bash -lc 'cargo --version'
as_user sudo --non-interactive cargo --version

# Checks a new project that has one test and no dependency. $1 is the function that runs each command:
# `run` for root, and `as_user` for the user vscode. `stable` is the channel that most projects select.
check_project() {
  "$1" cargo new --quiet --lib project
  printf '[toolchain]\nchannel = "stable"\n' > project/rust-toolchain.toml
  cd project
  "$1" cargo fmt --check
  "$1" cargo clippy --quiet -- --deny warnings
  "$1" cargo test --quiet
}
(cd /root && check_project run)
(cd /home/vscode && check_project as_user)

# A project can change the toolchain: the user can write to it, and rustup can move folders that are in
# a layer of the image.
cd /home/vscode
as_user rustup component remove rust-src
