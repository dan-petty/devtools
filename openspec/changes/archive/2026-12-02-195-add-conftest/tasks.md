# Tasks

## 1. Install conftest with mise

Kind: other. Reads: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`, `test/manifests.sh`. Changes: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`.

- [x] 1.1 Add `conftest = "0.71.1"` to `mise.toml` and run `mise lock --platform linux-x64,linux-arm64 conftest`. Add `conftest` to the copy loop of the `Dockerfile`, and run `conftest --version` in `test/tools.sh`.
  - Verification: `$ bash test/manifests.sh`

## Criteria

- Group 1: The copy loop of the Dockerfile names each tool of `mise.toml`, conftest included.
- Pending person: A release of the image holds the change; no test of this repository can assert it.
