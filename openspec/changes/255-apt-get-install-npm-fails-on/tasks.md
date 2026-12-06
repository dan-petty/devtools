# Tasks

## 1. Lock the node tool for both platforms

Kind: manifests. Reads: `mise.toml`, `mise.lock`. Changes: `mise.toml`, `mise.lock`.

- [ ] 1.1 Run `mise use node@26.14.0` and then `mise lock --platform linux-x64,linux-arm64`, and keep the comment of the file. `mise.toml` gains `node = "26.14.0"` in the alphabetical order of the `[tools]` table, with a comment that names the reason (sid's `npm` cannot be installed) and the second command of the tool.
  - Verification: `$ grep -c 'node-v26.14.0-linux-' mise.lock` prints 2
  - Verification: `$ git diff --numstat mise.lock` prints `13 0 mise.lock` and no other line
  - Verification: `$ git diff mise.lock | grep 'lockfile_version'` prints nothing

## 2. Copy node and npm from the mise node tool

Kind: behavior. Reads: `Dockerfile`, `test/manifests.sh`. Changes: `test/manifests.sh`, `Dockerfile`.

- [ ] 2.1 Write the two failing checks of `test/manifests.sh`. The `node` key of `mise.toml` gives the commands `node` and `npm`, so the mapping prints each word of the command on a line of its own (`printf '%s\n' "$command" | tr ' ' '\n'`), and the last line of the script counts commands rather than tools. A second check reads the packages between `apt-get install -y --no-install-recommends` and the end of that `RUN`, with the same `sed` and `tr` treatment as the copy loop, and fails with the package name when the list holds `nodejs` or `npm`. The header comment of the script names both checks.
  - Verification: `$ ! bash test/manifests.sh` exits 0, and its output names `node`, `npm` and `nodejs`
  - Verification: `$ shellcheck test/manifests.sh` exits 0
- [ ] 2.2 Change the `Dockerfile`. Remove `nodejs` and `npm` from the apt step, and say in the comment above that step that the mise `node` tool provides the Node packages and that `test/manifests.sh` refuses them in apt. Add `node` and `npm` to the copy loop of the `mise-tools` stage, copy the tree with `mkdir -p /out/lib/node_modules && cp -a "$(mise where node)/lib/node_modules/npm" /out/lib/node_modules/` before `rm -rf /tmp/mise`, and name that tree in the comment of the stage. In the `base` stage, below the apt step, add `COPY --from=mise-tools /out/bin/node /out/bin/npm /usr/local/bin/` and `COPY --from=mise-tools /out/lib/node_modules/npm/ /usr/local/lib/node_modules/npm/`, with a comment that names the conflict of sid.
  - Verification: `$ bash test/manifests.sh` exits 0 and prints the number of commands that the copy loop names
  - Verification: `$ docker buildx build --tag devtools:test --load .` exits 0, and its log holds no `E: Unable to satisfy dependencies`

## 3. Keep npx on PATH and stop the reshim of the npm wrapper

Kind: behavior. Reads: `Dockerfile`, `test/tools.sh`. Changes: `test/tools.sh`, `Dockerfile`.

- [ ] 3.1 Move `run node --version` and `run npm --version` from the apt section of `test/tools.sh` to the section of the mise tools, and add `run npx --version` after them, so that the comment of the section names the source of the three commands.
  - Verification: `$ shellcheck test/tools.sh` exits 0
  - Verification: `$ grep -n -A1 'run npm --version' test/tools.sh` prints the line of `npm` and the line of `npx`, below the comment of the mise tools
- [ ] 3.2 In the `Dockerfile`, add `ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx` to the link step of the last stage, and add `MISE_SKIP_RESHIM=1` to the `ENV` block of that stage with a comment that names the reshim of the `npm` wrapper.
  - Verification: `$ docker buildx build --tag devtools:test --load .` exits 0
  - Verification: `$ docker run --rm devtools:test sh -c 'node --version && npm --version && npx --version'` prints `v26.14.0`, `11.21.3` and `11.21.3`

## 4. Documents

Kind: documents. Reads: `README.md`. Changes: `README.md`.

- [ ] 4.1 Update `README.md`. The apt rule paragraph gains the conflict of 2026-12-06 (npm 12.2.2+ds1-1 needs node-minimatch 11 and node-path-scurry 3 through node-glob 14.0.7-2, and sid holds no binary package of both), and node and npm join mise. The mise paragraph names the two commands of the `node` tool, the tree in `/usr/local/lib/node_modules/npm`, and `MISE_SKIP_RESHIM`. The mise bullet of "Change a tool" says that a tool with two commands maps to both in `test/manifests.sh`. The sentence about `test/manifests.sh` names the check of the apt step.
  - Verification: `$ pre-commit run --files README.md` exits 0
  - Verification: `$ grep -c 'node-minimatch' README.md` prints 1
  - Verification: `$ grep -c 'MISE_SKIP_RESHIM' README.md` prints 1

## 5. Prove the image on both platforms

Kind: other. Reads: `test/tools.Dockerfile`, `test/copy-probe.Dockerfile`, `Dockerfile`. Changes: none.

- [ ] 5.1 Run the tool test on the image of the host platform with no network.
  - Verification: `$ docker buildx build --builder default --no-cache --output type=cacheonly --build-arg DEVTOOLS=devtools:test --file test/tools.Dockerfile test` exits 0, and its log holds `+ node --version`, `+ npm --version` and `+ npx --version`, each with a version after it
- [ ] 5.2 Run the copy probe and the three lints of the image.
  - Verification: `$ docker buildx build --builder default --build-arg DEVTOOLS=devtools:test --file test/copy-probe.Dockerfile test` exits 0
  - Verification: `$ docker run --rm -v "$PWD:/src:ro" -w /src devtools:test hadolint Dockerfile test/*.Dockerfile` prints no finding
  - Verification: `$ docker run --rm -v "$PWD:/src:ro" -w /src devtools:test shellcheck test/*.sh` exits 0
- [ ] 5.3 Read the result of the other architecture in the test job of the pull request.
  - Verification: manual check: the test job of `.github/workflows/image.yml` ends with the conclusion `success` for `linux/amd64` on `ubuntu-24.04` and for `linux/arm64` on `ubuntu-24.04-arm`, and neither log holds `E: Unable to satisfy dependencies`

## Workflow follow-up

- Archive the change in the last commit of the pull request with `devops openspec archive 255-apt-get-install-npm-fails-on`.
- Pending a person: merge the pull request into `main`, because the merge of a pull request outside homelab is a person step.
- Pending an agent: after the merge, run `devops gh run list --repo dan-petty/devtools --workflow image.yml --branch main --limit 1 --json databaseId,headSha,conclusion` to find the run of the merge commit and then `devops gh run view <run_id> --repo dan-petty/devtools --json jobs`, and post one comment with the conclusion of the job `Build, test and scan (linux/amd64)` and of the job `Build, test and scan (linux/arm64)`; the change is proven when both read `success` and neither log holds `E: Unable to satisfy dependencies`.
