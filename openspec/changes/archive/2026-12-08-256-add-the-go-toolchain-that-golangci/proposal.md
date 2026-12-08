# Proposal

## Why

The image ships golangci-lint 2.15.0 (`mise.toml:27`) and no `go` command, and golangci-lint loads the packages of a module through `go`: in the image, a run over a module with one Go file stops with `Running error: context loading failed: failed to load packages: ... go command required, not found: exec: "go": executable file not found in $PATH`. So the linter lints no Go code, and the image test does not see it, because `test/tools.sh:71` runs only `golangci-lint --version`. The runner image of dan-petty/devops-cli builds FROM this image, and its review pipeline runs golangci-lint on the Go files of a diff, so those runs stop with the same error, and dan-petty/devops-cli#8532 cannot record a run with findings for its fixtures. #256 adds the Go toolchain that the linter calls.

## What Changes

- Pin `go = "1.27.4"` in `mise.toml` beside `golangci-lint`, and its download URL and sha256 checksum for `linux-x64` and `linux-arm64` in `mise.lock` (`mise lock --platform linux-x64,linux-arm64 go`), so that Renovate updates the toolchain with the other mise tools.
- Copy the whole Go install tree to `/usr/local/go`, not the `go` binary: the copy loop of the `Dockerfile` names `go` and copies `mise where go` to `/out/go`, and the last stage copies that folder into the image. A `go` binary alone stops with `go: cannot find GOROOT directory: 'go' binary is trimmed and GOROOT is not set`.
- Put `/usr/local/go/bin` first on `PATH`, so that `go` finds its `GOROOT` and the image has `go` and `gofmt`, and set `GOTOOLCHAIN=local`, so that `go` runs the toolchain of `mise.lock` and downloads none.
- In `test/tools.sh`, run `go version`, check that `gofmt` is `/usr/local/go/bin/gofmt`, check that `go env GOTOOLCHAIN` prints `local`, and lint a temporary module of one Go file with `GOPROXY=off golangci-lint run --output.sarif.path=stdout`: the run prints one SARIF document, prints no `go command required` and exits 0.
- In `README.md`, name the Go toolchain as the one tool of `mise.toml` whose command is not a file of `/usr/local/bin`, and say how the copy loop installs a tool that needs its whole tree.
- Carry the spec delta of the new capability `image-go-toolchain`: the image installs the toolchain from `mise.lock`, holds its whole tree at `/usr/local/go` with `/usr/local/go/bin` first on `PATH`, sets `GOTOOLCHAIN=local`, lints a module offline through `go`, copies the whole tree of `go` in the copy loop, and stays below the runner size limit. `openspec/specs/` holds no capability today, so the delta creates the one that a later change of the Go toolchain adds its requirements to.
- The change fits one pull request.

## Capabilities

### New Capabilities

- `image-go-toolchain`: the Go toolchain that the image provides to the devcontainers and runner images that build FROM it, and the golangci-lint run that calls it.

### Modified Capabilities

None.

## Impact

