# Proposal: #260

## Why

The reusable workflow `pr-title.yml` of dan-petty/github-workflows must check each pull request title
with `cz check` of commitizen (#260). The owner decided that a tool that a workflow needs and the
image does not have goes into this image. The image has no commitizen, and no published action runs
`cz check`.

## What Changes

- Add `python/commitizen.in` with `commitizen==4.20.1`, and `python/commitizen.txt` with the hashes
  that `uv pip compile --universal --generate-hashes --python-version=3.15` writes.
- Add `commitizen` to the loop of the `python-tools` stage of `Dockerfile`, and
  `../lib/devtools/commitizen/bin/cz` to its `ln -s` list.
- Add `run cz version` to `test/tools.sh`.
- Add `python/commitizen.txt` to the lock files of the osv-scanner gate in
  `.github/actions/test-image/action.yml`.
- Name `commitizen` among the tools of the primary Python in `README.md`.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-commitizen`: the `cz` command that the image puts on `PATH`, from a hashed requirement file
  in its own environment.

### Modified Capabilities

None.

## Impact

- Code: `python/commitizen.in`, `python/commitizen.txt`, `Dockerfile`, `test/tools.sh`,
  `.github/actions/test-image/action.yml`, `README.md`.
- Image: the environment `/usr/local/lib/devtools/commitizen` and the link `/usr/local/bin/cz`.
- Consumers: dan-petty/github-workflows#70 can add the title check after a release holds this change
  and Renovate moves its devtools tag. The `pip-compile` manager of Renovate keeps the pin current.

## Feasibility

Confirmed with uv on linux-x64 and Python 3.15, in a fresh environment that `uv pip sync
--require-hashes python/commitizen.txt` built.

- `uv pip compile` writes 15 pinned and hashed requirements, and `commitizen==4.20.1` is one of them.
- `cz version` prints `4.20.1`.
- `cz check --message-length-limit 72 --message 'feat(api)!: add the endpoint'` exits 0.
- `cz check --message 'bad title'` exits 14.

## Existing Tool Considered

commitizen (`https://github.com/commitizen-tools/commitizen`, MIT) is the tool. The alternatives
check of 2026-12-06 in the issue body gives the verdict `in-use`. It covers `cz check`, and it needs
Python 3.10 or newer, which the primary Python 3.15 of the image gives. This change builds no code.
