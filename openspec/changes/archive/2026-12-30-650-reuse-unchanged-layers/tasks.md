# Tasks

## 1. Make the layers the same in each build

Kind: manifests. Changes: `Dockerfile`, `.github/workflows/image.yml`.

- [x] 1.1 Give `SOURCE_DATE_EPOCH` to the stages `base` and `python-tools`, and remove the logs, the
  cache of `ldconfig` and the machine ID in the apt step.
  - Verification: `$ hadolint Dockerfile`
- [x] 1.2 Give the constant and `rewrite-timestamp=true` to the two build steps of the push job.
  - Verification: `$ actionlint`

## 2. Split the large layers

Kind: manifests. Changes: `Dockerfile`.

- [x] 2.1 Copy the commands of `mise.toml` in 5 groups, and each Python tool in a layer of its own.
  - Verification: `$ bash test/manifests.sh`

## 3. Check and report the result

Kind: test-only edits. Changes: `test/tools.sh`, `test/layer-reuse.sh`, `.github/workflows/image.yml`.

- [x] 3.1 Fail the tool test on bytecode that Python validates by file time, and on no machine ID.
  - Verification: `$ docker buildx build --tag devtools:test --load . && docker buildx build --builder default --no-cache --output type=cacheonly --build-arg DEVTOOLS=devtools:test --file test/tools.Dockerfile test`
- [x] 3.2 Report the layer reuse of each release in the verify job.
  - Verification: `$ bash test/layer-reuse.sh ghcr.io/dan-petty/devtools:1.20.10 ghcr.io/dan-petty/devtools:1.20.11 linux/amd64`

## 4. Documents

Kind: documents. Changes: `README.md`.

- [x] 4.1 Describe what an update downloads, the groups of the copy loop and the new step of the
  verify job.
  - Verification: `$ grep -c "What an update downloads" README.md`

## Workflow follow-up

- After the second release that holds this change, read the job summary of its verify job. The first
  one still downloads each layer, because the layers before it have other file times.
