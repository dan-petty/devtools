# Design

## Decisions

- **The `copier` manager moves the template.** One pull request moves the answers, the callers and each other file of the template to the same release tag.
- **The config keeps its list of managers.** A manager runs only when `enabledManagers` names it.

## Rejected alternatives

- **Turn on the `github-actions` updates of the library pins.** Renovate would move only the two pins. `.copier-answers.yml` would stay at the old tag, and the preset turns the updates off because the Copier update then conflicts.
- **Run `copier update` by hand.** It moves the template one time. The next release again reaches no file.
- **Remove `enabledManagers`.** Each default manager of Renovate would then run, for example on the hook revisions of `.pre-commit-config.yaml`. That is a different change.
