# Design

## Decisions

- **Add only the name `pre-commit` to `enabledManagers` and keep the default file pattern.**: The hook file has the standard name `.pre-commit-config.yaml`, and the change of #143 added `copier` with no pattern entry.
- **Keep the `fix(deps):` package rule as it is, so hook updates use the default `chore(deps):` prefix.**: A hook revision update does not change the image, and the rule matches only `Dockerfile`, `mise.toml`, `npm/**` and `python/**`.
- **Name the `pre-commit` manager in the `description` field of `.github/renovate.json`.**: The field lists the managers, and rule 8 of `AGENTS.md` says to fix a document that the change makes wrong in the same pull request.
- **Prove the change with the strict Renovate config validator and a local Renovate dry run, as a manual process, and carry no spec delta.**: The validator checks the schema and the dry run shows which files each manager matches. No test asserts a value of a config file, and the archived change of #143 carried no spec delta.

## Rejected alternatives

- **Add a `managerFilePatterns` entry for `pre-commit`.**: `.github/renovate.json` sets `managerFilePatterns` only for `pip-compile` in `python/*.txt`, where the default does not match, and `copier` has no pattern entry in `"enabledManagers": ["copier", "dockerfile", "github-actions", "mise", "npm", "pip-compile"],`.
- **Add `.pre-commit-config.yaml` to the `matchFileNames` of the `fix(deps):` rule.**: The rule matches `"Dockerfile", "mise.toml", "npm/**", "python/**"`, and a hook revision update changes none of them, so the type `fix` would be wrong.
- **Prove the change with a repository test that reads the JSON.**: The rules of the project say that no test asserts a value of a config file, so a command must prove the change.
