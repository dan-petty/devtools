# Tasks

## 1. Build gitleaks without the gore2regex tag

Kind: behavior. Reads: `Dockerfile`, `mise.toml`, `mise.lock`, `test/tools.sh`, `test/base.sh`,
`test/lib.sh`, `test/manifests.sh`. Changes: `test/tools.sh`, `test/base.sh`, `mise.toml`,
`mise.lock`, `Dockerfile`.

- [x] 1.1 Add the failing image checks first. In `test/tools.sh`, remove `run gitleaks version` from
  the `# The tools of mise.lock` block and add a `# gitleaks built from source` block that:
  - runs `go version -m "$(command -v gitleaks)"` with `timeout --kill-after=5s 60s`, fails when the
    output contains `gore2regex` or lacks `github.com/zricethezav/gitleaks/v8`, and echoes a line
    that names the no-`gore2regex` check;
  - extracts the module version from the `mod github.com/zricethezav/gitleaks/v8 v...` line, runs
    `gitleaks version`, fails unless the printed version equals that module version without the
    leading `v`, and echoes the two values;
  - measures `gitleaks version` with the shell `time` keyword and `TIMEFORMAT` for user plus system
    time, converts the sum to seconds (for example with `python3.15` or `awk`), fails when it is not
    below `0.5`, and echoes the value;
  - creates a temporary git repository with `git init --quiet --initial-branch=main`, writes one
    file per rule for `aws-access-token`, `github-pat`, `gitlab-pat`, `slack-bot-token`,
    `stripe-access-token` and `npm-access-token` with the rule-named file holding the synthetic
    value on line 2 and nothing else on that line, generates each value at runtime with `python3.15`
    and `random.Random(7)` from mixed letters and digits, joins each rule prefix from two fragments
    so the script contains no complete credential-shaped literal, uses the `A-Z2-7` alphabet for the
    AWS value, commits with `git -c user.name=test -c user.email=test@example.com`, runs `gitleaks detect --no-banner --exit-code 0 --report-format
    json --report-path <report> --source <repo>`, and checks with `jq` that the report holds exactly
    six findings whose sorted `(RuleID, File, StartLine, StartColumn)` tuples equal the six expected
    tuples with `StartLine: 2` and `StartColumn: 2` and file name `<rule-id>.txt`; remove the
    temporary directory on exit and echo the finding count.
  - runs all checks with `timeout --kill-after=5s 60s` or the `run` helper and prints `FAIL:` to
    stderr and exits non-zero on any mismatch.
  In `test/base.sh`, keep `run gitleaks version`, capture the version, fail unless it matches
  `^[0-9]+\.[0-9]+\.[0-9]+$`, and echo the captured version.
  - Verification: `$ shellcheck test/tools.sh test/base.sh && bash -n test/tools.sh && bash -n test/base.sh`
- [x] 1.2 Remove `gitleaks = "8.30.1"` from `[tools]` in `mise.toml`. Delete the complete
  `[[tools.gitleaks]]` block and its platform blocks from `mise.lock` (from `[[tools.gitleaks]]`
  through the `url_api` line of `linux-x64`, keeping no extra blank line before `[[tools.go]]`).
  In the copy loop of the `mise-tools` stage of `Dockerfile`, remove `gitleaks` from the `for
  command in` list and from the `conftest|gitleaks|...` alternative of the `security` case, and
  rewrap the list to lines of at most 100 characters.
  - Verification: `$ bash test/manifests.sh` exits 0 and prints `The copy loop of the Dockerfile names the 39 tools of mise.toml.`
- [x] 1.3 Add the `gitleaks-tools` stage to `Dockerfile`, after `mise-tools` and before `apt-tools`:
  `FROM sid AS gitleaks-tools`, `ARG SOURCE_DATE_EPOCH`, `ARG GITLEAKS_VERSION=8.30.1`,
  `COPY --from=mise /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt`,
  `COPY --from=mise-tools /out/go/ /usr/local/go/`, and an `ENV` with
  `PATH=/usr/local/go/bin:$PATH`, `GOTOOLCHAIN=local`, `CGO_ENABLED=0`,
  `GOBIN=/out/bin/security`, `GOPROXY=https://proxy.golang.org`. Run:
  `go install -trimpath -buildvcs=false -ldflags "-s -w -X github.com/zricethezav/gitleaks/v8/version.Version=${GITLEAKS_VERSION}" github.com/zricethezav/gitleaks/v8@v${GITLEAKS_VERSION}`.
  Add a comment above the stage that explains the no-tag build, the version linker flag and that the
  Go checksum database verifies the source. In the `base` stage, replace the combined
  `COPY --from=mise-tools /out/bin/development/gh /out/bin/security/gitleaks /usr/local/bin/` line
  with one `COPY` for `/out/bin/development/gh` from `mise-tools` and one
  `COPY --from=gitleaks-tools /out/bin/security/gitleaks /usr/local/bin/`. In the `devtools` stage,
  add `COPY --from=gitleaks-tools /out/bin/security/gitleaks /usr/local/bin/` beside the
  `mise-tools` group copies.
  - Verification: `$ hadolint Dockerfile`

