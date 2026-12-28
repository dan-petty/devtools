# image-kubeconform-schemas Specification

## Purpose

The JSON schemas that `kubeconform` of the devtools image reads from a local folder, so that a check
of Kubernetes manifests needs no network, and one digest of the image always gives the same result.

## Requirements

### Requirement: Pinned schemas in the image

The image SHALL hold the strict schemas of `yannh/kubernetes-json-schema` and the schema of
`CustomResourceDefinition` in `/usr/local/share/kubeconform/kubernetes`, and the schemas of each API
group of `datreeio/CRDs-catalog` in `/usr/local/share/kubeconform/crds`, without those of its folder
`openshift/`. The build SHALL fetch each source at the commit that an `ARG` of the stage
`kubeconform-schemas` names.

#### Scenario: A commit that the source does not have

- **WHEN** `docker buildx build --target kubeconform-schemas .` runs with a build argument
  `CRD_SCHEMAS_COMMIT` of 40 times `a`
- **THEN** the build fails at the `RUN` step of the stage

### Requirement: Check with no network

`kubeconform -strict` SHALL check a built-in kind, a `CustomResourceDefinition` and a custom resource of
the catalog with no network, when its two schema locations name the folders of the image. No schema of
the image SHALL name a URL in `$ref`.

#### Scenario: The image test checks three kinds with no network

- **WHEN** `test/tools.Dockerfile` runs `test/tools.sh` in the built image with no network
- **THEN** kubeconform prints `Valid: 3, Invalid: 0, Errors: 0, Skipped: 0` for a `ConfigMap`, a
  `CustomResourceDefinition` and a `Certificate`, and the script exits 0

#### Scenario: A kind with no schema and an unknown field

- **WHEN** the same script runs kubeconform on a `Widget` of `example.com/v1`, and on a `ConfigMap` with
  the unknown field `dat`
- **THEN** kubeconform prints `could not find schema for Widget` and
  `additional properties 'dat' not allowed`

### Requirement: Weekly update of the commits

Renovate SHALL move the two commits to the newest commit of their branches in one pull request each
Monday.

#### Scenario: Renovate reads the two commits

- **WHEN** `renovate --platform=local` runs in a copy of the repository
- **THEN** its log names `yannh/kubernetes-json-schema` with the branch `master` and
  `datreeio/CRDs-catalog` with the branch `main`, with the datasource `git-refs` and the commits of the
  `Dockerfile`

### Requirement: Licenses of the schemas

Each of the two folders SHALL hold the `LICENSE` file of its source. A schema that the build changes
SHALL state the change in `$comment`.

#### Scenario: The files name their license and the change

- **WHEN** `ls /usr/local/share/kubeconform/*/LICENSE` and `jq -r '."$comment"'
  /usr/local/share/kubeconform/kubernetes/customresourcedefinition-apiextensions-v1.json` run in the
  image
- **THEN** the first command prints two files, and the second command prints a line that starts with
  `Changed by dan-petty/devtools`
