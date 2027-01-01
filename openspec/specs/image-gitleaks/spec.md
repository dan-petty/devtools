# image-gitleaks Specification

## Purpose

The gitleaks binary that the devtools and base images put on `PATH`, built from the pinned upstream
release without the `gore2regex` tag so that every start stays within its processor-time budget while
keeping the reported version, findings and Renovate updates.

## Requirements

### Requirement: gitleaks is built without the gore2regex tag

The image SHALL build gitleaks from the Go module `github.com/zricethezav/gitleaks/v8` at the pinned
version with no build tag, so that the installed binary does not contain the `gore2regex` build tag.

#### Scenario: Module metadata has no gore2regex tag

- **WHEN** `test/tools.sh` runs `go version -m "$(command -v gitleaks)"` in the devtools image
- **THEN** the output names `github.com/zricethezav/gitleaks/v8` and contains no `gore2regex`, and the
  script exits 0

### Requirement: gitleaks reports the pinned version

The installed gitleaks binary SHALL report the release version through `gitleaks version`, set from
the `GITLEAKS_VERSION` build argument with linker flags.

#### Scenario: Version matches the module metadata in devtools

- **WHEN** `test/tools.sh` runs `gitleaks version` and compares it with the module version that
  `go version -m "$(command -v gitleaks)"` prints in the devtools image
- **THEN** both values are equal, both are `X.Y.Z` without a leading `v`, and the script exits 0

#### Scenario: Version is a release version in base

- **WHEN** `test/base.sh` runs `gitleaks version` in the base image
- **THEN** the output matches `X.Y.Z` and the script exits 0

### Requirement: gitleaks starts within the processor-time budget

A start of the installed gitleaks binary SHALL use less than 0.5 s of user plus system processor time.

#### Scenario: Startup processor time in the image

- **WHEN** `test/tools.sh` measures the user and system time of `gitleaks version` in the devtools
  image
- **THEN** the sum is less than 0.5 s and the script exits 0

### Requirement: gitleaks reports the same six findings

The installed gitleaks binary SHALL report the same findings as the released binary for one synthetic
value of each of six default rules.

#### Scenario: Six-rule scan of a temporary repository

- **WHEN** `test/tools.sh` creates a temporary git repository with one runtime-generated value for
  each of the rules `aws-access-token`, `github-pat`, `gitlab-pat`, `slack-bot-token`,
  `stripe-access-token` and `npm-access-token`, scans it with `gitleaks detect` and writes a JSON
  report
- **THEN** the report holds exactly six findings with those rule IDs, one file per rule, every
  `StartLine` equal to 2 and every `StartColumn` equal to 2, and the script exits 0

### Requirement: Mise no longer installs gitleaks

`mise.toml` and `mise.lock` SHALL not name gitleaks, the copy loop of the `mise-tools` stage SHALL
not name it, and the build SHALL still complete with `mise install --locked`.

#### Scenario: Manifest check stays consistent

- **WHEN** `bash test/manifests.sh` runs at the repository root after the change
- **THEN** the command exits 0 and prints `The copy loop of the Dockerfile names the` followed by the
  number of tools of `mise.toml`

#### Scenario: Locked mise install succeeds in the image build

- **WHEN** the image workflow builds the `mise-tools` stage with `mise install --locked`
- **THEN** the step succeeds without gitleaks in `mise.lock`

### Requirement: Renovate tracks the gitleaks version

`.github/renovate.json` SHALL have a custom regex manager that reads `ARG GITLEAKS_VERSION` in
`Dockerfile` with the `github-releases` datasource for `gitleaks/gitleaks`, and Renovate SHALL still
propose the next gitleaks release.

#### Scenario: Renovate configuration validates

- **WHEN** `npx --yes --package renovate renovate-config-validator --strict .github/renovate.json`
  runs on the checkout
- **THEN** the command exits 0

#### Scenario: Renovate proposes the next gitleaks release

- **WHEN** a newer gitleaks release exists and Renovate runs with `.github/renovate.json` after the
  change
- **THEN** Renovate opens a pull request that changes the value of `GITLEAKS_VERSION` in `Dockerfile`
  to the new release without a leading `v`
