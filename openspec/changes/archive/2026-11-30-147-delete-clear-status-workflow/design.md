# Design

## Decisions

- **Delete the workflow although the Service can halt, as in dan-petty/devops-cli#7911 and dan-petty/devops-cli#7925.** A halt delays the removal. It does not end it:
  - The clear reads each closed issue, not events. After a person clears the halt, the rounds remove each label that a closed issue got or kept during the halt, as they did for #4.
  - A halt stops each round of the Service, so no round reads the labels during the halt. The Status sweep skips a closed issue, and `devops roadmap claim` refuses one.
  - A person can remove a label by hand, or revert the change. A reverted workflow acts only on an issue that closes after the revert.
  - `dan-petty/devops-cli`, `dan-petty/infra`, `dan-petty/vibes` and `dan-petty/devcontainer-features` hold no such workflow, and the Service removes the labels of their closed issues.
- **Accept the delay of the removal.** dan-petty/devops-cli#7944 and dan-petty/devops-cli#7945 are the issues for its source. This repository gets no code for it.

## Rejected alternatives

- **Keep the workflow until the Service cannot halt.** No fix gives that state: a refused identity halts the Service by design (`docs/CLUSTER.md` of `dan-petty/devops-cli`). The fixes of dan-petty/devops-cli#7911 and dan-petty/devops-cli#7925 lower the chance of a halt, and they do not change what removes the labels during one.
- **Wait for dan-petty/devops-cli#7944 and dan-petty/devops-cli#7945.** The delay was less than 1 hour in each of the three cases of the proposal, and the Service removed each label.
- **Keep the workflow as a second remover.** Two writers do one task, and each closed issue starts one more job on a runner.
- **Add a schedule or a script to this repository for the time of a halt.** It is a second remover again, with new code.
