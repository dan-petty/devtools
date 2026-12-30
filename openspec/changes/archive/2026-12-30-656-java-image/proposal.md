# Proposal: #656

## Why

No image of this repository holds a JDK (#656). A Java or Kotlin project thus has no dev container, and its CI
installs the JDK in each job.

## What Changes

- The new stage `java` of the `Dockerfile` makes the image `ghcr.io/dan-petty/devtools/java` on top of
  `base`, with the JDK 25 (LTS) of Debian sid.
- The test, push, verify and publish jobs run for the image too.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-java`: the contents and the use of the image `devtools/java`.

### Modified Capabilities

None.

## Impact

- Code: `Dockerfile`, `.github/workflows/image.yml`, `test/java.sh`, `README.md`.
- Registry: one new package. A package that a workflow creates gets the visibility of its repository.

## Feasibility

Confirmed on 2026-12-30 on the published image `devtools/base` 1.22.1:

- `openjdk-25-jdk-headless` 25.0.6~6ea-1 of sid compiles, packs and runs a class with no network, as root and
  as `vscode`.
- Two builds with no cache give the JDK layer the same digest. Only the certificate store is different.

## Existing Tool Considered

`mcr.microsoft.com/devcontainers/java` is maintained, but it is on Debian stable and does not hold the pinned
tools of this repository. The change installs one package of Debian and uses the build, test and publish steps
that the repository has. It writes no installer code, builds one test script of 39 lines, and deletes no
internal code.
