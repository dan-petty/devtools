# Tasks

## 1. Override the semgrep pins

Kind: other.

- [x] 1.1 Add `python/semgrep.override.txt` and compile `python/semgrep.txt` with `--override`
- [x] 1.2 Delete the 6 expired ignores of `python/osv-scanner.toml`
  - Verification: `$ osv-scanner scan source --lockfile requirements.txt:python/semgrep.txt` exits 0
