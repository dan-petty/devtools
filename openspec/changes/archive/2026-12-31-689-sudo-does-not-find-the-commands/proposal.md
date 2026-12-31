# Proposal: #689

## Why

In `devtools/base` and each image on top of it, `sudo` does not find the commands of `/usr/local/bin`, so the
user `vscode` gets `sudo: uv: command not found` in `base` and `sudo: cargo: command not found` in `rust`
(#689). The Debian sudo package sets `secure_path` without `/usr/local/bin`, while the images put uv, mise, gh,
gitleaks, pre-commit and the Rust commands there. Without `sudo`, the commands work.

## What Changes

- The build of the stage `base` writes `Defaults secure_path` in `/etc/sudoers.d/vscode` with the `PATH` of
  the image: `/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin`.
- The build validates `/etc/sudoers.d/vscode` with `visudo --check -f /etc/sudoers.d/vscode` after it writes
  the file.
- The build of the stage `rust` writes `Defaults env_keep` for `RUSTUP_HOME` and `RUSTUP_PERMIT_COPY_RENAME`
  in `/etc/sudoers.d/rust`. `sudo` clears the environment, and without them `cargo` finds no toolchain.
- `test/base.sh` runs `as_user sudo --non-interactive uv --version`, and `test/rust.sh` runs
  `as_user sudo --non-interactive cargo --version`. Both fail today.
- Fits in one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `image-base`: the user `vscode` runs each command of `/usr/local/bin` with `sudo`, and the build validates
  the sudoers drop-in.
- `image-rust`: the user `vscode` runs the Rust commands of `/usr/local/bin` with `sudo`.

## Impact

- Code: `Dockerfile`, `test/base.sh`, `test/rust.sh`.
- Images: `base`, `python`, `rust` and `java` inherit the drop-in. The user `vscode` already has all rights of
  root with no password, so the longer `secure_path` gives no new right.

## Feasibility

**Premise verdict:** holds

Confirmed against the repository and the sudo package of Debian sid:

- `Dockerfile:278` writes only `vscode ALL=(root) NOPASSWD:ALL` to `/etc/sudoers.d/vscode`, with no `Defaults
  secure_path`, and `Dockerfile:279` sets its mode to 0440.
- The review comment of the merged pull request #687 (merged on 2026-12-31) records the failure on the
  published `devtools/base` 1.24.2 image: `sudo python3` printed `sudo: python3: command not found`, because
  `secure_path` of sudo in sid is `/usr/sbin:/usr/bin:/sbin:/bin`.
- With `visudo` 1.9.17p2 of Debian sid, `visudo --check -f` exited 0 and printed `parsed OK` for a file with
  `Defaults secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"`, and exited 1 for a
  file with invalid sudoers syntax.
- The stage `base` sets no `PATH`; it keeps the default Debian path
  `/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin`.

## Existing Tool Considered

The alternatives check of #689 found no open tool; the need is one `Defaults secure_path` setting in an
existing sudoers drop-in. The change uses `visudo` from the Debian sudo package, already installed in the
image, to validate the drop-in during the build. It deletes no internal code and builds no tool.
