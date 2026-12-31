#!/usr/bin/env bash
# Tests the image devtools/fullstack: the test of the Python image passes in it, and Node runs the test of a
# module, for root and for the user of a dev container. test/tools.Dockerfile runs this script in the image as
# root, with no network.
set -euo pipefail

# shellcheck source=test/lib.sh
. "$(dirname "$0")/lib.sh"

# The checks of the bytecode in this script must run before a tool writes bytecode.
bash "$(dirname "$0")/python.sh"

# A login bash sets PATH again. Only a release of an LTS line has the name of its line.
run bash -lc "node --eval 'console.log(process.version, process.release.lts); assert(process.release.lts)'"

# Tests one module. $1 is the function that runs each command: `run` for root, and `as_user` for the user vscode.
check_node_project() {
  "$1" npm init --yes --silent
  "$1" npm pkg set 'scripts.test=node --test'
  "$1" cp /tmp/add.test.mjs add.test.mjs
  "$1" npm test
  "$1" npx --version
}
cat > /tmp/add.test.mjs <<'EOF'
import assert from "node:assert/strict";
import { test } from "node:test";

test("adds", () => assert.equal(1 + 1, 2));
EOF
run mkdir /root/node-project
as_user mkdir /home/vscode/node-project
(cd /root/node-project && check_node_project run)
(cd /home/vscode/node-project && check_node_project as_user)
