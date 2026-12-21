# Tasks

## 1. Test the command first

Kind: behavior. Changes: `test/tools.sh`.

- [x] 1.1 Add `run rendercv --version` to `test/tools.sh`. It fails on the image of main with status 127.
  - Verification: `$ grep -c 'rendercv --version' test/tools.sh`

## 2. Pin RenderCV

Kind: config edits. Changes: `python/rendercv.in`, `python/rendercv.txt`.

- [x] 2.1 Write `python/rendercv.in` and compile `python/rendercv.txt` with hashes.
  - Verification: `$ uv pip compile --universal --generate-hashes --python-version=3.15 python/rendercv.in --output-file=/dev/stdout | grep -c '^rendercv==2.8'`

## 3. Build and link the command

Kind: config edits. Changes: `Dockerfile`, `README.md`.

- [x] 3.1 Add `rendercv` to the loop of the `python-tools` stage and the command to the `ln -s` list.
  - Verification: `$ grep -c 'rendercv' Dockerfile`
- [x] 3.2 Name `rendercv` in the list of Python tools in `README.md`.
  - Verification: `$ grep -c 'rendercv' README.md`

## 4. Scan it

Kind: gate edits. Changes: `.github/actions/test-image/action.yml`.

- [x] 4.1 Add `python/rendercv.txt` to the osv-scanner lock files.
  - Verification: `$ grep -c 'python/rendercv.txt' .github/actions/test-image/action.yml`

## Workflow follow-up

- A render with no download of the Typst package `fontawesome`, or a hash for that package: #491.

## Criteria

- Group 1: the new line fails on an image with no RenderCV.
- Groups 2 and 3: the hashed sync with `UV_NO_BUILD=1` exits 0 and `rendercv --version` prints `RenderCV v2.8`.
- Group 4: osv-scanner scans the lock file in the CI.
