#!/usr/bin/env bash
# The functions that the test scripts of the images share: test/tools.sh for devtools, and
# test/<image>.sh for each other image.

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

# Runs a command as the user of a dev container. `env` sets HOME, because runuser keeps the one of root.
as_user() {
  run runuser -u vscode -- env HOME=/home/vscode "$@"
}

# The package systemd writes a random machine ID, so a layer with one has a new digest in each build.
check_no_machine_id() {
  run test ! -e /etc/machine-id
}

# The push job sets each newer file time of a layer to a constant. Python takes bytecode that it
# validates by file time as stale then, and compiles the module again at each start. Bytes 4 to 7 of
# a .pyc file are 0 for such bytecode, and not 0 for bytecode that Python validates by hash. Call
# this check first, because the tools can write bytecode when they run as root.
check_bytecode() {
  local stale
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
}
