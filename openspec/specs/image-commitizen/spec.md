# image-commitizen Specification

## Purpose

The `cz` command of commitizen that the devtools image puts on `PATH`, for the title check of the
reusable workflow `pr-title.yml` of dan-petty/github-workflows.

## Requirements

### Requirement: Hashed commitizen requirement

The image SHALL install commitizen 4.20.1 from the hashed requirement file `python/commitizen.txt`,
which `uv pip compile --universal --generate-hashes` generates from `python/commitizen.in`.

#### Scenario: The hashed install provides the cz command

- **WHEN** `uv pip sync --require-hashes python/commitizen.txt` builds an environment and `cz version` runs
- **THEN** the sync and the command exit 0, and the command prints `4.20.1`

### Requirement: cz is on PATH and tested offline

The image SHALL link `cz` into `/usr/local/bin`, and `test/tools.sh` SHALL run `cz version`.

#### Scenario: The image test runs cz with no network

- **WHEN** `test/tools.Dockerfile` runs `test/tools.sh` in the built image with no network
- **THEN** the log holds the line `+ cz version`, holds no `FAIL:` line, and the script exits 0

### Requirement: cz checks a pull request title

The `cz` command SHALL accept a Conventional Commits title and reject another title.

#### Scenario: A valid and an invalid title

- **WHEN** `cz check --message-length-limit 72 --message 'feat(api)!: add the endpoint'` runs, and then
  `cz check --message 'bad title'` runs
- **THEN** the first exits 0, and the second exits non-zero

### Requirement: The osv-scanner gate scans the lock file

`.github/actions/test-image/action.yml` SHALL pass `python/commitizen.txt` to osv-scanner as a lock file.

#### Scenario: The gate names the file

- **WHEN** `grep -c 'python/commitizen.txt' .github/actions/test-image/action.yml` runs
- **THEN** it prints `1`
