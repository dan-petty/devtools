# image-tool-sources Specification

## Purpose

Keeps each tool of the devtools image on the source that `README.md` names, with a check for each manifest, so that a tool cannot leave the image or come back to a source that cannot install it.

## Requirements

### Requirement: The apt step installs no Node package

The apt step of `Dockerfile` SHALL install neither `nodejs` nor `npm`, because sid serves an `npm` whose dependencies it cannot satisfy.

#### Scenario: The manifest check rejects a Node package in the apt step

- **WHEN** a commit adds `npm` to the packages of the apt step of `Dockerfile`, and the check runs `bash test/manifests.sh`
- **THEN** the command exits 1, and its output names `npm` as a package that the apt step must not install

### Requirement: The mise lock pins the node tool for both platforms

`mise.toml` SHALL name the `node` tool, and `mise.lock` SHALL hold a URL and a sha256 checksum of that tool for `linux-x64` and for `linux-arm64`.

#### Scenario: The locked install resolves both platforms

- **WHEN** the `mise-tools` stage of `Dockerfile` runs `mise install --locked` in the image build on `linux/amd64` and on `linux/arm64`
- **THEN** the command exits 0, and the build log names no tool that has no locked URL

### Requirement: The copy loop names the node and npm commands

The copy loop of `Dockerfile` SHALL name `node` and `npm`, so that both are real files in `/usr/local/bin` of the image.

#### Scenario: The manifest check accepts both commands

- **WHEN** the check runs `bash test/manifests.sh` with `node` in `mise.toml` and the copy loop naming `node` and `npm`
- **THEN** the command exits 0, and its output holds no error line for the command `node` or the command `npm`

### Requirement: The image holds the npm package tree

The image SHALL hold the npm package tree of the mise `node` tool in `/usr/local/lib/node_modules/npm`, because the `npm` command of the tool runs that tree from the prefix beside its own file.

#### Scenario: npm runs in the image on each platform

- **WHEN** the test job runs `docker run --rm devtools:test npm --version` on the image of `linux/amd64` and of `linux/arm64`
- **THEN** each command exits 0 and prints the version of npm

### Requirement: npx stays on PATH

The image SHALL hold the `npx` command, which the apt package `npm` provided before the change, as a link into the npm package tree.

#### Scenario: The tool test prints the version of npx

- **WHEN** the test job builds `test/tools.Dockerfile` with `--build-arg DEVTOOLS=devtools:test` on `ubuntu-24.04` and on `ubuntu-24.04-arm`
- **THEN** `test/tools.sh` prints the version of `npx`, and the build exits 0

### Requirement: The manifest check maps one tool to several commands

`test/manifests.sh` SHALL compare the copy loop of `Dockerfile` with the commands of each tool of `mise.toml`, and it SHALL map the `node` tool to the commands `node` and `npm`.

#### Scenario: The manifest check rejects a missing npm command

- **WHEN** the copy loop names `node` but not `npm`, and the check runs `bash test/manifests.sh`
- **THEN** the command exits 1, and its output names `npm` as a command that the copy loop must name

### Requirement: The tool test runs node, npm and npx

`test/tools.sh` SHALL run `node --version`, `npm --version` and `npx --version` in the image, beside the tools of `mise.lock`.

#### Scenario: The three commands run with no network

- **WHEN** the test job builds `test/tools.Dockerfile` with `--build-arg DEVTOOLS=devtools:test` on `ubuntu-24.04` and on `ubuntu-24.04-arm`
- **THEN** `test/tools.sh` prints the version of `node`, of `npm` and of `npx`, and the build exits 0

### Requirement: The image builds on both platforms

The `Dockerfile` SHALL build the whole image on `linux/amd64` and on `linux/arm64` with no npm dependency conflict.

#### Scenario: The test job builds the image on each platform

- **WHEN** the test job of `.github/workflows/image.yml` runs `docker buildx build --tag devtools:test --load .` on `ubuntu-24.04` and on `ubuntu-24.04-arm`
- **THEN** each build exits 0, and neither log holds the line `E: Unable to satisfy dependencies`

### Requirement: hadolint accepts the Dockerfile

`Dockerfile` SHALL pass hadolint with no finding after the change of the apt step, of the copy loop and of the link step.

#### Scenario: Lint the Dockerfile with the image

- **WHEN** the test job runs `docker run --rm -v "$PWD:/src:ro" -w /src devtools:test hadolint Dockerfile test/*.Dockerfile`
- **THEN** hadolint prints no finding, and the command exits 0
