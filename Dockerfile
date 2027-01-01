# syntax=docker/dockerfile:1.29.0@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
# check=error=true

# The devtools image: Debian sid with the development tools of devops-cli. Each tool comes from one
# source, and README.md names it: apt for a tool that sid has at a current version, the mise image
# for mise, the uv image for uv and uvx, mise.lock for each other binary tool, the hashed
# requirement files of python/ for the Python tools, and npm/package-lock.json for the Node tools.
# The image is for linux/amd64 and linux/arm64, and the Dockerfile has no code for one platform. A
# tool with no build for the platform stops the build.
# The image has no login user: each consumer adds its own user.
# A layer keeps its digest from one release to the next when its content is the same, so a consumer
# downloads only the layers that changed. For that, SOURCE_DATE_EPOCH is a constant (2026-01-01).
# BuildKit reads it here. In the push job of the CI, BuildKit sets each newer file time of a layer to
# it. test/layer-reuse.sh reports the result of each release.

ARG SOURCE_DATE_EPOCH=1767225600

# The Debian image of each stage. It is an argument, so that the image `base` can name it in its labels.
ARG DEBIAN=debian:sid-slim@sha256:519babd7eb8bea95d110bfcd2c322c1a4ddb453dcba0aec454073917eec5d28a

FROM ${DEBIAN} AS sid
FROM jdxcode/mise:2026.12.23@sha256:dd4b1599cfb3b0d7c06ce8bb91e1bae6d54a871c9734daab45143dfcd176f8b9 AS mise
FROM ghcr.io/astral-sh/uv:0.14.0@sha256:63f073253f2826c7776cfd6072c08003422c4ada0ed87c7edc734ad2358f2c7f AS uv

# The binary tools of mise.toml. `mise install --locked` downloads each tool from the URL in
# mise.lock and checks its checksum, with the retries of the mise `http_retries` setting
# (`MISE_HTTP_RETRIES=4`). A tool whose command needs its whole install tree, as `go` does for its
# `GOROOT`, goes to `/out/<tool>`, and each other command is copied as a real file to
# `/out/bin/<group>` so that a consumer can `COPY --from` one command. The last stage copies each
# group to a layer of its own, so an update of one tool changes the layer of its group only.
# An archive can hold more than its command (prometheus beside promtool), so the step copies the
# commands by name, and test/manifests.sh checks that the loop names each tool of mise.toml.
# The step makes no GitHub API request, so it gets no credential. The step mounts mise from the
# mise image.
FROM sid AS mise-tools
COPY --from=mise /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
WORKDIR /src
# mise sends a request to mise-versions.jdx.dev for each tool that it installs. DO_NOT_TRACK does
# not stop these requests; MISE_USE_VERSIONS_HOST_TRACK=0 stops them. MISE_HTTP_RETRIES=4 adds
# the fourth retry (~15 s backoff) so transient HTTP 5xx bursts (~20 s) do not fail the build.
ENV MISE_USE_VERSIONS_HOST_TRACK=0 \
    MISE_HTTP_RETRIES=4
RUN --mount=type=bind,from=mise,source=/usr/local/bin/mise,target=/usr/local/bin/mise \
    --mount=type=bind,source=mise.toml,target=/src/mise.toml \
    --mount=type=bind,source=mise.lock,target=/src/mise.lock \
    export MISE_DATA_DIR=/tmp/mise MISE_CACHE_DIR=/tmp/mise/cache MISE_YES=1 \
    && mise install --locked \
    && for command in actionlint argo argocd cloudflared conftest gh gh-dash go \
         golangci-lint hadolint helm k9s konmon kube-linter kubeconform kubectl \
         kubectl-argo-rollouts kustomize lychee minikube osv-scanner pint pluto polaris \
         promtool pv-migrate restic rumdl sloth tfcmt tflint tofu trivy tuicr untt \
         vale weaver yq zizmor; do \
         case $command in \
           go) mkdir -p /out && cp -a "$(mise where go)" /out/go || exit 1; continue ;; \
           argo|argocd|kubectl-argo-rollouts) group=argo ;; \
           helm|k9s|konmon|kubeconform|kubectl|kustomize|minikube|pluto|pv-migrate|untt) \
             group=kubernetes ;; \
           conftest|kube-linter|osv-scanner|polaris|trivy|zizmor) group=security ;; \
           cloudflared|pint|promtool|restic|sloth|tfcmt|tflint|tofu|weaver) \
             group=infrastructure ;; \
           *) group=development ;; \
         esac; \
         install -D -m 0755 "$(mise which "$command")" "/out/bin/$group/$command" || exit 1; \
       done \
    && rm -rf /tmp/mise

