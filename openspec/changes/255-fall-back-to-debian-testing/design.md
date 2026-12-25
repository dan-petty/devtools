# Design

## Decisions

- **Use testing as the fallback of sid.**: Debian moves a package from sid to testing only when testing stays installable, so testing has a version that installs while sid does not.
- **Set priority 100 and `--no-strict-pinning`.**: Priority 100 is below the 500 of sid, so sid stays the preferred source. The solver of apt 3 uses only the preferred version of a package by default, and exits 100 with the second source alone. `--no-strict-pinning` lets it use the other versions.
- **Remove the testing source in the same step.**: A consumer that runs `apt-get install` gets the packages of sid, as before.
- **Name no package in the priority file.**: `node-glob` and `node-amaro` failed in the two faults of #255, and the next fault can be a third package.

## Rejected alternatives

- **Install Node with mise.**: The official Node 24.24.0 has npm 11.21.3, which runs an install script that is not approved. The npm 12.2.3 of sid blocks it. A lock of npm 12.2.3 in `npm/package-lock.json` keeps that block, but osv-scanner then reports 29 findings, 23 of them in the bundled `tar` 7.5.22, and 12.2.3 is the newest release. The official Node also refuses a private CA of the system store unless `NODE_USE_SYSTEM_CA=1` is set.
- **Wait for Debian.**: The fault of 2026-12-06 ended after two days, and the same class of fault came back on 2026-12-25. Each one stops the pull requests and the weekly rebuild.
- **Pin `node-amaro` to the testing version.**: The pin repairs one package. It does nothing for the fault of 2026-12-06, which was in `node-glob`.
- **Build from testing only.**: The rule of `README.md` for apt needs the current versions of sid.
