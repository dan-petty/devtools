# Design

## Context

See the proposal's Why. RenderCV and Typst make PDF files in the image. No tool reads or changes one.

## Goals / Non-Goals

Goals: read the text, the pages, the images and the metadata of a PDF; merge, split, rotate, encrypt and
repair a PDF.

Non-Goals: no OCR, and no conversion of other formats to PDF.

## Decisions

1. **Both packages come from apt.** Sid has the newest version of each, which is the rule of `README.md`
   for apt.
2. **poppler-utils reads and qpdf changes.**
   - Rejected: only poppler-utils. It splits and joins files, but it does not rotate, encrypt or repair one.
   - Rejected: mupdf-tools. It overlaps both, and the PDF reader of Claude Code needs `pdftoppm`.
3. **The test reads a real PDF.** RenderCV renders one in the test already, so the test needs no new file.
