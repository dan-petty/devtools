# image-conventional-commits-parser Specification

## Purpose

The `@conventional-commits/parser` library, the parser that release-please uses, in the
`node_modules` folder of the devtools image, so that a job reads a pull request title with the
parser from the image and installs no package.

## Requirements

### Requirement: Parser pinned in the manifest and the lock file

`npm/package.json` SHALL list `@conventional-commits/parser` as a dependency at the exact version
`0.4.1`, and `npm/package-lock.json` SHALL pin the same version with its sha512 integrity value.

#### Scenario: The lock file installs the parser

- **WHEN** `npm ci --ignore-scripts --no-audit --no-fund` runs in `npm/`, and then
  `npm ls @conventional-commits/parser` runs in `npm/`
- **THEN** both commands exit 0, and `npm ls` prints `@conventional-commits/parser@0.4.1` with no
  `missing` or `invalid` entry

### Requirement: The image test imports the parser offline

`test/tools.sh` SHALL import `@conventional-commits/parser` by its name with
`/usr/local/lib/devtools/npm` as the working directory, SHALL compare the installed version with the
version that `package.json` pins, SHALL parse a valid title, and SHALL fail for a bad title.

#### Scenario: The image test loads the parser with no network

- **WHEN** `test/tools.Dockerfile` runs `test/tools.sh` in the built image with no network
- **THEN** the log holds a line that starts with `+ node -e`, holds no `FAIL:` line, and the script
  exits 0

#### Scenario: The image test fails for an image with no parser

- **WHEN** the block of the parser in `test/tools.sh` runs in an image whose `node_modules` has no
  `@conventional-commits/parser`
- **THEN** the block prints `FAIL: node exited with status 1` and exits non-zero

### Requirement: The image holds the parser and cz

The image SHALL hold `cz` from `python/commitizen.txt` and `@conventional-commits/parser` at the
version that `npm/package-lock.json` pins.

#### Scenario: Both tools load in the built image

- **WHEN** `cz version` runs in the built image, and `node -e "require('@conventional-commits/parser')"`
  runs in the built image with `/usr/local/lib/devtools/npm` as the working directory, with no network
- **THEN** both commands exit 0, and `cz version` prints `4.20.1`
