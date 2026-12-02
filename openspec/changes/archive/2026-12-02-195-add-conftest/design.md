# Design

## Decisions

- **Install conftest with mise.**: Debian sid has no current conftest, and each other binary tool of this image comes from `mise.lock` with a checksum.
- **Use the version 0.71.1.**: It is the last stable release, and it is two months old.
- **Run `conftest --version` as the only smoke check.**: Each other tool of the image runs its version command, and a check of a policy belongs to the repository that holds the policy.

## Rejected alternatives

- **Kyverno CLI.**: It needs Kyverno policy resources, and the owner asked for a tool for a policy on any YAML.
- **A script that downloads conftest in a layer of the `Dockerfile`.**: `mise install --locked` already downloads each tool and checks its checksum.

## Security

mise checks the checksum of each archive that `mise.lock` names, and the provenance of conftest is `github-attestations`.
