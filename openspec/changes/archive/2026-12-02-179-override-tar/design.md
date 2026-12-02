# Design

## Decisions

- **Override `tar` to exactly 8.0.4.**: It is the release that dan-petty/devops-cli uses, and it is outside the range of the advisory (fixed in 8.0.0).

## Rejected alternatives

- **Wait for `@fission-ai/openspec`.**: `skills` asks for `^7.5.22`, and the gate fails each pull request until the fix.
- **Add a dated ignore for the lock file.**: A released fix exists, so the rule "A Finding with No Fix" does not apply.