# gitleaks is built from source rather than installed from its release archive. The release binary
# of gitleaks 8.30.1 has the gore2regex build tag, which compiles a WebAssembly module at each start
# and uses about 3 s of processor time before it reads a file. This build has no tag and uses the
# regular expressions of the Go standard library. The module path keeps its older name. `go install`
# sets no version text, so the linker flag sets the version that `gitleaks version` prints. The Go
# checksum database verifies the module source, and GOTOOLCHAIN=local uses the Go tree of mise.lock.
FROM sid AS gitleaks-tools
ARG SOURCE_DATE_EPOCH
ARG GITLEAKS_VERSION=8.30.1
COPY --from=mise /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=mise-tools /out/go/ /usr/local/go/
ENV PATH=/usr/local/go/bin:$PATH \
    GOTOOLCHAIN=local \
    CGO_ENABLED=0 \
    GOBIN=/out/bin/security \
    GOPROXY=https://proxy.golang.org
RUN go install -trimpath -buildvcs=false \
    -ldflags "-s -w -X github.com/zricethezav/gitleaks/v8/version.Version=${GITLEAKS_VERSION}" \
    github.com/zricethezav/gitleaks/v8@v${GITLEAKS_VERSION}

# The apt packages. Each one floats with sid, and the scheduled rebuild takes their updates:
# `apt-get upgrade` also updates the packages of the base image. The packages have no version pins
# (hadolint DL3008). The step removes the package lists in its layer, and the docker-clean
# configuration of the Debian image removes the downloaded packages. The step has no cache mount: a
# cache mount on /var/lib/apt keeps /var/lib/apt/extended_states out of the layer, and apt then
# marks each package as manual. The CI keeps no build cache, so a cache mount makes no build faster.
# Podman takes the place of Docker, so the image has no Docker engine. dbus-x11 gives gnome-keyring
# its session bus.
# The packages of sid move one at a time, so sid cannot always install its own `nodejs` and `npm`
# (#255). Debian testing holds only sets of packages that install together. With testing at priority
# 100 and `--no-strict-pinning`, apt takes each package from sid, and takes one from testing only when
# the sid version cannot install. The step removes the testing source, so a consumer has sid only.
# Do not give this step a cache or a dated snapshot: it runs again for each release, so that a
# release has the newest security fixes of sid.
# The step removes the files that are different in each build: the logs, the cache of ldconfig and
# the machine ID, which the last stage makes again. Python validates its bytecode by file time, and
# the new file times of the layers would make the bytecode stale. With SOURCE_DATE_EPOCH set, Python
# writes bytecode that it validates by hash when a package script compiles a module. An import does
# not obey SOURCE_DATE_EPOCH, so PYTHONDONTWRITEBYTECODE stops the bytecode of the imports in these
# scripts.
FROM sid AS apt-tools
ARG DEBIAN_FRONTEND=noninteractive
ARG SOURCE_DATE_EPOCH
# hadolint ignore=DL3008
RUN export PYTHONDONTWRITEBYTECODE=1 \
    && printf '%s\n' 'Types: deb' 'URIs: http://deb.debian.org/debian' 'Suites: testing' \
         'Components: main' 'Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg' \
         > /etc/apt/sources.list.d/testing.sources \
    && printf '%s\n' 'Package: *' 'Pin: release a=testing' 'Pin-Priority: 100' \
         > /etc/apt/preferences.d/testing \
    && apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends --no-strict-pinning \
       ansible-core \
       bandit \
       bubblewrap \
       buildah \
       ca-certificates \
       containers-storage \
       crun \
       curl \
       dbus-x11 \
       fuse-overlayfs \
       git \
       gnome-keyring \
       iputils-ping \
       iputils-tracepath \
       jq \
       make \
       mtr-tiny \
       netcat-openbsd \
       nodejs \
       npm \
       passt \
       podman \
       poppler-utils \
       python-is-python3 \
       python3-ansible-runner \
       python3.14 \
       python3.15 \
       qpdf \
       shellcheck \
       skopeo \
       socat \
       sudo \
       tcpdump \
       traceroute \
       uidmap \
       unzip \
       yamllint \
       zsh \
    && rm -rf /var/lib/apt/lists/* /etc/apt/sources.list.d/testing.sources \
         /etc/apt/preferences.d/testing /var/cache/ldconfig/aux-cache /etc/machine-id \
         /var/lib/dbus/machine-id \
    && find /var/log -type f -delete

# The Python tools, each in a virtual environment of its own. `--require-hashes` refuses a
# distribution that the requirement file does not name with its hash. `UV_NO_BUILD` refuses to
# build a distribution from source, so a package with no wheel for the platform fails the build.
# uv makes a .lock file in each environment that all users can write. The image does not use the
# lock files after the sync, so the step removes them. SOURCE_DATE_EPOCH has the same purpose as in
# the stage `apt-tools`. The files that a process compiled before can change the bytecode of a file, so
# one process for each tool compiles all of its files in sorted order. uv divides the files between
# processes, and its result can be different in each build.
FROM apt-tools AS python-tools
ARG SOURCE_DATE_EPOCH
# hadolint ignore=DL4006
RUN --mount=type=bind,from=uv,source=/uv,target=/usr/local/bin/uv \
    --mount=type=bind,source=python,target=/tmp/python \
    --mount=type=cache,target=/root/.cache/uv \
    export UV_PYTHON_DOWNLOADS=never UV_LINK_MODE=copy UV_NO_BUILD=1 \
    && for tool in ansible-lint check-jsonschema commitizen copier pre-commit rendercv; do \
         uv venv --python /usr/bin/python3.15 "/usr/local/lib/devtools/$tool" \
         && uv pip sync --require-hashes --python "/usr/local/lib/devtools/$tool/bin/python" \
              "/tmp/python/$tool.txt" \
         || exit 1; \
       done \
    && uv venv --python /usr/bin/python3.14 /usr/local/lib/devtools/semgrep \
    && uv pip sync --require-hashes --python /usr/local/lib/devtools/semgrep/bin/python \
         /tmp/python/semgrep.txt \
    && printf '%s\0' /usr/local/lib/devtools/* \
       | xargs -0 -P 0 -n 1 sh -c '"$1/bin/python" -m compileall -q "$1/lib"' sh \
    && rm -f /usr/local/lib/devtools/*/.lock

