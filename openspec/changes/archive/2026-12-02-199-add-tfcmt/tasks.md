# Tasks

## 1. Install tfcmt with mise

Kind: other. Reads: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`, `test/manifests.sh`. Changes: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`.

- [x] 1.1 Add `"aqua:suzuki-shunsuke/tfcmt" = "4.14.21"` to `mise.toml` and run `mise lock --platform linux-x64,linux-arm64 "aqua:suzuki-shunsuke/tfcmt"`. Add `tfcmt` to the copy loop of the `Dockerfile`, and run `tfcmt --version` in `test/tools.sh`.
  - Verification: `$ bash test/manifests.sh`

## Criteria

- Group 1: The copy loop of the Dockerfile names each tool of `mise.toml`, tfcmt included.
- Pending person: A release of the image holds the change; no test of this repository can assert it.
