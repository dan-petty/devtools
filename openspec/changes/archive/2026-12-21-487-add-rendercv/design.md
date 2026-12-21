# Design: #487

RenderCV joins the loop of the stage `python-tools`, as `check-jsonschema` did. The extra `full` holds the Python package `typst`, which carries the Typst compiler as a wheel, so the image needs no Typst program from mise. The environment uses Python 3.15, because each package of the hashed file has a wheel for it and `UV_NO_BUILD=1` holds.

## Rejected alternatives

- **`uvx rendercv` in the workflow of dan-petty/resume.** Rejected: a workflow installs no package, and each tool comes from this image (owner rule of 2026-12-02). `uvx` also installs with no hash check.
- **Typst from mise and RenderCV with no extra.** Rejected: RenderCV calls the compiler through the Python package `typst` and has no setting for an outside program. `rendercv render` with no extra `full` stops and asks for the extra.
- **The Typst package `fontawesome` in the image.** Rejected for this item: RenderCV passes its own temporary folder as `package_path` (`get_package_path()` in `rendercv/renderer/pdf_png.py`) and passes no `package_cache_path`. So the compiler reads only `typst/packages` below `XDG_CACHE_HOME` or below `HOME/.cache`. GitHub Actions sets `HOME` of a container job to `/github/home`, so a folder of the image is found only with a wrapper script or with `XDG_CACHE_HOME` for each tool of the image. RenderCV 2.8 is the latest release and has no setting for this.

