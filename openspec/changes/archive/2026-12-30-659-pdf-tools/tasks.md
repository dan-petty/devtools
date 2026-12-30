# Tasks

## 1. Add the PDF tools

Kind: manifests. Changes: `Dockerfile`, `test/tools.sh`, `README.md`.

- [x] 1.1 Add `poppler-utils` and `qpdf` to the apt step.
  - Verification: `$ hadolint Dockerfile`
- [x] 1.2 Read the PDF of the RenderCV test with `pdftotext`, `pdftoppm` and `qpdf`.
  - Verification: `$ shellcheck test/tools.sh`
- [x] 1.3 Name the commands in the README.
  - Verification: `$ grep -c pdftotext README.md`
