# Proposal: #678

## Why

Two images of one release have different layers for the same packages (#678). In release 1.24.0 on linux/amd64,
the apt layer of `base` (88 MB) and its layer of pre-commit (7 MB) have one digest in `devtools/base` and a
different one in `devtools/java`. A project that uses the two images, or that takes a new release, downloads
these layers again.

## What Changes

- The apt step of `base` names `systemd-standalone-sysusers` and `systemd-standalone-tmpfiles`. apt then does
  not install `systemd`, whose installation writes a random machine ID.
- One process for each Python tool compiles all files of the tool in sorted order, with the `compileall` module
  of Python.
- The tests fail when `base`, `rust` or `java` has a machine ID, when `ssh-agent` has no group bit, and when a
  second compilation of pre-commit gives other bytes.
- Fits in one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `image-layer-reuse`: the images of one release share the layers of `base`.
- `image-base`: `ssh-agent` keeps the group bit that Debian gives it.

## Impact

- Code: `Dockerfile`, `test/lib.sh`, `test/base.sh`, `test/rust.sh`, `test/java.sh`, `README.md`.
- Consumers: `base`, `rust` and `java` have no `systemd`, `systemctl` or `journalctl`, and no
  `/etc/machine-id`. A project that installs a package that needs them gets them from apt.

## Feasibility

Confirmed on 2026-12-31 on the published images:

- Of the 8,630 files of the apt layer in `devtools/base` and `devtools/rust` 1.23.0, only `/etc/machine-id` is
  different. The installation script of `systemd` 263-1+b1 writes it.
- `openssh-client` 1:10.7p2-1 needs `systemd | systemd-standalone-sysusers | systemd-sysusers`. No other package
  of the image needs `systemd`.
- Of the 959 files of the pre-commit layer in `devtools/base` and `devtools/java` 1.24.0, only the bytecode of
  `filelock/_identity/_process.py` is different, in one bit of a constant.
- Python 3.15 gives that file two different results: 6 of 16 processes that compiled a random quarter of the
  other files before gave one result, and 10 gave the other. With all files in sorted order, 6 of 6 processes
  gave the same result.

## Existing Tool Considered

The two packages are from Debian, and `compileall` is a module of Python. The change deletes no internal code and
builds no tool.
