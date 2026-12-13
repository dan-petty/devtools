# Proposal: #350

## Why

The reusable workflow of dan-petty/github-workflows#187 must run `check-jsonschema` and needs
`check-jsonschema --version` to exit 0 in the pinned devtools image (#350). The owner decided that a
tool that a workflow needs and the image does not have goes into this image. The image has no
check-jsonschema.

## What Changes

- Add `python/check-jsonschema.in` with `check-jsonschema==0.40.0`, and `python/check-jsonschema.txt`
  with the hashes that `uv pip compile --universal --generate-hashes --python-version=3.15` writes.
- Add `check-jsonschema` to the loop of the `python-tools` stage of `Dockerfile`, and
  `../lib/devtools/check-jsonschema/bin/check-jsonschema` to its `ln -s` list.
- Add `run check-jsonschema --version` to `test/tools.sh`.
- Add `python/check-jsonschema.txt` to the lock files of the osv-scanner gate in
  `.github/actions/test-image/action.yml`.
- Name `check-jsonschema` among the tools of the primary Python in `README.md`, and fix the path of the
  osv-scanner step in the "Python" line of "Change a tool".
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-check-jsonschema`: the `check-jsonschema` command that the image puts on `PATH`, from a
  hashed requirement file in its own environment.

### Modified Capabilities

None.

## Impact

- Code: `python/check-jsonschema.in`, `python/check-jsonschema.txt`, `Dockerfile`, `test/tools.sh`,
  `.github/actions/test-image/action.yml`, `README.md`.
- Image: the environment `/usr/local/lib/devtools/check-jsonschema` and the link
  `/usr/local/bin/check-jsonschema`.
- Consumers: dan-petty/github-workflows#187 can use the command after a release holds this change and
  Renovate moves its devtools tag. The `pip-compile` manager of Renovate keeps the pin current.

## Feasibility

Confirmed with uv on linux-x64 and Python 3.15, in a layer on the image `devtools:1.13.7` with
`UV_NO_BUILD=1`, as the `python-tools` stage runs it.

- `test/tools.sh` with the new line fails on the image of main: `check-jsonschema` exits with status 127.
- `uv pip compile` writes 14 pinned and hashed requirements, and `check-jsonschema==0.40.0` is one of them.
- `uv pip sync --require-hashes` with `UV_NO_BUILD=1` exits 0, so each dependency has a wheel for
  Python 3.15.
- `check-jsonschema --version` prints `check-jsonschema, version 0.40.0` with no network.

## Existing Tool Considered

check-jsonschema (`https://github.com/python-jsonschema/check-jsonschema`, Apache-2.0) is the tool.
It is maintained (last release 2026-11-28), and it needs Python 3.11 or newer, which the primary
Python 3.15 of the image gives. This change builds no code.
