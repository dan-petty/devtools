# Design

## Decisions

- **Renew the 6 ignores to 2026-12-17, 14 days ahead.**: The owner decided this on 2026-12-03. A longer ignore is the decision of the owner, and the owner names the date.
- **Bump semgrep to 1.188.0 and delete the 2 ignores of opentelemetry-api.**: A released version holds the fix, and the rule says to bump the pin and not to ignore the finding. The lock file now holds opentelemetry-api 1.45.3.

## Rejected alternatives

- **Bump semgrep to drop all the ignores (#2).**: semgrep 1.188.0, the newest release, still requires mcp==1.29.0 and wcmatch~=8.3, so a bump keeps the same locked versions of these 2 packages.
- **Pin the fixed versions of mcp and wcmatch over the requirements of semgrep.**: `pip` refuses a lock file that breaks `mcp==1.29.0` and `wcmatch~=8.3`, and semgrep is not tested with those versions.
- **Remove the ignores.**: The gate then fails every pull request for findings that no change of this repository can fix.
