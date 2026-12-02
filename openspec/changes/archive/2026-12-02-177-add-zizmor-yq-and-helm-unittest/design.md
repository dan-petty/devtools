# Design

## Decisions

- **The registry names for yq and zizmor, the github backend for helm-unittest.** The mise registry has the short names `yq` and `zizmor`. It has no short name for helm-unittest, so `mise.toml` names it with the github backend, as for gh-dash, tuicr and weaver. The versions are those of dan-petty/github-workflows, so a workflow gets the same tool version in the image as it got from its own `mise.toml`.
- **The command `untt`.** The helm-unittest release is a Helm plugin folder with the binary `untt`. dan-petty/github-workflows runs `untt` and not `helm unittest`, so the image needs the binary on `PATH` and no Helm plugin. `test/manifests.sh` maps the tool to its command, as it does for `opentofu` and `argo-rollouts`.
- **`untt --help` in the tool test.** `untt` has no version option and no version command, so `--help` shows that the binary starts.

- **apt for yamllint.** The README rule is apt where sid is current, and sid has yamllint 1.38.0.
- **`node` stays the apt package.** dan-petty/github-workflows installs node 26.13.1 with mise, but it uses node only to run `npm ci` for `renovate-config-validator` and the release-please schemas. renovate 45.6.3 requires node `^24.22.3 || ^26.13.1`, and sid has nodejs 24.22.3, so the image needs no change.

## Rejected alternatives

- **apt packages.** Debian sid has no zizmor and no helm-unittest, and its `yq` is a different tool (Python yq 4.4.5).
- **A Helm plugin install (`helm plugin install`).** It needs the network at the first start, and the workflows call `untt` directly.
- **Take zizmor from its official image in the workflows.** The workflows run in this image, so each tool belongs in it.
