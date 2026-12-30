# image-pdf-tools Specification

## Purpose

The commands of the devtools image that read and change a PDF file, for a person or a coding agent in the
dev container of dan-petty/devops-cli.

## Requirements

### Requirement: The image reads and changes PDF files

The image SHALL hold the commands of the Debian packages `poppler-utils` and `qpdf` on `PATH`.

#### Scenario: The tool test reads a PDF with no network

- **WHEN** `test/tools.Dockerfile` runs `test/tools.sh` in the built image with no network
- **THEN** `pdftotext` prints the name of the rendered CV, `pdftoppm` writes an image of its page,
  `qpdf --check` exits 0, and the script exits 0
