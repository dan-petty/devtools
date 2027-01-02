# Design

## Context

See `proposal.md` "Why" for the incident. The `test` and `verify` jobs of `.github/workflows/image.yml` build `test/tools.Dockerfile` with `--builder default`, and the `Test the version of each tool` step and its `verify` counterpart add `--no-cache`. `test/tools.Dockerfile:1` declares `# syntax=docker/dockerfile:1.29.0@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183`, so BuildKit fetches the Dockerfile frontend image from Docker Hub before it reads the file. On the release run of 71df62e, Docker Hub refused the OAuth token request with `denied: Request blocked`, and the `verify` failure failed `CI gate`.

## Goals / Non-Goals

**Goals:**

- Build `test/tools.Dockerfile` with the Dockerfile frontend that BuildKit ships, so the build pulls no frontend image from Docker Hub.
- Keep `# check=error=true` and every instruction and check of `test/tools.Dockerfile` unchanged.
- Remove the Renovate-updated syntax pin from `test/tools.Dockerfile` along with the directive.

**Non-Goals:**

- Log in to Docker Hub or mirror an image to another registry.
- Change the `Dockerfile` or `test/copy-probe.Dockerfile`, which keep the same `# syntax` directive; the issue names `test/tools.Dockerfile`.
- Change the workflow jobs, the pushed image, `test/tools.sh`, or `CI gate`.
- Reproduce the Docker Hub refusal offline: it comes from Docker Hub's treatment of the runner IP.

## Decisions

- **Remove the `# syntax` line from `test/tools.Dockerfile`.** Without that directive, BuildKit parses the Dockerfile with the frontend compiled into it. The build resolves no `docker/dockerfile` image and makes no OAuth token request to Docker Hub. It works on pull requests without secrets, on a manual run, and in the `verify` job.
- **Keep `# check=error=true` as the first line.** It is a Dockerfile check directive interpreted by the frontend, not a reference to an external image, so the bundled frontend keeps the build checks.
- **Change no workflow.** The `verify` job runs the same `docker buildx build` command on `test/tools.Dockerfile`, so it picks up the fixed file with no edit to `.github/workflows/image.yml` or `.github/actions/test-image/action.yml`. `CI gate` keeps its `needs` and `allowed-skips`.
- **Rejected: log in to Docker Hub before the build.** That needs a credential that fork pull requests do not have, and Docker Hub can still refuse the runner IP with `Request blocked`; the alternatives check of #732 found no tool that fixes the block.
- **Rejected: mirror `docker/dockerfile` to another registry.** That adds an image and a refresh workflow to keep current. The bundled frontend removes the external pull and its update source together.
- **Rejected: raise the build timeout or retry the step.** The step failed at frontend resolution in seconds, not on a slow build; a retry would call Docker Hub again.

## Risks / Trade-offs

- The bundled frontend can lag the newest `dockerfile` frontend release; `test/tools.Dockerfile` uses only the `check=error=true` directive and a plain `FROM`/`ARG`/`RUN` file, which the bundled frontend supports.
- `Dockerfile` and `test/copy-probe.Dockerfile` still declare the same `# syntax` directive. A build of either with `--no-cache` or `--pull` can still fetch the frontend from Docker Hub and hit the same block; this change does not change them because the issue names `test/tools.Dockerfile`.
- Docker Hub blocking the runner IP can also affect other image pulls of the workflow, which are outside this change.

## Open Questions

- Whether to remove the same `# syntax` directive from `Dockerfile` and `test/copy-probe.Dockerfile` in a follow-up issue; this change leaves them as the issue asks.
