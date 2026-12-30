# Proposal: #659

## Why

The dev container of devops-cli cannot read or change a PDF file (#659). The image has no `pdftotext`,
`pdftoppm`, `pdfinfo` or `qpdf`. Coding agents need them also: the PDF reader of Claude Code calls
`pdftoppm`.

## What Changes

- The apt step installs `poppler-utils` and `qpdf`.
- `test/tools.sh` reads the PDF that it renders with RenderCV: its text, an image of its page, and its
  structure.
- `README.md` names the commands.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-pdf-tools`: the commands of the image that read and change a PDF file.

### Modified Capabilities

None.

## Impact

- Code: `Dockerfile`, `test/tools.sh`, `README.md`.
- Image: 17 MB more disk space, 8 packages.

## Feasibility

Confirmed on 2026-12-30 in devtools 1.20.0: apt installs poppler-utils 26.11.0-3 and qpdf 12.4.4-1 from
sid, and the new block of `test/tools.sh` passes with them.

## Existing Tool Considered

poppler-utils and qpdf have this function, and sid holds their newest versions. ocrmypdf and tesseract
add OCR, which only a scanned file needs. The change deletes no internal code.
