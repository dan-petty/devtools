# Tasks

## 1. Build and test the image

Kind: behavior. Changes: `test/java.sh`, `Dockerfile`.

- [x] 1.1 Test that the JDK compiles and runs a class, as root and as `vscode`, with no network.
  - Verification: `$ shellcheck -x test/java.sh`
- [x] 1.2 Add the stage `java`.
  - Verification: `$ hadolint Dockerfile`

## 2. Publish the image

Kind: workflows. Changes: `.github/workflows/image.yml`.

- [x] 2.1 Add the image to the test, push, verify and publish jobs, with a size limit.
  - Verification: `$ actionlint`

## 3. Documents

Kind: documents. Changes: `README.md`.

- [x] 3.1 Describe the image, the source of its JDK and how a project uses a different JDK.
  - Verification: `$ grep -c "devtools/java" README.md`
