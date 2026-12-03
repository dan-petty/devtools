# Design

## Decisions

- **No install script.** The `bin/kilo` launcher finds the native package in `node_modules`, so `npm rebuild` is not needed. The image keeps `allowScripts` at one entry, and the launcher fails when the native package is missing, so the build step `kilo --version` is the check.
- **`kilo --version` in the `npm-tools` stage.** It matches the check of `claude --version` and fails the build early.

## Rejected alternatives

- **`npm rebuild @kilocode/cli` with `allowScripts`.** The script only moves the binary and, when the package is missing, runs `npm install` at build time with no lockfile integrity. The launcher needs neither (build evidence in the proposal).
- **The GitHub release binary of Kilo.** It needs a pinned URL and a checksum outside `npm/package-lock.json`, and the other Node tools use the lockfile.
- **Remove the `x64-baseline` package.** npm gives no option to skip one optional package, and an `overrides` entry would add code that Renovate does not keep.
