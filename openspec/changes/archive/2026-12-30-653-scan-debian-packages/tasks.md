# Tasks

## 1. Scan the Debian packages

Kind: test-only edits. Changes: `.github/actions/scan-packages/action.yml`,
`.github/actions/test-image/action.yml`, `.github/workflows/image.yml`, `test/grype.sh`.

- [x] 1.1 Add the check and the job summary of the Grype report.
  - Verification: `$ shellcheck test/grype.sh`
- [x] 1.2 Add the action, and run it in the test action and in the verify job.
  - Verification: `$ actionlint`

## 2. Documents

Kind: documents. Changes: `README.md`.

- [x] 2.1 Describe the scan in the steps of the two jobs, and correct the reason for the 0 of Trivy.
  - Verification: `$ grep -c "scan-packages" README.md`
