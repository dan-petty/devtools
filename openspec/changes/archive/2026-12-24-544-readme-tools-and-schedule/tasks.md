# Tasks

## 1. Correct the public documents

Kind: documents. Changes: `README.md`, `SECURITY.md`.

- [x] 1.1 Write the opening of `README.md` with some of the tools, the files of the full lists and one command.
  - Verification: `$ grep -c 'docker run --rm -it ghcr.io/dan-petty/devtools:latest zsh' README.md` prints `1`
- [x] 1.2 Use `X.Y.Z` in the three examples and link to the latest release.
  - Verification: `$ grep -c 'devtools:X.Y.Z' README.md` prints `3`
- [x] 1.3 Name the weekly schedule of `image.yml` in the two documents.
  - Verification: `$ grep -ciE 'daily|each day' README.md SECURITY.md` prints `README.md:0` and `SECURITY.md:0`
