# Proposal: #155

## Why

The `Image` workflow fails when a tool download in the `mise-tools` stage receives a brief burst of HTTP 5xx responses (#155). With the default `http_retries` of 3, `mise install --locked` stops after roughly 5 seconds (for example, `k9s` v0.51.0 on `linux/arm64` in run `46737060419` failed after 4 requests with `500 Internal Server Error`).

## What Changes

- Set `ENV MISE_HTTP_RETRIES=4` in the `mise-tools` stage of `Dockerfile`, adding the documented 15 s fourth retry wait so `mise install --locked` retries across roughly 20 seconds.
- Update the comment above the `mise-tools` stage in `Dockerfile` to state the `MISE_HTTP_RETRIES=4` value.
- Keep `mise install --locked` so `mise.lock` checksum verification stays unchanged.
- Carry no spec delta and set `skip_specs: true`: this change modifies only the build-time `mise-tools` stage and alters no behavior a consumer of the published `devtools` image observes.
- Fits in one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Build: `Dockerfile` (`mise-tools` stage only; final `devtools` stage is unchanged).

## Feasibility

- Checked `Dockerfile:16-33` on `main` (`04654c0`): `FROM jdxcode/mise:2026.12.5` is used in `mise-tools`, `ENV MISE_USE_VERSIONS_HOST_TRACK=0` is set at line 28, and `mise install --locked` runs at line 33 with no `MISE_HTTP_RETRIES` override.
- Checked `mise` 2026.12.5 locally (`mise settings get http_retries` gives `3`, and `mise.jdx.dev/configuration/settings.html` documents `http_retries` / `MISE_HTTP_RETRIES` with backoff roughly `200ms, 1s, 4s, 15s`).
- `mise-tools` uses `ENV MISE_HTTP_RETRIES=4` only at build time; the final `devtools` stage does not inherit it.

## Existing Tool Considered

`mise` (`https://github.com/jdx/mise`, MIT) is already in use (`Dockerfile:13`) and provides the built-in `http_retries` setting (`MISE_HTTP_RETRIES`). Using this setting builds no custom retry code and deletes no code.
