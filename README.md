# devtools

The command-line tools of a DevOps workstation, ready to use in one container image. Start a dev container from it, or run your CI jobs in it, and everyone works with the same tools. It runs on `linux/amd64` and `linux/arm64`.

Inside you'll find kubectl, helm, kustomize, k9s, argocd, OpenTofu, tflint, Ansible, trivy, gitleaks, zizmor, osv-scanner, promtool, gh, Go, Python, Node and more. The full lists are [`mise.toml`](mise.toml), [`python/`](python), [`npm/package.json`](npm/package.json) and the apt step of the [`Dockerfile`](Dockerfile).

Try it:

```sh
docker run --rm -it ghcr.io/dan-petty/devtools:latest zsh
```

The first run downloads about 2.5 GB. Docker picks the image for your platform on its own.

- **Versioned:** each release has a version tag and a build provenance attestation that you can verify.
- **Kept fresh:** the newest release is rebuilt each week.
- **Locked:** the binary, Python and Node tools are locked by checksum. The apt packages follow Debian sid.

The image has no login user, so add your own as shown below. It's also the image behind the dev container and the jobs of [devops-cli](https://github.com/dan-petty/devops-cli).

## Images

Each release publishes these images, with the same version, tags and attestations, from one `Dockerfile`:

| Image | Contents | User |
| --- | --- | --- |
| `ghcr.io/dan-petty/devtools` | all tools of this page | root, and no login user |
| `ghcr.io/dan-petty/devtools/base` | curl, git, jq, less, make, the SSH client, sudo, unzip, zsh, zstd, Python 3.15, uv, mise, the GitHub CLI, gitleaks and pre-commit | root, with the login user `vscode` (UID 1000) for a dev container |
| `ghcr.io/dan-petty/devtools/python` | `base`, and the commands `python3` and `python`, the modules `venv` and `ensurepip`, the headers of Python 3.15, gcc, g++ and pkg-config | the same as `base` |
| `ghcr.io/dan-petty/devtools/fullstack` | `python`, and Node of the active LTS line with npm | the same as `base` |
| `ghcr.io/dan-petty/devtools/rust` | `base`, and rustup with one Rust version, clippy, rustfmt, rust-src, rust-analyzer, gcc, g++ and pkg-config | the same as `base` |
| `ghcr.io/dan-petty/devtools/java` | `base`, and the JDK 25 (LTS) of Debian sid, with no graphics libraries | the same as `base` |

Use `base` for a project that needs none of the Kubernetes, OpenTofu or agent tools. mise and uv install the toolchain that the project pins. A dev container needs no `remoteUser`, because the label `devcontainer.metadata` of the image names the user:

```json
{ "image": "ghcr.io/dan-petty/devtools/base:<version>@sha256:<digest>" }
```

The user `vscode` can run `sudo` with no password. The image starts as root, because the `container:` of a GitHub job needs root. The rest of this page is about `devtools`, if it does not name a different image.

### The Python image

Python 3.15 is a package of Debian sid, and `python3` and `python` start it. uv is in the image too. Use `base` for a project that only runs `uv sync` and `uv run` and whose packages all have wheels: it is smaller. Use this image when a package needs a compiler, or when a script calls `python3` or makes an environment with `venv`.

For a different Python version, name it in `.python-version`: uv downloads that version. The image has no ruff, no type checker and no pytest. Name them in the `dev` group of the project, so that its lock file pins them and `uv run` starts them.

Install a Python library with uv, not with `apt-get`. A `python3-*` package of Debian also installs the default Python of sid, which can be an older version.

### The full stack image

This image is for a project with a Python back end and a web front end. It has all of the Python image, so a computer that has the Python image downloads only Node and npm.

Node comes from the Docker official image, which had each security release of the LTS lines in 2026 at most 2 days after Node. For a different Node version, name it in the `mise.toml` of the project, for example `node = "24"` in the table `[tools]`, and run the commands with `mise exec`.

Install the commands of a project as its `devDependencies` and start them with `npx`. For a global command, use `sudo npm install --global`, because root owns `/usr/local`. The image has no pnpm and no yarn.

### The Rust image

