# Tasks

## 1. Test the command first

Kind: behavior. Changes: `test/tools.sh`.

- [x] 1.1 Add `run check-jsonschema --version` to `test/tools.sh`. It fails on the image of main with status 127.
  - Verification: `$ grep -c 'check-jsonschema --version' test/tools.sh`

## 2. Pin check-jsonschema

Kind: config edits. Changes: `python/check-jsonschema.in`, `python/check-jsonschema.txt`.

- [x] 2.1 Write `python/check-jsonschema.in` and compile `python/check-jsonschema.txt` with hashes.
  - Verification: `$ uv pip compile --universal --generate-hashes --python-version=3.15 python/check-jsonschema.in --output-file=/dev/stdout | grep -c '^check-jsonschema==0.40.0'`

## 3. Build and link the command

Kind: config edits. Changes: `Dockerfile`, `README.md`.

- [x] 3.1 Add `check-jsonschema` to the loop of the `python-tools` stage and the command to the `ln -s` list.
  - Verification: `$ grep -c 'check-jsonschema' Dockerfile`
- [x] 3.2 Name `check-jsonschema` in the list of Python tools in `README.md`, and fix the path of the osv-scanner step.
  - Verification: `$ grep -c 'check-jsonschema' README.md`

## 4. Scan it

Kind: gate edits. Changes: `.github/actions/test-image/action.yml`.

- [x] 4.1 Add `python/check-jsonschema.txt` to the osv-scanner lock files.
  - Verification: `$ grep -c 'python/check-jsonschema.txt' .github/actions/test-image/action.yml`

## Criteria

- Group 1: the new line fails on an image with no check-jsonschema.
- Groups 2 and 3: the hashed sync with `UV_NO_BUILD=1` exits 0 and `check-jsonschema --version` prints `0.40.0`.
- Group 4: osv-scanner scans the lock file in the CI.
