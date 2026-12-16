# Design

## Context

See the proposal's Why. The `npm-tools` stage of `Dockerfile` runs `npm ci --ignore-scripts` on
`npm/package-lock.json`, and the last stage copies `/usr/local/lib/devtools/npm` into the image. A
tool with a `bin` entry gets a link in `/usr/local/bin`. `test/tools.sh` runs each tool once with no
network. The osv-scanner gate of `.github/actions/test-image/action.yml` scans
`npm/package-lock.json`, so it scans the parser and its dependencies with no edit.

## Decisions

1. **Pin `0.4.1` in `npm/package.json` and write the lock file with npm,** as the README says for
   each npm tool: `npm install --package-lock-only --ignore-scripts --save-exact` with an empty
   `HOME`. `--save-exact` is needed because npm writes `^0.4.1` with no flag, and `package.json`
   pins every dependency exactly. The README line now names the flag.
   - Rejected: the range `^0.4.1`. A range can install a different version at the build, and the
     version must be the version of release-please.
2. **Expose the parser as a library in `/usr/local/lib/devtools/npm/node_modules`, with no link.**
   The package has no `bin` entry, so there is no command to link into `/usr/local/bin`. A job links
   the folder to `node_modules` in its checkout, and then a bare `import` resolves (dan-petty/devops-cli#9839).
   - Rejected: `ENV NODE_PATH=/usr/local/lib/devtools/npm/node_modules`. Node reads `NODE_PATH` for
     `require` only, so an `import` still fails. The variable would also change the module search
     of each Node program in each consumer image.
   - Rejected: a wrapper command that parses a title. It is code to keep, and release-please reads
     the library API, not a command.
3. **Test the parser in `test/tools.sh` as a consumer uses it:** `import()` by name with
   `/usr/local/lib/devtools/npm` as the working directory. The test compares the installed version
   with the pin of `package.json` in the image, so the test holds no copy of the version and
   Renovate can move the pin. It parses `feat(api)!: add the endpoint` and refuses `bad title`.
   - Rejected: only `node -e "require('@conventional-commits/parser')"`. It does not prove the
     version, the named `import` that the job uses, or the parse of a valid and a bad title.
4. **Change no workflow.** The job `PR title / Semantic PR title` of this repository keeps
   `amannn/action-semantic-pull-request`. dan-petty/devops-cli#9839 moves its own job.

## Rejected alternatives

- A newer parser than 0.4.1: none exists, and release-please 17.12.1 asks for `^0.4.1`.
- The check of the released image from the issue, `docker run --rm <image> node -e
  "require('@conventional-commits/parser')"`: it fails in the image, because the working directory
  is `/` and Node finds no `node_modules` there. The check in the tasks sets `-w
  /usr/local/lib/devtools/npm`.
