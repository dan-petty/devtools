# Proposal: #487

## Why
dan-petty/resume builds its PDF and its Markdown page with RenderCV 2.8 (`make resume`). The image holds no RenderCV (#487), so a workflow of that repository cannot run the build: a workflow installs no package, and each tool comes from this image.

## What Changes
- `python/rendercv.in` pins `rendercv[full]==2.8`, and `python/rendercv.txt` holds the hashed requirements.
- The stage `python-tools` of the `Dockerfile` builds the environment `rendercv` on Python 3.15, and the image links `rendercv` into `/usr/local/bin`.
- `test/tools.sh` runs `rendercv --version`.
- The osv-scanner step of `.github/actions/test-image/action.yml` scans `python/rendercv.txt`.
- `README.md` names `rendercv` in the list of the Python tools.

## Capabilities
- New: `image-rendercv`.

## Impact
The image grows by the environment of RenderCV, 223 MB: 27 packages in the hashed file (26 on Linux), with the Typst compiler and the fonts of `rendercv-fonts` as wheels. The first render of a container downloads one Typst package, `fontawesome` 0.6.0, from `packages.typst.org`. No file of this repository pins the hash of that package. Renovate proposes each new release through its manager `pip-compile`, which reads each `python/*.txt` file. The change fits one pull request.

## Feasibility
- `uv pip compile --universal --generate-hashes --python-version=3.15 rendercv.in` resolves 27 packages (uv of the devtools image).
- `uv pip sync --require-hashes` with `UV_NO_BUILD=1` on `/usr/bin/python3.15` exits 0, and `rendercv --version` prints `RenderCV v2.8`.
- `rendercv render resume.yaml` writes the PDF of dan-petty/resume. The compiler and the fonts come from the wheels.
- A render needs the network when the Typst cache is empty: `unshare -rn rendercv render resume.yaml` with an empty `XDG_CACHE_HOME` exits with `TypstError: failed to download package (https://packages.typst.org/preview/fontawesome-0.6.0.tar.gz ...)`. `rendercv/renderer/rendercv_typst/lib.typ` of the wheel imports `@preview/fontawesome:0.6.0`, and the Typst compiler downloads that package into `typst/packages` of the cache folder of the user. With that cache filled, the same command writes the PDF with no network.

## Existing Tool Considered
RenderCV (MIT) is the tool, and uv installs it as it installs each other Python tool of the image. The change adds no code and deletes none.