# The Node tools. `npm ci` installs the lockfile, and npm checks the sha512 of each package.
# `--ignore-scripts` runs no install script. From the optional dependencies of a package, npm
# installs only the native package of the build platform. Then `npm rebuild` runs one install
# script, that of Claude Code, which `allowScripts` of package.json approves: the script links the
# native binary of the platform in place of the bin/claude.exe placeholder. The script does not
# fail when the native package is missing, so `claude --version` fails the build. Kilo has an
# install script too, but the script is not needed: the bin/kilo launcher finds the native package
# in node_modules. `allowScripts` does not approve it, and `npm rebuild` does not run it. The
# launcher fails when the native package is missing, so `kilo --version` fails the build.
FROM apt-tools AS npm-tools
WORKDIR /usr/local/lib/devtools/npm
COPY npm/package.json npm/package-lock.json ./
RUN --mount=type=cache,target=/root/.npm \
    npm ci --ignore-scripts --no-audit --no-fund \
    && npm rebuild @anthropic-ai/claude-code \
    && node_modules/.bin/claude --version \
    && node_modules/.bin/kilo --version

# The Typst package fontawesome, which the template of RenderCV 2.8 imports. The Typst compiler of
# RenderCV looks for it in typst/packages below XDG_CACHE_HOME, and downloads it when the folder
# does not hold it. `ADD --checksum` stops the build when the archive has a different hash. The
# version is the one that the template imports: test/tools.sh renders with no network, and fails
# when they differ. Delete this stage when a RenderCV release holds the package in its wheel, as
# its main branch does since the commit c917f3a.
FROM sid AS typst-packages
ADD --checksum=sha256:31374c788d6850c7fd3da742a67e8a753e5644fa0c677b845f75be8aa488380c \
    https://packages.typst.org/preview/fontawesome-0.6.0.tar.gz /src/fontawesome.tar.gz
