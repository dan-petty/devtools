# Tasks

## 1. Same layers in each build

Kind: behavior. Changes: `test/lib.sh`, `test/base.sh`, `test/rust.sh`, `test/java.sh`, `Dockerfile`.

- [x] 1.1 Test that the images have no machine ID, that `ssh-agent` has its group bit, and that a second
  compilation of pre-commit gives the same bytes.
  - Verification: `$ shellcheck -x test/lib.sh test/base.sh test/rust.sh test/java.sh`
- [x] 1.2 Name the two systemd-standalone packages in the apt step of `base`.
  - Verification: `$ hadolint Dockerfile`
- [x] 1.3 Compile the Python tools with one process for each tool.
  - Verification: `$ hadolint Dockerfile`

## 2. Documents

Kind: documents. Changes: `README.md`.

- [x] 2.1 Say that the stack images have no machine ID, and how the bytecode of a tool is made.
  - Verification: `$ grep -c "no machine ID" README.md`
