# Design: #602

kubeconform looks for a schema at each `-schema-location` in turn. The folder `kubernetes/` has the file names of `yannh/kubernetes-json-schema`, and `crds/` has those of the CRDs-catalog, so a check needs one location for each folder and no list of API groups. `crds/` comes first: a built-in file name holds only the first label of the API group, and a custom resource can match it.

The schemas come from the folder `master-standalone-strict`, the same that kubeconform downloads by default with `-strict`. That folder holds no schema of `CustomResourceDefinition`. The folder `master/` has it, with three references to a URL of `_definitions.json`. The strict folder has a file of that name too, so the step points the references at it, and the schema also refuses an unknown field.

`crds/` takes each folder with a dot in its name, because Kubernetes refuses a CRD whose group has no dot. This leaves out the scripts of the catalog and `openshift/`, whose schemas have one more folder level that the location above cannot name.

A commit names the content of the files, and Git checks it, so the stage needs no checksum.

## Licenses

- `yannh/kubernetes-json-schema` is under the Apache License 2.0. Section 4 asks for a copy of the license, for a notice in each changed file, and for the copyright notices of the source. Debian has the license in `/usr/share/common-licenses/Apache-2.0`, the changed schema has a `$comment`, and `kubernetes/LICENSE` has the copyright notice. The repository has no `NOTICE` file.
- `datreeio/CRDs-catalog` is under the MIT license, which asks for its copyright and permission notice in each copy: `crds/LICENSE`.

## Rejected alternatives

- **A raw URL with a pinned commit.** Rejected: the edge of the host holds almost no such file, so it refuses more requests than now.
- **Git or a release asset at check time.** Rejected: each check then needs the network and 8 to 20 s. The folder in the image needs 0.1 s for 112 resources.
- **`ADD` of an archive or of a Git URL.** Rejected: the archive of `kubernetes-json-schema` holds each version of Kubernetes and is larger than 625 MB. BuildKit fetches a Git URL with `--depth=1` and no filter, so it gets the same files.
- **Only the API groups that the repositories use today.** Rejected: it saves about 20 MB of 2.5 GB compressed, and each new custom resource needs a change of the list.
- **The cache of kubeconform (`-cache`) in the image.** Rejected: the file names are hashes of the URLs, and a new kind still needs the network.
- **An update on each day that a source changes.** Rejected: the catalog changes on about 12 days in 40, and each update makes a release of the image.
