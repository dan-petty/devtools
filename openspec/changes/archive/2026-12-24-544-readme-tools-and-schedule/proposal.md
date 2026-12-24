# Proposal: #544

## Why

`README.md` does not help a new reader to decide if the image is useful, and some of its facts are old (#544). The opening names no tool, and the page has no command to try the image. The examples pin release 1.0.0, whose tags do not move again. `README.md` and `SECURITY.md` name a daily rebuild, but the schedule of `image.yml` is weekly.

## What Changes

- The opening of `README.md` says what the image is and for whom. It names some of the tools, links to the files that hold the full lists, and gives one `docker run` command.
- The three examples of "Use the image" use `X.Y.Z` and link to the latest release. The table of "Versions" keeps `1.0.0`, because it shows the forms of the tags.
- `README.md` and `SECURITY.md` name the weekly rebuild, each Monday at 04:17 UTC.
- Each heading keeps its name, so a link to a heading still works.
- The change alters no behavior that a consumer observes, so it has no spec delta and sets `skip_specs: true`.
- The change fits one pull request.

## Capabilities

None. No spec changes.

## Impact

- A reader sees the content of the image and a command to try it before the details.

## Feasibility

- `.github/workflows/image.yml` has one schedule: `cron: "17 4 * * 1"`.
- Each tool that the opening names is in `mise.toml`, in `python/ansible-lint.in` or in the apt step of the `Dockerfile`.
- `mise.lock`, the lock files of `python/` and `npm/package-lock.json` hold a checksum of each tool. The apt packages have no pin.

## Existing Tool Considered

release-please can write the version into the examples with `extra-files`. A placeholder with a link needs no such setting, and the reader also needs the digest of the release. The change builds no code and deletes no internal code.
