# Tasks

## 1. Start from the slim variant

Kind: manifests. Changes: `Dockerfile`, `README.md`.

- [x] 1.1 Change the `FROM` line of the Debian image.
  - Verification: `$ hadolint Dockerfile`
- [x] 1.2 Say in the README what the image leaves out.
  - Verification: `$ grep -c "sid-slim" README.md`
