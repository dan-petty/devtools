# Tasks

## 1. Build the image

Kind: manifests. Changes: `Dockerfile`.

- [x] 1.1 Add the stage `base`, and give the stage of the apt packages of `devtools` the name `apt-tools`.
  - Verification: `$ hadolint Dockerfile`

## 2. Test the image

Kind: test-only edits. Changes: `test/base.sh`, `test/lib.sh`, `test/tools.sh`, `test/tools.Dockerfile`,
`.github/actions/test-stack/action.yml`, `.github/actions/test-image/action.yml`.

- [x] 2.1 Test each tool and the work of the login user, with no network.
  - Verification: `$ shellcheck test/*.sh`
- [x] 2.2 Build, measure, test and scan the image in the test jobs.
  - Verification: `$ zizmor --offline .github`

## 3. Publish the image

Kind: manifests. Changes: `.github/workflows/image.yml`.

- [x] 3.1 Run the push, verify and publish jobs for each image.
  - Verification: `$ actionlint`

## 4. Documents

Kind: documents. Changes: `README.md`.

- [x] 4.1 Name the images, their contents and their user, and the new step of the test job.
  - Verification: `$ grep -c "devtools/base" README.md`

## Workflow follow-up

- After the first release with this change, a person sets the visibility of the package `devtools/base` to
  public in its settings on GitHub. GitHub has no API for this setting.
