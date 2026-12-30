#!/usr/bin/env bash
# Runs each tool of the image once and prints its version. A tool that is missing, that does not
# start or that runs for more than 60 s fails the test with its name. The script also checks the
# state of the image. test/tools.Dockerfile runs this script in the image with no network.
set -euo pipefail

# The timeout of each command is shorter than the timeout of the CI step.
run() {
  echo "+ $*"
  local status=0
  timeout --kill-after=5s 60s "$@" || status=$?
  if [ "$status" -eq 124 ]; then
    echo "FAIL: $1 did not stop in 60 s" >&2
  elif [ "$status" -ne 0 ]; then
    echo "FAIL: $1 exited with status $status" >&2
  fi
  return "$status"
}

# The push job sets each newer file time of a layer to a constant. Python takes bytecode that it
# validates by file time as stale then, and compiles the module again at each start. Bytes 4 to 7 of
# a .pyc file are 0 for such bytecode, and not 0 for bytecode that Python validates by hash. This
# check is the first one, because the tools can write bytecode when they run as root.
echo "+ find the bytecode that Python validates by file time"
stale=$(python3.15 -B - <<'EOF'
import pathlib

for path in pathlib.Path("/usr").rglob("*.pyc"):
    with path.open("rb") as file:
        if file.read(8)[4:] == bytes(4):
            print(path)
EOF
)
if [ -n "$stale" ]; then
  echo "FAIL: Python validates $(wc -l <<< "$stale") bytecode files by file time:" >&2
  head -n 20 <<< "$stale" >&2
  exit 1
fi

# apt
run ansible --version
run ansible-runner --version
run bandit --version
run buildah --version
run bwrap --version
run crun --version
run curl --version
run fuse-overlayfs --version
run git --version
run gnome-keyring-daemon --version
run jq --version
run make --version
run mtr --version
run node --version
run npm --version
run passt --version
run ping -V
run podman --version
run python --version
run python3.14 --version
run python3.15 --version
run shellcheck --version
run skopeo --version
run socat -V
run sudo --version
run tcpdump --version
run tracepath -V
run traceroute --version
run unzip -v
run yamllint --version
run zsh --version
# These commands have no version option. `containers-storage version` needs privileges that the
# build does not have, so the test checks only that the command is present.
for command in containers-storage dbus-launch nc newgidmap newuidmap; do
  echo "+ command -v $command"
  if ! command -v "$command"; then
    echo "FAIL: $command is missing" >&2
    exit 1
  fi
done

# The tools of mise.lock
run actionlint --version
run argo version --short
run argocd version --client --short
run cloudflared --version
run conftest --version
run gh --version
run gh-dash --version
run gitleaks version
run go version
run golangci-lint --version
run hadolint --version
run helm version
run k9s version --short
run konmon version
run kube-linter version
run kubeconform -v
run kubectl version --client
run kubectl-argo-rollouts version --short
run kustomize version
run lychee --version
run minikube version
run osv-scanner --version
run pint version
run pluto version
run polaris version
run promtool --version
run pv-migrate --version
run restic version
run rumdl --version
run sloth version
run tfcmt --version
run tflint --version
run tofu --version
run trivy --version
run tuicr --version
# untt, the command of helm-unittest, has no version option.
run untt --help
run vale --version
run weaver --version
run yq --version
run zizmor --version

# kubeconform finds each schema in the image. The test has no network, so a schema that is missing,
# or that names a URL in `$ref`, fails here. The strict schemas refuse a field that they do not know.
schemas=/usr/local/share/kubeconform
kubeconform=(kubeconform -strict -summary
  -schema-location "$schemas/crds/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json"
  -schema-location "$schemas/kubernetes/{{.ResourceKind}}{{.KindSuffix}}.json")
run "${kubeconform[@]}" - <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: valid
data:
  key: value
---
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: widgets.example.com
spec:
  group: example.com
  names:
    kind: Widget
    plural: widgets
  scope: Namespaced
  versions:
    - name: v1
      served: true
      storage: true
      schema:
        openAPIV3Schema:
          type: object
---
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: valid
spec:
  secretName: valid
  issuerRef:
    name: valid
