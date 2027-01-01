# Design

## Context

See `proposal.md` for the motivation (#683). Today gitleaks 8.30.1 comes from `mise.toml` and
`mise.lock` as the aqua release archive, and `Dockerfile` copies it from the `security` group of
`mise-tools` into `base` and `devtools`. The release archive was compiled with the `gore2regex` tag.
The image already installs Go 1.27.5 from `mise.toml` and copies its tree to `/out/go` in the
`mise-tools` stage.

## Goals / Non-Goals

**Goals:**

- Build gitleaks 8.30.1 from source without build tags in the image, with the release version set by
  linker flags, and put the binary in both `base` and `devtools`.
- Keep one version source for Renovate and no gitleaks entry in `mise.toml`/`mise.lock`.
- Prove the binary properties in the offline image tests.

**Non-Goals:**

- No change to gitleaks rules, options or output format, and no new tool.
- No upstream request for a release without the tag.
- No attempt to beat go-re2 on very large single inputs; the standard-library regular expressions are
  faster on the measured repository scans and starts, and go-re2 remains the upstream option for a
  large input.

## Decisions

1. **Build gitleaks in a dedicated Dockerfile stage `gitleaks-tools`.**
   The stage is `FROM sid AS gitleaks-tools`, copies `/etc/ssl/certs/ca-certificates.crt` from the
   `mise` stage (as `mise-tools` does) and copies `/out/go/` from `mise-tools` to `/usr/local/go/`.
   It sets `PATH=/usr/local/go/bin:$PATH`, `GOTOOLCHAIN=local`, `CGO_ENABLED=0`,
   `GOBIN=/out/bin/security` and `GOPROXY=https://proxy.golang.org`, then runs `go install` with no
   `-tags` argument:
   `go install -trimpath -buildvcs=false -ldflags "-s -w -X github.com/zricethezav/gitleaks/v8/version.Version=${GITLEAKS_VERSION}" github.com/zricethezav/gitleaks/v8@v${GITLEAKS_VERSION}`.
   `CGO_ENABLED=0` gives a static binary that runs in `base` (which has no compiler) and makes the
   build independent of a C compiler. `GOTOOLCHAIN=local` uses the Go tree that `mise.lock` pins, and
   the default Go checksum database verifies the module source. `-trimpath` and `-buildvcs=false` keep
   the binary reproducible and independent of the build directory. `ARG GITLEAKS_VERSION=8.30.1` is
   the single version source.
   - Rejected: the mise Go backend (`"go:github.com/zricethezav/gitleaks/v8" = "8.30.1"`) in
     `mise.toml`. The issue states that `mise install --locked` can refuse a Go-backend tool, and the
     backend gives no clear place for the version linker flag that `gitleaks version` needs. The
     dedicated stage uses the Go toolchain that mise already installs and sets the flag explicitly.
   - Rejected: keeping the released binary. Its `go version -m` output has `-tags=gore2regex`, which
     causes the measured 2.6 s to 3.7 s startup processor cost.
   - Rejected: building with the `gore2regex` tag. That keeps the startup cost this change removes.

2. **Remove gitleaks from mise and copy it from the new stage.**
   Delete `gitleaks = "8.30.1"` from `mise.toml`, the `[[tools.gitleaks]]` block from `mise.lock`,
   `gitleaks` from the copy-loop list and from the `security` alternatives of the `case` in
   `mise-tools`. In `base`, split the current combined copy of `gh` and `gitleaks` so `gh` still comes
   from `mise-tools` and gitleaks comes from `gitleaks-tools`; in `devtools`, add a `COPY` of
   `/out/bin/security/gitleaks` from `gitleaks-tools` beside the `mise-tools` group copies. This keeps
   `test/manifests.sh` comparing the remaining mise tools with the copy loop.
   - Rejected: leaving a gitleaks entry in `mise.toml` while copying the built binary. That would make
     the image install an unused release archive and keep a version source that no image content
     uses.

3. **Track the version with a Renovate `custom.regex` manager on `ARG GITLEAKS_VERSION`.**
   Add a second object to `customManagers` in `.github/renovate.json`, scoped to `/^Dockerfile$/`,
   matching `ARG GITLEAKS_VERSION=(?<currentValue>\d+\.\d+\.\d+)`, with
   `datasourceTemplate: github-releases`, `packageNameTemplate: gitleaks/gitleaks` and
   `extractVersionTemplate: ^v?(?<version>.*)$`. The existing custom manager matches only
   40-character commit digests, so it cannot update a release version. The `v` prefix of the upstream
   tag is stripped so the ARG keeps the `X.Y.Z` form that `-ldflags` and `gitleaks version` use.
   - Rejected: keeping the version in `mise.toml` for the Go backend. The image build no longer uses
     mise for gitleaks, and the lock-file problem above remains.
   - Rejected: manual version bumps. That gives no Renovate proposal for the next release.

4. **Compare the reported version with the built module metadata instead of hardcoding it in tests.**
   `test/tools.sh` parses `go version -m "$(command -v gitleaks)"` for the module version and checks
   that `gitleaks version` equals it without a leading `v`. `test/base.sh` has no Go toolchain, so it
   checks that `gitleaks version` matches `X.Y.Z`. A missing `-ldflags` value fails these checks; a
   Renovate bump of `GITLEAKS_VERSION` updates the ARG, the module version and the linker flag
   together without requiring a test edit.
   - Rejected: hardcoding `8.30.1` in the image tests. Every Renovate version pull request would then
     fail the image test until the test is edited by hand.

5. **Keep the six-rule fixture free of credential-shaped literals.**
   `test/tools.sh` creates a temporary git repository, one file per rule, with the value on line 2
   and no other text on that line, so the expected `StartLine` is 2 and `StartColumn` is 2: gitleaks
   counts the column from the newline before the line. Each value is generated at run time with
   `python3.15` and `random.Random(7)`, and each rule prefix is joined from two fragments, so neither
   the test source nor this plan holds a complete token-shaped string. The values use mixed letters
   and digits because four rules have a minimum entropy, and the AWS value uses the `A-Z2-7`
   alphabet only. The script runs `gitleaks detect --no-banner --exit-code 0 --report-format json
   --report-path <file> --source <repo>` and uses `jq` to compare the sorted
   `(RuleID, File, StartLine, StartColumn)` tuples with the six expected ones.
   - Rejected: committing literal made-up tokens in the test script. Secret scanners and the
     repository's own guard rails can report such a literal, and the test does not need it stored.

## Risks / Trade-offs

- The image build now downloads the Go module from `proxy.golang.org` and verifies it against
  `sum.golang.org`. The build already downloads mise tools, apt packages and other archives, so this
  adds no new kind of dependency; the checksum database proves the source.
- A Go module download failure stops the image build. Mitigation: the CI build has network access and
  the Go proxy retries; a rerun of the image job is the normal recovery, as for other downloads.
- Standard-library regular expressions can be slower than go-re2 on a very large single input. The
  issue measured the no-tag build faster on the 150-commit repository scans and much faster on starts;
  the startup cost is paid by every hook and check.
- The startup timing threshold could be sensitive to a very slow machine, but it measures processor
  time rather than wall time and the measured no-tag cost is 0.01 s to 0.05 s against a 0.5 s limit.
- The six-rule fixture reads default rules of gitleaks 8.30.1. If an upstream update renames a rule,
  the image test fails in that Renovate pull request and the fixture and expected list are adjusted
  there.

## Open Questions

None. The stage layout, version source, Renovate manager and test assertions are decided above.
