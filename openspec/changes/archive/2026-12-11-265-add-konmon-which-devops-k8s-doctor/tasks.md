# Tasks

## 1. Pin and lock konmon in mise

Kind: manifests. Reads: `mise.toml`, `mise.lock`, `test/manifests.sh`. Changes: `mise.toml`,
`mise.lock`.

- [x] 1.1 In the `[tools]` table of `mise.toml`, add these two lines between
  `"github:dlvhdr/gh-dash" = "4.27.0"` (line 15) and `"github:helm-unittest/helm-unittest" =
  "v1.3.0"` (line 16), in the alphabetical place of the backend keys:

  ```toml
  # konmon runs the orphaned check of `devops k8s doctor` of dan-petty/devops-cli.
  "github:guettli/konmon" = "v0.1.1"
  ```

  Then run `mise lock github:guettli/konmon --platform linux-x64,linux-arm64` with mise 2026.12.5.
  It adds one block to `mise.lock` and changes no other line: `[[tools."github:guettli/konmon"]]`
  with `version = "0.1.1"`, `backend = "github:guettli/konmon"` and `specifiers = ["v0.1.1"]`, then
  the platforms `linux-arm64` and `linux-x64`, each with `checksum_source = "mise-versions"`, a
  sha256 checksum, `url_api`, and the URL
  `https://github.com/guettli/konmon/releases/download/v0.1.1/konmon-linux-arm64` or
  `.../konmon-linux-amd64`. Keep every field that `mise lock` writes and add none by hand. For konmon
  these are `checksum`, `checksum_source`, `url` and `url_api` for each platform. Keep `lockfile_version = 4`, and do not run `mise lock --upgrade`, which
  rewrites the whole file.
  - Verification: `$ mise install --locked github:guettli/konmon && mise exec -- konmon version` prints `v0.1.1`
  - Verification: the two checksums in the new block equal the two Linux lines of `checksums.txt` of release v0.1.1 of `guettli/konmon`

## 2. Copy konmon into the image

Kind: manifests. Reads: `Dockerfile`, `mise.toml`, `test/manifests.sh`. Changes: `Dockerfile`.

- [x] 2.1 In the copy loop of the `mise-tools` stage (`Dockerfile:39-42`), add `konmon` between `k9s`
  and `kube-linter`, and replace the four lines of the list with these four lines, the first one
  indented 4 spaces and the others 9 spaces, each at most 100 characters, because the word `konmon`
  takes the line that holds `k9s` past that length otherwise:

  ```dockerfile
      && for command in actionlint argo argocd cloudflared conftest gh gh-dash gitleaks go \
           golangci-lint hadolint helm k9s konmon kube-linter kubeconform kubectl \
           kubectl-argo-rollouts kustomize minikube osv-scanner pint pluto polaris promtool \
           pv-migrate sloth tfcmt tflint tofu trivy tuicr untt vale weaver yq zizmor; do \
  ```

  The body of the loop stays as it is: konmon installs as one file, so
  `install -m 0755 "$(mise which konmon)" "/out/bin/konmon"` is its whole install.
  - Verification: `$ bash test/manifests.sh` prints `The copy loop of the Dockerfile names the 37 tools of mise.toml.`

## 3. Run konmon in the image test

Kind: test-only edits. Reads: `test/tools.sh`, `test/tools.Dockerfile`. Changes: `test/tools.sh`.

- [x] 3.1 In the block `# The tools of mise.lock` of `test/tools.sh`, add `run konmon version`
  between `run k9s version --short` (line 75) and `run kube-linter version` (line 76), in the
  alphabetical place of the block.
  - Verification: `$ docker buildx build --tag devtools:test --load . && docker buildx build --builder default --no-cache --output type=cacheonly --build-arg DEVTOOLS=devtools:test --file test/tools.Dockerfile test` exits 0 and its log holds the line `+ konmon version`

## Criteria

- Group 1: `grep -c 'github:guettli/konmon' mise.toml` prints `1`, and
  `grep -c 'guettli/konmon/releases/download' mise.lock` prints `2`, one for each platform.
- Group 2: `bash test/manifests.sh` exits 0 and prints no `FAIL:` line, and
  `sed -n '/for command in/,/; do/p' Dockerfile | grep -cw konmon` prints `1`.
- Group 3: the image test of `test/tools.sh` prints `+ konmon version`, prints no `FAIL:` line and
  exits 0, on linux-amd64 and on linux-arm64.
- Pending an agent: after the release that holds this change, run `docker run --rm ghcr.io/dan-petty/devtools:latest konmon version` and `docker run --rm ghcr.io/dan-petty/devtools:latest konmon check orphaned --help`; the review agent posts one comment with the result, which is exit 0 for both commands and a first output line that starts with `v`.

## Workflow follow-up

- Pending a person: after the merge of the Renovate pull request that updates the devtools tag in dan-petty/devops-cli, run `uv run devops k8s doctor -f json | jq '[.. | objects | select(.resource? == "konmon")] | length'` in its devcontainer; it prints `0`. The merge of a pull request outside this repository is a person step (AGENTS.md), and the image release that carries konmon comes first.
