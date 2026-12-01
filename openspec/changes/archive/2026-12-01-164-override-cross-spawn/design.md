# Design

## Decisions

- **Override `cross-spawn` to exactly 7.1.2.**: It is the newest release of the major version that `@fission-ai/openspec` names, and it holds the fixes of 7.1.0 and 7.1.1. dan-petty/devops-cli uses the same release.

## Rejected alternatives

- **Override to 7.1.0, the first release outside the range of GHSA-ghv9-86vm-4v8m.**: The release notes of 7.1.1 name a second command injection flaw in 7.1.0.
- **Override to 8.0.0.**: A new major version under a parent that pins 7.0.6 adds a risk that the fix does not need.
- **Wait for `@fission-ai/openspec`.**: 2.2.0 pins 7.0.6 exactly, and the gate fails each pull request until the fix.
- **Add a dated ignore for the lock file.**: A released fix exists, so the rule "A Finding with No Fix" does not apply.
