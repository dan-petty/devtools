# Tasks

## 1. mise locks a new release

Kind: other.

- [x] 1.1 Add the rule to `.github/renovate.json` that sets `extractVersion` for each `github:` tool of the mise manager
  - Verification: `$ npx --yes --package renovate@45.6.4 -- renovate-config-validator --strict` exits 0
  - Verification: manual check: set a pin to a release that is less than 24 hours old, without a `v`, and run `MISE_SAFE=1 mise lock <tool>`. It writes the new entry

## Workflow follow-up

- Pending a person or an agent: after the merge, see Renovate write the pins of #156 without a `v`, and see its commit change `mise.lock`.
