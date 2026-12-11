# Tasks

## 1. Lock the tools

Kind: config edits. Changes: `mise.toml`, `mise.lock`.

- [x] 1.1 Add `lychee = "0.24.2"` and `rumdl = "0.4.1"` to `mise.toml`, then run
  `mise lock --platform linux-x64,linux-arm64`.
  - Verification: `$ grep -c 'rumdl\|lychee' mise.toml` prints `2`, and `grep -c 'lycheeverse/lychee/releases/download\|rvben/rumdl/releases/download' mise.lock` prints `4`

## 2. Name both commands in the copy loop

Kind: config edit. Changes: `Dockerfile`.

- [x] 2.1 Add `lychee` and `rumdl` to the `for command in` loop of the `mise-tools` stage.
  - Verification: `$ bash test/manifests.sh` exits 0 and prints `The copy loop of the Dockerfile names the 38 tools of mise.toml.`

## 3. Run both commands in the image test

Kind: test-only edit. Changes: `test/tools.sh`.

- [x] 3.1 Add `run lychee --version` after `run kustomize version`, and `run rumdl --version` after
  `run pv-migrate --version`, in the block of the tools of `mise.lock`.
  - Verification: `$ mise exec rumdl lychee -- sh -c 'rumdl --version && lychee --version'` exits 0

## Criteria

- Group 1: `mise install --locked rumdl lychee` exits 0.
- Group 2: `bash test/manifests.sh` exits 0 and prints no `FAIL:` line.
- Group 3: the image test of `test/tools.sh` prints `+ rumdl --version` and `+ lychee --version`, prints
  no `FAIL:` line and exits 0.
