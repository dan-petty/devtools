# Tasks

## 1. Delete the copy of the settings

Kind: a deletion and documents. Changes: `github/repository.yaml`, `README.md`, `.github/workflows/image.yml`.

- [x] 1.1 Delete `github/repository.yaml`.
  - Verification: `$ git ls-files github` prints nothing
- [x] 1.2 Name the root of the ruleset `main` in `README.md`, with the reason for `Analyze (actions)`, `CodeQL` and `Trivy`.
  - Verification: `$ grep -c 'tf/github/dan-petty' README.md` prints `1`
- [x] 1.3 Take the name of the file out of the comment of the job `CI gate`.
  - Verification: `$ grep -rn 'github/repository.yaml' README.md .github` prints nothing
