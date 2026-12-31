# Tasks

## 1. Build and test the image

Kind: behavior. Changes: `test/python.sh`, `Dockerfile`.

- [x] 1.1 Test that a project makes an environment and builds an extension, as root and as `vscode`, with no
  network.
  - Verification: `$ shellcheck -x test/python.sh`
- [x] 1.2 Add the stages `compilers` and `python`, and use `compilers` in the stage `rust`.
  - Verification: `$ hadolint Dockerfile`

## 2. Publish the image

Kind: workflows. Changes: `.github/workflows/image.yml`.

- [x] 2.1 Add the image to the test, push, verify and publish jobs, with a size limit.
  - Verification: `$ actionlint`

## 3. Documents

Kind: documents. Changes: `README.md`.

- [x] 3.1 Describe the image, when `base` is enough and how a project uses a different Python version.
  - Verification: `$ grep -c "devtools/python" README.md`
