# Design

## Context

See the proposal's Why. The facts of this checkout on 2026-12-08:

- `mise.toml` pins 36 tools before this change, and `mise.lock` (`lockfile_version = 4`) holds the
  download URL and sha256 checksum of each one for `linux-x64` and `linux-arm64`.
- The `mise-tools` stage of the `Dockerfile` runs `mise install --locked`, then copies each command
  with `install -m 0755 "$(mise which "$command")" "/out/bin/$command"`, or the whole install tree
  for `go`. The last stage copies `/out/bin/` into `/usr/local/bin/`.
- `test/manifests.sh` derives the command of each key of `mise.toml` (the name after the last slash
  for a backend key) and fails when the copy loop and the manifest disagree. It maps the three keys
  whose command has another name (`argo-rollouts`, `helm-unittest`, `opentofu`); konmon needs no
  mapping, because `github:guettli/konmon` gives the command `konmon`.
- `test/tools.sh` runs each command of the image once, with a timeout of 60 s, and
  `test/tools.Dockerfile` runs it in the built image with `--network=none`. The tools of
  `mise.lock` are one block in alphabetical order.
- mise 2026.12.5 has no registry short name for konmon (`mise ls-remote konmon`: `konmon not found
  in mise tool registry`), and the aqua backend has no package for it (`mise ls-remote
  aqua:guettli/konmon`: `registry not available: no aqua-registry found for guettli/konmon`). The
  `github:` backend is the only mise source.
- Renovate writes the release tag, such as `v0.1.2`, for a `github:` tool of `mise.toml`. The
  archived change `openspec/changes/archive/2026-12-03-762-drop-the-extractversion-rule` states that
  the Renovate job sets `MISE_MINIMUM_RELEASE_AGE=0s`. That setting is in the cluster, not in this
  repository, so this change does not depend on it. A `mise lock` in a developer shell keeps the
  default 24-hour hold, so only a release older than 24 hours locks there.

## Goals / Non-Goals

Goals: konmon from a locked download for `linux-x64` and `linux-arm64`; `/usr/local/bin/konmon` in
the image; the offline tool test proves that the command runs; Renovate keeps the version current.

Non-Goals:

- No scanner code here or in dan-petty/devops-cli: the design of `dan-petty/devops-cli#5480`
  rejected a kubectl and jq scan, and the owner adopted guettli/konmon.
- No kubeconfig, cluster access or credential in the image: konmon reads the kubeconfig of its user,
  and the check runs in the devcontainer of dan-petty/devops-cli.
- No change to `README.md`: it names no tool of `mise.toml`, and konmon has a `linux/arm64` build, so
  the list of tools without one stays empty.
- No requirement about the devcontainer of dan-petty/devops-cli in the spec: that behavior belongs
  to a repository this change does not touch. The check of it after the merge is a task.

## Decisions

1. **Install konmon from the `github:` backend of mise, under the key
   `"github:guettli/konmon" = "v0.1.1"`, with the comment that names the `devops k8s doctor` check of
   dan-petty/devops-cli.** The key is in the alphabetical place of the backend keys, between
   `"github:dlvhdr/gh-dash"` and `"github:helm-unittest/helm-unittest"`, and the comment matches the
   form of the comment above `"github:utkuozdemir/pv-migrate"`. Evidence: `mise lock` writes the two
   URLs and the two checksums, and `mise which konmon` prints a path that ends in `/konmon`, so the
   backend removes the `-linux-amd64` suffix of the single-file asset.
   - Rejected: the aqua backend. Evidence: mise finds no aqua registry entry for `guettli/konmon`.
   - Rejected: a `curl` download in the `Dockerfile`. It would have no entry in `mise.lock`, no
     Renovate update, and `test/manifests.sh` would not check it.
   - Rejected: pin the newest release `v0.1.10` (published 2026-12-08T06:08:14Z). Evidence: `mise
     lock` fails with `refusing to install github:guettli/konmon@0.1.10: minimum_release_age chose
     0.1.10 by a release older than the cutoff`, because the cutoff of this shell is
     2026-12-07T17:55:39Z. `v0.1.1` locks now, and Renovate brings the newer releases.
   - Rejected: the pin `0.1.1` without the `v`. Renovate writes the release tag for a `github:` tool,
     so the tag form is the form that its update keeps.

2. **Copy the command in the existing loop of the `mise-tools` stage, with no `case` entry.**
   konmon installs as one file (78,272,664 bytes), so
   `install -m 0755 "$(mise which konmon)" "/out/bin/konmon"` is the whole install, as for each other
   single-binary tool.
   - Rejected: copy the whole install tree, as the loop does for `go`. konmon needs no sibling file,
     so the tree copy would add nothing.

3. **Run `konmon version` in `test/tools.sh`, between `run k9s version --short` and
   `run kube-linter version`.** `konmon version` prints `v0.1.1` with no kubeconfig and no network,
   so the offline image test proves that the command starts. `konmon check orphaned --help` also runs
   with no cluster, but it is the check of the published image, and the tool test keeps one line per
   tool.
   - Rejected: test `konmon check orphaned` in the image test. It needs a cluster, and the image
     test runs with no network.

4. **Wrap the copy loop at 4 lines of at most 100 characters.** The list grows by one word, and its
   second line would reach 103 characters otherwise. The tasks give the exact lines.

## Risks / Trade-offs

- **konmon is new and pre-1.0**: the repository started on 2026-10-27, it made more than 60
  releases, its contributor list names only bot accounts, and its JSON output can change between
  releases → the pin of `mise.toml` and the checksums of `mise.lock` hold one release, and only a
  Renovate pull request brings a new one, where a reviewer sees the change. If the JSON that the
  doctor reads changes, the fix is a change in dan-petty/devops-cli or a re-pin here.
- **The checksums come from mise-versions, not from the release** (`checksum_source =
  "mise-versions"`) → they equal the two Linux lines of the release's `checksums.txt` (verified for
  v0.1.1: `9c6dc56a…` and `7a219e16…`), and `mise install --locked` verifies what `mise.lock` holds,
  as for each other tool of mise.
- **A tool of `mise.toml` that the copy loop does not name ships an image without the command, and
  no build fails** → `test/manifests.sh` fails the test job before the build, and the image test
  would fail too.
- **The image grows by about 78,272,664 bytes, the size of the binary** → the runner smoke test of
  dan-petty/devops-cli allows 7,000,000,000 bytes (`image-go-toolchain`), and the `test-image` action
  (`.github/actions/test-image/action.yml`) writes `Image size (<platform>)` to the job summary of the
  pull request run, so the reviewer sees the growth before the merge.
- **Another pull request on the same four files at the same time** → the owner decision of
  2026-12-01 allows no two such pull requests. The tools of #240 (`pint`, `sloth`) and #256 (`go`)
  are in the tree, so their work has merged, and the blocking condition of the issue is gone.

## Migration Plan

- The change is a `fix`, so release-please makes a patch release, and the image workflow publishes
  both platforms. A consumer gets konmon by updating the devtools tag or digest, which Renovate does
  in dan-petty/devops-cli; no consumer code changes.
- Rollback: revert the commit. The next release drops `konmon`, and `devops k8s doctor` prints its
  `warning` finding again. Nothing else breaks.

## Open Questions

- Whether the owner keeps a pre-1.0 tool with no human contributor in the image. The issue answers it
  for now: adopt guettli/konmon, and open a new dan-petty/devops-cli issue to choose another tool if
  a more established one is wanted. A later swap changes `mise.toml`, `mise.lock`, the copy loop and
  the tool test, and no requirement of `image-konmon` besides the name of the command.