A project whose `rust-toolchain.toml` selects the channel `stable`, or the exact version of the image, builds with no download. For a different version, rustup downloads that toolchain. When Rust has a newer release than the image, a project on `stable` that needs one more target or component gets the newer toolchain with it. This toolchain replaces the one of the image, also for a project that selects the exact version.

The image holds no target and no library of one project. Add them in an image of your project, and run rustup and cargo as `vscode`, so that this user can change the files later:

```dockerfile
FROM ghcr.io/dan-petty/devtools/rust:<version>@sha256:<digest>
RUN apt-get update && apt-get install -y --no-install-recommends libasound2-dev && rm -rf /var/lib/apt/lists/*
USER vscode
RUN rustup target add wasm32-unknown-unknown
USER root
```

Each user has a cargo folder of its own, `~/.cargo`. A command that `cargo install` adds is in `~/.cargo/bin`, which is not on `PATH`: cargo finds its subcommands there, and you add the folder to `PATH` for each other command.

### The Java image

The JDK is a package of Debian sid. In 2026, sid had each JDK 25 release of the Docker official image of Temurin 2 to 37 days before that image. Between two releases sid has a pre-release, so `java -version` can show `-ea`. The weekly rebuild takes each update.

The image has no Maven and no Gradle: `mvnw` or `gradlew` of a project gets the version that the project pins. A project that needs a different JDK names it in its `mise.toml`, for example `java = "temurin-21"` in the table `[tools]`. Then run the build with `mise exec -- ./gradlew build`, or put `~/.local/share/mise/shims` first on `PATH`: without this, the wrapper uses the JDK of the image. The image sets no `JAVA_HOME`, because the wrappers read it before `PATH`.

## Use the image

