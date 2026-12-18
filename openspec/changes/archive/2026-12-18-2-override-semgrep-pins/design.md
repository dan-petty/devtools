# Design

## Decisions

- **Override the pins with `uv pip compile --override`.**: The pins are in the requirements of semgrep, so no bump of semgrep removes them. An override file replaces them at compile time and stays in the lock header, so Renovate repeats the same command.
- **Limit mcp to `<2`.**: The mcp package serves only the `semgrep mcp` command. The range keeps the major version that semgrep is built for.
- **Delete the ignores.**: With the fixed versions locked, no finding remains, and osv-scanner fails on an unused ignore.

## Rejected alternatives

- **Renew the ignores again.**: The exception passed the 14-day limit of the rule "A Finding with No Fix", and the same renewal comes back for each new advisory.
- **Wait for semgrep/semgrep#12057.**: The release that allows the fix is not known. The override ends the wait, and one line of the file is removed when semgrep allows the fixed versions.