EOF
echo "+ kubeconform on a kind with no schema and on an unknown field"
refused=$(timeout --kill-after=5s 60s "${kubeconform[@]}" - 2>&1 <<'EOF' || true
apiVersion: example.com/v1
kind: Widget
metadata:
  name: no-schema
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: unknown-field
dat: {}
EOF
)
echo "$refused"
for text in 'could not find schema for Widget' "additional properties 'dat' not allowed" \
  'Valid: 0, Invalid: 1, Errors: 1, Skipped: 0'; do
  if [[ $refused != *"$text"* ]]; then
    echo "FAIL: kubeconform did not say: $text" >&2
    exit 1
  fi
done
echo "+ grep for a URL in \$ref below $schemas"
if grep -rlE '"[$]ref": *"[a-z]+://' "$schemas"; then
  echo "FAIL: these schemas name a URL in \$ref, and kubeconform downloads it" >&2
  exit 1
fi

# Go toolchain and offline golangci-lint check
echo "+ command -v gofmt"
gofmt_path=$(command -v gofmt || true)
echo "$gofmt_path"
if [ "$gofmt_path" != "/usr/local/go/bin/gofmt" ]; then
  echo "FAIL: gofmt path is '$gofmt_path', expected '/usr/local/go/bin/gofmt'" >&2
  exit 1
fi
echo "+ go env GOTOOLCHAIN"
toolchain=$(timeout --kill-after=5s 60s go env GOTOOLCHAIN)
echo "$toolchain"
if [ "$toolchain" != "local" ]; then
  echo "FAIL: GOTOOLCHAIN is '$toolchain', expected 'local'" >&2
  exit 1
fi
echo "+ golangci-lint offline one-file module check"
go_mod_dir=$(mktemp -d)
trap 'rm -rf "$go_mod_dir"' EXIT
printf 'module example.com/one\n\ngo 1.21\n' > "$go_mod_dir/go.mod"
printf 'package main\n\nfunc main() {}\n' > "$go_mod_dir/main.go"
lint_out=$(cd "$go_mod_dir" && GOPROXY=off GOCACHE="$go_mod_dir/go-cache" GOLANGCI_LINT_CACHE="$go_mod_dir/lint-cache" \
  timeout --kill-after=5s 60s golangci-lint run --output.sarif.path=stdout)
sarif_count=$(printf '%s\n' "$lint_out" | grep -c '^{"version":"2\.1\.0"' || true)
if [ "$sarif_count" -ne 1 ]; then
  echo "FAIL: expected 1 SARIF document from golangci-lint, got $sarif_count" >&2
  printf '%s\n' "$lint_out" >&2
  exit 1
fi
if printf '%s\n' "$lint_out" | grep -q 'go command required'; then
  echo "FAIL: golangci-lint reported missing go command" >&2
  exit 1
fi
rm -rf "$go_mod_dir"
trap - EXIT

# mise, uv and uvx, each from its official image
run mise --version
run uv --version
run uvx --version
run ansible-lint --version
run check-jsonschema --version
run cz version
run copier --version
run pre-commit --version
run rendercv --version
# rendercv renders with no download. Its template imports the Typst package fontawesome, and the
# image holds that package in the cache folder below. A RenderCV that imports a different version
# of the package fails here, because the test has no network.
render_dir=$(mktemp -d)
trap 'rm -rf "$render_dir"' EXIT
mkdir "$render_dir/home"
printf 'cv:\n  name: Jane Doe\n' > "$render_dir/cv.yaml"
(cd "$render_dir" && HOME=$render_dir/home XDG_CACHE_HOME=/usr/local/share/rendercv-cache run rendercv render cv.yaml)
pdf=$render_dir/rendercv_output/Jane_Doe_CV.pdf
echo "+ head --bytes=5 $pdf"
pdf_head=$(head --bytes=5 "$pdf" || true)
echo "$pdf_head"
if [ "$pdf_head" != "%PDF-" ]; then
  echo "FAIL: rendercv render wrote no PDF" >&2
  exit 1
