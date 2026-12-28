# Proposal: #602

## Why

The image holds kubeconform, but none of the schemas that it reads (#602). Each check downloads them from `raw.githubusercontent.com`, from branches that move. That host answers 503 for a file that its edge does not hold, and then a correct manifest fails its check. A schema can also change with no commit in the repository that runs the check.

## What Changes

- The stage `kubeconform-schemas` of the `Dockerfile` fetches the strict schemas of the `master` branch of Kubernetes, the default of kubeconform, and the schemas of the CRDs-catalog, each at a pinned commit. The image holds them in `/usr/local/share/kubeconform`.
- Renovate moves the two commits in one pull request each Monday.
- `test/tools.sh` runs kubeconform on a built-in kind, a `CustomResourceDefinition` and a custom resource with no network. It also checks that kubeconform refuses a kind with no schema and an unknown field, and that no schema names a URL in `$ref`.
- `README.md` names the folder, the two values of `-schema-location`, the sources and their licenses.

## Capabilities

- New: `image-kubeconform-schemas`.

## Impact

The image grows by 307 MB unpacked (4.5 %) and 30 MB compressed (1.2 %). A check that does not name the folder works as before. A repository that uses the folder can delete its schema cache and its download. The change fits one pull request.

## Feasibility

- kubeconform v0.8.0 reads a local folder: its README names "remote, or local schemas locations, enabling validating Kubernetes custom resources (CRDs) and offline validation capabilities".
- With the two folders and a proxy that refuses each connection, the rendered manifests of four repositories are valid: 997 resources of 57 kinds, the largest set (745) in 1.2 s.
- `test/tools.sh` on the image 1.18.0, which holds no schema, prints `could not find schema for ConfigMap` and exits 1.
- The answer of the host is `503 Backend.max_conn reached` with `x-cache: MISS`. In one test it refused 32 of 60 requests for files at a pinned commit, while 12 of 12 `git fetch` commands to github.com passed.
- `renovate --platform=local` of Renovate 45.53.0 finds both commits. With two old commits in the `Dockerfile`, it plans both digest updates on the one branch `renovate/kubeconform-schemas`.

## Existing Tool Considered

kubeconform reads local schemas, Git fetches a part of a repository at a commit (`git clone --revision --filter`), and Renovate has the datasource `git-refs`. The change adds no program of its own and deletes none here. It lets dan-petty/github-workflows delete the weekly schema cache of `k8s-validate.yml`.