WORKDIR /out/typst/packages/preview/fontawesome/0.6.0
RUN tar -xzf /src/fontawesome.tar.gz

# The schemas that kubeconform reads with no network, each from a commit that Renovate moves (the
# custom manager of .github/renovate.json). Git fetches the schemas of one Kubernetes version only:
# the archive of kubernetes-json-schema holds each version, and is larger than 625 MB. crds/ holds
# each API group of the catalog but those of OpenShift, whose files lie one folder deeper than the
# template of kubeconform can name. So a new custom resource needs no change here.
# The strict schemas have none for CustomResourceDefinition, so the step adds the one of the folder
# master/. Its references name a URL, and the step points them at _definitions.json of the strict
# schemas. `$comment` states the change, as section 4 of the Apache License 2.0 asks. The text of
# that license is in /usr/share/common-licenses of the image.
FROM apt-tools AS kubeconform-schemas
# renovate: depName=yannh/kubernetes-json-schema branch=master
ARG KUBERNETES_SCHEMAS_COMMIT=d1c4696e4196b30341bd6831f1eaead0585ce936
# renovate: depName=datreeio/CRDs-catalog branch=main
ARG CRD_SCHEMAS_COMMIT=b2fda0af6c83ddb67f0f3190d0170c5daac622e6
WORKDIR /src
RUN mkdir -p /out/crds \
    && git clone --quiet --revision="$KUBERNETES_SCHEMAS_COMMIT" --depth=1 --filter=tree:0 --sparse \
         https://github.com/yannh/kubernetes-json-schema kubernetes \
    && git -C kubernetes sparse-checkout set --sparse-index master-standalone-strict \
    && git -C kubernetes show HEAD:master/customresourcedefinition-apiextensions-v1.json > crd.json \
    && mv kubernetes/master-standalone-strict /out/kubernetes \
    && mv kubernetes/LICENSE /out/kubernetes/ \
    && jq '{"$comment": "Changed by dan-petty/devtools: each $ref names a local file."} + . \
         | (.. | objects | select(has("$ref"))["$ref"]) \
           |= sub("^https://.*/_definitions.json#"; "_definitions.json#")' \
         crd.json > /out/kubernetes/customresourcedefinition-apiextensions-v1.json \
    && git clone --quiet --revision="$CRD_SCHEMAS_COMMIT" --depth=1 --bare \
         https://github.com/datreeio/CRDs-catalog crds.git \
    && git -C crds.git archive --output=/src/crds.tar HEAD LICENSE ':(glob)*.*/*.json' \
    && tar -xf crds.tar -C /out/crds

# The image devtools/base: the tools that each project needs, for a dev container or a CI job. It has no
# Kubernetes, OpenTofu or agent tool. The step of the apt packages follows the rules of the stage
# apt-tools. Each of these packages installs from sid, so the step has no testing source. python3.15
# runs pre-commit. The SSH client needs the two commands of the systemd-standalone packages. With no
# such name in the list, apt installs all of systemd, which writes a random machine ID.
FROM sid AS base
ARG DEBIAN
ARG DEBIAN_FRONTEND=noninteractive
ARG SOURCE_DATE_EPOCH
LABEL devcontainer.metadata='[{"remoteUser":"vscode"}]' \
      org.opencontainers.image.base.name="docker.io/library/${DEBIAN%@*}" \
      org.opencontainers.image.base.digest="${DEBIAN#*@}"
