# Design

## Decisions

- **Set `ENV MISE_HTTP_RETRIES=4` in the `mise-tools` stage of `Dockerfile`.**: The fourth retry adds the documented 15 s backoff wait (after ~200 ms, 1 s, and 4 s), covering a ~20 s transient HTTP 5xx burst with zero custom code while keeping `mise install --locked`.
- **Keep `MISE_HTTP_RETRIES` out of the final `devtools` stage and `mise.toml`.**: Consumers of the image do not run `mise install` for the image's own tools, and `mise.toml` holds only `[tools]` pins managed by Renovate and `mise lock`.
- **Verify via `docker buildx build --target mise-tools`, `printenv MISE_HTTP_RETRIES`, and a wrong-checksum build check.**: `mise` is bind-mounted only during the `RUN` step of `mise-tools`, so `printenv MISE_HTTP_RETRIES` in the built `mise-tools` stage checks the `ENV` value without asserting on `Dockerfile` source text.

## Rejected alternatives

- **Keep default `http_retries` (3).**: Stops after ~5 seconds, which failed on run `46737060419` when `k9s` returned HTTP 500 across 4 requests.
- **Set `[settings] http_retries = 4` in `mise.toml`.**: `mise.toml` is reserved for `[tools]` (`mise.toml:3-6`), and a setting there would apply to non-image `mise install` runs outside the Docker build.
- **Wrap `mise install --locked` in a shell retry loop.**: Re-runs all tool downloads on any failure and adds a custom script, test, and CI maintenance for an unattested HTTP-200-corrupt-bytes case.
- **Retry the entire `docker build` step in `.github/workflows/image.yml`.**: Re-runs every build stage rather than retrying the single transient download.