- Code: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`
- Documents: `README.md` (the "copy one command" example, the paragraph on `mise.lock` and the copy loop, the apt rule of "Tool sources", and the mise bullet of "Change a tool")
- Size: the Go tree of 1.27.4 is 244,338,457 bytes on linux/amd64 (`du -sb`), so the image grows by that much, and the runner image of dan-petty/devops-cli inherits the growth. That runner must stay below 7,000,000,000 bytes (`docs/CLUSTER.md:80` of dan-petty/devops-cli), and the last recorded size of it is 6,296,100,499 bytes at its v0.224.2 (proposal of #97, 2026-11-27). The pull request body gives the measured size of this image before and after the change.
- Workflows: none. The Trivy scan of the image stays report-only (owner decision of 2026-11-19 in #1), so findings in the binaries of the toolchain fail no job.

## Dependencies

None. dan-petty/devops-cli#8532 waits on a release of this image, because its runner builds FROM this image.

## Feasibility

- The image has no `go` command: `mise.toml` holds no `go` key, the apt step of the `Dockerfile` installs no Go package, and the copy loop of `Dockerfile:35-37` names no `go`. `test/tools.sh:71` runs only `golangci-lint --version`, so the image test passes without it.
- With mise 2026.12.4, `mise ls-remote go` lists 1.27.4 as the newest release, and `https://go.dev/dl/?mode=json` marks `go1.27.4` stable (2026-12-07).
- `mise lock --platform linux-x64,linux-arm64 go` (mise 2026.12.4) added one block to `mise.lock` and changed no other line: `[[tools.go]]` with `backend = "core:go"`, `url = "https://dl.google.com/go/go1.27.4.linux-amd64.tar.gz"` and `url = "https://dl.google.com/go/go1.27.4.linux-arm64.tar.gz"`, each with the sha256 that go.dev publishes. The file stays at `lockfile_version = 4`: mise prints `mise.lock uses lockfile format version 4; run mise lock --upgrade to enable the latest lockfile features`, and this change does not run `--upgrade`.
- `mise install --locked` installed `go@1.27.4` from that URL and verified its checksum ("verifying checksum" in the install log), and `mise exec -- go version` printed `go version go1.27.4 linux/amd64`. `mise which go` printed `<MISE_DATA_DIR>/installs/go/1.27.4/bin/go`, and `mise where go` printed `<MISE_DATA_DIR>/installs/go/1.27.4`, a tree of 244,338,457 bytes (`du -sb`) with `bin/go`, `bin/gofmt`, `src` and `pkg`.
- A copy of `bin/go` alone stops with `go: cannot find GOROOT directory: 'go' binary is trimmed and GOROOT is not set`, exit 2. A copy of the whole tree at `/usr/local/go`, with `/usr/local/go/bin` first on `PATH` and no `GOROOT`, printed `go version go1.27.4 linux/amd64`, `command -v gofmt` printed `/usr/local/go/bin/gofmt`, and `go env GOTOOLCHAIN` printed `local` with `GOTOOLCHAIN=local`.
- golangci-lint 2.15.0 with no `go` on `PATH` printed `Running error: context loading failed: failed to load packages: ... go command required, not found: exec: "go": executable file not found in $PATH` and exited 3. The fault is the image, not the linter.
- golangci-lint 2.15.0 over a temporary module (`go 1.21`, one `main.go` with an empty `main`) with `GOPROXY=off GOTOOLCHAIN=local` printed one SARIF document on stdout (`{"version":"2.1.0",...}` and then a second line `0 issues.`), printed no `go command required`, and exited 0. It also exited 0 with `HOME` unset and with an empty `GOCACHE`.
- golangci-lint 2.15.0 is built with go1.27.0 and refuses a module that targets a newer language version: with a module at `go 1.28` it printed `can't load config: the Go language version (go1.27) used to build golangci-lint is lower than the targeted Go version (1.28)`, and `go list` printed `go.mod requires go >= 1.28 (running go 1.27.4; GOTOOLCHAIN=local)`. So 1.27.4 covers the language version of this linter, and a newer Go adds nothing until golangci-lint is built with it.
- `bash test/manifests.sh` prints "The copy loop of the Dockerfile names the 33 tools of mise.toml." today. `test/manifests.sh` turns the key `go` into the command `go` with no change to the script, and a copy of the tree with `go` added to `mise.toml` and to a loop that copies the tree printed "The copy loop of the Dockerfile names the 34 tools of mise.toml."
- The `mise-tools` stage installs the tools with `MISE_DATA_DIR=/tmp/mise` and copies each command with `install -m 0755 "$(mise which <command>)" /out/bin/<command>` (`Dockerfile:29-38`), so a tool whose command needs its whole tree has no path in that form: the loop needs a branch for `go`. In a shell without `set -e`, a loop with `case $command in go) cp -a "$(mise where go)" "/out/$command" ;; *) install ... ;; esac || exit 1` ran under `dash`, and it produced `/out/go` and `/out/bin/golangci-lint` from the installed tools.
- The image test runs with `--network=none` and a timeout of 60 s per command (`test/tools.Dockerfile:11`, `test/tools.sh:8-18`). The offline lint run of the probe needed no network beyond `GOPROXY=off`, and it finished in under 2 s.
- Debian sid has `golang-go` 2:1.27~1 (sources.debian.org, 2026-12-07): the same language version as 1.27.4, but no lock entry, no per-platform checksum and no Renovate update (see Existing Tool Considered).

## Existing Tool Considered

The Go toolchain (BSD-3-Clause, [golang/go](https://github.com/golang/go)) is the upstream program that golangci-lint calls, and the alternatives check of #256 (2026-12-06) gives it the verdict `in-use`. The image installs it as it installs each other binary tool: mise, pinned in `mise.toml` and `mise.lock` with a URL and a sha256 for each platform, and Renovate updates it. The upstream image `golangci/golangci-lint` also ships the toolchain, but the devcontainer and the runner of dan-petty/devops-cli start from this image, so the toolchain must be in this image. The change builds no code of its own and deletes no code.
