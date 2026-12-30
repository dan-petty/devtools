#!/usr/bin/env bash
# Tests the image devtools/base: each tool starts, and the user of a dev container can work.
# test/tools.Dockerfile runs this script in the image as root, with no network.
set -euo pipefail

# shellcheck source=test/lib.sh
. "$(dirname "$0")/lib.sh"

check_bytecode

run curl --version
run gh --version
run git --version
run gitleaks version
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

# The user vscode works in its home folder. `env` sets HOME, because runuser keeps the one of root.
as_user() {
  run runuser -u vscode -- env HOME=/home/vscode "$@"
}
cd /home/vscode
as_user git init --quiet --initial-branch=main project
as_user git -C project -c user.name=test -c user.email=test@example.com commit --quiet --allow-empty --message test
as_user git -C project log --oneline
as_user uv venv --quiet --offline --python python3.15 project/.venv
as_user project/.venv/bin/python -c 'import ssl'
as_user pre-commit --version
as_user mise --version
as_user sudo --non-interactive true

# An interactive zsh with no .zshrc asks questions and does not run the command.
as_user zsh -i -c 'echo zsh works'

echo "+ write a character that is not in ASCII"
python3.15 -c 'print("\N{CHECK MARK}")'
