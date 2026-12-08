# Design

## Context

See `proposal.md` — Why for the failure. The current state that shapes the approach:

- The apt step of the `base` stage installs `nodejs` and `npm`. The `npm-tools` stage is `FROM base` and runs `npm ci`, `npm rebuild` and `node_modules/.bin/claude --version`, so it needs `node` and `npm` at build time. The last stage inherits them from `base`.
- The `mise-tools` stage is `FROM sid`. It runs `mise install --locked` from `mise.toml` and `mise.lock` with `MISE_DATA_DIR=/tmp/mise`, copies one command of each tool with `install -m 0755 "$(mise which "$command")" "/out/bin/$command"`, and removes `/tmp/mise`. The last stage copies `/out/bin/` into `/usr/local/bin/`.
- `test/manifests.sh` compares one command for each key of `mise.toml` with the words of that copy loop. `test/tools.sh` runs each command of the image once, with no network.
- sid's `npm` ships `/usr/bin/npm` and `/usr/bin/npx` today, so the image has `npx` before this change and must keep it.
- The image installs node and npm nowhere else: no `nodejs` in `npm/package.json`, no other apt package depends on them.

## Goals / Non-Goals

**Goals:**

- The `base` stage builds on `linux/amd64` and on `linux/arm64` with no npm dependency conflict.
- `node`, `npm` and `npx` stay on `PATH` in the image, from a source that `mise.lock` pins with a checksum per platform.
- A check fails when `nodejs` or `npm` comes back to the apt step.

**Non-Goals:**

- The Node tools of `npm/` and the `npm-tools` stage keep their behavior.
- No second base image, no apt source of a third party, and no installer code of this repository.
- No change to the workflows: the test job already builds both platforms.

## Decisions

- **The mise `node` tool provides node and npm.** `mise.toml` names `node = "26.14.0"`, the newest LTS line of `mise ls-remote node@lts`, and `mise lock --platform linux-x64,linux-arm64` writes the official tarball URL and sha256 for both platforms into `mise.lock`. The lock is generated with mise 2026.12.4, the version of the `mise` stage, so it keeps `lockfile_version = 4` and the diff is the 13 lines of the `node` tool alone. Renovate's `mise` manager reads `mise.toml` and `mise.lock` (`.github/renovate.json`), so the pin moves without code.
- **The copy loop names `node` and `npm`, and the npm tree goes to `/usr/local/lib/node_modules/npm`.** The `npm` command of the node tool resolves `<prefix>/bin/node` and `<prefix>/lib/node_modules/npm/bin/npm-cli.js` from its own folder, so it needs the tree beside it at the same prefix. `test/manifests.sh` maps the `node` key to the two commands, which keeps the check exact for a tool with more than one command. `/usr/local` is the prefix that `npm install -g` writes, so the layout matches npm's own default and `npm ls -g` finds the npm it runs.
- **Build `mise-tools` from `base`, and copy `node`, `npm`, and the npm tree into `npm-tools` and `devtools`.** `core:node@26.14.0` links dynamically against `libatomic.so.1` and `libstdc++.so.6`, which `base` installs while raw `sid` does not, so `mise install --locked` fails in a raw `sid` stage. Building `mise-tools` `FROM base` keeps `base` as a pure apt stage with no extra `apt-get` step, and `npm-tools` and `devtools` copy `/out/bin/node`, `/out/bin/npm`, and `/out/lib/node_modules/npm/` from `mise-tools`.
- **`npx` is a link in the last stage.** The tarball has no `npx` file: it is a symbolic link to `../lib/node_modules/npm/bin/npx-cli.js`, and `install -m 0755` follows a link, so a copy of it would be a script that cannot find `../lib/cli.js`. The link block of the last stage gets `ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx`.
- **`MISE_SKIP_RESHIM=1` in the `ENV` block of the last stage.** The `npm` wrapper that mise installs runs `mise reshim` and prints `Reshimming mise …` after `npm install -g` (source of `<install>/bin/npm`, mise 2026.12.4). With the variable the wrapper runs `exec <prefix>/bin/node <prefix>/lib/node_modules/npm/bin/npm-cli.js "$@"`, which is upstream npm. The image already sets mise variables that stop its reports and its self-update.
- **`test/manifests.sh` rejects the Node packages in the apt step.** The words between `apt-get install -y --no-install-recommends` and the end of that `RUN` must name neither `nodejs` nor `npm`. The check reads the `Dockerfile` offline, as the copy-loop check does, and it fails when the conflict returns.

## Rejected alternatives

- **Keep apt and wait for the `arch: all` builds of sid.** `madison` shows `node-minimatch` 11.0.10-2 and `node-path-scurry` 3.0.3-2 in `unstable` as `source` only on 2026-12-06. The build stays red on both platforms for an unknown time, and the repository changes nothing.
- **The NodeSource apt repository.** It adds a third-party apt source and its key to the image, and Renovate has no manager for that source, so the pin would not move.
- **Copy node and npm from the official `node` image.** It adds a second base image whose node is built against an older glibc, and its npm is the same tree that this design copies; mise installs the same official tarball with a checksum in `mise.lock`.
- **Copy the whole node install into the image.** It is 232 MB unpacked: `bin/` 146 MB, `include/` 67 MB of headers and `share/` 168 KB. The image needs `bin/node` and the 19 MB npm tree only.
- **Link `bin/npm` of the tarball into `/usr/local/bin`.** That link points at `../lib/node_modules/npm/bin/npm-cli.js`, so `/usr/local/bin/npm` would be a symbolic link, and `README.md` promises a real file in `/usr/local/bin` for each command that mise installs. The copy loop cannot produce a link either, because `install` follows it.
- **Run `mise install --locked` a second time in the `base` stage, or put mise shims on `PATH`.** The second install downloads each of the 33 tools of `mise.toml` again, in a second layer, for one tool. The image does not activate mise in a shell (`README.md`), and shims would put every mise tool of a consumer's `mise.toml` ahead of the image's commands.

## Risks / Trade-offs

- [npm goes from 12.2.2 to the 11.21.3 that node 26.14.0 ships] → `npm ci --dry-run` of `npm/package-lock.json` resolves with it, and the next node LTS update brings the newer npm. A consumer that needs npm 12 needs a node release that ships it, which mise installs the same way.
- [The `bin/node` of the tarball is 146 MB and the npm tree 19 MB, against the `nodejs`, `npm` and `node-*` packages that leave the apt step] → the test job prints the image size on each platform, so the pull request shows the net change, and the Renovate `mise` update keeps node current.
- [The npm tree sits outside the copy loop, so a later tool with a tree would miss it] → `README.md`, "Change a tool", names the tree and the mapping of a tool to two commands.
- [The apt step could pull `nodejs` in as a dependency of another package] → the sid binary index holds no such `Depends` for the packages of the step, and the build fails loudly if one appears.
- [Renovate may have no datasource for the core `node` tool] → the pin is exact and the lock is complete, so the build works either way; a missing datasource means a manual edit of `mise.toml` and `mise.lock`.

## Migration Plan

- One pull request into `main`, titled `fix(image): …` so release-please gives the next patch release.
- The test job of `image.yml` builds and tests both platforms on the pull request, before the merge. Nothing runs on the registry until the release, so a revert of the commit restores the apt packages with no other step.
- The daily rebuild of the newest release takes the next `node` update with the Renovate pull request of `mise.toml`.

## Open Questions

- Does the Renovate `mise` manager resolve the core `node` tool of `mise.toml` to a datasource? The pin and the lock are correct either way; if it does not, a person edits `mise.toml` and runs `mise lock --platform linux-x64,linux-arm64`.
