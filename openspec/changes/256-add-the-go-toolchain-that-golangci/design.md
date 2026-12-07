# Design

## Context

See `proposal.md` - Why. The image installs its binary tools in the `mise-tools` stage and copies each command into `/out/bin` as a real file, so that a consumer can `COPY --from` one command (`Dockerfile:23-41`, `README.md:20-24`). The last stage copies `/out/bin/` into `/usr/local/bin`. The Go toolchain is not one file: `go` needs `src` and `pkg` beside `bin`, and a lone `go` exits 2 with `go: cannot find GOROOT directory: 'go' binary is trimmed and GOROOT is not set`. The image test runs in the built image with no network and a timeout of 60 s per command (`test/tools.Dockerfile:11`, `test/tools.sh:8-18`).

## Goals / Non-Goals

- Goal: `go` and `gofmt` work in the image, and golangci-lint lints a module with no network.
- Goal: Renovate keeps the toolchain current beside the linter, with one pinned URL and sha256 per platform.
- Non-goal: a Go project toolchain for consumers (a repository that pins its own Go keeps its own tree), a `GOPATH` layout, and any trim of the Go tree.

## Decisions

- **Pin Go 1.27.4 with mise, beside golangci-lint.** It is the newest stable release (`mise ls-remote go`, go.dev, 2026-12-07), and it matches the language version of golangci-lint 2.15.0, which is built with go1.27.0. `mise.lock` pins the URL and the sha256 for both platforms, `mise install --locked` verifies them, and Renovate's mise manager updates the entry in the grouped `tools` pull request (`.github/renovate.json`).
- **Copy the whole tree in the copy loop, with a `case` branch for `go`.** The loop stays the one place that names each tool, so `test/manifests.sh` needs no exception and no tool can be left out; the branch copies `mise where go` to `/out/go`, and the last stage copies that folder to `/usr/local/go`.
- **Put `/usr/local/go/bin` first on `PATH`, and set no `GOROOT`.** `go` finds its `GOROOT` from its own path, and a global `GOROOT` would override the tree of a Go that a repository installs with its own `mise.toml`. `ENV PATH=/usr/local/go/bin:$PATH` names `PATH` in its own assignment only, which hadolint DL3044 allows.
- **Set `GOTOOLCHAIN=local`.** A module whose `go` line is newer than the toolchain stops with `go: go.mod requires go >= 1.28 (running go 1.27.4; GOTOOLCHAIN=local)`, which names the cause. With `auto`, `go` downloads a toolchain, which a lint run in the image test cannot do and which a consumer's review run does not expect.
- **Prove the pair in `test/tools.sh` with a temporary module of one Go file, `go 1.21`, and `GOPROXY=off`.** The probe printed one SARIF document and exited 0, and the same run without `go` exited 3 with `go command required, not found`. `go 1.21` is below the language version of the linter, so a Renovate bump of either tool keeps the fixture valid. The test counts the SARIF document by its first line (`^{"version":"2.1.0"`), because golangci-lint prints `0 issues.` after it on stdout, and it greps for `go command required` instead of comparing the whole output. It sets `GOCACHE` and `GOLANGCI_LINT_CACHE` under the temporary module, so the run writes no user cache and needs no `HOME`.
- **Carry the delta of the new capability `image-go-toolchain`.** The image's behavior for a consumer changes: it gains the `go` and `gofmt` commands, and golangci-lint lints a module with no network. `openspec/specs/` holds no capability, so the delta creates the one for the Go toolchain, instead of setting `skip_specs`. The active change of #255 creates `image-tool-sources` for the source of each tool; this delta keeps to the Go toolchain, so neither change adds to the requirements of the other while both are open.

## Rejected alternatives

- **apt package `golang-go`.** Debian sid has 2:1.27~1 (sources.debian.org, 2026-12-07), so the language version matches upstream today. It still gives no lock entry, no per-platform checksum and no Renovate update: the version floats with sid, so a module whose `go` line is newer than the sid toolchain fails to load with `GOTOOLCHAIN=local`, and the toolchain would no longer share the source of the other binary tools. #256 records this decision.
- **`COPY --from=mise-tools` with the versioned install path.** The path holds the Go version, so each Renovate bump would break the copy step. The `cp -a "$(mise where go)" /out/go` of the loop keeps the version out of the `Dockerfile`.
- **Copy only `bin/go` and `bin/gofmt`.** `go` then has no `pkg/tool` and no `src`, and the probe exited 2 with `cannot find GOROOT directory`.
- **Copy Go from the `golangci/golangci-lint` image.** The devcontainer and the runner of dan-petty/devops-cli start from this image, so the toolchain must be in this image, and a second source would hold a second version.
- **Trim `doc/`, `test/` and `api/` from the tree.** They are 17,235,947 bytes of the 244,338,457, so the saving does not change the verdict on the size bound, and the tree would no longer be the release archive.
- **A `GOROOT` variable instead of the `PATH` order.** `GOROOT` applies to every `go` run in a consumer image, including the run of a Go that the repository installs with its own `mise.toml`.

## Risks / Trade-offs

- The image grows by 244,338,457 bytes on linux/amd64, and the runner image of dan-petty/devops-cli must stay below 7,000,000,000 bytes (`docs/CLUSTER.md:80`). The last recorded runner size is from 2026-11-27 and the image has grown since (the native packages of Kilo, `README.md:95`) → the pull request gives the measured size before and after (task 5), and the implementer stops and comments the evidence on #256 when the growth does not fit.
- A `go` newer than the language version of golangci-lint → Renovate's grouped `tools` update brings minor and patch updates in one pull request, the linter refuses only a module that targets a newer version than its own build, and the fixture targets `go 1.21`.
- A consumer that needs `go` to fetch a toolchain → the image's `GOTOOLCHAIN=local` is a default that the consumer overrides in its own image or command.
- hadolint and shellcheck on the new lines → `ENV PATH` names its own variable only, the `case` sits inside the existing loop, and the probe ran the new `test/tools.sh` through shellcheck 0.11.0 with no finding. The CI lints both files (`.github/workflows/image.yml:154` and `:164`).

## Migration Plan

The next release of the image carries the toolchain, and a consumer gets it from the base image. A rollback is a revert of the pull request: the image holds no state and no lock file of a consumer names the toolchain.

## Open Questions

- The size of the runner image of dan-petty/devops-cli today: this repository cannot measure it, and task 5 records the growth of this image against the bound instead. A growth that does not fit stops the work with a comment on #256, not a compensating change here.
