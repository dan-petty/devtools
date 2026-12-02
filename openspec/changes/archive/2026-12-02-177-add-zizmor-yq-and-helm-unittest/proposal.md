# Proposal

## Why

The reusable workflows of dan-petty/github-workflows run in this image (`container:`), and the owner decided on 2026-12-02 to remove each `mise.toml` and `mise.lock` from every repository except this one. The image must then carry each tool that the workflows use. The `mise.toml` of dan-petty/github-workflows lists 17 binary tools. The image has 14 of them. It has no zizmor, no yq and no helm-unittest. It has no yamllint either (#177).

## What Changes

- Add `zizmor = "1.33.1"`, `yq = "4.54.3"` and `"github:helm-unittest/helm-unittest" = "v1.3.0"` to `mise.toml`, the versions of dan-petty/github-workflows, and their URLs and checksums for `linux-x64` and `linux-arm64` to `mise.lock` (`mise lock --platform linux-x64,linux-arm64`).
- Add `untt`, `yq` and `zizmor` to the copy loop of the `Dockerfile`. The command of helm-unittest is `untt`, and `test/manifests.sh` maps the tool `helm-unittest` to it.
- Run the three commands in `test/tools.sh`, beside the other tools of `mise.lock`. `untt` has no version option, so the test runs `untt --help`.
- Add `yamllint` to the apt step of the `Dockerfile`. Debian sid has version 1.38.0, the version of `uv.lock` of dan-petty/github-workflows.
- Run `yamllint --version` in `test/tools.sh`.
- Fix the two places that say "the image has no zizmor": the comment in `.github/workflows/image.yml` and step 2 of the test job in `README.md`. The step runs before the build, so it still takes zizmor from its official image.
- Carry no spec delta: the repository holds no living spec, so no requirement can name code that a behavior test changes.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Code: `mise.toml`, `mise.lock`, `Dockerfile`, `test/manifests.sh`, `test/tools.sh`
- Documents: `README.md` (one sentence)
- Workflows: `.github/workflows/image.yml` (one comment)

## Feasibility

- `mise ls-remote` (mise 2026.12.0) lists yq 4.54.3, zizmor 1.33.1 and helm-unittest 1.3.0, so the registry has each version of dan-petty/github-workflows.
- The mise registry maps `yq` to `aqua:mikefarah/yq` and `zizmor` to `aqua:zizmorcore/zizmor`. Debian sid has no zizmor and no helm-unittest, and its `yq` is the Python yq 4.4.5, not mikefarah yq (sources.debian.org, 2026-12-02), so apt cannot give any of the three.
- `mise lock --platform linux-x64,linux-arm64` wrote the two platforms of each tool and changed no other line of `mise.lock`. The provenance is `cosign` for yq and `github-attestations` for zizmor.
- `mise install --locked yq zizmor github:helm-unittest/helm-unittest` with an empty data folder installed the three tools. `yq --version` printed `v4.54.3` and `zizmor --version` printed `1.33.1`. The helm-unittest release gives the command `untt`, which dan-petty/github-workflows runs in `scripts/k8s-validate.sh`, and `mise which helm-unittest` fails with "it provides: untt".
- Debian sid has `yamllint` 1.38.0 (sources.debian.org, 2026-12-02).
- `bash test/manifests.sh` printed "The copy loop of the Dockerfile names the 31 tools of mise.toml."

## Existing Tool Considered

zizmor, mikefarah yq, helm-unittest and yamllint are the open, maintained tools that the workflows already use. The image installs each as it installs each other tool of its kind: mise for the binary tools and apt for yamllint. The change builds no code of its own and deletes no code.

## Dependencies

None. Removing the `mise.toml` of dan-petty/github-workflows waits on a release of this image.
