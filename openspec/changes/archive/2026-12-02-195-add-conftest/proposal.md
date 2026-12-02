# Proposal

## Why

The image has no tool that checks a policy on the YAML of a repository (#195). dan-petty/homelab checks its Argo CD Applications with its own Python script, and the owner decided on 2026-12-02 to replace custom checks with standard tools. conftest, the CLI of Open Policy Agent, is the standard tool for a policy on structured files.

## What Changes

- Add `conftest = "0.71.1"` to `mise.toml`, and its URLs and checksums for `linux-x64` and `linux-arm64` to `mise.lock` (`mise lock --platform linux-x64,linux-arm64 conftest`).
- Add `conftest` to the copy loop of the `Dockerfile`.
- Run `conftest --version` in `test/tools.sh`, beside the other tools of `mise.lock`.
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

- `mise ls-remote conftest` (mise 2026.12.1) lists 0.71.1 as the last version. The release v0.71.1 of open-policy-agent/conftest is not a prerelease, and GitHub gives its date as 2026-10-06, so it is two months old.
- The mise registry maps `conftest` to `aqua:open-policy-agent/conftest`. `mise lock` wrote the two platforms and changed no other line of `mise.lock`. The provenance is `github-attestations`.
- `mise install --locked conftest` with an empty data folder installed the tool, and `conftest --version` printed `Conftest: 0.71.1` and `OPA: 1.21.1`.
- `bash test/manifests.sh` printed "The copy loop of the Dockerfile names the 32 tools of mise.toml." It failed with the name `conftest` before the `Dockerfile` change.

## Existing Tool Considered

conftest (Apache-2.0, maintained by the Open Policy Agent project) covers the need. The image installs it as it installs each other binary tool: mise with a locked checksum, and Renovate for the updates. The change builds no code and deletes no code.

## Dependencies

None. A policy in dan-petty/homelab that uses conftest waits on a release of this image.
