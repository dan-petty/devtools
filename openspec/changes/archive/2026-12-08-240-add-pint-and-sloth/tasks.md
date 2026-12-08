# Tasks

## 1. Pin and lock pint and sloth

Kind: manifests. Reads: `mise.toml`, `mise.lock`. Changes: `mise.toml`, `mise.lock`.

- [x] 1.1 Add `pint = "0.90.0"` and `sloth = "0.16.0"` to `mise.toml` and run `mise lock pint sloth --platform linux-x64,linux-arm64` to update `mise.lock`.
  - Verification: `$ grep -c 'pint\|sloth' mise.toml && grep -c 'pint\|sloth' mise.lock`

## 2. Install and test pint and sloth in the image

Kind: behavior. Reads: `Dockerfile`, `test/tools.sh`, `test/manifests.sh`. Changes: `Dockerfile`, `test/tools.sh`.

- [x] 2.1 Add `run pint version` and `run sloth version` to `test/tools.sh` so the offline tool test requires both commands.
  - Verification: `$ bash -n test/tools.sh`
- [x] 2.2 Add `pint` and `sloth` to the `for command in` copy loop in `Dockerfile` and build and test the image offline.
  - Verification: `$ bash test/manifests.sh && docker buildx build --tag devtools:test --load . && docker buildx build --builder default --no-cache --output type=cacheonly --build-arg DEVTOOLS=devtools:test --file test/tools.Dockerfile test`
