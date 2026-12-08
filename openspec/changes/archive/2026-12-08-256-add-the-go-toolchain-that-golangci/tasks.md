# Tasks

## 1. Pin the Go toolchain in mise

Kind: manifests. Reads: `mise.toml`, `mise.lock`, `test/manifests.sh`, `Dockerfile`. Changes: `mise.toml`, `mise.lock`.

- [x] 1.1 In `mise.toml`, add a two-line comment that names `go` as the command golangci-lint loads the packages of a module with, and `go = "1.27.4"` between `gitleaks = "8.30.1"` and `golangci-lint = "2.15.0"`. Widen the first line of the file, which says the file holds the tools that Debian sid does not have or has at an old version, so that it also names the Go toolchain, whose version must match the language version of the linter. Then run `mise lock --platform linux-x64,linux-arm64 go` with mise 2026.12.4: it adds one block to `mise.lock` (`[[tools.go]]`, `backend = "core:go"`, the URLs `https://dl.google.com/go/go1.27.4.linux-amd64.tar.gz` and `...linux-arm64.tar.gz` with their sha256) and changes no other line. Keep `lockfile_version = 4` and do not run `mise lock --upgrade`, which rewrites the whole file.
  - Verification: `$ mise install --locked go && mise exec -- go version` prints `go version go1.27.4 linux/amd64`

## 2. Copy the whole Go tree into the image

Kind: manifests. Reads: `Dockerfile`, `mise.toml`, `mise.lock`, `test/manifests.sh`. Changes: `Dockerfile`.

