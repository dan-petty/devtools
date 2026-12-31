# Tasks

## 1. Build and test the image

Kind: behavior. Changes: `test/fullstack.sh`, `Dockerfile`.

- [x] 1.1 Test that the checks of the Python image pass and that `npm test` runs a module, as root and as `vscode`,
  with no network.
  - Verification: `$ shellcheck -x test/fullstack.sh`
- [x] 1.2 Add the stage `fullstack`.
  - Verification: `$ hadolint Dockerfile`

## 2. Publish the image

Kind: workflows. Changes: `.github/workflows/image.yml`, `.github/renovate.json`.

- [x] 2.1 Add the image to the test, push, verify and publish jobs, with a size limit.
  - Verification: `$ actionlint`
- [x] 2.2 Give the updates of Node a pull request of their own.
  - Verification: `$ jq '.packageRules[] | select(has("groupName") and .groupName == null) | .matchPackageNames' .github/renovate.json`

## 3. Documents

Kind: documents. Changes: `README.md`.

- [x] 3.1 Describe the image, the source of Node and how a project uses a different version.
  - Verification: `$ grep -c "devtools/fullstack" README.md`
