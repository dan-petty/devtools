#!/usr/bin/env bash
# Writes the counts of a Grype scan of the Debian packages to the job summary, report-only: findings
# do not change the exit status. Debian sid always has open CVEs for the packages of the image, so a
# report with no finding from the data for sid is a scan that does not work, and it fails the test.
# Usage: test/grype.sh REPORT, with REPORT the JSON report of `grype --only-fixed`. In this report,
# the ignored matches are the findings that sid has not fixed.
set -euo pipefail

report=$1

if ! jq -e '[(.matches + (.ignoredMatches // []))[].matchDetails[].searchedBy.namespace]
    | index("debian:distro:debian:unstable")' "$report" > /dev/null; then
  echo "FAIL: Grype has no finding from the data for Debian sid. Distribution: $(jq -c .distro "$report")" >&2
  exit 1
fi

jq -r '
  def findings: map({cve: .vulnerability.id, severity: .vulnerability.severity});
  (.matches | findings) as $fixed
  | ((.ignoredMatches // []) | findings) as $open
  | "Debian packages, scanned by Grype \(.descriptor.version) with the data of \(.descriptor.db.status.built):",
    "",
    "| Severity | CVEs with a fix in sid that this image does not have | CVEs with no fix in sid |",
    "| --- | ---: | ---: |",
    (("Critical", "High", "Medium", "Low", "Negligible", "Unknown") as $severity
      | "| \($severity) | \([$fixed[] | select(.severity == $severity) | .cve] | unique | length) | \([$open[] | select(.severity == $severity) | .cve] | unique | length) |")
' "$report" | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
