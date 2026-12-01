# Tasks

## 1. Override cross-spawn

Kind: other.

- [x] 1.1 Add the override `"cross-spawn": "7.1.2"` to `npm/package.json` and run `npm install --package-lock-only --ignore-scripts` in `npm/` with an empty `HOME`
  - Verification: `$ osv-scanner scan source --lockfile npm/package-lock.json` exits 0
- [x] 1.2 Check the installed tree and the OpenSpec command in a copy of `npm/package.json` and `npm/package-lock.json`
  - Verification: `$ npm ci --ignore-scripts && npm ls cross-spawn && node_modules/.bin/openspec --version` exits 0 and prints `cross-spawn@7.1.2`
