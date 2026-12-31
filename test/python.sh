#!/usr/bin/env bash
# Tests the image devtools/python: a project gets an environment and builds a C++ extension, for root and for
# the user of a dev container. test/tools.Dockerfile runs this script in the image as root, with no network.
set -euo pipefail

# shellcheck source=test/lib.sh
. "$(dirname "$0")/lib.sh"

check_bytecode
check_no_machine_id

# A login bash sets PATH again. The python3 of sid can be an older version, so the two short names must not
# start it.
for name in python python3; do
  run bash -lc "$name -c 'import sys; print(sys.version); assert sys.version_info[:2] == (3, 15)'"
done
run test ! -e /usr/bin/python3

run pkg-config --cflags python-3.15

# Builds an extension module and imports it. $1 is the function that runs each command: `run` for root, and
# `as_user` for the user vscode. The wheel of setuptools comes from the Debian package of `venv`.
check_project() {
  "$1" python3 -m venv with-venv
  "$1" with-venv/bin/pip --version
  "$1" uv venv --quiet --offline with-uv
  "$1" cp -r /tmp/probe probe
  "$1" uv pip install --quiet --offline --no-index --find-links /usr/share/python-wheels \
    --python with-uv/bin/python ./probe
  "$1" with-uv/bin/python -c 'import probe; assert probe.answer() == 42'
}
mkdir /tmp/probe
cat > /tmp/probe/pyproject.toml <<'EOF'
[build-system]
requires = ["setuptools"]
build-backend = "setuptools.build_meta"

[project]
name = "probe"
version = "1"

[tool.setuptools]
ext-modules = [{ name = "probe", sources = ["probe.cpp"] }]
EOF
cat > /tmp/probe/probe.cpp <<'EOF'
#include <Python.h>

static PyObject *answer(PyObject *, PyObject *) { return PyLong_FromLong(42); }
static PyMethodDef methods[] = {{"answer", answer, METH_NOARGS, nullptr}, {}};
static PyModuleDef module = {PyModuleDef_HEAD_INIT, "probe", nullptr, -1, methods};

PyMODINIT_FUNC PyInit_probe() { return PyModule_Create(&module); }
EOF
(cd /root && check_project run)
(cd /home/vscode && check_project as_user)
