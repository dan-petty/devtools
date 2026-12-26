# Design

## Decisions

- **Install restic with mise.** The short name of the registry gives the aqua backend, `mise.lock` holds the checksums, and Renovate updates the version, as for each other binary tool.
- **Pin 0.20.0.** It is the last release, and the tests of dan-petty/devops-cli replay its exit codes and error texts.
- **Run `restic version` as the only check.** The contract test of the backup belongs to dan-petty/devops-cli.

## Rejected alternatives

- **The package of Debian sid.** sid has restic 0.20.0-1 (`qa.debian.org/madison.php`, 2026-12-26), so the rule of `README.md` for apt permits it. But the version of apt moves with each weekly rebuild and no pull request shows it. dan-petty/devops-cli reads the exit codes of restic, and its tests replay a record of one version. `README.md` names restic as the exception.
- **An install at the start of the dev container.** It needs the network at each new container, and a checksum that a person keeps by hand.

## Risks / Trade-offs

- The image grows by one binary: 39.1 MB for amd64 (13.7 MB with gzip) and 36.0 MB for arm64 (12.3 MB with gzip).
