# Design

## Context

See the proposal's Why. The Trivy scan of the image stays, because it reads the Go binaries, the npm
packages and the Python packages.

## Goals / Non-Goals

Goals: a report of the open CVEs of the Debian packages; an alert for each fix that the image does not
have; a scan that stops working fails the job.

Non-Goals:

- No gate on the findings. A fix can come to sid minutes after a build, and a pull request must not
  wait for it.
- No Grype in the image. A consumer can use the image of Grype.

## Decisions

1. **Scan the package list, not the image.** The step copies `os-release` and the `dpkg` status file
   out of the image, and Grype reads these files only.
   - Rejected: scan the full image. Grype and Trivy then both report the binaries and the lock files,
     and Grype reads more than 2 GB of layers.
2. **The SARIF holds only the findings with a fix in sid.** No change in this repository closes the
   others.
   - Rejected: all findings. That gives 380 more alerts, and 203 of them have the severity Negligible.
3. **No cache for the database.** The compressed database is 244 MB, so a restore from the cache takes
   as long as the download, and a cache can hold old data.
4. **Grype comes from its own image.**
   - Rejected: `anchore/scan-action`. It writes one output format in each run, so the job summary would
     need a second scan.
   - Rejected: debsecan. It writes no SARIF.
   - Rejected: Debian stable as the base, only to get more scanners. The owner rejected this on
     2026-12-30, because sid gets the fixes earlier.
5. **A failed scan stops the test job, and not a release.** The scan depends on the download of its
   database. A release can hold security fixes, so the verify job continues after a failed scan.
