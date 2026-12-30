# Proposal: #661

## Why

The image holds 213 MB of manuals, documents and translations that nothing in it can use (#661). It has no
`man` command. Each release that changes the apt layer makes each consumer download these files again.

## What Changes

- The `Dockerfile` starts from `debian:sid-slim` and not from `debian:sid`, at a pinned digest for each
  platform.
- `README.md` says what the image leaves out, and how a consumer gets it back.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-debian-base`: the Debian image that the devtools image starts from.

### Modified Capabilities

None.

## Impact

- Code: `Dockerfile`, `README.md`.
- Consumers: a package that a consumer installs with apt also comes without its manuals and translations.
  The packages and their versions stay the same.

## Feasibility

Confirmed on 2026-12-30:

- `dpkg-query -W` prints the same 81 packages and versions in `debian:sid` and `debian:sid-slim`.
- `debian:sid` has 131 MB unpacked, and `debian:sid-slim` has 87.5 MB.
- In devtools 1.20.0, `/usr/share/locale` has 145 MB, `/usr/share/doc` 53 MB, `/usr/share/man` 14 MB and
  `/usr/share/info` 1 MB.

## Existing Tool Considered

`debian:sid-slim` is an official image of Debian with this function. The change deletes no internal code.
