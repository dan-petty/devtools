# Tasks

## 1. Build and test the image

Kind: behavior. Changes: `test/rust.sh`, `test/base.sh`, `test/lib.sh`, `Dockerfile`.

- [x] 1.1 Test a new project on the channel `stable`, as root and as `vscode`, with no network.
  - Verification: `$ shellcheck -x test/rust.sh test/base.sh test/lib.sh`
- [x] 1.2 Add the stages `rust-toolchain` and `rust`, and `zstd` to the stage `base`.
  - Verification: `$ hadolint Dockerfile`

## 2. Publish the image

Kind: workflows. Changes: `.github/workflows/image.yml`, `.github/actions/test-stack/action.yml`,
`.github/renovate.json`.

- [x] 2.1 Add the image to the test, push, verify and publish jobs, with a size limit.
  - Verification: `$ actionlint`
- [x] 2.2 Give the Rust image a Renovate pull request of its own.
  - Verification: `$ python3 -m json.tool .github/renovate.json`

## 3. Documents

Kind: documents. Changes: `README.md`, the archived change of #654.

- [x] 3.1 Describe the image, how a project adds a target, and the source of the toolchain.
  - Verification: `$ grep -c "devtools/rust" README.md`
- [x] 3.2 Correct the visibility of a new package in the archived change of #654.
  - Verification: `$ grep -c "visibility of its repository" openspec/changes/archive/2026-12-30-654-base-image/proposal.md`
