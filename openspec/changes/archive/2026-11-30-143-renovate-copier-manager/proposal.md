# Proposal

## Why

Nothing updates the repository template of `dan-petty/github-workflows` in this repository (#143). `.copier-answers.yml` names `v0.1.0`, and the callers `pr-title.yml` and `release.yml` call the reusable workflows at the commit of `v0.1.0`, while the library released `v0.2.0` on 2026-11-28 and `v0.3.0` on 2026-11-30.

## What Changes

- Add `copier` to `enabledManagers` of `.github/renovate.json`, and name the manager in its `description`.
- Renovate then proposes each new release tag of the template as one pull request that runs `copier update`. The change edits no file of the template.
- Carry no spec delta: the repository holds no living spec, and the change alters only the Renovate config.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Code: `.github/renovate.json`.
- Documents: none. `README.md` stays correct: a template update does not change the image, so it keeps the `chore(deps):` of the shared preset and makes no release.
- The first template update goes from `v0.1.0` to the newest release. To `v0.3.0` it changes `.copier-answers.yml` (the tag and the new answer `extra_labels: {}`), the header comment of `.github/labels.yml`, the commit pin and tag comment of `.github/workflows/pr-title.yml` and `.github/workflows/release.yml`, and the tag in the header comment of `github/repository.yaml`.
- It changes no label, no workflow input and no release setting. Between the two tags, the reusable workflow `release.yml` does not change, and `pr-title.yml` takes a new version of `jdx/mise-action` and of mise.
- The shared preset merges the update pull request after all of its checks pass. A minor update waits for the Monday schedule of the preset.

## Feasibility

- A local run of Renovate 45.6.0, the version of the newest Renovate pull requests here (`renovate --platform=local --dry-run=lookup`), matches no file for the `copier` manager on the config before this change. With the change, it reads `.copier-answers.yml` and finds the update `v0.1.0` to `v0.3.0` (update type `minor`).
- The preset `github>dan-petty/infra//renovate/base` turns off the `github-actions` updates of `dan-petty/github-workflows` in `pr-title.yml` and `release.yml`. The Dependency Dashboard (#7) lists no dependency of the two files and no `copier` manager.
- `copier update --skip-answered --defaults --answers-file .copier-answers.yml --vcs-ref v0.3.0` (Copier 9.19.1), the command of the Renovate 45.6.0 `copier` manager, ran on a clone with no conflict. `actionlint` 1.17.1 and `zizmor --offline` 1.33.1 passed on the result.
- A render of the template at `v0.1.0` with the answers of this repository differs from the tree only in `.github/renovate.json`, `.release-please-manifest.json` and `version.txt`. The three files are in `_skip_if_exists` of the template, and the update changes none of them.

## Existing Tool Considered

The `copier` manager of Renovate covers the need, and the shared preset already configures it. The change builds no code of its own and deletes no code.

## Dependencies

None.
