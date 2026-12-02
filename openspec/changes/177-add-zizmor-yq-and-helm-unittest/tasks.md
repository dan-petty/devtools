# Tasks

## 1. Install zizmor, yq and helm-unittest with mise

Kind: other. Reads: `mise.toml`, `mise.lock`, `Dockerfile`, `test/tools.sh`, `test/manifests.sh`, `README.md`, `.github/workflows/image.yml`. Changes: the same files.

- [ ] 1.1 Add `zizmor = "1.33.1"`, `yq = "4.54.3"` and `"github:helm-unittest/helm-unittest" = "v1.3.0"` to `mise.toml` and run `mise lock --platform linux-x64,linux-arm64`. Add `untt`, `yq` and `zizmor` to the copy loop of the `Dockerfile`, map `helm-unittest` to `untt` in `test/manifests.sh`, and run `untt --help`, `yq --version` and `zizmor --version` in `test/tools.sh`.
  - Verification: `$ bash test/manifests.sh`
- [ ] 1.2 Replace "the image has no zizmor" with the true reason, that the zizmor step runs before the build, in step 2 of the test job of `README.md` and in the comment of `.github/workflows/image.yml`.
  - Verification: `$ grep -rn "has no zizmor" README.md .github`, which finds nothing.

## 2. Install yamllint

Kind: other. Reads: `Dockerfile`, `test/tools.sh`. Changes: `Dockerfile`, `test/tools.sh`.

- [ ] 2.1 Add `yamllint` to the apt step of the `Dockerfile` and `run yamllint --version` to `test/tools.sh`.
  - Verification: `$ shellcheck test/tools.sh`
