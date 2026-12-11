# Proposal: #259

## Why

The `docs-audit` step of dan-petty/devops-cli runs `rumdl`, and its `pages-health` step runs
`lychee` (#259). No image of this repository puts either command on `PATH`, so both steps exit 1
in the devcontainer and in the runner image that start from this image. `rumdl` lints Markdown but
has no external HTTP link check and no HTML crawl, so one tool cannot serve both steps.

## What Changes

- Add `rumdl = "0.4.1"` and `lychee = "0.24.2"` to `mise.toml`, in the alphabetical place of the
  registry short names.
- Lock both tools for `linux-x64` and `linux-arm64` in `mise.lock` with the download URL and the
  sha256 checksum of each platform.
- Name `rumdl` and `lychee` in the copy loop of the `mise-tools` stage of `Dockerfile`.
- Add `run lychee --version` and `run rumdl --version` to `test/tools.sh`, in the alphabetical
  place of the `# The tools of mise.lock` block.
- No document changes: `README.md` names no tool of `mise.toml`, and both tools have a `linux/arm64`
  build, so the list of tools without one stays empty.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-rumdl-and-lychee`: the `rumdl` and `lychee` commands that the image puts on `PATH`, from
  the locked download of `linux-x64` and `linux-arm64`, proven by the manifest check and by the
  offline tool test.

### Modified Capabilities

None.

## Impact

- Code: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`.
- Image: `/usr/local/bin/rumdl` and `/usr/local/bin/lychee` in the `mise-tools` layer of both
  platforms.
- Consumers: the devcontainer and the runner image of dan-petty/devops-cli get both commands with
  the devtools release that holds this change. Its `docs-audit` and `pages-health` steps then find
  the commands. dan-petty/devops-cli needs no code change.

## Feasibility

Confirmed with mise 2026.12.6 on linux-x64, in a copy of this checkout.

- `mise ls-remote rumdl` and `mise ls-remote lychee` resolve in the mise registry, so both tools use
  the short name and not a backend key. `0.4.1` and `0.24.2` are the newest releases outside the
  `minimum_release_age` cutoff.
- `mise lock --platform linux-x64,linux-arm64` adds 34 lines to `mise.lock` and removes none: the
  URL and the checksum of each tool for each platform.
- `mise install --locked rumdl lychee` exits 0. `rumdl --version` prints `rumdl 0.4.1`, and
  `lychee --version` prints `lychee 0.24.2`.
- `bash test/manifests.sh` prints `The copy loop of the Dockerfile names the 38 tools of mise.toml.`
  and exits 0.

## Existing Tool Considered

`rumdl` (`https://github.com/rvben/rumdl`) is the tool of the `docs-audit` step. The alternatives
check of 2026-12-07 in the issue body gives the verdict `in-use`: the item already names it. It
lacks external HTTP link checking and an HTML crawl. `lychee` (`https://github.com/lycheeverse/lychee`)
is a maintained link checker that covers those lacks for the `pages-health` step. This change builds
no code: it installs two released binaries, and Renovate brings each new release.
