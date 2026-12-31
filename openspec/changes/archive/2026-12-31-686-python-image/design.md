# Design

## Context

See the proposal's Why. The matrix of the image jobs takes one more image as one more entry.

## Goals / Non-Goals

Goals: the usual steps of a Python project work with no `apt-get`; security fixes come from sid.

Non-Goals:

- No ruff, no type checker and no pytest. The lock file of a project pins them.
- No second Python version. uv downloads the version that `.python-version` names.

## Decisions

1. **`python3` and `python` are links to `python3.15` in `/usr/local/bin`.**
   - Rejected: the packages `python3` and `python-is-python3`. On 2026-12-31 they install Python 3.14 as a second
     Python, and `python3` is then 3.14.
   - Rejected: links in `/usr/bin`. A later `apt-get install python3` writes to the same path.
2. **The compilers have a stage of their own.** With one step for the compilers and the headers, a consumer of the
   Python and the Rust image downloads the compilers twice.
   - Rejected: the compilers in `base`. They add 335 MB, and most consumers of `base` do not need them.
3. **Python comes from sid.** It is the Python of `base`, and the scan of the Debian packages reads it.
