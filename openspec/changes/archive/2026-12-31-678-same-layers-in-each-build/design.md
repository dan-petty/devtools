# Design

## Context

See the proposal's Why. The push job builds each image in a job of its own with no cache, so each image has its
own build of the stage `base`.

## Goals / Non-Goals

Goals: two builds of `base` with the same packages give the same layers.

Non-Goals: no machine ID in `devtools`. `dbus-launch` needs one, and the ID is in the last small layer of that
image.

## Decisions

1. **Do not install `systemd` in `base`.** No init system runs in these containers, and the package brings 22 MB.
   - Rejected: delete `/etc/machine-id` in the apt step. It removes the difference, but keeps the 22 MB.
2. **Install `systemd-standalone-tmpfiles` too.** The installation of `openssh-client` uses the command
   `systemd-tmpfiles`, if it is there, to set the group bit of `/usr/bin/ssh-agent`.
   - Rejected: install only `systemd-standalone-sysusers`. `ssh-agent` then loses the bit, and no error shows.
3. **Compile with `python -m compileall`, one process for each tool.**
   - Rejected: uv with one worker. Its order is that of the file system, which can be different in each build.
   - Rejected: a constant `PYTHONHASHSEED`. 120 compilations of the file alone, with three values, gave the
     same bytes, so the hash seed is not the cause.