- [x] 2.1 In the copy loop of the `mise-tools` stage (`Dockerfile:35-39`), add `go` to the list between `gitleaks` and `golangci-lint`, rewrap the list to 4 lines of at most 100 characters, and replace the body of the loop with `case $command in \`, `go) cp -a "$(mise where go)" "/out/$command" ;; \`, `*) install -m 0755 "$(mise which "$command")" "/out/bin/$command" ;; \`, `esac || exit 1; \`. Add a sentence to the comment above the stage (`Dockerfile:16-22`): a tool whose command needs its whole install tree, as `go` does for its `GOROOT`, goes to `/out/<tool>`, and each other command is a real file in `/out/bin`.
  - Verification: `$ bash test/manifests.sh` prints `The copy loop of the Dockerfile names the 36 tools of mise.toml.`
- [x] 2.2 In the last stage, after `COPY --from=mise-tools /out/bin/ /usr/local/bin/` (`Dockerfile:156`), add `COPY --from=mise-tools /out/go/ /usr/local/go/` and, with a comment, `ENV PATH=/usr/local/go/bin:$PATH \` and `GOTOOLCHAIN=local`. Set no `GOROOT`: `go` finds it from its own path, and a global value would override the tree of a Go that a repository installs with its own `mise.toml`.
  - Verification: `$ docker buildx build --tag devtools:test --load . && docker run --rm --network=none devtools:test bash -c 'go version && command -v gofmt && go env GOTOOLCHAIN'` prints `go version go1.27.4 linux/amd64`, `/usr/local/go/bin/gofmt` and `local`

## 3. Prove the toolchain in the image test

Kind: test-only edits. Reads: `test/tools.sh`, `test/tools.Dockerfile`, `mise.toml`. Changes: `test/tools.sh`.

- [x] 3.1 In `test/tools.sh`, add `run go version` between `run gitleaks version` and `run golangci-lint --version`. After `run zizmor --version`, add the check that `command -v gofmt` prints `/usr/local/go/bin/gofmt`, the check that `go env GOTOOLCHAIN` prints `local` in the form of the `mise settings get` check of `test/tools.sh:138-144`, and the offline run: make a temporary module with `mktemp -d`, write a `go.mod` with `module example.com/one` and `go 1.21` and a `main.go` with one empty `main`, and run `GOPROXY=off GOCACHE=<module>/go-cache GOLANGCI_LINT_CACHE=<module>/lint-cache timeout --kill-after=5s 60s golangci-lint run --output.sarif.path=stdout` in it. Fail unless the run exits 0, prints exactly one line that starts with `{"version":"2.1.0"` (golangci-lint prints `0 issues.` after the SARIF document on stdout) and prints no `go command required`. Remove the temporary module at the end.
  - Verification: `$ docker buildx build --builder default --no-cache --output type=cacheonly --build-arg DEVTOOLS=devtools:test --file test/tools.Dockerfile test` exits 0 and its log holds `go version go1.27.4 linux/amd64`, `/usr/local/go/bin/gofmt`, `local` and one SARIF document

## 4. Document the Go toolchain

Kind: documents. Reads: `README.md`, `Dockerfile`, `mise.toml`. Changes: `README.md`.

- [x] 4.1 In `README.md`: after the `COPY --from=... /usr/local/bin/gh` example (`README.md:20-24`), say that the Go toolchain is the one tool of `mise.toml` whose command is not a file of `/usr/local/bin`, that its tree is `/usr/local/go` with `/usr/local/go/bin` first on `PATH`, and that a consumer copies the whole tree. In the paragraph on `mise.lock` and the copy loop (`README.md:89`), say that the loop copies the whole install tree of a tool whose command needs it, and that `GOTOOLCHAIN=local` keeps `go` to the toolchain of `mise.lock`. In the apt rule (`README.md:74`), say that a tool whose version must match another tool of the image, as `go` must match the language version of golangci-lint, comes from mise also where sid is current. In the mise bullet of "Change a tool" (`README.md:100`), say how the loop installs a tool that needs its whole tree.
  - Verification: `$ grep -n 'usr/local/go' README.md` prints the lines of the "copy one command" example, of the `mise.lock` paragraph and of the mise bullet

## 5. Record the image size in the pull request

Kind: other. Reads: `.github/workflows/image.yml`, `Dockerfile`. Changes: the body of the pull request.

- [x] 5.1 Build the image of `origin/main` in a worktree of that commit and the image of the change, and give both sizes in the body of the pull request with the growth and the bound of 7,000,000,000 bytes (`docs/CLUSTER.md:80` of dan-petty/devops-cli). The Go tree is 244,338,457 bytes on linux/amd64, so the growth is about that. When the growth does not fit the bound, stop, comment the evidence on #256 and change nothing here.
  - Verification: `$ docker history --human=false --format '{{.Size}}' devtools:test | awk '{ sum += $1 } END { print sum }'` prints the size of the image of the change. The growth over the image of `origin/main` is near the 244,338,457 bytes of the Go tree, and the pull request body gives both sizes

## Criteria

- Group 1: `mise.lock` pins the Go 1.27.4 archive for `linux-x64` and `linux-arm64` with its sha256, and `mise install --locked go` installs it.
- Group 2: The image holds the whole tree at `/usr/local/go`, `/usr/local/go/bin` comes first on `PATH`, and `GOTOOLCHAIN` is `local`.
- Group 3: `test/tools.sh` proves `go version`, `gofmt`, `GOTOOLCHAIN=local` and one offline golangci-lint run over a one-file module that prints one SARIF document and no `go command required`.
- Group 4: `README.md` names `/usr/local/go`, the `PATH` order and the copy of the tree, and no document calls the Go toolchain a file of `/usr/local/bin`.
- Group 5: The body of the pull request gives the image size before and after the change, and the growth fits the bound of the runner smoke test.
- Pending an agent: after the merge, build the image of the merged tree with `docker buildx build --tag devtools:test --load .`, then run the image test `docker buildx build --builder default --no-cache --output type=cacheonly --build-arg DEVTOOLS=devtools:test --file test/tools.Dockerfile test`; the review agent posts one comment with the result, which exits 0 and holds the lines `go version go1.27.`, `/usr/local/go/bin/gofmt`, `local` and one SARIF document.
