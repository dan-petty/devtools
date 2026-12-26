# Proposal

## Why

`devops devcontainer backup-state` and `restore-state` of dan-petty/devops-cli (dan-petty/devops-cli#11581) run restic, and the devcontainer image takes its tools from this image. The image has no restic, so each of the two commands exits 1 with an install hint, and no container makes a backup (#568).

## What Changes

- Add `restic = "0.20.0"` to `mise.toml`, and its URLs and checksums for `linux-x64` and `linux-arm64` to `mise.lock`.
- Add `restic` to the copy loop of the `Dockerfile`, and run `restic version` in `test/tools.sh`.
- Name restic in `README.md` as the exception from the rule for apt.
- The change fits one pull request.

## Capabilities

### New Capabilities

- `image-restic`: the `restic` command of the image.

### Modified Capabilities

None.

## Impact

- Code: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`
- Documentation: `README.md`

## Feasibility

- `git grep -il restic` finds no file of the image at 1.18.3.
- `mise registry` (2026.12.8) names `restic` as `aqua:restic/restic`. 0.20.0 is the last release, of 2026-11-19, and it is not a prerelease.
- The two checksums that `mise lock` wrote are equal to the lines of the file `SHA256SUMS` of the release.
- `mise install --locked restic` with an empty data folder installed the binary for each platform. The amd64 one printed `restic 0.20.0 compiled with go1.27.4 on linux/amd64`.
- `bash test/manifests.sh` failed with the name `restic` before the change of the `Dockerfile`, and it passes after it.

## Existing Tool Considered

[restic](https://github.com/restic/restic) (BSD-2-Clause) covers the need. The change builds no code and deletes no code.

## Dependencies

None.
