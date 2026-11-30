# Design

## Decisions

- **The registry short name of mise.** `polaris` resolves to the aqua backend, which verifies the cosign signature of the release.
- **One change replaces the tool.** The image holds no unused command.

## Rejected alternatives

- **Ship Popeye and Polaris together.** The image would hold a tool that nothing starts after dan-petty/devops-cli#7872, and a second pull request would have to remove it.