ENV LANG=C.UTF-8 \
    DO_NOT_TRACK=1 \
    GH_NO_UPDATE_NOTIFIER=1 \
    MISE_USE_VERSIONS_HOST_TRACK=0 \
    MISE_DISABLE_UPDATE_WARNING=1
# hadolint ignore=DL3008
RUN export PYTHONDONTWRITEBYTECODE=1 \
    && apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends \
       ca-certificates \
       curl \
       git \
       jq \
       less \
       make \
       openssh-client \
       python3.15 \
       sudo \
       systemd-standalone-sysusers \
       systemd-standalone-tmpfiles \
       unzip \
       zsh \
       zstd \
    && rm -rf /var/lib/apt/lists/* /var/cache/ldconfig/aux-cache \
    && find /var/log -type f -delete
COPY --from=uv /uv /uvx /usr/local/bin/
COPY --from=mise /usr/local/bin/mise /usr/local/bin/mise
COPY --from=mise-tools /out/bin/development/gh /usr/local/bin/
COPY --from=gitleaks-tools /out/bin/security/gitleaks /usr/local/bin/
COPY --from=python-tools /usr/local/lib/devtools/pre-commit/ /usr/local/lib/devtools/pre-commit/
# The user of a dev container. The image starts as root, because the `container:` of a GitHub job needs
# root. With no .zshrc, the first start of zsh asks questions, so the user gets the one of Debian.
RUN ln -s ../lib/devtools/pre-commit/bin/pre-commit /usr/local/bin/ \
    && cp /etc/zsh/newuser.zshrc.recommended /etc/skel/.zshrc \
    && useradd --create-home --uid 1000 --shell /usr/bin/zsh vscode \
    && printf 'Defaults secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"\nvscode ALL=(root) NOPASSWD:ALL\n' > /etc/sudoers.d/vscode \
    && chmod 0440 /etc/sudoers.d/vscode \
    && visudo --check -f /etc/sudoers.d/vscode

# The C and C++ compilers of the stacks that need them. The images of these stacks share this layer.
FROM base AS compilers
ARG DEBIAN_FRONTEND=noninteractive
ARG SOURCE_DATE_EPOCH
# hadolint ignore=DL3008
RUN export PYTHONDONTWRITEBYTECODE=1 \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
       g++ \
       gcc \
       libc6-dev \
       pkg-config \
    && rm -rf /var/lib/apt/lists/* /var/cache/ldconfig/aux-cache \
    && find /var/log -type f -delete

# The image devtools/python: the image base with the parts of Python 3.15 that a project needs to make an
# environment and to build an extension. The package python3 of sid can be an older version, so python and
# python3 are links to python3.15 in /usr/local/bin. uv downloads each other Python version.
FROM compilers AS python
ARG DEBIAN_FRONTEND=noninteractive
ARG SOURCE_DATE_EPOCH
# hadolint ignore=DL3008
RUN export PYTHONDONTWRITEBYTECODE=1 \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
       python3.15-dev \
       python3.15-venv \
    && ln -s /usr/bin/python3.15 /usr/local/bin/python3 \
    && ln -s python3 /usr/local/bin/python \
    && rm -rf /var/lib/apt/lists/* /var/cache/ldconfig/aux-cache \
    && find /var/log -type f -delete

# The image devtools/fullstack: the image devtools/python with Node and npm, for a project with a Python back end
# and a web front end. Node comes from the Docker official image. In 2026, that image had each security release of
# the LTS lines at most 2 days after Node. sid has one LTS line, and got Node 24 six months after it became LTS.
# The image has no headers of Node: node-gyp downloads the headers of the Node version that runs it.
FROM node:26.15.1-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e AS node
FROM python AS fullstack
ENV npm_config_update_notifier=false
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm/ /usr/local/lib/node_modules/npm/
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# The Rust toolchain of the Docker official image. Its name is a version, and most projects select the
# channel `stable`: with no toolchain of that name, rustup downloads a second one. So `stable` is a link
# to the toolchain. With one download at a time, rustup writes the list of the components in the same
# order in each build. Each user can write to the folder, as in the official image, so that a project can
# add a target. A new rustup comes with a new image: with the self-update on, `rustup update` as root fails,
# because it looks for rustup in ~/.cargo.
FROM rust:1.101.0-slim@sha256:80ef3a39857119e38e07dec5b547e64e0834a0454a94786fd3b4addf82d18f97 AS rust-toolchain
RUN RUSTUP_CONCURRENT_DOWNLOADS=1 rustup component add clippy rust-analyzer rust-src rustfmt \
    && rustup set auto-self-update disable \
    && toolchain=$(basename "$RUSTUP_HOME"/toolchains/*) \
    && ln -s "$toolchain" "$RUSTUP_HOME/toolchains/stable-${toolchain#*-}" \
    && chmod -R a+w "$RUSTUP_HOME" \
    && chmod 0755 "$CARGO_HOME/bin/rustup"

# The image devtools/rust: the image base with the compilers and the Rust toolchain. Each user has a
# CARGO_HOME of its own, ~/.cargo: in a shared folder, the files that root writes stop the user vscode.
# A rename of a folder that is in a layer of the image fails, so rustup copies it
# (RUSTUP_PERMIT_COPY_RENAME).
FROM compilers AS rust
ENV RUSTUP_HOME=/usr/local/rustup \
    RUSTUP_PERMIT_COPY_RENAME=1
# sudo clears the environment, and without RUSTUP_HOME cargo and rustc find no toolchain.
RUN echo 'Defaults env_keep += "RUSTUP_HOME RUSTUP_PERMIT_COPY_RENAME"' > /etc/sudoers.d/rust \
    && chmod 0440 /etc/sudoers.d/rust \
    && visudo --check -f /etc/sudoers.d/rust
# --parents keeps the mode of the folder.
COPY --from=rust-toolchain --parents /usr/local/rustup /
COPY --from=rust-toolchain /usr/local/cargo/bin/ /usr/local/bin/

# The image devtools/java: the image base with the JDK of the current LTS version. The JDK comes from sid:
# in 2026, each release was there 2 to 37 days before it was in the Docker official image of Temurin.
# Between two releases, sid has a pre-release. The image sets no JAVA_HOME: the wrappers of Gradle and Maven
# read it before PATH, so it would hide the JDK that a project installs with mise.
FROM base AS java
ARG DEBIAN_FRONTEND=noninteractive
ARG SOURCE_DATE_EPOCH
# hadolint ignore=DL3008
RUN export PYTHONDONTWRITEBYTECODE=1 \
    && apt-get update \
    && apt-get install -y --no-install-recommends openjdk-25-jdk-headless \
    && rm -rf /var/lib/apt/lists/* /var/cache/ldconfig/aux-cache /etc/ssl/certs/java/cacerts \
    && find /var/log -type f -delete
# The certificate store of the JDK is different in each build, so it has a small layer of its own.
RUN update-ca-certificates --fresh \
    && find /var/log -type f -delete

FROM apt-tools AS devtools
# The settings of the tools for each consumer image: no telemetry, no update notice and no
# self-update. A tool of the image gets a new version only with a new image. DO_NOT_TRACK does not
# stop the install report of mise; MISE_USE_VERSIONS_HOST_TRACK=0 stops it.
ENV DO_NOT_TRACK=1 \
    OPENSPEC_TELEMETRY=0 \
    OPENSPEC_NO_UPDATE_CHECK=1 \
    GH_NO_UPDATE_NOTIFIER=1 \
    npm_config_update_notifier=false \
    COPILOT_AUTO_UPDATE=false \
    DISABLE_AUTOUPDATER=1 \
    KILO_TELEMETRY_LEVEL=off \
    MISE_USE_VERSIONS_HOST_TRACK=0 \
    MISE_DISABLE_UPDATE_WARNING=1 \
    SEMGREP_SEND_METRICS=off \
    SEMGREP_ENABLE_VERSION_CHECK=0
COPY --from=uv /uv /uvx /usr/local/bin/
# mise is the tool installer of the repositories that pin their tools in a mise.toml. It is a
# static binary. mise reads the instructions file below from the lib folder of its prefix: the
# file turns off `mise self-update` for each user, and mise prints its message in place of the
# update.
COPY --from=mise /usr/local/bin/mise /usr/local/bin/mise
RUN mkdir /usr/local/lib/mise \
    && printf 'message = "The devtools image installs mise. To get a newer mise, use a newer image."\n' \
       > /usr/local/lib/mise/mise-self-update-instructions.toml
COPY --from=mise-tools /out/bin/argo/ /usr/local/bin/
COPY --from=mise-tools /out/bin/kubernetes/ /usr/local/bin/
COPY --from=mise-tools /out/bin/security/ /usr/local/bin/
COPY --from=gitleaks-tools /out/bin/security/gitleaks /usr/local/bin/
COPY --from=mise-tools /out/bin/infrastructure/ /usr/local/bin/
COPY --from=mise-tools /out/bin/development/ /usr/local/bin/
COPY --from=mise-tools /out/go/ /usr/local/go/
# /usr/local/go/bin goes first on PATH. `go` finds its GOROOT from the path of its own file, so the
# image sets no GOROOT: a global GOROOT overrides the tree of a Go that a repository installs with its
# own mise.toml. GOTOOLCHAIN=local stops `go` from the download of a different toolchain.
ENV PATH=/usr/local/go/bin:$PATH \
    GOTOOLCHAIN=local
COPY --from=python-tools /usr/local/lib/devtools/semgrep/ /usr/local/lib/devtools/semgrep/
COPY --from=python-tools /usr/local/lib/devtools/rendercv/ /usr/local/lib/devtools/rendercv/
COPY --from=python-tools /usr/local/lib/devtools/ansible-lint/ /usr/local/lib/devtools/ansible-lint/
COPY --from=python-tools /usr/local/lib/devtools/copier/ /usr/local/lib/devtools/copier/
COPY --from=python-tools /usr/local/lib/devtools/commitizen/ /usr/local/lib/devtools/commitizen/
COPY --from=python-tools /usr/local/lib/devtools/pre-commit/ /usr/local/lib/devtools/pre-commit/
COPY --from=python-tools /usr/local/lib/devtools/check-jsonschema/ /usr/local/lib/devtools/check-jsonschema/
COPY --from=npm-tools /usr/local/lib/devtools/npm/ /usr/local/lib/devtools/npm/
# The step that renders sets XDG_CACHE_HOME to this folder. The image does not set the variable: each
# other tool would then use the folder as its cache.
COPY --from=typst-packages /out/ /usr/local/share/rendercv-cache/
COPY --from=kubeconform-schemas /out/ /usr/local/share/kubeconform/
# The commands of the Python and Node tools go on PATH. The step also makes the machine ID,
# because `dbus-launch` reports an error without one. The ID is different in each build, so it is in
# this small layer.
RUN ln -s ../lib/devtools/ansible-lint/bin/ansible-lint \
          ../lib/devtools/check-jsonschema/bin/check-jsonschema \
          ../lib/devtools/commitizen/bin/cz \
          ../lib/devtools/copier/bin/copier \
          ../lib/devtools/pre-commit/bin/pre-commit \
          ../lib/devtools/rendercv/bin/rendercv \
          ../lib/devtools/semgrep/bin/semgrep \
          ../lib/devtools/semgrep/bin/pysemgrep \
          ../lib/devtools/npm/node_modules/.bin/claude \
          ../lib/devtools/npm/node_modules/.bin/copilot \
          ../lib/devtools/npm/node_modules/.bin/devcontainer \
          ../lib/devtools/npm/node_modules/.bin/kilo \
          ../lib/devtools/npm/node_modules/.bin/openspec \
          ../lib/devtools/npm/node_modules/.bin/style-dictionary \
          /usr/local/bin/ \
    && dbus-uuidgen --ensure=/etc/machine-id \
    && dbus-uuidgen --ensure
