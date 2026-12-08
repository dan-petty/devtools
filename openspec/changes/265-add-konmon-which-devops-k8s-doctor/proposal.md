# Proposal: #265

## Why

`devops k8s doctor` of dan-petty/devops-cli runs `konmon check orphaned -o json` to find the
workloads that no Argo CD Application manages (#265). The devcontainer of dan-petty/devops-cli and
its runner image start from this image, and no image of this repository puts `konmon` on `PATH`, so
the doctor skips the check and prints one finding of the severity `warning`: `konmon executable is
missing from PATH; unmanaged workloads were not checked.` A command that a workflow of a downstream
repository runs belongs in this image, as `pv-migrate` does for `devops k8s volume move`.

## What Changes

- Add `"github:guettli/konmon" = "v0.1.1"` to `mise.toml`, with a comment above it and in the
  alphabetical place of the backend keys.
- Lock the tool for `linux-x64` and `linux-arm64` in `mise.lock` with the download URL and the
  sha256 checksum of each platform.
- Name `konmon` in the copy loop of the `mise-tools` stage of `Dockerfile`, so `/usr/local/bin/konmon`
  is a real file of the image.
- Add `run konmon version` to `test/tools.sh`, between `run k9s version --short` and
  `run kube-linter version`.
- No document changes: `README.md` names no tool of `mise.toml`, and konmon has a `linux/arm64`
  build, so the list of tools without one stays empty.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-konmon`: the `konmon` command that the image puts on `PATH`, from the locked download of
  `linux-x64` and `linux-arm64`, proven by the manifest check and by the offline tool test.

### Modified Capabilities

None.

## Impact

- Code: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`.
- Image: `/usr/local/bin/konmon` (v0.1.1, 78,272,664 bytes) in the `mise-tools` layer of both
  platforms.
- Consumers: the devcontainer and the runner image of dan-petty/devops-cli get the command with the
  devtools release that holds this change, which Renovate brings into that repository. Its
  `devops k8s doctor` then runs the orphaned check. dan-petty/devops-cli needs no code change.

## Feasibility

Confirmed on 2026-12-08 with mise 2026.12.5 on linux-x64, against upstream and against a copy of
this checkout.

- `mise ls-remote github:guettli/konmon` lists `0.1.1` as the newest release outside the 24-hour
  `minimum_release_age` cutoff, and warns that 9 newer releases are hidden.
- `mise lock github:guettli/konmon --platform linux-x64,linux-arm64` with the pin `v0.1.1` writes one
  block to `mise.lock` and changes no other line: `lockfile_version = 4` stays, and the two URLs are
  `.../download/v0.1.1/konmon-linux-amd64` and `.../download/v0.1.1/konmon-linux-arm64`.
- The checksums that `mise lock` wrote equal the lines `konmon-linux-amd64` and `konmon-linux-arm64`
  of the release's `checksums.txt`: `9c6dc56a…` and `7a219e16…`.
- `mise install --locked github:guettli/konmon` exits 0, and `mise which konmon` prints
  `<install>/0.1.1/konmon`: the github backend removes the `-linux-amd64` suffix of the single-file
  asset, so the command is `konmon`. `mise exec -- konmon version` prints `v0.1.1`, and
  `mise exec -- konmon check orphaned --help` exits 0.
- A pin of the newest release `v0.1.10` (published 2026-12-08T06:08:14Z) does not lock today:
  `refusing to install github:guettli/konmon@0.1.10: minimum_release_age chose 0.1.10 by a release
  older than the cutoff`.
- `bash test/manifests.sh` in a copy of this checkout with `konmon` in `mise.toml` and in the copy
  loop prints `The copy loop of the Dockerfile names the 37 tools of mise.toml.` and exits 0.
  `test/manifests.sh` needs no mapping for the key: the name after the last slash of
  `github:guettli/konmon` is the command `konmon`.
- The blocking condition of the issue is gone: the tools of #240 (`pint`, `sloth`) and of #256 (`go`)
  are in `mise.toml` and in `test/tools.sh` at this commit, so those changes have merged.

## Existing Tool Considered

`guettli/konmon` (`https://github.com/guettli/konmon`, Apache-2.0) is the tool, and the alternatives
check of 2026-12-07 in the issue body gives the verdict `in-use`. The owner adopted it on
`dan-petty/devops-cli#5480` on 2026-11-24, and `dan-petty/devops-cli#7186` already runs
`konmon check orphaned -o json`. This change builds no code and deletes no code: it installs a
released binary. It answers the three gaps that the check names. mise has no registry short name for
konmon, so the `github:` backend installs the single binary. The JSON output can change before 1.0,
so the pin of `mise.toml` and the checksums of `mise.lock` hold one release, and only a Renovate pull
request brings a new one. konmon needs a kubeconfig and cluster access, so the image installs only
the command, and the check runs in the devcontainer of dan-petty/devops-cli.
