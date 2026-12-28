# Tasks

## 1. Test the check with no network first

Kind: behavior. Changes: `test/tools.sh`.

- [x] 1.1 Run kubeconform with the two folders on a `ConfigMap`, a `CustomResourceDefinition` and a `Certificate`, then on a kind with no schema and on an unknown field, and look for a URL in `$ref`. On an image without the schemas, the first run fails: `could not find schema for ConfigMap`.
  - Verification: `$ grep -c 'schemas=/usr/local/share/kubeconform' test/tools.sh`

## 2. Put the schemas in the image

Kind: build edits. Changes: `Dockerfile`.

- [x] 2.1 Add the stage `kubeconform-schemas` with the two pinned commits, and copy its folder into the last stage.
  - Verification: `$ docker buildx build --target kubeconform-schemas .`
- [x] 2.2 Run the image test with no network.
  - Verification: `$ docker buildx build --builder default --no-cache --output type=cacheonly --build-arg DEVTOOLS=devtools:test --file test/tools.Dockerfile test`

## 3. Let Renovate move the commits

Kind: configuration. Changes: `.github/renovate.json`.

- [x] 3.1 Add the custom manager for the two `ARG` lines, and the group with its weekly schedule.
  - Verification: `$ npx --yes --package renovate@45.53.0 -- renovate-config-validator --strict`

## 4. Document the folder

Kind: documents. Changes: `README.md`.

- [x] 4.1 Name the folder, the two locations, the sources and their licenses.
  - Verification: `$ grep -c '/usr/local/share/kubeconform' README.md`

## Workflow follow-up

- dan-petty/github-workflows#354: `k8s-validate.yml` reads the folder in place of the download, after its image pin has a release with the schemas.

## Criteria

- Group 1: the test fails on an image without the schemas, and passes on the built image.
- Group 2: a commit that the source does not have stops the build. The log of the image test holds `Valid: 3, Invalid: 0, Errors: 0, Skipped: 0` and no `FAIL:` line.
- Group 3: a local dry run of Renovate finds both commits.
- Group 4: the README names no download for a check that uses the folder.
