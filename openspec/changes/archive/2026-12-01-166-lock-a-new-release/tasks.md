# Tasks

## 1. mise locks a new release

Kind: other.

- [x] 1.1 Set `minimum_release_age = "0s"` in `mise.toml`, with the reason in a comment
  - Verification: `$ bash test/manifests.sh` exits 0
  - Verification: manual check: set a pin to a `v` form of a release that is less than 24 hours old, and run `mise lock <tool>`. It writes the new entry

## Workflow follow-up

- Pending a person or an agent: after the merge, ask Renovate to rebase #156 (the rebase box, because the branch holds a merge commit), and see that its commit changes `mise.lock`.
