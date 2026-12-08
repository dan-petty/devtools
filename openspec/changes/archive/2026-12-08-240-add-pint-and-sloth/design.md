# Design

## Decisions

- **Use the mise registry short names `pint` and `sloth` in `mise.toml`.**: `mise` resolves `pint` (`aqua:cloudflare/pint`) and `sloth` (`aqua:slok/sloth`) directly from its registry, and `test/manifests.sh` derives the binary names `pint` and `sloth` with no special-case mapping.
- **Pin `pint = "0.90.0"` and `sloth = "0.16.0"` in `mise.toml` and lock both `linux-x64` and `linux-arm64` in `mise.lock`.**: Matches the repository standard (`README.md`) so `mise install --locked` verifies checksums on both architectures and Renovate keeps both versions updated.
- **Copy `pint` and `sloth` in the `Dockerfile` `mise-tools` loop and run `pint version` and `sloth version` in `test/tools.sh`.**: Keeps the single maintained binary-copy and offline verification path for all `mise.toml` tools.

## Rejected alternatives

- **Use explicit `aqua:cloudflare/pint` and `aqua:slok/sloth` keys in `mise.toml`.**: `mise.toml` reserves backend keys for tools without a mise registry short name.
- **Use `prymitive/pint-action` in GitHub workflows instead of installing `pint` in `devtools`.**: GitHub actions do not run in local pre-commit hooks (`make lint`) or devcontainers, and the owner decided workflow tools belong in this image.
- **Rely on `test/manifests.sh` without adding `pint version` and `sloth version` to `test/tools.sh`.**: `test/manifests.sh` only checks command names, not that the binaries execute offline on both architectures.