fi
# The PDF tools of apt read this file: its text, one image for each page, and its structure.
echo "+ pdftotext $pdf -"
pdf_text=$(pdftotext "$pdf" -)
if [[ "$pdf_text" != *"Jane Doe"* ]]; then
  echo "FAIL: pdftotext did not find the name in the PDF" >&2
  exit 1
fi
run pdftoppm -png -r 50 "$pdf" "$render_dir/page"
run test -s "$render_dir/page-1.png"
run qpdf --check "$pdf"
rm -rf "$render_dir"
trap - EXIT
# With no network, the version check of semgrep waits 98 s for its timeout.
run semgrep --disable-version-check --version

# npm
run claude --version
run copilot --version
run kilo --version
run devcontainer --version
run openspec --version
run style-dictionary --version
# @conventional-commits/parser is a library, so it has no command to run. release-please reads each
# squash title with it, and a job that checks a title imports it from the node_modules folder of the
# image. The test imports it as such a job does, by its name with the folder as the working
# directory. The version of node_modules must be the version that package.json pins, a valid title
# must parse, and a bad title must fail.
parser_check='
import("@conventional-commits/parser").then(({ parser }) => {
  const name = "@conventional-commits/parser";
  const pinned = require("./package.json").dependencies[name];
  const installed = require(name + "/package.json").version;
  if (installed !== pinned) {
    throw new Error(name + " is " + installed + ", and package.json pins " + pinned);
  }
  parser("feat(api)!: add the endpoint");
  let refused = false;
  try {
    parser("bad title");
  } catch {
    refused = true;
  }
  if (!refused) {
    throw new Error("the parser accepted the title: bad title");
  }
});
'
(cd /usr/local/lib/devtools/npm && run node -e "$parser_check")

# The state of the image. apt keeps the automatic mark of each dependency, so that
# `apt-get autoremove` can find the packages that no package needs. Most packages of the image are
# dependencies. When a cache mount hid /var/lib/apt/extended_states, apt marked only 77 of 764
# packages as automatic.
echo "+ apt-mark showauto | wc -l"
automatic=$(apt-mark showauto | wc -l)
echo "$automatic"
if [ "$automatic" -le 100 ]; then
  echo "FAIL: apt marks only $automatic packages as automatic" >&2
  exit 1
fi
run apt-get --simulate autoremove

# The apt step of the Dockerfile uses Debian testing as its fallback and then removes that source, so
# that a consumer installs the packages of sid.
echo "+ grep -rlsw testing /etc/apt/sources.list /etc/apt/sources.list.d /etc/apt/preferences.d"
leftover=$(grep -rlsw testing /etc/apt/sources.list /etc/apt/sources.list.d /etc/apt/preferences.d || true)
if [ -n "$leftover" ]; then
  echo "FAIL: the image keeps the Debian testing source in: $leftover" >&2
  exit 1
fi

# mise gets a new version only with a new image, and it sends no install report. `mise doctor`
# exits with a status that is not 0 when it has a warning, so the test reads only its report.
echo "+ mise doctor | grep self_update_available"
self_update=$(timeout --kill-after=5s 60s mise doctor 2>&1 | grep '^self_update_available:' || true)
echo "$self_update"
if [ "$self_update" != "self_update_available: no" ]; then
  echo "FAIL: mise can update itself in the image" >&2
  exit 1
fi
echo "+ mise settings get use_versions_host_track"
track=$(timeout --kill-after=5s 60s mise settings get use_versions_host_track)
echo "$track"
if [ "$track" != "false" ]; then
  echo "FAIL: mise sends an install report: MISE_USE_VERSIONS_HOST_TRACK is '${MISE_USE_VERSIONS_HOST_TRACK-}'" >&2
  exit 1
fi

# uv makes a lock file in each virtual environment that all users can write.
echo "+ find /usr/local/lib/devtools -name .lock -perm -002"
writable=$(find /usr/local/lib/devtools -name .lock -perm -002)
if [ -n "$writable" ]; then
  echo "FAIL: all users can write these lock files: $writable" >&2
  exit 1
fi

# dbus-launch, which gives gnome-keyring its session bus, reports an error without a machine ID.
run dbus-uuidgen --get
