# Proposal

## Why

Popeye is not actively maintained: the newest release of `derailed/popeye` is v0.22.1 of 2025-01-28, and the newest commit on its default branch is of 2025-04-14. dan-petty/devops-cli#7872 replaces Popeye with Polaris in `devops k8s audit` (#136).

## What Changes

- Replace `popeye = "0.22.1"` with `polaris = "10.2.7"` in `mise.toml`, and its URL, checksum and provenance for `linux-x64` and `linux-arm64` in `mise.lock`.
- Replace `popeye` with `polaris` in the copy loop of the `Dockerfile` and in `test/tools.sh`.
- Carry no spec delta: the repository holds no `src/` package and no living spec, so no requirement can name code that a behavior test changes.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Code: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`
- Documents: none. `README.md` names no tool of this change.
- The image holds no `popeye` command. A devops-cli release without dan-petty/devops-cli#7872 then reports that its cluster audit did not run, until it has that change.

## Feasibility

- Polaris v10.2.7 (2026-11-25), Apache-2.0, not archived, last push 2026-11-27 (GitHub API, 2026-11-30).
- The mise registry has the short name `polaris` (`aqua:FairwindsOps/polaris`).
- `mise lock polaris --platform linux-x64,linux-arm64` (mise 2026.11.15) wrote the two platforms with `provenance = "cosign"`.
- `mise install --locked polaris` with an empty data folder installed it, and the binary printed `Polaris version:10.2.7`.
- `bash test/manifests.sh`, `hadolint Dockerfile test/*.Dockerfile` and `shellcheck test/*.sh` exited 0.

## Existing Tool Considered

Polaris is the open tool that replaces Popeye. dan-petty/devops-cli#7872 holds the comparison with Trivy, kor and Kubescape. The change builds no code of its own and deletes no code.

## Dependencies

None.
