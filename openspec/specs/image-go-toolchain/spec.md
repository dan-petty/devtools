# image-go-toolchain Specification

## Purpose

The Go toolchain that the devtools image provides to the devcontainers and runner images that build FROM it, and the golangci-lint run that calls it.

## Requirements

### Requirement: The Go toolchain comes from mise

The image SHALL install the Go toolchain from the version in `mise.toml`, and `mise.lock` SHALL pin its download URL and sha256 checksum for `linux-x64` and `linux-arm64`.

#### Scenario: The locked toolchain installs

- **WHEN** `mise install --locked go` runs at the repository root of a clean checkout, and then `mise exec -- go version` runs
- **THEN** both commands exit 0, and the second prints a line that starts with `go version go1.`

### Requirement: The whole Go tree is at /usr/local/go

The image SHALL hold the whole Go installation directory at `/usr/local/go` and SHALL put `/usr/local/go/bin` first on `PATH`, so that `go` and `gofmt` run with the `GOROOT` of that tree. The image SHALL set no `GOROOT`.

#### Scenario: go and gofmt in the built image

- **WHEN** the image workflow builds the image from the `Dockerfile` and runs `test/tools.sh` in it
- **THEN** `go version` prints a line that starts with `go version go1.`, `command -v gofmt` prints `/usr/local/go/bin/gofmt`, and both commands exit 0

### Requirement: Go downloads no toolchain

The image SHALL set `GOTOOLCHAIN=local` in the environment of every `go` run, so that `go` runs the toolchain that `mise.lock` pins and fetches none.

#### Scenario: go reports the local toolchain mode

- **WHEN** `test/tools.sh` runs `go env GOTOOLCHAIN` in the built image
- **THEN** the command prints `local` and exits 0

### Requirement: golangci-lint lints through the go command

golangci-lint in the image SHALL load the packages of a module through the `go` command of the image, with the module proxy off and no network.

#### Scenario: An offline run over a one-file module

- **WHEN** `test/tools.sh` makes a module with one Go file and runs `GOPROXY=off golangci-lint run --output.sarif.path=stdout` in it
- **THEN** the run exits 0, prints one SARIF document, and prints no `go command required`

### Requirement: The copy loop copies the whole tree of go

The copy loop of the `Dockerfile` SHALL name `go`, and SHALL copy its whole installation tree rather than its command alone, because `go` needs `src` and `pkg` beside `bin`.

#### Scenario: The manifest check with the Go tool

- **WHEN** `bash test/manifests.sh` runs at the repository root
- **THEN** the command exits 0 and prints `The copy loop of the Dockerfile names the` followed by the number of tools of `mise.toml`

### Requirement: The image stays below the runner size limit

The image SHALL stay below 7,000,000,000 bytes, the limit of the runner smoke test of dan-petty/devops-cli.

#### Scenario: The size of the built image

- **WHEN** the image workflow builds the image and reports the sum of its uncompressed layers
- **THEN** the size is below 7,000,000,000 bytes
