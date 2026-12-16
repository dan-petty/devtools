# Tasks

## 1. Test the parser first

Kind: behavior. Changes: `test/tools.sh`.

- [x] 1.1 Add the block of the parser to the npm section of `test/tools.sh`. It fails on an image with
  no parser: `node` exits with status 1 and prints `ERR_MODULE_NOT_FOUND`.
  - Verification: `$ grep -c 'conventional-commits/parser' test/tools.sh`

## 2. Pin the parser

Kind: manifest edits. Changes: `npm/package.json`, `npm/package-lock.json`.

- [x] 2.1 Add `@conventional-commits/parser` at `0.4.1` to `npm/package.json`, and write the lock file
  with npm.
  - Verification: `$ npm ci --ignore-scripts --no-audit --no-fund --prefix npm && npm ls --prefix npm @conventional-commits/parser`
- [x] 2.2 Run the block of the parser on an image with the new `node_modules` folder, and on an image
  with a different pin.
  - Verification: the block exits 0 with the pin `0.4.1`, and exits 1 and prints both versions with
    the pin `0.4.0`.

## 3. Document the parser

Kind: documents. Changes: `README.md`.

- [x] 3.1 Name the parser in `README.md`: it is a library with no command, a job links
  `/usr/local/lib/devtools/npm/node_modules` into its checkout, and the npm line of "Change a tool"
  names `--save-exact` and the rule for a library.
  - Verification: `$ grep -c 'conventional-commits/parser' README.md`

## 4. Archive the change

Kind: documents. Changes: `openspec/`.

- [x] 4.1 Archive the change with `devops openspec archive`, which writes the living spec
  `openspec/specs/image-conventional-commits-parser/spec.md`.
  - Verification: `$ openspec validate --all --strict`

## Criteria

- Group 1: the new block fails on an image with no parser.
- Group 2: `npm ls` exits 0 and prints `@conventional-commits/parser@0.4.1`.
- Group 3: the README names the parser, the link of `node_modules` and `--save-exact`.
- Group 4: `openspec validate --all --strict` exits 0.
- The image test of the CI (`docker buildx build ... --file test/tools.Dockerfile test`) prints a line
  that starts with `+ node -e` and no `FAIL:` line.

## Workflow follow-up

- Pending a person: the release that holds this change. The release workflow makes the release pull
  request after the merge, and a release is a step of a person (AGENTS.md).
- Pending an agent: after the release that holds this change, run `docker run --rm -w
  /usr/local/lib/devtools/npm ghcr.io/dan-petty/devtools:v$(cat version.txt) node -e
  "require('@conventional-commits/parser')"` with `version.txt` of the release tag; the review agent
  posts one comment with the result, which is exit 0 and no output. The working directory is
  needed: the image sets no `NODE_PATH` and its default working directory is `/`.
