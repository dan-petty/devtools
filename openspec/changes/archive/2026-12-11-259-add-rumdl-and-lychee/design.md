# Design

## Context

See the proposal's Why. `mise.toml` pins the binary tools, and `mise.lock` holds the download URL
and sha256 checksum of each one for `linux-x64` and `linux-arm64`. The `mise-tools` stage of the
`Dockerfile` runs `mise install --locked` and copies each command named in its loop to
`/out/bin`. `test/manifests.sh` fails when the loop does not name a tool of `mise.toml`.
`test/tools.sh` runs each command once, with no network, in the built image.

## Decisions

1. **Install both tools by the registry short name** `rumdl` and `lychee`. `mise.toml` reserves the
   backend key for a tool that has no short name, and `mise ls-remote` resolves both names.
   - Rejected: `aqua:rvben/rumdl` and `aqua:lycheeverse/lychee`. The short name locks the same
     platform URLs and matches the other tools of the file.
2. **Name both commands in the copy loop of the `Dockerfile`.** The loop is the one maintained path
   from `mise.toml` to the image `PATH`, and `test/manifests.sh` checks it.
   - Rejected: a separate `RUN` install. `test/manifests.sh` still needs the loop to name each tool,
     so a second path adds work and no benefit.
3. **Run `lychee --version` and `rumdl --version` in the `mise.lock` block of `test/tools.sh`,** each
   in its alphabetical place.
   - Rejected: a new block for the two tools. It splits the tools of `mise.lock`.
4. **Add both tools, not `rumdl` alone.** `rumdl` has no external link check, so the `pages-health`
   step would still exit 1.

## Rejected alternatives

- A newer release than `0.4.1` of `rumdl`: `mise` hides it by `minimum_release_age`, and Renovate
  brings it later.
