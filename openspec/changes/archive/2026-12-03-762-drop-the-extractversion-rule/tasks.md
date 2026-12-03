# Tasks

## 1. Remove the extractVersion rule

Kind: other. Reads: `.github/renovate.json`. Changes: `.github/renovate.json`.

- [x] 1.1 Remove the rule with `extractVersion` for the `github:` tools of the mise manager, and add one sentence to the `description` field.
  - Verification: `$ npx --yes --package renovate@45.6.4 -- renovate-config-validator --strict --no-global .github/renovate.json` exits 0
  - Verification: manual check: with `MISE_SAFE=1 MISE_MINIMUM_RELEASE_AGE=0s`, `mise lock` locks a `github:` tool whose pin has a `v` and whose release is less than 24 hours old

## Criteria

- Group 1: `.github/renovate.json` holds no `extractVersion` rule for the `github:` tools.
