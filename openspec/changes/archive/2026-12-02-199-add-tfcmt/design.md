# Design

## Decisions

- **Install tfcmt with mise and the aqua backend.**: Debian sid has no tfcmt, and each other binary tool of this image comes from `mise.lock` with a checksum. The registry has no short name, and the aqua backend is the one that the registry lists for tfcmt.
- **Use the version 4.14.21.**: It is the last stable release, and the issue asks for 4.14.21 or newer.
- **Run `tfcmt --version` as the only smoke check.**: Each other tool of the image runs its version command, and a check of a plan belongs to the repository that posts it.

## Rejected alternatives

- **The github backend.**: The registry lists the aqua backend for tfcmt, and the aqua backend reads the name of the archive of each platform from the package.
- **A step in the workflow that downloads tfcmt.**: This is what the issue removes. It needs a checksum that a person keeps by hand.

## Security

mise checks the checksum of each archive that `mise.lock` names, and the provenance of tfcmt is `github-attestations`.
