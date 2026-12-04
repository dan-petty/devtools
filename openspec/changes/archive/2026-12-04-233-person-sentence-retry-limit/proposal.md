# Proposal: #233

## Why

Pull request #232 (change 231) rewrote the person steps of `AGENTS.md` and `openspec/config.yaml` (#233). A review of the merged text found 3 defects:

- `AGENTS.md:22` lists 3 person steps. The body of #232 says a login at a provider stays with a person, and the text does not say it. The text also lacks the release, the exposed credential, the risk past the 14-day limit and the edit of `config.yaml`.
- `openspec/config.yaml` says "after 2 failed retries". Agent Steps in SECURITY.md of dan-petty/devops-cli sets 1 retry.
- `openspec/config.yaml` differs from the template of dan-petty/github-workflows, which #160 changed after #232 copied it.

## What Changes

- Replace the person sentence of `AGENTS.md:22` with the sentence of the template `AGENTS.md.j2` of dan-petty/devops-cli (merged with #8322). It lists the 7 person steps, names the second agent as "a second agent in a separate session" and sets at most 1 retry.
- Replace `openspec/config.yaml` with `templates/repository/openspec/config.yaml` of dan-petty/github-workflows at its default branch (merged with #160). The retry limit is 1 and the person steps are the same 7.
- Both files are template-owned. A Copier update brings the same text and finds no conflict.
- The change alters no behavior that a consumer observes: it changes two documents. It sets `skip_specs: true`.
- The change fits one pull request.

## Capabilities

None. The change has no spec delta.

## Impact

- No live file of this repository says 2 retries. The archived change 231 keeps its history.

## Feasibility

`git grep -n -i -E "2 failed retries"` on `main` lists `openspec/config.yaml:7` and `openspec/config.yaml:68`. `diff` of `openspec/config.yaml` with the template at github-workflows `51419d9` lists 13 changed lines. `AGENTS.md:22` starts with "Only a person merges pull requests, sees a secret value or works on hardware".

## Existing Tool Considered

Copier (MIT) renders the template files and a later `copier update` brings them. The change builds no code and deletes no internal code.
