# Tasks

## 1. Renew the osv-scanner ignores

Kind: other.

- [x] 1.1 Set `effectiveUntil = 2026-12-03T00:00:00Z` on the 8 ignores of `python/osv-scanner.toml`
  - Verification: `$ osv-scanner scan source --lockfile requirements.txt:python/copier.txt --lockfile requirements.txt:python/pre-commit.txt --lockfile requirements.txt:python/semgrep.txt --lockfile requirements.txt:python/ansible-lint.txt` exits 0
