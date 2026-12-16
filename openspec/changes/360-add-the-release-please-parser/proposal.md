# Proposal: #360

## Why

The job `Semantic PR title` of dan-petty/devops-cli (dan-petty/devops-cli#9839) must read a pull
request title with `@conventional-commits/parser`, the parser that release-please uses. It must take
the parser from this image, and not from `npm ci` (#360). The image holds commitizen (#260), and it
holds no `@conventional-commits/parser`.

## What Changes

- Add `@conventional-commits/parser` at the exact version `0.4.1` to `npm/package.json`, and write
  `npm/package-lock.json` with `npm install --package-lock-only --ignore-scripts --save-exact`. The
  lock file pins the parser and its four dependencies with their sha512 data.
- Add a check of the parser to the npm section of `test/tools.sh`: it imports the parser by its name,
  compares the installed version with the pin of `npm/package.json`, parses a valid title, and
  refuses a bad title.
- Name the parser in `README.md`: it is a library with no command, a job links
  `/usr/local/lib/devtools/npm/node_modules` into its checkout, and the "Change a tool" line for npm
  gives `--save-exact` and the rule for a library.
- The `npm-tools` stage of `Dockerfile` needs no edit: `npm ci` installs each package of the lock
  file, and the last stage copies the folder `/usr/local/lib/devtools/npm`. The parser has no
  `bin` entry, so the `ln -s` list gets no new link.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-conventional-commits-parser`: the `@conventional-commits/parser` library that the image holds
  in `/usr/local/lib/devtools/npm/node_modules`, at the version that `npm/package-lock.json` pins.

### Modified Capabilities

None.

## Impact

- Code: `npm/package.json`, `npm/package-lock.json`, `test/tools.sh`, `README.md`.
- Image: the folders `@conventional-commits/parser`, `@types/unist`, `unist-util-is`,
  `unist-util-visit` and `unist-util-visit-parents` in `/usr/local/lib/devtools/npm/node_modules`.
- Consumers: dan-petty/devops-cli#9839 can move the job `Semantic PR title` into the image after a
  release holds this change and Renovate moves its devtools tag. The `npm` manager of Renovate keeps
  the pin current. The job `PR title / Semantic PR title` of this repository is not part of this
  change: it keeps `amannn/action-semantic-pull-request`.

## Feasibility

Confirmed with npm 12.2.3 and Node 24.24.0 on linux-x64, and in a layer over the image
`devtools:1.14.0`, which has the Node of the image.

- release-please 17.12.1, the latest release, depends on `@conventional-commits/parser` `^0.4.1`.
  The latest release of the parser is `0.4.1` (published on 2021-01-07), so `0.4.1` is the version that
  release-please uses, and it is the version that `package.json` of dan-petty/devops-cli pins.
- The `integrity` value of `npm/package-lock.json` for the parser, `sha512-H2ZmUVt6q+...`, is the value
  that the lock file of dan-petty/devops-cli holds.
- `npm ci --ignore-scripts --no-audit --no-fund` in `npm/` installs 176 packages, and
  `npm ls @conventional-commits/parser` prints `@conventional-commits/parser@0.4.1` and exits 0.
- The new test lines fail on the image `devtools:1.14.0`: `node` exits with status 1 and prints
  `ERR_MODULE_NOT_FOUND`. With the new `node_modules` folder in place, they exit 0. With a pin of
  `0.4.0` in `package.json`, they exit 1 and print the two versions.
- `import { parser } from '@conventional-commits/parser'` resolves with a link of `node_modules` in
  the working directory. With `NODE_PATH` set to the folder, `require` finds the parser and `import`
  fails with `ERR_MODULE_NOT_FOUND`.
- The image has no `NODE_PATH`, and its working directory is `/`, so `node -e "require(...)"` fails
  there until the working directory is `/usr/local/lib/devtools/npm`.

## Existing Tool Considered

`@conventional-commits/parser` (`https://www.npmjs.com/package/@conventional-commits/parser`, ISC) is
the library. The alternatives check of 2026-12-14 in the issue body gives the verdict
`not-applicable`. The library has had no release since 2021-01-07 and has no command, so a job
imports it as a Node module. This change builds no code, and no internal code is deleted.
