# Design

## Context

See the proposal's Why. The image workflow tests, pushes, verifies and publishes one image. The next images
are for one language each, on top of `base`.

## Goals / Non-Goals

Goals: a small image with the common tools; one `Dockerfile` and one release for all images; no change for a
consumer of `devtools`.

Non-Goals:

- No language toolchain in `base`, other than the Python that runs pre-commit.
- No Trivy scan of `base`. It holds the same binaries and lock files as `devtools`, so each finding would
  have two alerts.

## Decisions

1. **The image jobs have a matrix over the images.** One more image is one more entry.
   - Rejected: a reusable workflow for each image. The attestation of `devtools` would then name a different
     workflow as its signer, and a policy of a consumer can name the signer.
   - Rejected: `docker-bake.hcl`. Each job builds one target, and the `target` input of
     `docker/build-push-action` does this with no more files.
2. **`base` has an apt step of its own, and does not share a layer with `devtools`.**
   - Rejected: build `devtools` on top of `base`. That changes the layers of `devtools`, and gives it the user
     and the packages of `base`.
3. **The login user is `vscode` with UID 1000, and the image starts as root.** The label
   `devcontainer.metadata` selects the user for a dev container only.
   - Rejected: `USER vscode`. The `container:` of a GitHub job must write to folders of root.
4. **One failed image stops the publish of all images.** All images of a release then have one version.
   - Rejected: a separate chain of jobs for each image. The pull request tests each image first, so a failure
     of one image only in the release is rare.
5. **The size limit is a fixed number, and only a pull request fails on it.** A new package that makes the image
   much larger must change the number in the same pull request. A package of sid that grows must not stop a
   release.
