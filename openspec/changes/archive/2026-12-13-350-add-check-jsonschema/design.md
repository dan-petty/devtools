# Design

## Context

See the proposal's Why. Each Python tool of the image has its own environment, built in the
`python-tools` stage from `python/<tool>.txt` with `uv pip sync --require-hashes`. A `ln -s` list in
the last stage puts the command on `PATH`, and `test/tools.sh` runs the version command of each tool.
The osv-scanner gate of `.github/actions/test-image/action.yml` scans each `python/*.txt` file.

## Decisions

1. **Use the pattern of the other Python tools:** `python/check-jsonschema.in`, a hashed
   `python/check-jsonschema.txt`, the build loop, and a link in `/usr/local/bin`.
   - Rejected: install check-jsonschema with `pip` in the workflow. The owner decided that a tool that
     a workflow needs goes into the image.
2. **Build the environment with the primary Python 3.15,** as `ansible-lint`, `commitizen`, `copier`
   and `pre-commit` do. The requirement file is compiled for `--python-version=3.15`.
   - Rejected: the isolated Python 3.14 of `semgrep`. The hashed sync with `UV_NO_BUILD=1` passes on
     Python 3.15, so each dependency has a wheel for it.
3. **Add the new lock file to the osv-scanner gate,** so that a vulnerable dependency of
   check-jsonschema fails the check as for each other Python tool.
4. **Run `check-jsonschema --version` in `test/tools.sh`,** which works with no network.

## Rejected alternatives

- A newer check-jsonschema than 0.40.0: it was the newest release when this change was planned, and
  Renovate brings the next one.
