# Proposal

## Why

The `base` stage of the `Dockerfile` fails on both platforms: `apt-get install` cannot install `npm` from Debian sid, so no image build succeeds and each pull request stays red (#255). sid serves `npm` 12.2.2+ds1-1, whose `node-glob` 14.0.7-2 needs `node-minimatch (>= 11~)` and `node-path-scurry (>= 3~)`, and sid holds only the source package of both.

## What Changes

- Remove `nodejs` and `npm` from the apt step of the `Dockerfile`, so the step installs no Node package.
- Add the mise `node` tool to `mise.toml` (`node = "26.14.0"`, the newest LTS line), and its URL and sha256 for `linux-x64` and `linux-arm64` to `mise.lock`.
- Name `node` and `npm` in the copy loop of the `mise-tools` stage, build `mise-tools` from `base` so `core:node` has `libatomic1` and `libstdc++6`, copy the npm package tree of the node tool to `/out/lib/node_modules/npm`, and `COPY` the two commands and that tree into `npm-tools` and `devtools`.
- Link `npx` into `/usr/local/bin`, and set `MISE_SKIP_RESHIM=1` so that the npm command that mise installs runs npm as upstream npm does.
- Teach `test/manifests.sh` that the `node` tool gives the two commands `node` and `npm`, and that the apt step of the `Dockerfile` names neither `nodejs` nor `npm`.
- Move `run node --version` and `run npm --version` to the mise section of `test/tools.sh`, and add `run npx --version`.
- Update `README.md`: the source of node and npm, the npm tree in `/usr/local/lib/node_modules`, the rule of `Change a tool` for a tool with two commands, and the description of `test/manifests.sh`.
- Add the capability `image-tool-sources`: the source of each tool of the image, and the check of each manifest. `openspec/specs/` holds no capability yet, so the delta starts with its `## Purpose`.
- The change fits one pull request.

## Capabilities

### New Capabilities

- `image-tool-sources`: the source of each tool of the image (apt, mise, the Python locks, the npm lock), the check of each manifest, and the test that runs each command of the image. The change adds the requirements of the Node runtime and of the two checks that hold it.

### Modified Capabilities

None.

## Impact

- Code: `Dockerfile`, `mise.toml`, `mise.lock`, `test/manifests.sh`, `test/tools.sh`
- Documents: `README.md`
- Image: node 26.14.0 with the npm 11.21.3 that it ships replaces the nodejs 24.22.3 and npm 12.2.2 of sid; `npx` stays. The `node` command and the npm tree of the tarball are 165 MB unpacked, against the `nodejs`, `npm` and `node-*` packages that the apt step no longer installs; the test job prints the image size on each platform.
- CI: no change. The test job of `.github/workflows/image.yml` builds and tests both platforms on `ubuntu-24.04` and `ubuntu-24.04-arm`, so the pull request proves the acceptance criterion.

## Feasibility

Checked against the real system on 2026-12-06:

- The conflict, from the source package `debian/control` of `npm` 12.2.2+ds1-1 and of `node-glob` 14.0.7-2 (sources.debian.org): `npm` depends on `node-glob`, `node-minimatch`, `node-path-scurry` and `nodejs:any`; `node-glob` depends on `node-minimatch (>= 11~)`, `node-path-scurry (>= 3~)` and `node-minipass (>= 7.1.3~)`.
- The binary index of sid (`dists/sid/main/binary-amd64/Packages.xz`, 2026-12-06) holds `node-minimatch` 9.0.7-3 and `node-path-scurry` 2.0.2-2 only, and no package `Provides` either of them. `api.ftp-master.debian.org/madison` shows `node-minimatch` 11.0.10-2 and `node-path-scurry` 3.0.3-2 in `unstable` as `source` only: their `arch: all` builds are pending. apt therefore has no candidate, and it exits 100.
- The same index holds each package of the apt step of the `Dockerfile`, and none of them depends on `nodejs` or on `npm`, so the apt step builds without the two packages. `nodejs` is 24.22.3+dfsg+~cs24.19.2-2+b1 on `amd64` and on `arm64`; it is installable, and the failing package is `npm` alone.
- mise 2026.12.4, the version of the `mise` stage of the `Dockerfile`: `mise lock --platform linux-x64,linux-arm64` with `node = "26.14.0"` adds 13 lines and changes nothing else of `mise.lock`, and it keeps `lockfile_version = 4`. It writes `https://nodejs.org/dist/v26.14.0/node-v26.14.0-linux-x64.tar.gz` with `sha256:a7fa9204…` and `…-linux-arm64.tar.gz` with `sha256:20612167…`; both checksums equal the line of that tarball in `https://nodejs.org/dist/v26.14.0/SHASUMS256.txt`. `mise ls-remote node@lts` ends at 26.14.0, so that version is the newest LTS line. `mise install --locked` downloaded the x64 tarball, checked its checksum and printed node v26.14.0 and npm 11.21.3.
- The npm command that mise installs is a bash wrapper of 3253 bytes: it resolves its own folder and runs `<install>/lib/node_modules/npm/bin/npm-cli.js` with `<install>/bin/node`. Copied alone into a folder it fails with `Error: Cannot find module '/tmp/lib/node_modules/npm/bin/npm-cli.js'`. Laid out as the prefix `bin/node`, `bin/npm` and `lib/node_modules/npm`, `npm --version` prints 11.21.3, and `npx`, a link to `../lib/node_modules/npm/bin/npx-cli.js`, prints 11.21.3 too. So the copy loop keeps `node` and `npm` as real files in `/usr/local/bin`, and the npm tree goes to `/usr/local/lib/node_modules/npm`, the prefix that `npm install -g` writes.
- `install -m 0755` follows a symbolic link, so the `npx` entry of the tarball, which is a link, must be linked in the image rather than copied.
- `npm ci --dry-run --ignore-scripts --no-audit --no-fund` of `npm/package-lock.json` (lockfileVersion 3) resolves 171 packages with that node and npm, so the `npm-tools` stage keeps its behavior.
- Not run here: `docker buildx build`, the `linux/arm64` build, and `apt-get install` in `debian:sid`. This host runs no container engine: `podman info` ends with `cannot clone: Operation not permitted`. The test job of `image.yml` proves both platforms in the pull request, and `test/tools.sh` proves each command in the image.
- Update (2026-12-08): Debian `sid` subsequently published `node-minimatch` 11.0.10-3 and `node-path-scurry` 3.0.3-3, unblocking `apt-get install npm`; moving `node` and `npm` to `mise` (`node = "26.14.0"`) permanently prevents future `sid` dependency skew and pins the newest LTS line with sha256 checksums. Container builds showed that `core:node@26.14.0` links dynamically against `libatomic.so.1` and `libstdc++.so.6` during `mise install --locked`, so `mise-tools` builds `FROM base AS mise-tools` (where `base` already installs both libraries) and `npm-tools` and `devtools` copy `/out/bin/node`, `/out/bin/npm`, and `/out/lib/node_modules/npm/`.

## Existing Tool Considered

mise (MIT, <https://github.com/jdx/mise>) covers the need, and the image already installs its tools with `mise install --locked`: the change adds the `node` tool to the manifest that mise reads, and builds no code of its own. The change deletes the `nodejs` and `npm` lines of the apt step, and moves the two `run` lines of `test/tools.sh`.
