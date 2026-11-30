# Tasks

## 1. Replace Popeye with Polaris

Kind: other. Reads: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`, `test/manifests.sh`. Changes: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`.

- [x] 1.1 Replace `popeye` with `polaris = "10.2.7"` in `mise.toml`, run `mise lock polaris --platform linux-x64,linux-arm64`, and remove the `popeye` entry of `mise.lock`. Name `polaris` in the copy loop of the `Dockerfile`, and print its version in `test/tools.sh`.
  - Verification: `$ bash test/manifests.sh`
