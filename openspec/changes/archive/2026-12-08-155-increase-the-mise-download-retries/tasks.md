# Tasks

## 1. Increase mise download retries in Dockerfile

Kind: other. Reads: `Dockerfile`. Changes: `Dockerfile`.

- [x] 1.1 Update the comment above the `mise-tools` stage (`Dockerfile:16-18`) to name `MISE_HTTP_RETRIES=4`, and add `ENV MISE_HTTP_RETRIES=4` in the `mise-tools` stage while keeping `mise install --locked`.
  - Verification: `$ docker buildx build --target mise-tools --tag devtools-mise-tools:test --load . && docker run --rm --entrypoint sh devtools-mise-tools:test -c 'printenv MISE_HTTP_RETRIES'`
- [x] 1.2 Verify that `mise install --locked` still rejects a modified `mise.lock` checksum, and lint `Dockerfile` and the full image build.
  - Verification: `$ bash test/manifests.sh && docker buildx build --tag devtools:test --load .`
