# Proposal: #683

## Why

The released gitleaks 8.30.1 binary in the devtools image is built with the `gore2regex` build tag (#683). It runs its regular expressions in go-re2, a WebAssembly module that wazero compiles again at each start, so each `gitleaks` start costs about 3 s of processor time before it reads a file. The `gitleaks-domain` hook of dan-petty/devops-cli has an 8 s limit, which this cost exceeds on a busy computer. The image must install gitleaks 8.30.1 built from its Go source with no tag, while keeping the version text, the findings and Renovate updates.

## What Changes

- Remove `gitleaks = "8.30.1"` from `mise.toml`, delete the `[[tools.gitleaks]]` block from `mise.lock`, and remove `gitleaks` from the copy loop and the `security` group of the `mise-tools` stage of `Dockerfile`.
- Add a `gitleaks-tools` stage to `Dockerfile` that copies the Go tree already installed by `mise-tools`, installs `github.com/zricethezav/gitleaks/v8@v${GITLEAKS_VERSION}` from source with `go install`, no build tags, `CGO_ENABLED=0`, `-trimpath`, `-buildvcs=false` and `-ldflags` setting `github.com/zricethezav/gitleaks/v8/version.Version` from `ARG GITLEAKS_VERSION=8.30.1`. Copy the built binary into the `base` and `devtools` images.
- Add a Renovate `custom.regex` manager in `.github/renovate.json` that matches `ARG GITLEAKS_VERSION=` in `Dockerfile`, uses the `github-releases` datasource for `gitleaks/gitleaks`, and strips an optional `v` prefix from the release tag.
- Extend `test/tools.sh` and `test/base.sh` with the image checks: `go version -m` on the gitleaks binary has no `gore2regex`, `gitleaks version` matches the module version reported by `go version -m`, a start of `gitleaks version` uses less than 0.5 s of user plus system time, and a temporary git repository with one synthetically generated value for each of six default rules reports the same six findings. `test/base.sh` checks that `gitleaks version` prints a `X.Y.Z` version. The test values are assembled at test runtime from short fragments, so the repository holds no credential-shaped literal.
- Update `README.md` to name the new source of gitleaks and the `custom.regex` update manager.
- All behavior criteria have an offline image test except the next-version Renovate proposal: no offline test asserts that Renovate opens the next update pull request, because that needs a newer upstream release and a live Renovate run, so the spec keeps it as a live check.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-gitleaks`: the gitleaks binary in the devtools and base images, built from source without the `gore2regex` tag, its version text, startup processor time, six-rule findings, and its Renovate update source.

### Modified Capabilities

None.

## Impact

- Files: `mise.toml`, `mise.lock`, `Dockerfile`, `.github/renovate.json`, `test/tools.sh`, `test/base.sh`, `README.md`.
- Images: `devtools` and `base` get `/usr/local/bin/gitleaks` from the new build stage. The `devtools` image keeps the Go toolchain from `mise-tools`, which the new stage reuses.
- Consumers: hooks and checks that call `gitleaks`, including `gitleaks-domain` of dan-petty/devops-cli, no longer pay the WebAssembly compile cost. gitleaks behaviour and default rules stay the same, except regular expressions use the Go standard library and can be slower than go-re2 on very large single inputs.

## Feasibility

**Premise verdict:** holds

The repository confirms the current state: `mise.toml` pins `gitleaks = "8.30.1"`, `mise.lock` records the aqua backend and the `v8.30.1` release tarballs for both platforms, `Dockerfile` copies gitleaks from `/out/bin/security` of `mise-tools`, and `test/tools.sh` and `test/base.sh` run `gitleaks version`. The issue records the real-system measurement with gitleaks 8.30.1: `go version -m` of the released binary printed `-tags=gore2regex` and `github.com/wasilibs/go-re2 v1.9.0`, a start cost 2.6 s to 3.7 s of processor time against 0.01 s to 0.05 s for a build with no tag, and the no-tag build gave the same six findings and the same scan results on 150 commits. The image already pins Go 1.27.5 in `mise.toml` and copies its tree to `/out/go` in `mise-tools`, so the build needs no new toolchain. The build runs in the CI image job with network access and Go verifies the module against the checksum database.

## Existing Tool Considered

gitleaks stays in use; no new tool is added. Its source build is an option of the existing project, and the image already has the Go toolchain. The alternatives check in #683 records none found. This change maintains no source code of its own: the new Dockerfile stage is a few build commands around the upstream module. Internal configuration this change deletes: the `gitleaks` pin in `mise.toml`, the `[[tools.gitleaks]]` lock block in `mise.lock`, `gitleaks` in the copy-loop list and `security` case of `Dockerfile`, and the gitleaks copy from `mise-tools` in the `base` stage. `test/manifests.sh` continues to compare the copy loop with the tools that remain in `mise.toml`.
