# Proposal

## Why

Two statements of the section "Releases" in `README.md` are wrong. #146: the text says that `release-please-config.json` holds the first version `1.0.0`, but the file holds `"initial-version": "0.1.0"`. #149: the text says that the scope of a title is a `scope/*` label of `.github/labels.yml` or `main`, and that the check also reads the subject of the commit for a pull request with one commit. The reusable workflow that the check calls does neither.

## What Changes

- Replace the first version `1.0.0` with `"initial-version": "0.1.0"` in `README.md`, and state that the value applies only when the repository has no release.
- Replace the sentence about the scope and the commit subject with the real behavior: the check accepts the scopes of the input `scopes` of the caller (`ci`, `deps`, `docs`, `image`, `infra`, `main`, `security`, `spec`), reads no labels file, and reads the title only. The repository sets `squash_merge_commit_title` to `PR_TITLE`.
- The change alters no behavior that a consumer observes: it corrects a document. It sets `skip_specs: true`.
- The change closes two issues in one pull request, because both edit the same lines of `README.md`. It fits one pull request.

## Feasibility

- `release-please-config.json` holds `"initial-version": "0.1.0"` (read on 2026-12-03). The tag `v1.0.0` exists, so the other mentions of `1.0.0` in `README.md` (image tag examples, the images before release `1.0.0`) stay true.
- `devops gh api repos/dan-petty/devtools --jq .squash_merge_commit_title` gives `PR_TITLE`.
- `dan-petty/github-workflows` at the tag `v0.8.5` (the pin of `.github/workflows/pr-title.yml`; #149 names `v0.4.0`, an older release) states in its header that it checks the title only, that a title scope must be in the input `scopes`, and that every caller passes `ci`, `deps`, `docs`, `main` and `spec`. The caller in this repository adds `image`, `infra` and `security`.

## Existing Tool Considered

None: the change corrects a document. It builds no code and deletes no internal code.
