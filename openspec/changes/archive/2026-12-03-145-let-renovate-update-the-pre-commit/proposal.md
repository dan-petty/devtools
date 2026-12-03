# Proposal

## Why

Renovate does not update the hook revisions of `.pre-commit-config.yaml` (#145), although the header of the file says `Renovate updates rev.` The cause is that `enabledManagers` does not name the `pre-commit` manager, and Renovate runs only the managers that the list names.

## What Changes

- Add `pre-commit` to `enabledManagers` in `.github/renovate.json`, in alphabetical order after `pip-compile`.
- Name the `pre-commit` manager and `.pre-commit-config.yaml` in the `description` field of `.github/renovate.json`.
- Carry no spec delta: the repository holds no living spec, and the change alters only the Renovate config. The archived change of #143 did the same for the `copier` manager. A Renovate validator and a local Renovate run prove the change, not a test.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Code: `.github/renovate.json`

## Feasibility

- Premise confirmed with the context lines of `.github/renovate.json`: `"enabledManagers": ["copier", "dockerfile", "github-actions", "mise", "npm", "pip-compile"],` so `pre-commit` is absent from the list.
- Probe lines: "The path `.pre-commit-config.yaml` is a file of the staging commit." and "The path `.github/renovate.json` is a file of the staging commit." The hook file holds `rev: v6.0.0` for `pre-commit/pre-commit-hooks`.
- The tool `search_code` with the text `renovate` over `openspec` shows that the archived change of #143 added the `copier` manager to the same list with no `managerFilePatterns` entry, so the default pattern of `pre-commit` should match `.pre-commit-config.yaml`: not checked against a Renovate run in this plan run.
- The tool `search_code` with the text `devops ci` found no match in the repository, so no repository check runs the Renovate validator, and the repository holds no living spec (`capabilities` is empty). The change has no spec delta, as the archived change of #143 had none.
- The context lists no overlap, no metric sender and no issue dependency. Issue #35 is related (it changes the preset source) and changes no line of this edit: not checked with a tool in this run.
- First checks for the implementation, each needing a network and a checkout of the repository: `LOG_LEVEL=debug npx --yes --package renovate@45.6.0 renovate --platform=local --dry-run=lookup` and `npx --yes --package renovate@45.6.0 renovate-config-validator --strict --no-global .github/renovate.json`.
- Program `npx` comes from the `npm` of the image. The `renovate` package is NOT_IN_RUNNER: it is not in the image. Both checks need network access to the npm registry and to GitHub, so a person runs them on a workstation. The group uses `process`, not `verify`, and runs no pod command, so no pod setting applies.
- No constant of the staged tree is relied on. No identifier of `src/` changes, so no `References to` search is quoted. The change adds no Python code, so no behavior group applies.

## Existing Tool Considered

Renovate is the open, maintained tool, and its built-in `pre-commit` manager reads `.pre-commit-config.yaml` and updates the hook revisions. The repository already runs Renovate from its config file, so the change builds no code of its own.

## Dependencies

None.
