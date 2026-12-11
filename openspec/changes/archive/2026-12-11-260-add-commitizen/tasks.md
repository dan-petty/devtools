# Tasks

## 1. Pin commitizen

Kind: config edits. Changes: `python/commitizen.in`, `python/commitizen.txt`.

- [x] 1.1 Write `python/commitizen.in` and compile `python/commitizen.txt` with hashes.
  - Verification: `$ uv pip sync --require-hashes --python <venv>/bin/python python/commitizen.txt` exits 0

## 2. Build and link the command

Kind: config edits. Changes: `Dockerfile`, `README.md`.

- [x] 2.1 Add `commitizen` to the loop of the `python-tools` stage and `cz` to the `ln -s` list.
  - Verification: `$ grep -c 'commitizen' Dockerfile` prints `2`
- [x] 2.2 Name `commitizen` in the list of Python tools in `README.md`.
  - Verification: `$ grep -c 'commitizen' README.md` prints `1`

## 3. Test and scan it

Kind: test and gate edits. Changes: `test/tools.sh`, `.github/actions/test-image/action.yml`.

- [x] 3.1 Add `run cz version` to `test/tools.sh`, and `python/commitizen.txt` to the osv-scanner lock files.
  - Verification: `$ grep -c 'cz version' test/tools.sh` prints `1`, and `grep -c 'python/commitizen.txt' .github/actions/test-image/action.yml` prints `1`

## Criteria

- Group 1: the hashed sync exits 0 and `cz version` prints `4.20.1`.
- Group 2: `cz check` exits 0 for a valid title and non-zero for `bad title`.
- Group 3: the image test prints `+ cz version` and no `FAIL:` line.
