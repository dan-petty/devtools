#!/usr/bin/env bash
# Tests the image devtools/base: each tool starts, and the user of a dev container can work.
# test/tools.Dockerfile runs this script in the image as root, with no network.
set -euo pipefail

# shellcheck source=test/lib.sh
. "$(dirname "$0")/lib.sh"

check_bytecode
check_no_machine_id

run curl --version
run gh --version
run git --version
gitleaks_version=$(run gitleaks version | tail -n 1)
if ! [[ $gitleaks_version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "FAIL: gitleaks version is '$gitleaks_version', expected X.Y.Z" >&2
  exit 1
fi
echo "+ gitleaks version $gitleaks_version"
run jq --version
run less --version
run make --version
run mise --version
run pre-commit --version
run python3.15 --version
run ssh -V
run sudo --version
run unzip -v
run uv --version
run uvx --version
run zsh --version
run zstd --version

# The user vscode works in its home folder.
cd /home/vscode
as_user git init --quiet --initial-branch=main project
as_user git -C project -c user.name=test -c user.email=test@example.com commit --quiet --allow-empty --message test
as_user git -C project log --oneline
as_user uv venv --quiet --offline --python python3.15 project/.venv
as_user project/.venv/bin/python -c 'import ssl'
as_user pre-commit --version
as_user mise --version
as_user sudo --non-interactive true
as_user sudo --non-interactive uv --version

# Debian protects the memory of the agent, which holds the keys, with this bit. The installation of the
# SSH client sets it only when the image has systemd-tmpfiles.
run test -g /usr/bin/ssh-agent

# With no .zshrc, the first start of zsh in a terminal asks questions.
as_user test -s /home/vscode/.zshrc

run test "$(locale charmap)" = UTF-8

# Compiles the bytecode of pre-commit again. With other bytes, each build gives the layer a new digest.
bytecode_digest() {
  find /usr/local/lib/devtools/pre-commit -name '*.pyc' -exec sha256sum {} + | sort | sha256sum
}
built=$(bytecode_digest)
run env SOURCE_DATE_EPOCH=1 /usr/local/lib/devtools/pre-commit/bin/python -m compileall -q -f /usr/local/lib/devtools/pre-commit/lib
run test "$(bytecode_digest)" = "$built"
