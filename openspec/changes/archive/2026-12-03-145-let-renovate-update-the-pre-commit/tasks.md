# Tasks

## 1. Enable the pre-commit manager in the Renovate config

Kind: other. Reads: `.github/renovate.json`, `.pre-commit-config.yaml`. Changes: `.github/renovate.json`.

- [x] 1.1 Edit `.github/renovate.json`. Add `"pre-commit"` to `enabledManagers`, after `"pip-compile"`, in alphabetical order. Add one sentence to the `description` field: the `pre-commit` manager updates the hook revisions of `.pre-commit-config.yaml`. Change no other setting. Keep the default file pattern and the `fix(deps):` rule, and run this check by hand: 1. In a clone with the change, run `npx --yes --package renovate@45.6.0 renovate-config-validator --strict --no-global .github/renovate.json` and check that it exits with status 0 and prints no error. 2. Run `LOG_LEVEL=debug npx --yes --package renovate@45.6.0 renovate --platform=local --dry-run=lookup`. 3. Check that the `packageFiles with updates` line names `.pre-commit-config.yaml` under `pre-commit` and a matched file for each of `copier`, `dockerfile`, `github-actions`, `mise`, `npm` and `pip-compile`.

## Criteria

- Group 1: `.github/renovate.json` names `pre-commit` in `enabledManagers`.
- Group 1: A local run of Renovate lists `.pre-commit-config.yaml` for the manager.
