# image-ci Specification

## Purpose

The GitHub Actions workflow that builds, tests, scans and publishes the devtools image of each platform, and the check that reports its result on a pull request, a push to `main` and a release.

## Requirements

### Requirement: The arm64 test job runs for a pull request that changes a file of the image

The workflow `.github/workflows/image.yml` SHALL run the job `Build, test and scan (linux/arm64)` on a pull request that changes `Dockerfile`, `.dockerignore`, `mise.toml`, `mise.lock`, a file under `npm/`, `python/` or `test/`, `.github/workflows/image.yml` or a file under `.github/actions/`, and on each event that publishes a release. It SHALL skip that job on a pull request that changes no such file.

#### Scenario: A pull request changes a Dockerfile

- **WHEN** a pull request changes `Dockerfile` and its run of `image.yml` starts.
- **THEN** `pre-commit run check-yaml --all-files` exits 0, and the live read of that run finds the job `Build, test and scan (linux/arm64)` not skipped, with the conclusion `success`.

#### Scenario: A pull request changes a lock file of a tool

- **WHEN** a pull request changes `mise.lock` or a file under `python/` and its run of `image.yml` starts.
- **THEN** `actionlint` exits 0, and the live read of that run finds the job `Build, test and scan (linux/arm64)` not skipped, with the conclusion `success`.

#### Scenario: A pull request changes no file of the image

- **WHEN** a pull request changes only `README.md` or only `openspec/`, and its run of `image.yml` starts.
- **THEN** `zizmor --offline .github/workflows` exits 0, and the live read of that run finds the job `Build, test and scan (linux/arm64)` skipped, with the job `Find the changed files` of the conclusion `success`.

#### Scenario: A release run still tests both platforms

- **WHEN** the run of `image.yml` publishes a release, from a tag `vX.Y.Z` or a weekly rebuild, and changes no pull request file.
- **THEN** `actionlint` exits 0, and the live read of that run finds the job `Build, test and scan (linux/arm64)` not skipped.

### Requirement: The file list of a pull request decides the arm64 test

The job `Find the changed files` of the workflow SHALL read the file names of the pull request from the files endpoint of the GitHub REST API, on each page, and SHALL fail the run when the read fails. Each event that is not a pull request SHALL output no image change.

#### Scenario: The read of the pull request files fails

- **WHEN** the step `Find the changed files` cannot read the file list, for example on an API error.
- **THEN** `actionlint` exits 0, and the live read of that run finds the job `Find the changed files` of the conclusion `failure`, and `CI gate` of the conclusion `failure`.

#### Scenario: A push to main runs the job

- **WHEN** a push to `main` starts `image.yml` with no pull request.
- **THEN** `zizmor --offline .github/workflows` exits 0, and the live read of that run finds the job `Find the changed files` of the conclusion `success`, and the job `Build, test and scan (linux/arm64)` skipped.

### Requirement: The CI gate requires the arm64 test of a pull request that changes a file of the image

The job `CI gate` SHALL fail when the job `Build, test and scan (linux/arm64)` does not succeed in a run of a pull request that changes a file of the image, and SHALL still allow the skip of `push`, `verify` and `publish` in a run that publishes no release.

#### Scenario: The arm64 test of an image pull request fails

- **WHEN** a pull request changes a file of the image and the job `Build, test and scan (linux/arm64)` fails.
- **THEN** `actionlint` exits 0, and the live read of that run finds `CI gate` of the conclusion `failure`.

#### Scenario: The arm64 test of an image pull request is skipped

- **WHEN** a pull request changes a file of the image and the job `Build, test and scan (linux/arm64)` is skipped.
- **THEN** `pre-commit run check-yaml --all-files` exits 0, and the live read of that run finds `CI gate` of the conclusion `failure`.

#### Scenario: The arm64 test of a pull request outside the image

- **WHEN** a pull request changes no file of the image and the job `Build, test and scan (linux/arm64)` is skipped.
- **THEN** `actionlint` exits 0, and the live read of that run finds `CI gate` of the conclusion `success`.

### Requirement: The arm64 test job stays within its 30-minute limit

The job `Build, test and scan (linux/arm64)` SHALL keep `timeout-minutes: 30`, and its duration in a pull request run that executes it SHALL stay below that limit.

#### Scenario: Duration of the arm64 job on a pull request

- **WHEN** a pull request that changes a file of the image runs the job `Build, test and scan (linux/arm64)` to its end.
- **THEN** `zizmor --offline .github/workflows` exits 0, and the live read of that run reports the `started_at` and `completed_at` of the job, less than 30 minutes apart.

### Requirement: The README states when the workflow runs the arm64 test

`README.md` SHALL state that the `linux/amd64` test runs for each event, that the `linux/arm64` test runs for each event that publishes a release and for a pull request that changes a file of the image, and that `CI gate` requires the `linux/arm64` test of such a pull request.

#### Scenario: A reader checks the CI section

- **WHEN** a reader opens the section `CI` of `README.md`.
- **THEN** `pre-commit run trailing-whitespace --all-files` exits 0, and `grep -c 'linux/arm64' README.md` prints a count of at least the count before the change.