Use the image as a base. Pin a release tag and its digest, and add your own user. Take `X.Y.Z` from the [latest release](https://github.com/dan-petty/devtools/releases/latest):

```dockerfile
FROM ghcr.io/dan-petty/devtools:X.Y.Z@sha256:<digest>
RUN useradd --create-home --uid 1000 --shell /bin/zsh dev
```

Or copy one command into a different image. Each command that mise installs is a real file in `/usr/local/bin`:

```dockerfile
COPY --from=ghcr.io/dan-petty/devtools:X.Y.Z@sha256:<digest> /usr/local/bin/gh /usr/local/bin/gh
```

The Go toolchain is the one tool of `mise.toml` whose command is not a file of `/usr/local/bin`: its install tree lives at `/usr/local/go` with `/usr/local/go/bin` first on `PATH`, so a consumer copies the whole `/usr/local/go` tree.

The digest is the digest of the manifest list. The line `Digest:` of this command shows it:

```sh
docker buildx imagetools inspect ghcr.io/dan-petty/devtools:X.Y.Z
```

Renovate keeps the pin current: it updates the digest after each weekly rebuild, and the tag after each release (see [Versions](#versions)).

The image sets environment variables that stop the telemetry, the update notices and the self-update of its tools: `DO_NOT_TRACK`, and the variables of OpenSpec, gh, npm, Copilot, Claude Code, Kilo, mise and Semgrep. Kilo has only `KILO_TELEMETRY_LEVEL=off`: it shows an update notice at most and never installs an update by itself (its published config schema says so). A tool of the image gets a new version only with a new image. The `ENV` block of the last stage of the `Dockerfile` sets them, and a consumer image gets them from the base image. `MISE_USE_VERSIONS_HOST_TRACK=0` stops the install report that mise sends for each tool that it installs, in the build and for each user of the image. `mise self-update` is off: the file `/usr/local/lib/mise/mise-self-update-instructions.toml` tells mise that the image installs it. Copilot downloads no newer version by itself. It still writes one copy of its package for each version to `~/.cache/copilot/pkg`, when that version starts for the first time.

Each published image has a build provenance attestation. To verify it:

```sh
gh attestation verify oci://ghcr.io/dan-petty/devtools:latest --owner dan-petty
```

## Versions

Each release has a semantic version `X.Y.Z` and the git tag `vX.Y.Z` (see [Releases](#releases)). The image of a release has 4 tags:

| Tag | Example | Names |
| --- | --- | --- |
| `X.Y.Z` | `1.0.0` | the release |
| `X.Y` | `1.0` | the newest release of version `X.Y` |
| `X` | `1` | the newest release of version `X` |
| `latest` | `latest` | the newest release |

The label `org.opencontainers.image.version` of each platform image is `X.Y.Z`, and so is the annotation of the same name on the manifest list.

The weekly rebuild builds the newest release again with the current sid packages, and moves its 4 tags to the new digest. When a newer release comes, the tags that only the older release has do not move again. So a tag names a release, and a digest names one build of it: pin the two. Renovate gives a pin a digest update after each weekly rebuild, and a version update after each release.

### What an update downloads

A layer whose content does not change keeps its digest from one build to the next, so an update downloads only the layers that changed. These rules make that work:

- The push job sets each newer file time of a layer to one constant, `SOURCE_DATE_EPOCH` (2026-01-01), with the BuildKit option `rewrite-timestamp`. So the `created` field of an image is always that date. The label `org.opencontainers.image.created` holds the time of the build.
- With `SOURCE_DATE_EPOCH` set, Python writes bytecode that it validates by hash. Bytecode that Python validates by file time is stale after the new file times. `test/tools.sh` fails when the image holds such bytecode. One process compiles all files of a tool in sorted order, because the files that a process compiled before can change the bytecode of a file.
- The apt step keeps no file that is different in each build. The machine ID, which D-Bus reads, is in the small last layer. The stack images have no machine ID and no init system: a project that installs `dbus` gets an ID at that time.
- The commands of `mise.toml` are in 5 layers (`argo`, `kubernetes`, `security`, `infrastructure` and `development`), and each Python tool has a layer of its own. An update of uv changes all Python layers, because uv writes its version into each environment.

The apt step has no cache and no dated snapshot. It runs again in each build, so each release has the newest security fixes of sid, and its layer changes when a package of sid changes.

The verify job writes the size of the layers that the previous image has already to the job summary (`test/layer-reuse.sh`). To compare two releases:

```sh
bash test/layer-reuse.sh ghcr.io/dan-petty/devtools:X.Y.Z ghcr.io/dan-petty/devtools:latest linux/amd64
```

The tags `YYYYMMDD.<run>` of the images before release `1.0.0` stay in the registry. No new image gets such a tag.

## Platforms

Each platform builds natively on a GitHub-hosted runner of its own architecture (`ubuntu-24.04` and `ubuntu-24.04-arm`), with no emulation. The `Dockerfile` has no code for one platform.

Tools with no `linux/arm64` build: none (2026-11-19). If a tool has no build for a platform, write its name here. The build of that platform then fails, because the image never skips a tool:

- `mise install --locked` refuses a tool that has no URL for the platform in `mise.lock`.
- `uv pip sync` with `UV_NO_BUILD=1` refuses to build a Python package from source when it has no wheel for the platform.
- The build runs `claude --version`, because the install script of Claude Code does not fail when the native package is missing. It runs `kilo --version` too, to find a missing native package of Kilo.
- The tool test runs each tool once on each platform.

## Tool sources

Each tool comes from one source. No version of a tool is copied into code: a version is only in the standard file of its source, and Renovate updates that file with a built-in manager. The two commits of the kubeconform schemas and the gitleaks release version are the exception: they are in the `Dockerfile`, and custom managers of `.github/renovate.json` update them.

The rule for apt: **use apt only where sid is current.** If sid does not have a tool, or has an old version of it, or if a tool's version must match another tool of the image (as `go` must match the language version of `golangci-lint`), a different source of the table below installs the tool: mise for a binary tool, the hashed lock of `python/` for a Python tool, and npm for a Node tool. On 2026-11-19, sid had gh 2.46.0 (upstream 2.105.0), kubectl 1.36.4 (1.37.2), promtool 3.5.3 (3.16.0), kustomize 5.8.1 (5.8.3) and gitleaks 8.26.0 (8.30.1). On 2026-11-22, sid had no copier package (upstream 9.19.1). On 2026-11-27, sid had ansible-lint 26.4.0 (upstream 26.11.1). `restic` is the exception: sid had the current 0.20.0 on 2026-12-26, but the tests of devops-cli replay the answers of one version, so mise pins it and an update is a pull request.

The packages of sid move one at a time, so sid cannot always install its own `nodejs` and `npm`. The apt step has Debian testing as a second source at priority 100 and runs `apt-get install --no-strict-pinning`: apt takes each package from sid, and takes a package from testing only when the sid version cannot install. The step then removes the testing source, so a consumer image has sid only.

The manifests are the full lists of the tools:

| Source | Manifest | Update |
| --- | --- | --- |
| apt (Debian sid, with testing as the fallback) | the apt step of the `Dockerfile`; the packages float with sid | the weekly rebuild |
| mise | `mise.toml`, `mise.lock` | Renovate `mise` |
| mise image | the `FROM` line of the mise image in the `Dockerfile` | Renovate `dockerfile` |
| uv image | the `FROM` line of the uv image in the `Dockerfile` | Renovate `dockerfile` |
| Node image, for `devtools/fullstack` | the `FROM` line of the Node image in the `Dockerfile` | Renovate `dockerfile` |
| Rust image, for `devtools/rust` | the `FROM` line of the Rust image in the `Dockerfile` | Renovate `dockerfile` |
| uv, hashed lock | `python/<tool>.in`, `python/<tool>.txt` | Renovate `pip-compile` |
| npm | `npm/package.json`, `npm/package-lock.json` | Renovate `npm` |
| Typst package of RenderCV | the `ADD` line of the stage `typst-packages` in the `Dockerfile` | by hand, with RenderCV |
| Schemas of kubeconform | the `ARG` lines of the stage `kubeconform-schemas` in the `Dockerfile` | Renovate `custom.regex`, each Monday |
| gitleaks | the `GITLEAKS_VERSION` `ARG` of the stage `gitleaks-tools` in the `Dockerfile`, built from source without the `gore2regex` tag | Renovate `custom.regex` |

`test/tools.sh` runs each command of the image. Podman takes the place of Docker. The image has no Docker engine.

The image starts from `debian:sid-slim`. Debian builds it from the same packages as `debian:sid`, but its `dpkg` configuration leaves out the manuals, the documents and the translations of each package. If your image needs them, delete `/etc/dpkg/dpkg.cfg.d/docker` before you install the package.

`mise.lock` holds the download URL and the sha256 checksum of each mise tool for `linux-x64` and `linux-arm64`. The build runs `mise install --locked`, which refuses a tool that has no locked URL. The copy loop of the `Dockerfile` copies each command of a mise tool to `/usr/local/bin`, or copies the whole install tree when a tool needs its tree (such as `/usr/local/go` for `go`), and `test/manifests.sh` fails when the loop does not name a tool of `mise.toml`. `GOTOOLCHAIN=local` keeps `go` to the toolchain of `mise.lock`. mise, uv and uvx come from their official images at a pinned digest: the last stage copies them into `/usr/local/bin` with `COPY --from`. The build uses that mise, and the image has it for the repositories that pin their tools in a `mise.toml` of their own: `mise install --locked` and `mise exec` of such a repository need only the `mise` command from the image. The image does not activate mise in a shell, so mise changes no `PATH`.

The image has two Python versions from apt. `python3.15` is the primary Python for projects and tool environments (`ansible-lint`, `check-jsonschema`, `commitizen`, `copier`, `pre-commit`, `rendercv`). `python3.14` stays isolated for `semgrep` only until upstream publishes Python 3.15 wheels.

`rendercv render` needs the Typst package `fontawesome`, which the template of RenderCV imports. The image holds the package in `/usr/local/share/rendercv-cache`. Set `XDG_CACHE_HOME` to that folder for the step that renders, and the render needs no network:

```sh
XDG_CACHE_HOME=/usr/local/share/rendercv-cache rendercv render resume.yaml
```

Without the variable, the Typst compiler looks in the cache folder of the user, and downloads the package from `packages.typst.org` when that folder does not hold it. RenderCV 2.8 has no setting for a different folder, and the Typst compiler of RenderCV does not read `TYPST_PACKAGE_CACHE_PATH`. The image does not set `XDG_CACHE_HOME`, because each other tool would then use the folder as its cache.

For PDF files, the image has poppler-utils and qpdf. poppler-utils reads: `pdftotext` for the text, `pdftoppm` for an image of each page, `pdfimages` for the images, and `pdfinfo` for the metadata. qpdf changes: it merges, splits, rotates, encrypts and repairs a file. The image has no OCR, so a scanned file gives page images and no text:

```sh
pdftotext -layout report.pdf -
pdftoppm -png -r 150 report.pdf page
qpdf --empty --pages first.pdf second.pdf -- merged.pdf
```

`kubeconform` downloads its schemas unless each `-schema-location` names a local folder. The image holds the schemas in `/usr/local/share/kubeconform`, and with these two locations a check needs no network:

```sh
kubeconform -strict -summary \
  -schema-location '/usr/local/share/kubeconform/crds/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json' \
  -schema-location '/usr/local/share/kubeconform/kubernetes/{{.ResourceKind}}{{.KindSuffix}}.json' \
  manifests/
```

`crds/` comes first. The name of a built-in schema holds only the first label of the API group, so in the other order a `PodGroup` of `scheduling.volcano.sh` gets the built-in schema of the group `scheduling.k8s.io`.

| Folder | Source | License |
| --- | --- | --- |
| `kubernetes/` | the strict schemas of the `master` branch of Kubernetes, the default of kubeconform, from [yannh/kubernetes-json-schema](https://github.com/yannh/kubernetes-json-schema), and the schema of `CustomResourceDefinition` with local references | Apache-2.0 |
| `crds/` | each API group of [datreeio/CRDs-catalog](https://github.com/datreeio/CRDs-catalog), without the folder `openshift/` | MIT |

A kind with no schema fails the check with `could not find schema`. A new custom resource needs no change here when the catalog has it outside `openshift/`: the next update of the commit brings its schema. Each folder holds the `LICENSE` file of its source.

Each Python tool has a virtual environment of its own in `/usr/local/lib/devtools`. `uv pip sync --require-hashes` refuses a distribution that the lock file does not name with its hash. The lock files of `python/` are universal: they hold the hash of the wheel of each platform.

The Node tools are in `/usr/local/lib/devtools/npm`. `npm ci --ignore-scripts` checks the sha512 of each package and runs no install script. npm installs only the native package of the build platform from the optional dependencies of a package. Then `npm rebuild` runs one install script, that of Claude Code, which `allowScripts` in `npm/package.json` approves. The script links the native binary of the platform in place of the placeholder of the `claude` command. Kilo has an install script too, which `allowScripts` does not approve: the `kilo` launcher finds the native package in `node_modules` and needs no script. The image holds the `x64` and the `x64-baseline` native packages of Kilo on `linux/amd64`, about 320 MB each.

`@conventional-commits/parser` is a library with no command, so the last stage links nothing of it into `/usr/local/bin`. release-please reads each squash title with this parser, and a job that checks a title imports the parser from the image. Link `/usr/local/lib/devtools/npm/node_modules` to `node_modules` in the checkout of the job: Node reads `NODE_PATH` for `require` only, not for `import`. `test/tools.sh` imports the parser from that folder, checks that it has the version that `npm/package.json` pins, and checks that it parses a valid title and refuses a bad title.

## Change a tool

- **apt**: add the package to the apt step of the `Dockerfile` only if sid has a current version.
- **mise**: run `mise use <tool>@<version>`, then `mise lock --platform linux-x64,linux-arm64`. Add the command name to the copy loop of the `Dockerfile`, and to the group of its layer in the `case` of the loop: a command with no group goes to `development` (for a tool that needs its whole tree, copy `mise where <tool>` into `/usr/local/<tool>`, as `/usr/local/go` does, in the `case` of the loop). If the command name is not the tool name of `mise.toml`, add the two names to `test/manifests.sh`.
- **Python**: write `python/<tool>.in` with `<tool>==<version>`. In `python/`, run `uv pip compile --universal --generate-hashes --python-version=3.15 <tool>.in --output-file=<tool>.txt`. Add the tool to the loop of the `python-tools` stage, a `COPY` line for its folder and its command to the links of the last stage. Add `--lockfile requirements.txt:python/<tool>.txt` to the `osv-scanner` step of `.github/actions/test-image/action.yml`.
- **npm**: in `npm/`, run `npm install --package-lock-only --ignore-scripts --save-exact <package>@<version>` with `HOME` set to an empty folder, so that your `~/.npmrc` cannot change the registry URLs of the lock file. Add the command to the links of the last stage. A library has no command: add no link, and make `test/tools.sh` import it.
- **Typst package of RenderCV**: when an update of RenderCV imports a different version of `fontawesome`, the render of `test/tools.sh` fails. Write the new version and the sha256 checksum of its archive in the stage `typst-packages` of the `Dockerfile`. When RenderCV holds the package in its wheel, delete the stage.

Then add `run <command> --version` to `test/tools.sh`. For a tool of a different image, change its stage in the `Dockerfile` and its test script, for example `test/base.sh`.

## Build and test

The build makes the image of the platform of your host:

```sh
bash test/manifests.sh
docker buildx build --tag devtools:test --load .
docker buildx build --builder default --no-cache --output type=cacheonly --build-arg DEVTOOLS=devtools:test --file test/tools.Dockerfile test
docker buildx build --builder default --build-arg DEVTOOLS=devtools:test --file test/copy-probe.Dockerfile test
```

The lint steps of the CI use the tools of the image:

```sh
docker run --rm -v "$PWD:/src:ro" -w /src devtools:test hadolint Dockerfile test/*.Dockerfile
docker run --rm -v "$PWD:/src:ro" -w /src devtools:test actionlint
docker run --rm -v "$PWD:/src:ro" -w /src devtools:test shellcheck test/*.sh
```

`test/manifests.sh` checks that the copy loop of the `Dockerfile` and `mise.toml` name the same commands. `test/tools.Dockerfile` runs `test/tools.sh` in the image with no network. Each tool prints its version once, and each command has a timeout of 60 s. `rendercv` also renders one PDF, and `kubeconform` checks manifests with the schemas of the image. `test/tools.sh` also checks the gitleaks build for no `gore2regex` tag, its version against the module metadata, the startup processor time below 0.5 s, and six default rules on a temporary repository. Then the script checks the state of the image: apt marks the dependencies as automatic, no apt file names Debian testing, mise cannot update itself and sends no install report, no lock file of `/usr/local/lib/devtools` is writable by all users, and Python validates all bytecode by hash.

## CI

The workflow [`image.yml`](.github/workflows/image.yml) runs for each pull request, for each push to `main`, for each release tag `vX.Y.Z`, each Monday at 04:17 UTC, and on demand. Its first job finds the release that the run publishes:

- A release tag publishes the image of its commit.
- The weekly run and a manual run on `main` are the weekly rebuild: they build the commit of the newest release again. Before the first release, they test `main` and publish nothing.
- A pull request, a push to `main` and a manual run on a different branch test their commit and publish nothing.

Each later job checks out the commit of the release, or the commit of the event when the run publishes nothing.

A push to `main` publishes nothing, so each such run has a concurrency group of its own: a different run does not make it wait or cancel it. Each other run shares the group of its ref. For example, the weekly run and a manual run on `main` share one group. In a group, one run runs and at most one run waits: a newer run cancels the waiting run. A new run of a pull request also cancels the running one.

The job `Find the changed files` runs for each event. It reads the file names of the pull request with `gh api` and outputs `image=true` when one of them is `Dockerfile`, `.dockerignore`, `mise.toml`, `mise.lock`, a file under `npm/`, `python/` or `test/`, `.github/workflows/image.yml` or a file under `.github/actions/`. Each event that is not a pull request outputs `image=false`.

The job `Build, test and scan (linux/amd64)` runs for each event on a runner of that architecture. The job `Build, test and scan (linux/arm64)` runs on a runner of that architecture for each event that publishes a release and for a pull request that changes `Dockerfile`, `.dockerignore`, `mise.toml`, `mise.lock`, a file under `npm/`, `python/` or `test/`, `.github/workflows/image.yml` or a file under `.github/actions/`. Its token cannot write packages.

1. Run `test/manifests.sh`, which fails when the copy loop of the `Dockerfile` does not name a tool of `mise.toml`.
2. On `linux/amd64` only: lint the workflows with zizmor, offline. zizmor comes from its official image at a pinned digest, because the step runs before the build of the image. A finding fails the job.
3. Build the image with the docker driver of the default builder. The image goes into the image store of Docker with no export. The weekly rebuild uses `--pull --no-cache`.
4. On `linux/amd64` only: lint each Dockerfile with hadolint, the workflows with actionlint (which also runs shellcheck on each `run` script), and `test/*.sh` with shellcheck. The three tools come from the image that the job built, so a pull request that updates one of them lints with the new version. A finding fails the job.
5. Build `test/tools.Dockerfile`, which starts each tool once with no network and checks the state of the image.
6. Build `test/copy-probe.Dockerfile`, which copies `gh` into `python:3.15-slim-trixie` and runs it.
7. Scan the npm and Python lock files with osv-scanner. A finding fails the job.
8. Scan the image with Trivy (`test/trivy.sh`), report-only. The SARIF goes to code scanning in the category `trivy-image-amd64` or `trivy-image-arm64`, and the job summary names the image size, the detected OS and the finding counts. The Trivy databases come from the cache that the newest run on `main` saved.
9. Scan the Debian packages with Grype (`.github/actions/scan-packages`), report-only. Trivy has no advisories for sid, so it reports no Debian package. Grype uses the data of the Debian security tracker for sid. The SARIF goes to code scanning in the category `grype-image-<image>-<architecture>`, and it holds only the findings that sid has fixed. The job summary also counts the CVEs with no fix in sid. The job fails when the report has no finding from the data for sid, because the scan does not work then.
10. Build the images `base`, `python`, `fullstack`, `rust` and `java` from the layers of step 3, and fail a pull request when one is larger than its limit (`max-size-mb` in `image.yml`). Then run `test/<image>.sh` in each one and scan its Debian packages (`.github/actions/test-stack`). Trivy does not scan them: it reads the tools of `base` in `devtools`, and it cannot find the version of a Rust toolchain. The JDK of `java` is a Debian package, which Grype scans. No step scans the Node and the npm of `fullstack`. A security fix of Rust or Node arrives as a new version, in a Renovate pull request.

For a release, when the two test jobs pass, the push job runs once for each image and platform, on a runner of that architecture. It builds the image again with the docker-container driver, and pushes it by digest with SBOM and provenance attestations. The label `org.opencontainers.image.version` of each platform image is the version `X.Y.Z` of the release, and the label `org.opencontainers.image.revision` is the commit of the release.

Then the verify job runs once for each image and platform, on a runner of that architecture. It runs the image checks of the test job again on the pushed digest, because the publish job tags these bytes:

1. Write the size of the layers that the previous image has already to the job summary (`test/layer-reuse.sh`), report-only.
2. Pull the pushed image into the image store of Docker.
3. Build `test/tools.Dockerfile` on the pushed image, with the test script of the image. For `devtools`, build also `test/copy-probe.Dockerfile`.
4. For `devtools`, scan the pushed image with Trivy, report-only. The SARIF goes to code scanning in the category `trivy-pushed-amd64` or `trivy-pushed-arm64`.
5. Scan the Debian packages of the pushed image with Grype, report-only. A scan that fails does not stop the release. The SARIF goes to code scanning in the category `grype-pushed-<image>-<architecture>`.

Then the publish job runs once for each image:

1. Stops if the release is not the newest release, for example when a newer release came during a weekly rebuild. Then no tag moves.
2. Makes one manifest list of the two digests with `docker buildx imagetools create`, and tags it `X.Y.Z`.
3. Attests the build provenance of the manifest list.
4. Moves `X.Y`, `X` and `latest` to the attested manifest list, and stops if a tag gets a different digest.
5. Copies the referrers index `sha256-<digest>` that the attestation pushed, with `docker buildx imagetools create --annotation` and the annotations of the manifest list, so that both package versions carry the description. A dry run comes first: the job stops before the push when the copy would change a field of a descriptor of the referrers index or would not carry the description.

The manifest list has the OCI annotations of `docker/metadata-action`, such as `org.opencontainers.image.description`, `source` and `licenses`. The package page of `ghcr.io/dan-petty/devtools` shows the newest package version as Latest, with its description. `actions/attest` with `push-to-registry` pushes the referrers index `sha256-<digest>` of the attestation after the manifest list, so that index is the newest version, and step 5 copies it with the annotations of the manifest list. The page still marks the referrers index as Latest, so its install command names the `sha256-` tag: pull `latest` or a version tag.

After a publish on `main`, check that the copy kept the attestation in the registry and that the page shows the description:

```sh
gh attestation verify oci://ghcr.io/dan-petty/devtools:latest --owner dan-petty --bundle-from-oci
```

The command exits 0, which proves that the attestation in the registry still reads after the copy, and the package page shows the description.

The gate is on the lock files: osv-scanner fails the job on a finding in the npm and Python locks. The Trivy scan of the image is report-only (owner decision of 2026-11-19 in #1), because the Go binaries of upstream tools at their newest release hold HIGH and CRITICAL findings that no change here can fix. The weekly rebuild and the Renovate updates close the alerts in code scanning. Trivy has no advisories for Debian sid, so Grype scans the Debian packages. An alert of Grype names a fix that came to sid after the apt step of the scanned build, and the next build closes it. No job scans a published image again, so few alerts are normal.

An ignore of a finding that has no released fix has a reason, a tracking issue and an end date. `python/osv-scanner.toml` holds the ignores of the Python lock files.

The check `CI gate` reports the result of the workflow. Its job needs each other job of `image.yml` and runs also after a failure or a cancel. [re-actors/alls-green](https://github.com/re-actors/alls-green) fails it when one of these jobs fails or is cancelled. A pull request that changes a file of the image passes only when the `linux/arm64` test succeeds, with the push, verify and publish jobs skipped. Each other run that publishes nothing passes with the arm64 test, push, verify and publish jobs skipped. In a run that publishes, each job must succeed. Add each new job to the `needs` of `CI gate`. When only some runs run the new job, `allowed-skips` must name it for each other run.

The OpenTofu root `tf/github/dan-petty` of dan-petty/homelab holds the ruleset `main` and the list of its required checks. The list has `CI gate` and the title check `PR title / Semantic PR title`, and also `Analyze (actions)` and `CodeQL` of the CodeQL default setup. The reason is that the rule `code_scanning` of the ruleset blocks a pull request on an alert and during an analysis, and [its documents](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets) name no block for a failed analysis. The list also has `Trivy`, which code scanning reports from the uploaded SARIF. The scan is report-only, and the test job fails when the scan or its upload fails.

## Releases

[release-please](https://github.com/googleapis/release-please) makes each release from the Conventional Commit titles of the commits on `main`. The workflow [`release.yml`](.github/workflows/release.yml) runs it on each push to `main`:

1. release-please keeps one release pull request open. The pull request holds the next version in `version.txt` and `.release-please-manifest.json`, and the new entry of `CHANGELOG.md`.
2. The release workflow turns on auto-merge and requests review from `dan-petty`, and GitHub merges the pull request when its required checks pass. The next run creates the tag `vX.Y.Z` and its GitHub release.
3. The tag starts `image.yml`, which publishes the image of the release (see [CI](#ci)).

`release-please-config.json` holds the release type `simple`, the tag form `vX.Y.Z` and `"initial-version": "0.1.0"`. The initial version applies only when the repository has no release, so it has no effect on the next release. The next version comes from the commit types since the last release: `fix` gives a patch release, `feat` a minor release, and `!` or a `BREAKING CHANGE` footer a major release. A type such as `chore`, `ci`, `docs` or `test` gives no release.

Renovate writes `fix(deps):` for an update of a tool or of a base image of the image (`Dockerfile`, `mise.toml`, `npm/`, `python/`), so the update gets a release. An update of a GitHub action or of a test image keeps `chore(deps):`, because it does not change the image. `.github/renovate.json` is self-contained so this repository has no dependency on `dan-petty/infra` or `dan-petty/github-workflows`.

The workflow [`pr-title.yml`](.github/workflows/pr-title.yml) runs inline so this repository stays a self-contained Layer 0 leaf repository with no dependency on `dan-petty/github-workflows`. It checks that the title of each pull request into `main` is a Conventional Commit with a summary of at most 60 characters. The scope is optional. A scope must be one of the allowed scopes in `pr-title.yml`: `ci`, `deps`, `docs`, `image`, `infra`, `main`, `security` and `spec`. The check reads the title only, and checks no commit subject. This repository sets `squash_merge_commit_title` to `PR_TITLE`, so a squash commit gets the title of its pull request.

The release workflow uses a token of the release App from the environment `release`: the variable `RELEASE_APP_CLIENT_ID` and the secret `RELEASE_APP_PRIVATE_KEY`. A pull request or a tag that `GITHUB_TOKEN` creates starts no workflow, but the ruleset of `main` requires the checks of `image.yml` on the release pull request, and the tag must start `image.yml`. Only `main` deploys to the environment. If a credential is missing, the first step of the job names it and stops.

## License

[MIT](LICENSE)
