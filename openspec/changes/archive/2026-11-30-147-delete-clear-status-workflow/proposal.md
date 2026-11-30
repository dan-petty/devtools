# Proposal

## Why

`.github/workflows/clear-status.yml` removes the `status/*` and `owner/*` labels of a closed issue (#147). The roadmap Service of `dan-petty/devops-cli` does the same task with no file in this repository (dan-petty/devops-cli#4660). So two writers do one task, and each closed issue starts one more job on a runner.

## What Changes

- Delete `.github/workflows/clear-status.yml`. The Service is then the only automatic remover of the two label families.
- Carry no spec delta: the repository holds no living spec, and the change alters only a CI workflow.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Code: `.github/workflows/clear-status.yml`.
- Documents: none. `README.md` does not name the workflow.
- Checks: the workflow runs only for a closed issue, so no pull request loses a check.
- Time of the removal: the workflow removed the labels when its job ran. The Service removes them in a later round. On 2026-11-30, three closed issues of other repositories lost both labels 32 to 39 minutes after their close. The source gives the cause: the clear reads a cached issue for up to 1 hour (dan-petty/devops-cli#7945), and no `issues` delivery refreshed the cache (dan-petty/devops-cli#7944).
- A halt of the Service: no automatic writer removes the labels, so closed issues keep them. A refused identity halts the Service, and a restart does not clear that halt. A person removes the halt record and restarts the Service (`docs/CLUSTER.md` of `dan-petty/devops-cli`). The rounds after that remove the labels from each closed issue that holds one.
- An issue that a person reopens before the removal keeps its labels. With an `owner/agent` or `owner/human` label, the jobs `stage` and `implement` skip it until `devops roadmap release` removes the label. The Status sweep does not change an old `status/in-review` label, so a person corrects it.

## Feasibility

Confirmed on 2026-11-30 against the releases `v0.259.0` and `v0.264.1` of `dan-petty/devops-cli`, which the Service ran. The two releases hold the same code for this clear. All times are UTC.

- `clear_closed_issues` in `src/devops_cli/roadmap/status_sync.py` removes each `status/*` and each `owner/*` label of each closed issue. It reads the listing of all issues, so it needs no event of the close. Each round of the row `implement` calls it (`src/devops_cli/roadmap/implement/implement_submit.py`).
- The label `owner/agent` was added to the closed issue #4 at 17:44:17, while the Service was halted (dan-petty/devops-cli#7911). The Service was restarted at 19:09, and `devops-cli-service[bot]` removed the label at 19:13:59. No workflow starts for a new label on a closed issue.
- The Service halted again at 19:19 (dan-petty/devops-cli#7925) and started again at 19:30. Its log of `v0.259.0` from 19:30 to 20:43 holds rounds of the row `implement` for `dan-petty/devtools` and no halt message. `v0.264.1` ran such a round at 20:55, also with no halt message.
- The labels `status/new` and `owner/agent` were added to #4 at 21:16:04, while `v0.264.1` ran. `devops-cli-service[bot]` removed them at 21:24:08 and 21:24:39.
- The template of `dan-petty/github-workflows` renders no `clear-status.yml` at `v0.4.0`, the tag in `.copier-answers.yml`, or on `main`.
- `actionlint` 1.17.1 and `zizmor --offline` 1.33.1 pass on the tree without the file.

## Existing Tool Considered

The roadmap Service of `dan-petty/devops-cli` covers the need. The change builds no code. It deletes the workflow and no other code.
