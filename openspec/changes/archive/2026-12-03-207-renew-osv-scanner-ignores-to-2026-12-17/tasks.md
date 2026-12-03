# Tasks

## 1. Renew the osv-scanner ignores

Kind: other.

- [x] 1.1 Bump semgrep to 1.188.0 in `python/semgrep.in`, compile `python/semgrep.txt` and delete the 2 ignores of opentelemetry-api
- [x] 1.2 Set `effectiveUntil = 2026-12-17T00:00:00Z` on the 6 ignores of `python/osv-scanner.toml`
  - Verification: `$ osv-scanner scan source --lockfile requirements.txt:python/copier.txt --lockfile requirements.txt:python/pre-commit.txt --lockfile requirements.txt:python/semgrep.txt --lockfile requirements.txt:python/ansible-lint.txt` exits 0
