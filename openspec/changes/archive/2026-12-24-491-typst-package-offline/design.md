# Design: #491

The compiler of RenderCV 2.8 finds a package in two places. The first is `package_path`, a temporary folder that RenderCV makes for its own package `rendercv`. The second is `typst/packages` below `XDG_CACHE_HOME`, or below `~/.cache` when the variable is not set. So the image holds `fontawesome` in a folder with the second layout, and a render points `XDG_CACHE_HOME` at `/usr/local/share/rendercv-cache`. RenderCV also keeps the result of its version check below `XDG_CACHE_HOME`, and ignores the error when the user cannot write there.

The version of the package is a fact of the RenderCV release, so Renovate does not update it. A RenderCV release that imports a different version fails the render of `test/tools.sh`. A RenderCV release that holds the package in its wheel needs no stage and no variable, and then a render with an empty `XDG_CACHE_HOME` works too.

## Rejected alternatives

- **`TYPST_PACKAGE_CACHE_PATH` in the `ENV` block of the image.** Rejected: only the Typst command line reads it. RenderCV uses the Python package `typst`, and the render fails with the variable set.
- **`XDG_CACHE_HOME` in the `ENV` block of the image.** Rejected: each other tool of the image would use a folder of root as its cache.
- **A wrapper script, or a changed copy of RenderCV, that sets the folder.** Rejected: #491 asks for a way with no wrapper script, and a changed copy does not match the hash of the wheel.
- **Wait for the RenderCV release that holds the package.** Rejected: on 2026-12-24 no release has followed 2.8 of 2026-03-21, and until one does, each render downloads the package with no pinned hash.
- **RenderCV from the commit `c917f3a`.** Rejected: `UV_NO_BUILD=1` refuses to build a package from source.
- **`ADD --unpack` with no `tar` step.** Rejected: buildah 1.43.6, which `podman build` uses, refuses the flag. The stage must build with podman too.
