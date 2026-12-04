# Design

## Decisions

- Copy the template text. Copier then finds the same text on the next update, so no conflict arises.
- Keep the placeholder line `Product: <one line: ...>` of `openspec/config.yaml`. The template owns the file, and the next Copier update would overwrite a fact written there.
- Write the best-practice source in the issue (#233) and the pull request body. The step compares the current text of #232 with the template of github-workflows and with Agent Steps in SECURITY.md of dan-petty/devops-cli. The template text wins because Copier updates it.

## Rejected alternatives

- Add a login clause to the old sentence in place: the next Copier update would conflict with the template text.
- Change the retry limit to 1 in `openspec/config.yaml` only: the file would still differ from the template, and the person list of `AGENTS.md` would still disagree with the body of #232.
