# Tasks

## 1. Install Kilo with npm

Kind: other. Reads: `npm/package.json`, `Dockerfile`, `test/tools.sh`, `README.md`. Changes: `npm/package.json`, `npm/package-lock.json`, `Dockerfile`, `test/tools.sh`, `README.md`.

- [x] 1.1 Add `run kilo --version` to `test/tools.sh` before the install, add `"@kilocode/cli": "7.8.40"` to `npm/package.json`, and run `npm install --package-lock-only --ignore-scripts` in `npm/`.
  - Verification: `$ cd npm && npm ci --ignore-scripts --dry-run --no-audit --no-fund`
- [x] 1.2 Add `kilo --version` to the `npm-tools` stage and the `kilo` link to the `Dockerfile`, and set `KILO_TELEMETRY_LEVEL=off`.
  - Verification: `$ podman build --target npm-tools .`
- [x] 1.3 Update the Node paragraph, the telemetry paragraph and the platform list of `README.md`.
  - Verification: `$ grep -c 'Kilo' README.md`
