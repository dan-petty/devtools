# Tasks

## 1. Remove the Docker Hub frontend pull from the test build

Kind: manifests. Reads: `test/tools.Dockerfile`, `.github/actions/test-image/action.yml`, `.github/workflows/image.yml`, `README.md`. Changes: `test/tools.Dockerfile`.

- [x] 1.1 Delete line 1, `# syntax=docker/dockerfile:1.29.0@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183`, from `test/tools.Dockerfile`. Keep `# check=error=true` as the first line and leave the rest of the file unchanged.
  - Verification: `$ hadolint test/tools.Dockerfile`
  - Verification: `$ pre-commit run --files test/tools.Dockerfile`
  - Verification: `$ docker buildx build --builder default --no-cache --output type=cacheonly --build-arg DEVTOOLS=devtools:test --file test/tools.Dockerfile test` exits 0 with no `failed to fetch oauth token` line (the command of `README.md:247`; it needs a local `devtools:test` image)

The Docker Hub refusal cannot be made on demand, so the next release run is read after the merge.

## Workflow follow-up

- Pending an agent: after the next release creates a tag that includes this change, run `devops gh run list --workflow=image.yml --limit=10` and then `devops gh run view <run_id> --log-failed` on the run for the new release tag; post one comment on #732 that holds the line `<!-- devops-roadmap-agent-result -->` with the result: the `verify` and `CI gate` jobs succeeded and the log has no `failed to fetch oauth token` line.
