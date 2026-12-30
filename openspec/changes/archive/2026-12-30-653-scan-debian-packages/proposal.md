# Proposal: #653

## Why

No scan reads the Debian packages of the image (#653). Trivy 0.77.0 reads 781 packages, has no
advisories for sid, reports 0 findings and exits 0. That 0 is a gap in the data, not a clean result.

## What Changes

- A new local action, `.github/actions/scan-packages`, scans the Debian packages of an image with
  Grype. The test action runs it on the image under test, and the verify job runs it on the pushed
  image.
- The scan is report-only. The SARIF holds only the findings that sid has fixed, because the next build
  of the image closes them. The job summary also counts the CVEs with no fix in sid.
- `test/grype.sh` fails the job when the report has no finding from the data for sid. Sid always has
  open CVEs for these packages, so an empty report is a scan that does not work.
- The README names the correct reason for the 0 of Trivy, and says what a Grype alert means.
- No consumer sees a difference, because the change is in the CI only. So it has no spec delta.
- Fits in one pull request.

## Impact

- Code: `.github/actions/scan-packages/action.yml`, `.github/actions/test-image/action.yml`,
  `.github/workflows/image.yml`, `test/grype.sh`, `README.md`.
- Code scanning: a new tool, Grype, with 4 categories.
- Each job downloads the Grype database, 244 MB compressed.

## Feasibility

Confirmed on 2026-12-30 with Grype 0.124.0 on the package list of devtools 1.20.0:

- Grype uses the data `debian:distro:debian:unstable` and gives 524 findings. Trivy 0.77.0 gives 0 on
  the same list.
- 144 of the findings have a fix in sid. For example, the fix of CVE-2026-161184 is
  OpenSSH 10.7p2-1, and the image has 10.6p2-2.
- One run with `--only-fixed` writes the JSON report and the SARIF. The SARIF has the 144 findings, and
  the report has the other 380 as ignored matches.
- `test/grype.sh` exits 0 on this report, and exits 1 on a report with no finding.

## Existing Tool Considered

Grype has this function, and its image runs as a step at a pinned digest, as zizmor does. The change
builds one script of 27 lines for the check and the job summary. It deletes no internal code.
