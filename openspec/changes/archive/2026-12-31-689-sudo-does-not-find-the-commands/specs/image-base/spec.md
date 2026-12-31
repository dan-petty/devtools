# Spec Delta

## MODIFIED Requirements

### Requirement: The login user can work in a dev container

The image SHALL have the user `vscode` with UID 1000, and its label `devcontainer.metadata` SHALL name that
user. The image SHALL start as root, because the `container:` of a GitHub job needs root. `sudo` SHALL find
each command on the `PATH` of the image, including `/usr/local/bin`, and the build SHALL validate
`/etc/sudoers.d/vscode` with `visudo`.

#### Scenario: The user makes a commit and a virtual environment

- **WHEN** `test/base.sh` runs `git commit`, `uv venv` and `sudo --non-interactive true` as `vscode` in the
  home folder of that user
- **THEN** each command exits 0 with no question

#### Scenario: The user runs a tool of /usr/local/bin with sudo

- **WHEN** `test/base.sh` runs `as_user sudo --non-interactive uv --version` in the image with no network
- **THEN** the command exits 0 and prints the version of uv

#### Scenario: The build validates the sudoers drop-in

- **WHEN** the build of the stage `base` runs `visudo --check -f /etc/sudoers.d/vscode`
- **THEN** the build succeeds only when the drop-in has valid sudo syntax
