# Design

## Context

See the proposal's Why. The apt step runs `apt-get upgrade` from sid in each build, on top of the pinned
Debian image.

## Goals / Non-Goals

Goals: a smaller image with the same packages.

Non-Goals: no change of the source or the speed of the security fixes. The packages come from sid as before.

## Decisions

1. **Start from `debian:sid-slim`.** Its file `/etc/dpkg/dpkg.cfg.d/docker` makes `dpkg` leave out the
   manuals, the documents and the translations of each package. It keeps the copyright files.
   - Rejected: delete the folders in the apt step. The files of the Debian image stay in its layer, and each
     later install needs the same step.
   - Rejected: Debian stable slim. The owner rejected stable on 2026-12-30, because sid gets the security
     fixes earlier.
