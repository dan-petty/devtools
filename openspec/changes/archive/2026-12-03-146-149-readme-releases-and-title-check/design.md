# Design

## Decisions

- Name the scopes of the caller in `README.md`, because they are the facts that a reader needs. The statement that the check reads no labels file prevents the old reading of `.github/labels.yml`.
- Keep the other mentions of `1.0.0`: the tag `v1.0.0` exists, so they are true.

## Rejected alternatives

- Two pull requests, one for each issue. Rejected: both edit the same paragraph of `README.md`, so two pull requests conflict.
- Remove the scope list from `README.md`. Rejected: the list is the fact that a person needs to write a valid title, and the workflow file is the one place that holds it.