## 2. Track the gitleaks version with Renovate

Kind: manifests. Reads: `.github/renovate.json`, `Dockerfile`. Changes: `.github/renovate.json`.

- [x] 2.1 Add a second object to `customManagers` in `.github/renovate.json` with `"customType":
  "regex"`, a description that it tracks the gitleaks release that the `gitleaks-tools` stage builds,
  `"managerFilePatterns": ["/^Dockerfile$/"]`, `"matchStrings": ["ARG
  GITLEAKS_VERSION=(?<currentValue>\\d+\\.\\d+\\.\\d+)"]`, `"datasourceTemplate":
  "github-releases"`, `"packageNameTemplate": "gitleaks/gitleaks"`, `"versioningTemplate":
  "semver"` and `"extractVersionTemplate": "^v?(?<version>.*)$"`. Keep the existing kubeconform
  custom manager unchanged.
  - Verification: `$ npx --yes --package renovate renovate-config-validator --strict .github/renovate.json`
  - Verification: `$ pre-commit run check-json --files .github/renovate.json`

## 3. Update the README

Kind: documents. Reads: `README.md`, `Dockerfile`, `.github/renovate.json`. Changes: `README.md`.

- [x] 3.1 In the `Tool sources` section of `README.md`, add a row to the manifests table for
  gitleaks: its manifest is the `GITLEAKS_VERSION` ARG of the `gitleaks-tools` stage of `Dockerfile`,
  built from source without the `gore2regex` tag, and its update is Renovate `custom.regex`. Widen the
  sentence that names the kubeconform schema commits as the exception so it also names the gitleaks
  release version in `Dockerfile` and its custom manager. In the `Build and test` paragraph that
  describes `test/tools.sh`, add that the script checks the gitleaks build for no `gore2regex` tag,
  its version against the module metadata, startup processor time below 0.5 s, and six default rules
  on a temporary repository.
  - Verification: `$ pre-commit run --files README.md`
  - Verification: `$ grep -n 'gitleaks' README.md` shows the new source row and test description

## Criteria

- Group 1: `bash test/manifests.sh` exits 0 and prints `The copy loop of the Dockerfile names the 39
  tools of mise.toml.`, `hadolint Dockerfile` exits 0, `shellcheck test/*.sh` exits 0, and the
  `image.yml` job `Build, test and scan (linux/amd64)` builds and passes `test/tools.sh` and the
  `base` stack test `test/base.sh` with no `FAIL:` line.
- Group 2: `npx --yes --package renovate renovate-config-validator --strict .github/renovate.json`
  exits 0, and after a newer gitleaks release Renovate opens a pull request that updates
  `GITLEAKS_VERSION` in `Dockerfile`.
- Group 3: `pre-commit run --files README.md` exits 0 and `README.md` names the gitleaks source and
  update manager.
- Pending an agent: after the merge, read the `image.yml` run for the merge commit on `main`: run
  `devops gh run list --workflow image.yml --branch main --limit 1 --json databaseId,headSha,conclusion`
  and then `devops gh run view <databaseId> --log | grep -E 'gitleaks|FAIL:'`; the review agent posts
  one comment with the head SHA, the conclusion, and the matching log lines. The result is the
  conclusion `success`, no `FAIL:` line, and log lines showing the no-`gore2regex` metadata check,
  the version match, the startup time below 0.5 s, and six findings.
- Pending an agent: after the next gitleaks release, run
  `devops gh api 'repos/dan-petty/devtools/pulls?state=all&per_page=100' --jq '.[] | select(.title | test("gitleaks")) | .title'`;
  the review agent posts one comment with the Renovate pull request title and state, showing that
  Renovate still updates `GITLEAKS_VERSION` after the change.
