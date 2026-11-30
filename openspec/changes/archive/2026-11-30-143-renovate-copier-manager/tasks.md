# Tasks

## 1. Enable the copier manager

Kind: other. Reads: `.github/renovate.json`, `.copier-answers.yml`. Changes: `.github/renovate.json`.

- [x] 1.1 Add `copier` to `enabledManagers` of `.github/renovate.json`, and name the manager and the files that it updates in the `description`.
  - Verification: `$ npx --yes --package renovate@45.6.0 renovate-config-validator --strict --no-global .github/renovate.json`
- [x] 1.2 Prove that Renovate reads `.copier-answers.yml` and finds the newest release of the template. The debug log holds the manager `copier` and its update in the message `packageFiles with updates`.
  - Verification: `$ LOG_LEVEL=debug npx --yes --package renovate@45.6.0 renovate --platform=local --dry-run=lookup`
