# Design

## Context

See the proposal's Why. The matrix of the image jobs takes one more image as one more entry.

## Goals / Non-Goals

Goals: one image for a Python back end and a web front end; a small download for a computer with the Python image.

Non-Goals:

- No JDK and no Rust. Each one has its own image.
- No pnpm and no yarn. A project pins its package manager.

## Decisions

1. **Node comes from the Docker official image.** This table has the security releases of 2026 for the LTS lines, and
   the days between the release of Node and its arrival in each source. The data comes from the index of nodejs.org,
   the history of docker-library/official-images and the changelog of Debian.

   | Release | Date | Docker official image `node` | sid |
   | --- | --- | --- | --- |
   | 24.13.0 | 12 January | 2 | no release |
   | 24.14.1 | 24 March | 1 | no release |
   | 24.17.0 and 26.3.1 | 17 June | 1 | 1 (only 24) |
   | 24.18.1 and 26.5.1 | 28 July | 2 | no release |
   | 24.22.1 | 20 October | 1 | 7 |
   | 26.12.1 | 21 October | 0 | no release |
   | 24.22.3 and 26.13.1 | 10 November | 1 | 8 (only 24) |
   | 24.24.0 and 26.15.0 | 7 December | 2 | 4 (only 24) |

   - Cost: the scan of the Debian packages does not read this Node. A fix arrives as a new version from Renovate.
   - Rejected: `nodejs` and `npm` of sid. They are on the older LTS line and install 385 packages with 307 MB.
2. **The image has no headers of Node.** node-gyp downloads the headers of the Node version that runs it, so headers in
   the image have no use, and a variable that names them would give a project with a different Node the wrong ones.
3. **The test asks for an LTS line, not for a number.** Renovate can propose a new major version. The test then stops a
   version with no LTS line, and an update to the next LTS line needs no change of the test.
