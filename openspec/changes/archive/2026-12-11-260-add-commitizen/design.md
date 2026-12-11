# Design

## Context

See the proposal's Why. Each Python tool of the image has its own environment, built in the
`python-tools` stage from `python/<tool>.txt` with `uv pip sync --require-hashes`. A `ln -s` list in
the last stage puts the command on `PATH`, and `test/tools.sh` runs the version command of each tool.
The osv-scanner gate of `.github/actions/test-image/action.yml` scans each `python/*.txt` file.

## Decisions

1. **Use the pattern of the other Python tools:** `python/commitizen.in`, a hashed
   `python/commitizen.txt`, the build loop, and a link in `/usr/local/bin`.
   - Rejected: install commitizen with `pip` in the workflow. The owner decided that a tool that a
     workflow needs goes into the image.
   - Rejected: a published action. None runs `cz check`.
2. **Build the environment with the primary Python 3.15,** as `ansible-lint`, `copier` and
   `pre-commit` do. The requirement file is compiled for `--python-version=3.15`.
3. **Add the new lock file to the osv-scanner gate,** so that a vulnerable dependency of commitizen
   fails the check as for each other Python tool.
4. **Run `cz version` in `test/tools.sh`,** which works with no network.

## Rejected alternatives

- A newer commitizen than 4.20.1: dan-petty/devops-cli checks its titles with this version, and
  Renovate brings the next one.
