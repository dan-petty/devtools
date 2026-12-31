## ADDED Requirements

### Requirement: The SSH agent keeps its protection

The image SHALL have the group bit on `/usr/bin/ssh-agent` that Debian gives it.

#### Scenario: The test reads the mode of the agent

- **WHEN** `test/base.sh` runs in the image
- **THEN** `test -g /usr/bin/ssh-agent` exits 0
