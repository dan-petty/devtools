# Tasks

## 1. Install restic with mise

Kind: other. Reads: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`, `test/manifests.sh`. Changes: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`, `README.md`.

- [x] 1.1 Add `restic = "0.20.0"` to `mise.toml` and `run restic version` to `test/tools.sh`. Run `mise lock --platform linux-x64,linux-arm64 restic`, and add `restic` to the copy loop of the `Dockerfile`. Name restic in the rule for apt of `README.md`.
  - Verification: `$ bash test/manifests.sh`

## Criteria

- Group 1: The copy loop of the Dockerfile names each tool of `mise.toml`, restic included, and the image test of the CI runs `restic version` on amd64 and arm64.
- Pending person: A release of the image holds the change; no test of this repository can assert it.
