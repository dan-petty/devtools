# Tasks

## 1. Align the person steps and the retry limit

Kind: documents.

- [x] 1.1 Replace the person sentence of `AGENTS.md` with the sentence of the template `AGENTS.md.j2`
  - Verification: `$ git grep -c "Only a person does these steps: the merge of a pull request outside homelab" AGENTS.md` prints 1
- [x] 1.2 Replace `openspec/config.yaml` with the template file of github-workflows
  - Verification: `$ git grep -n -i -E "2 failed retries|at most 2" -- AGENTS.md openspec/config.yaml` prints nothing
