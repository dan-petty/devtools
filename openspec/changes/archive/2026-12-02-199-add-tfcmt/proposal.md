# Proposal

## Why

The workflow `tf-github.yml` of dan-petty/infra (dan-petty/infra#372) runs tfcmt to post the plan of OpenTofu as one pull request comment (#199). The image has OpenTofu and has no tfcmt. So the workflow downloads tfcmt with curl and a SHA-256 that a person keeps by hand, in two jobs. The owner decided on 2026-12-02 that a workflow does not install a package: the tools come from the devtools image.

## What Changes

- Add `"aqua:suzuki-shunsuke/tfcmt" = "4.14.21"` to `mise.toml`, and its URLs and checksums for `linux-x64` and `linux-arm64` to `mise.lock` (`mise lock --platform linux-x64,linux-arm64 "aqua:suzuki-shunsuke/tfcmt"`).
- Add `tfcmt` to the copy loop of the `Dockerfile`.
- Run `tfcmt --version` in `test/tools.sh`, beside the other tools of `mise.lock`.
- Update the comment of `mise.toml` about the backends: a tool with no short name uses the aqua or the github backend.
- Carry no spec delta (`skip_specs: true`): the change adds a tool to an image, and the repository holds no living spec.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Code: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`

## Feasibility

- `mise ls-remote aqua:suzuki-shunsuke/tfcmt` (mise 2026.12.0) lists 4.14.21 as the last version. The release v4.14.21 of suzuki-shunsuke/tfcmt is not a prerelease, and GitHub gives its date as 2026-11-16.
- The mise registry has no short name `tfcmt` (`mise ls-remote tfcmt` fails). The registry lists the backend `aqua:suzuki-shunsuke/tfcmt`, so the key names it. `mise lock` wrote the two platforms with the provenance `github-attestations`.
- `mise install --locked` with an empty data folder installed the tool, and `tfcmt --version` printed `tfcmt version 4.14.21`.
- `bash test/manifests.sh` failed with the name `tfcmt` before the `Dockerfile` change. It printed "names the 33 tools of mise.toml" after it.

## Existing Tool Considered

tfcmt (MIT, suzuki-shunsuke) covers the need. The image installs it as it installs each other binary tool: mise with a locked checksum, and Renovate for the updates. The change builds no code and deletes no code.

## Dependencies

None. The removal of the two install steps from `tf-github.yml` in dan-petty/infra waits on a release of this image.
