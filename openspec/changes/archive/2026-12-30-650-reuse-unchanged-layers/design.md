# Design

## Context

See the proposal's Why. The push job builds each release with no cache, on a new runner. The stages
`mise-tools`, `python-tools` and `npm-tools` make their files again in each build, and the last stage
copies them.

## Goals / Non-Goals

Goals: a layer whose content does not change keeps its digest; an update of one tool changes the
layer of its group only; each release keeps the newest packages of sid.

Non-Goals:

- No smaller image. The layers hold the same files as before.
- No split of `npm/`. Its tools share one `node_modules` folder and one lock file, so an update of
  one Node tool still changes that layer (552 MB compressed at most).
- No limit on the size of the changed layers. A base image or many apt packages can change with good
  reason, so the report does not fail the job.

## Decisions

1. **`SOURCE_DATE_EPOCH` is a constant, 2026-01-01.** BuildKit sets each file time that is newer than
   this value to the value.
   - Rejected: the time of the release commit, which is the usual value. It is different in each
     release, so each layer would get a new digest again.
   - Rejected: a second copy of the constant in the workflow. The daily rebuild runs the workflow of `main`
     on the `Dockerfile` of the newest release, so the two could be different.
   - Rejected: 0. The ZIP format cannot store a time before 1980, and the tools of the image can
     pack files of the image.
2. **Python validates its bytecode by hash.** `py_compile` selects this form when
   `SOURCE_DATE_EPOCH` is set, for the packages of apt and for uv. An import in a package script does
   not use `py_compile`, so `PYTHONDONTWRITEBYTECODE` stops its bytecode. The package scripts still
   compile each module.
   - Rejected: no bytecode in the image. Each start of a Python tool would then compile its modules,
     because a consumer that is not root cannot write them.
3. **The apt step runs again for each release, with no cache.** Its layer changes only when a package
   changes.
   - Rejected: a dated snapshot of Debian or a registry cache. Each one makes the layer more stable
     and makes the security fixes late. OpenSSH 10.7p2-1 came to sid on 2026-12-29 at 21:04 UTC, and
     the image of 2026-12-30 06:51 UTC has it.
4. **5 layers for the commands of `mise.toml`, one for each kind of work.** The `case` of the copy
   loop names the group of a command, and a command with no group goes to `development`.
   - Rejected: one layer for each command. It adds 38 layers, and a consumer image has at most 127.
5. **The machine ID is in the last small layer.** It is random in each build.
   - Rejected: no machine ID in the image. `dbus-launch` reports an error then, and a
     consumer that is not root cannot make the ID.
