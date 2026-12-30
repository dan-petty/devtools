# Proposal: #650

## Why

Each release makes a consumer download almost the full image again (#650). Release 1.20.11 changed
one Python tool of 22 MB, and 2,441 MB of the 2,494 MB of compressed layers on linux/amd64 got a new
digest. The push job builds with no cache, so each build writes new file times, and a layer digest
includes the file times. New images for single languages would multiply this cost.

## What Changes

- The `Dockerfile` has a constant `SOURCE_DATE_EPOCH`, and the push job gives BuildKit the output option
  `rewrite-timestamp=true`, so a layer with the same content keeps its digest.
- The apt step and the step of the Python tools get `SOURCE_DATE_EPOCH`, so Python writes bytecode
  that it validates by hash. The new file times would make bytecode stale that Python validates by
  file time. An import does not obey `SOURCE_DATE_EPOCH`, so the apt step also sets
  `PYTHONDONTWRITEBYTECODE`.
- The apt step removes its logs, the cache of `ldconfig` and the machine ID. The last step makes the
  machine ID again, because `dbus-launch` reports an error without one.
- The commands of `mise.toml` go to 5 layers, and each Python tool goes to a layer of its own. Each
  command keeps its path.
- `test/layer-reuse.sh` writes the size of the layers that the previous image has already to the job
  summary of the verify job, report-only.
- `test/tools.sh` fails when the image holds bytecode that Python validates by file time, or no
  machine ID.
- The apt step keeps no cache and no dated snapshot, so each release has the newest security fixes of
  sid.
- Fits in one pull request.

## Capabilities

### New Capabilities

- `image-layer-reuse`: what a consumer of one release downloads for the next one.

### Modified Capabilities

None.

## Impact

- Code: `Dockerfile`, `.github/workflows/image.yml`, `test/tools.sh`, `test/layer-reuse.sh`,
  `README.md`.
- Image: the same commands at the same paths, in 22 layers and not 12. The `created` field of the
  image is always 2026-01-01. The label `org.opencontainers.image.created` keeps the build time.
- Consumers: no change of a `FROM` or a `COPY --from` line.

## Feasibility

Confirmed on 2026-12-30:

- `skopeo inspect` of 1.20.9, 1.20.10 and 1.20.11: each update keeps 53 MB of 2,494 MB.
- BuildKit 0.35.2 with `rewrite-timestamp=true` builds one `COPY` two times with the same layer digest when
  the `Dockerfile` has the global `ARG SOURCE_DATE_EPOCH`. With no such `ARG`, the two digests are different,
  and BuildKit writes a warning only.
- Two installs of `python/commitizen.txt` with no cache, in two new containers of devtools 1.20.0:
  424 of 1,009 files are different, and each one is a bytecode file. With `SOURCE_DATE_EPOCH` set, no
  file is different, and each bytecode file has the flag for the validation by hash.
- Two runs of the full apt step with no cache, in two new containers of the same sid image: 64,065
  files and all links are the same.
- An install of `yamllint` and `python3-yaml` writes 714 bytecode files, and Python validates 5 of them
  by file time. With `PYTHONDONTWRITEBYTECODE=1`, it writes the same 714 files and validates each one
  by hash.
- `dbus-launch` reports `D-Bus library appears to be incorrectly set up` with no machine ID, and
  reports nothing after `dbus-uuidgen --ensure`.

## Existing Tool Considered

BuildKit has this function (`SOURCE_DATE_EPOCH` and `rewrite-timestamp`), and Python has the
validation of bytecode by hash. The change builds one script of 43 lines for the report, with
`docker buildx imagetools` and `jq`. It deletes no internal code.
