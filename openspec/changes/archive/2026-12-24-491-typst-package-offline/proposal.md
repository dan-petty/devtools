# Proposal: #491

## Why

The template of RenderCV 2.8 imports the Typst package `fontawesome` 0.6.0, and the Typst compiler downloads it from `packages.typst.org` at the first render of each container (#491). With no network the render fails, and no file of this repository pins the hash of the package. A workflow installs no package, and each tool comes from this image.

## What Changes

- The stage `typst-packages` of the `Dockerfile` downloads the archive of `fontawesome` 0.6.0 with a pinned SHA-256, and the image holds the package below `/usr/local/share/rendercv-cache`.
- `test/tools.sh` renders one PDF with no network, an empty `HOME` and `XDG_CACHE_HOME` set to that folder.
- `README.md` names the folder, the variable that a render sets, and the steps to change the package.

## Capabilities

- Modified: `image-rendercv`.

## Impact

The image grows by 420 KB, the seven files of the package. A render that does not set `XDG_CACHE_HOME` works as before: it uses the cache of the user, and downloads the package when that cache is empty. A repository that renders in the image sets the variable for the step that renders. The change fits one pull request.

## Feasibility

- `rendercv render` of the requirements of `python/rendercv.txt` in `unshare -rn`, with an empty `HOME`: an empty `XDG_CACHE_HOME` gives `TypstError: failed to download package` and exit 1. `XDG_CACHE_HOME` set to a folder that holds `typst/packages/preview/fontawesome/0.6.0` gives a PDF and exit 0, also when the user cannot write the folder.
- The same command with an empty `XDG_CACHE_HOME`, and `TYPST_PACKAGE_CACHE_PATH` set to a folder with the package, fails with the same error. The binary of `typst` 0.15.2 does not hold that string: only the Typst command line reads the variable.
- `src/world.rs` of typst-py 0.15.2 falls back to `FsPackages::system_cache()` of typst-kit 0.15.1, which gives `$XDG_CACHE_HOME/typst/packages` or `~/.cache/typst/packages`.
- The files of `fontawesome-0.6.0.tar.gz` are equal to `packages/preview/fontawesome/0.6.0` of the repository `typst/packages`. `fontawesome` imports no other package.
- A build of the stage with a different SHA-256 stops at the `ADD` step.

## Existing Tool Considered

The Typst compiler has the package cache, and `ADD --checksum` of the Dockerfile checks the archive. The change adds no code of its own and deletes none. The main branch of RenderCV holds the package in its wheel since the commit `c917f3a` of 2026-03-21, but the newest release is 2.8, from before that commit.
