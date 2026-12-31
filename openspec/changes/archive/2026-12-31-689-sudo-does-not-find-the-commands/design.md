# Design

## Context

See the proposal's Why. In the stage `base`, `Dockerfile:278` writes `/etc/sudoers.d/vscode` with only the
rule `vscode ALL=(root) NOPASSWD:ALL`, and the Debian sudo package sets `secure_path` to
`/usr/sbin:/usr/bin:/sbin:/bin`. That path omits `/usr/local/sbin` and `/usr/local/bin`, where the image
puts its commands. The stage `base` keeps the default Debian `PATH`
`/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin`.

## Goals / Non-Goals

Goals:

- `sudo` runs each command of `/usr/local/bin` for the user `vscode` in `base` and each image on top of it.
- The build fails when `/etc/sudoers.d/vscode` has invalid sudo syntax.

Non-Goals:

- No change to `/etc/sudoers` and no new package.
- No assertion on the text of `/etc/sudoers.d/vscode` in the test scripts. The behavior tests run `sudo`,
  and the build runs `visudo`.

## Decisions

1. **Set `Defaults secure_path` in the existing `/etc/sudoers.d/vscode` drop-in.**
   The build already owns this file for the user `vscode`, and `Defaults secure_path` there is read after the
   `Defaults` of the main `/etc/sudoers`.
   - Rejected: edit `/etc/sudoers` directly. The Debian sudo package owns that file, and a package update or
     configuration merge can overwrite a local edit.
   - Rejected: add only `/usr/local/bin` to `secure_path`. The issue names `/usr/local/sbin` and
     `/usr/local/bin`, and the full `PATH` of the image keeps the setting as the single source.
2. **Validate the drop-in in the build with `visudo --check -f /etc/sudoers.d/vscode`.**
   The check runs in the same `RUN` step of stage `base`, after the write and `chmod 0440`, so the build fails
   at the step that creates the file. `visudo` 1.9.17p2 accepts a drop-in with `Defaults secure_path`, and
   exits 1 for invalid syntax.
   - Rejected: validate it only in a test script. A malformed drop-in breaks `sudo` for every command of the
     image, and the image build should not produce it.
3. **Keep `RUSTUP_HOME` and `RUSTUP_PERMIT_COPY_RENAME` with `env_keep` in `/etc/sudoers.d/rust`.**
   `sudo` clears the environment, so `cargo` of the image `rust` starts and then finds no toolchain:
   `rustup could not choose a version of cargo to run`. The stage `rust` sets the two variables, so it also
   writes the drop-in, and `visudo` checks it. `CARGO_HOME` is not set, so root has its own `~/.cargo`.
   - Rejected: a default toolchain in `/root/.rustup`. It is a second copy or a link of the toolchain folder.
4. **Test the behavior through `sudo` in `test/base.sh` and `test/rust.sh`.**
   `test/base.sh` adds `as_user sudo --non-interactive uv --version`, and `test/rust.sh` adds
   `as_user sudo --non-interactive cargo --version`. Both fail today with `command not found` and exit 1.
   - Rejected: read `/etc/sudoers.d/vscode` in a test. That asserts a value of a file and does not prove that
     `sudo` resolves the commands.

## Risks / Trade-offs

- [The drop-in also affects `python` and `java`, which inherit `base`] → The setting only widens `sudo`'s
  search path to directories that are already on `PATH`; the user already has `NOPASSWD:ALL`.
- [A sudoers syntax change in a future sudo package] → The build runs `visudo --check` from the same image,
  so the first build with the new package validates the file and fails if it is invalid.
