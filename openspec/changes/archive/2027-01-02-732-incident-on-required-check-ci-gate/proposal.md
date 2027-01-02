# Proposal: #732

## Why

The required check `CI gate` failed on `main` (71df62e) because `Test the version of each tool in the pushed image` of `Test and scan the pushed image (rust, linux/amd64)` failed in `docker buildx build` on `test/tools.Dockerfile`. That file declares `# syntax=docker/dockerfile:1.29.0@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183`, so BuildKit tries to pull the Dockerfile frontend image from Docker Hub, and Docker Hub refuses the OAuth token request with `denied: Request blocked` (#732).

## What Changes

- Delete line 1, `# syntax=docker/dockerfile:1.29.0@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183`, from `test/tools.Dockerfile`, keeping `# check=error=true` and the rest of the file unchanged. BuildKit then uses the Dockerfile frontend that it ships and resolves no frontend image from Docker Hub.
- Keep `.github/workflows/image.yml`, `.github/actions/test-image/action.yml`, `test/tools.sh` and `README.md` unchanged: the failing step already runs `test/tools.Dockerfile`, and the `verify` job and `CI gate` need no edit.
- Carry no spec delta: the change alters only a test Dockerfile, `test/tools.Dockerfile`, and no behavior a consumer observes. Its `.openspec.yaml` sets `skip_specs: true`.
- Add no test. The failure comes from an external Docker Hub refusal that cannot be reproduced offline, and the change removes one directive line; `hadolint` checks the Dockerfile, the README build command is the acceptance check, and the post-merge read below confirms the next release run.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Code: `test/tools.Dockerfile` only, one line removed.
- Checks: `hadolint test/tools.Dockerfile` and `pre-commit run --files test/tools.Dockerfile` must pass. The Docker Hub refusal cannot be made on demand, so the acceptance command in `README.md:247` and the next release run of `image.yml` need a live check.
- Runs: `Test the version of each tool` and `Test the version of each tool in the pushed image` build `test/tools.Dockerfile` with the bundled BuildKit frontend, pull no frontend image from Docker Hub, and keep the same `test/tools.sh` checks.
- The `CI gate` job, its `needs` and its `allowed-skips` expression do not change.

## Feasibility

Confirmed on 2027-01-02 against the repository and the incident log of #732:

- `test/tools.Dockerfile:1` holds the `# syntax=docker/dockerfile:1.29.0@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183` directive, and line 2 holds `# check=error=true`.
- `.github/actions/test-image/action.yml:64` runs `docker buildx build --builder default --no-cache --output type=cacheonly --build-arg DEVTOOLS=devtools:test --file test/tools.Dockerfile test` in the step `Test the version of each tool`. The `verify` job of `.github/workflows/image.yml:343` runs only when the run has a release version, and its step `Test the version of each tool in the pushed image` runs the same build on the pushed digest. The `CI gate` job at `.github/workflows/image.yml:685` needs the `verify` job, so its failure fails `CI gate`.
- The incident log of #732 records the failed step `Test the version of each tool in the pushed image` of `Test and scan the pushed image (rust, linux/amd64)` with `failed to fetch oauth token: denied: Request blocked` while resolving `docker.io/docker/dockerfile:1.29.0@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183`, and the failed `CI gate` step `Report the result of each job` with `verify` failed and `publish` skipped.
- `README.md:247` documents the same `docker buildx build` command on `test/tools.Dockerfile`.
- `hadolint 2.20.0` exits 0 on the current `test/tools.Dockerfile`, and `pre-commit run --files test/tools.Dockerfile` exits 0.
- The branch `fix/732-incident-on-required-check-ci-gate` is based on `origin/main` at commit 71df62e and holds only the scaffold commit of this change.

**Premise verdict:** holds

## Existing Tool Considered

The alternatives block of #732 records verdict `none` (`Tool: none found`): the searches found only operational fixes (auth, registry mirrors, image cache), and the block says no open-source tool covers this CI incident. The change uses the Dockerfile frontend that BuildKit already ships, adds no code and no dependency, and costs one line removal and its review. It deletes one directive line of `test/tools.Dockerfile` and no other internal code.
