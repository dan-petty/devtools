#!/usr/bin/env bash
# Checks that the copy loop of the Dockerfile and the tools of mise.toml name the same commands,
# and that the apt step of the Dockerfile installs neither nodejs nor npm.
# mise installs each tool of mise.toml, but the image gets only the commands that the copy loop
# names. Thus a tool that the loop does not name is not in the image, and the build does not fail.
# The CI runs this check before the build. Usage: bash test/manifests.sh, from any folder.
set -euo pipefail

cd "$(dirname "$0")/.."

# The tool keys of mise.toml. tomllib is in the standard library of Python 3.11 and later.
keys=$(python3 -c 'import sys, tomllib; print(*tomllib.load(open(sys.argv[1], "rb"))["tools"], sep="\n")' mise.toml)

# The command(s) of each tool. A key with a backend ("github:owner/name") gives the name after the
# last slash. Four tools have a command with a different name or more than one command.
expected=$(
  while read -r key; do
    command=${key##*[:/]}
    case $command in
      argo-rollouts) command=kubectl-argo-rollouts ;;
      helm-unittest) command=untt ;;
      node) command="node npm" ;;
      opentofu) command=tofu ;;
    esac
    printf '%s\n' "$command" | tr ' ' '\n'
  done <<< "$keys" | sort -u
)

# The words between "for command in" and "; do" in the Dockerfile.
copied=$(sed -n '/for command in/,/; do/p' Dockerfile | tr '\\\n' '  ' \
  | sed -e 's/.*for command in//' -e 's/; do.*//' | tr -s ' ' '\n' | sed '/^$/d' | sort -u)

status=0
missing=$(comm -23 <(echo "$expected") <(echo "$copied"))
if [ -n "$missing" ]; then
  echo "FAIL: the copy loop of the Dockerfile does not name these tools of mise.toml: $(paste -sd " " <<< "$missing")" >&2
  status=1
fi
extra=$(comm -13 <(echo "$expected") <(echo "$copied"))
if [ -n "$extra" ]; then
  echo "FAIL: the copy loop of the Dockerfile names these commands, which are not in mise.toml: $(paste -sd " " <<< "$extra")" >&2
  status=1
fi

# The packages between "apt-get install -y --no-install-recommends" and "&& rm -rf" in the Dockerfile.
apt_packages=$(sed -n '/apt-get install -y --no-install-recommends/,/&& rm -rf/p' Dockerfile \
  | tr '\\\n' '  ' \
  | sed -e 's/.*apt-get install -y --no-install-recommends//' -e 's/&& rm -rf.*//' \
  | tr -s ' ' '\n' | sed '/^$/d' | sort -u)
forbidden_apt=$(comm -12 <(printf 'nodejs\nnpm\n') <(echo "$apt_packages"))
if [ -n "$forbidden_apt" ]; then
  echo "FAIL: the apt step of the Dockerfile must not install Node packages: $(paste -sd " " <<< "$forbidden_apt")" >&2
  status=1
fi

if [ "$status" -eq 0 ]; then
  echo "The copy loop of the Dockerfile names the $(echo "$expected" | wc -l) commands of mise.toml."
fi
exit "$status"
