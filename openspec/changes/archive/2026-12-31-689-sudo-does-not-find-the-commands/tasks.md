# Tasks

## 1. Sudo finds the commands of /usr/local/bin

Kind: behavior. Changes: `test/base.sh`, `test/rust.sh`, `Dockerfile`.

- [x] 1.1 Add `as_user sudo --non-interactive uv --version` after the existing `as_user sudo --non-interactive
  true` line of `test/base.sh`, and add `as_user sudo --non-interactive cargo --version` to `test/rust.sh`.
  Both fail on the current images with `sudo: uv: command not found` and `sudo: cargo: command not found`,
  and exit 1.
  - Verification: `$ shellcheck -x test/base.sh test/rust.sh`
- [x] 1.2 In the `RUN` step of the stage `base` of `Dockerfile` that creates `/etc/sudoers.d/vscode`, write
  `Defaults secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"` before
  `vscode ALL=(root) NOPASSWD:ALL`, and after `chmod 0440 /etc/sudoers.d/vscode` run
  `visudo --check -f /etc/sudoers.d/vscode` in the same step.
  - Verification: `$ hadolint Dockerfile`
- [x] 1.3 In the stage `rust` of `Dockerfile`, write `Defaults env_keep += "RUSTUP_HOME
  RUSTUP_PERMIT_COPY_RENAME"` to `/etc/sudoers.d/rust`, with mode 0440 and `visudo --check`. Without it,
  `sudo cargo` finds no toolchain.
  - Verification: `$ hadolint Dockerfile`

## Workflow follow-up

- Pending an agent: after the merge, read the first run of `image.yml` on `main` for the merged commit with `devops gh api "repos/dan-petty/devtools/actions/workflows/image.yml/runs?branch=main&per_page=5" -q '.workflow_runs[] | "\(.id) \(.head_sha) \(.conclusion)"'` and its jobs with `devops gh api repos/dan-petty/devtools/actions/runs/<run-id>/jobs -q '.jobs[] | "\(.name) \(.conclusion)"'`; post one comment on #689 giving the result: the jobs `Build, test and scan (linux/amd64)` and `Build, test and scan (linux/arm64)` of the conclusion `success`, and `CI gate` of the conclusion `success`.
