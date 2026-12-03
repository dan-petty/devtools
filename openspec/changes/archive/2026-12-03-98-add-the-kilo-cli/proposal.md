# Proposal

## Why

The image has the coding agents Claude Code and Copilot, and it has no Kilo CLI. A consumer of the image cannot run `kilo` (#98).

## What Changes

- Add `"@kilocode/cli": "7.8.40"` to `npm/package.json`, and its lock entries with sha512 integrity to `npm/package-lock.json`.
- Put the `kilo` command on `PATH` in the `Dockerfile`, and run `kilo --version` in the `npm-tools` stage, so that a missing native package fails the build.
- Set `KILO_TELEMETRY_LEVEL=off` in the `ENV` block of the `Dockerfile`.
- Print the version of `kilo` in `test/tools.sh`, beside the other Node tools.
- Update the Node paragraph, the telemetry paragraph and the platform list of `README.md`.
- Carry no spec delta: the repository holds no living spec, so no requirement can name the behavior. The change sets `skip_specs: true`.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Code: `npm/package.json`, `npm/package-lock.json`, `Dockerfile`, `test/tools.sh`
- Documents: `README.md`

## Feasibility

- `npm view @kilocode/cli` (npm 12.2.2, 2026-12-03): version 7.8.40, license MIT, `bin` `kilo` and `kilocode`, tarball `https://registry.npmjs.org/@kilocode/cli/-/cli-7.8.40.tgz`. The package has `postinstall` (`node ./postinstall.mjs`) and 12 optional native packages `@kilocode/cli-<os>-<arch>[-baseline][-musl]`. The native package `@kilocode/cli-linux-x64` has the MIT license text in its `LICENSE` file.
- `postinstall.mjs` only links the native binary to `bin/.kilo`. When the native package is missing it runs `npm install` of that package at install time. `bin/kilo` finds the native package in `node_modules` when `bin/.kilo` is absent. So the image needs no install script: `npm ci --ignore-scripts` is enough, and `allowScripts` does not list Kilo.
- `podman build --target npm-tools` of the `Dockerfile` ran `npm ci --ignore-scripts` and `node_modules/.bin/kilo --version`, which printed `7.8.40`. `ln -s ../lib/devtools/npm/node_modules/.bin/kilo /usr/local/bin/kilo` then `kilo --version` printed `7.8.40` in a container with `--network=none`.
- `npm ci` installs `cli-linux-x64` and `cli-linux-x64-baseline`, 319 MB each, on `linux/amd64`. The musl packages have `libc: musl` and npm skips them. The two variants cost 638 MB of uncompressed image size on `linux/amd64`. Kilo has no option that installs only one.
- The telemetry setting comes from the Kilo documents (`KILO_TELEMETRY_LEVEL=off`, which takes precedence over config). Kilo documents no variable that stops the self-update.

## Existing Tool Considered

The npm package `@kilocode/cli` of Kilo-Org/kilocode is the open tool, and the image installs it as it installs each other Node tool. The change builds no code of its own and deletes no code.
