# Tasks

## 1. Add Debian testing as the fallback

Kind: manifests. Changes: `Dockerfile`, `test/tools.sh`.

- [x] 1.1 In the apt step of the `base` stage, write the testing source and its priority 100, and add `--no-strict-pinning` to `apt-get install`.
  - Verification: `$ hadolint Dockerfile` exits 0
- [x] 1.2 Remove the testing source and its priority at the end of the same step, and make `test/tools.sh` fail when an apt file of the image names testing.
  - Verification: the CI step "Test the version of each tool" runs `test/tools.sh` in the image and exits 0. A pull request runs it on `linux/amd64`, and a release also on `linux/arm64`

## 2. Describe the fallback

Kind: documents. Changes: `README.md`.

- [x] 2.1 Describe the fallback in "Tool sources" and in the apt row of its table, and name the new check in the description of `test/tools.sh`.
  - Verification: `$ grep -c 'testing as the fallback' README.md` prints `1`
