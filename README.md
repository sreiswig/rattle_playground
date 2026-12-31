# rattle_playground

Experiment with [Anthropic's Rattle](https://github.com/anthropics/rattle), a
Rust-like language published as a research preview on 2026-12-17. Functions
carry contracts. The build fails unless a machine-checked proof in AnTT shows
that those contracts hold.

> **Research preview.** Rattle is unaudited and not for production. Do not use
> it to verify untrusted code, and do not treat a passing check as a security
> audit. See the upstream [threat model](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/docs/THREAT_MODEL.md).

This repository is an experiment and design work in progress. There are no
measured results.

## What Rattle is

Rattle looks like Rust: ownership, borrowing, structs, enums, and a standard
library in the same shape. The difference is that a function can declare
`requires` and `ensures` contracts in AnTT, a cubical proof assistant. The
compiler turns each function into proof obligations. Memory safety is the
default; the same machinery can state functional correctness.

The only supported target is x86-64 Linux. Building the compiler from source
takes about four to six hours on 12 cores with 32 GiB of memory, according to
the upstream README.

## First example: path confinement

[`examples/path_confinement`](examples/path_confinement) joins a base directory
with a requested relative path. It handles `.`, `..`, repeated separators,
leading separators, and empty segments, and returns either a normalized path
or a rejection.

The contract says:

- any returned path is the normalized base followed only by normal segments,
  so it cannot escape the base;
- a relative request with no `..` is accepted when the base itself normalizes.

**Limitation.** The function is pure. It does no filesystem IO and does not
resolve symbolic links. Opening the returned path can still escape through a
symlink. That is outside this claim.

`/` is the only separator. NUL, backslash, and `%` are ordinary name bytes and
are preserved. Percent-encoded text such as `%2e%2e` is not decoded.

The same confinement rule is already property-tested in a Python service.
Hypothesis samples paths and checks that accepted results stay under a root.
A Rattle proof is meant to cover every input of the function, not a sample.
That Python check also resolves real paths, so it sees symlinks; this example
stops at the lexical claim.

### Proof status

**The path-confinement proof has not passed.** The latest
`bazel build //examples/path_confinement:path_confinement` exited 1.
`scan_ok` and `walk_extends` now check. These goals closed:
`apply_segments` `apply-init`, `collect_segments` `returns`, and
`join_segments` `returns`. The other loop and `confine` goals are still open.
Do not treat the proof as verified until `make check` exits 0.
Trimmed logs are in [`docs/build-logs/`](docs/build-logs/), including
`2026-12-31-round3.txt`.

## Prerequisites

- x86-64 Linux with AVX2
- GNU Make
- Git
- Bazelisk installed as `bazel`, selecting Bazel 9.3.1 from `.bazelversion`
- rustup, with the `x86_64-unknown-linux-musl` target for the AnTT bootstrap
- gcc
- Python 3, for `make model-cases`
- about 32 GiB of memory for the compiler bootstrap

Bare `make` runs `make check`.

## Build and check locally

The compiler is pinned to Anthropic Rattle commit
`3237c1496bb7566637d2bacf51c67d8c984d4e56` (the 2026-12-17 initial release).
`make check` refuses a different checkout.

Bazel 9.3.1 is selected by `.bazelversion`. The linux-x86_64 Bazel binary used
for the recorded checks has SHA-256
`7f775b54bbec487efaf0f49ccda1d2ed02cd34f582edfdd6aeeec76e39ef585c`.

`.bazelrc` runs Bazel actions locally and unsandboxed, because the sandbox did
not see the compiler in Rattle's gitignored `build/` folder.

```sh
# 1. Build the pinned Rattle compiler (hours).
git clone https://github.com/anthropics/rattle.git
git -C rattle checkout 3237c1496bb7566637d2bacf51c67d8c984d4e56
cd rattle/antt && rustup target add x86_64-unknown-linux-musl
cd ../rattle && ./bootstrap.sh
# result: rattle/build/rattle

# 2. Check this playground's example.
cd /path/to/rattle_playground
make check RATTLE_DIR=/path/to/rattle/rattle
```

`make check` builds `//examples/path_confinement:path_confinement`. A proved
Rattle build fails unless every proof checks. GNU Make exits 2 when a recipe
fails, so `scripts/check.sh` is the entry point that returns the Bazel exit
code. `make model-cases` checks the documented edge cases against a separate
Python model of the spec. That model is not the AnTT proof.
`make test-check-exit` checks that `scripts/check.sh` returns a failing tool's
exit code, and that `make check` fails and reports that code.

While iterating, from the playground root after `ln -sfn "$RATTLE_DIR" .rattle`:

```sh
bazel run //examples/path_confinement:path_confinement.dev
```

`.dev` rechecks changed goals and gives no verdict. Only `make check` (a full
`bazel build`) is a proof check.

## Layout

| Path | Contents |
|---|---|
| `examples/path_confinement/` | Contracts, implementation, and proofs |
| `skills/` | Upstream Rattle and AnTT Agent Skills (Apache-2.0) |
| `AGENTS.md` | Instructions for coding agents |
| `Makefile` | bare `make` runs `check` |
| `docs/build-logs/` | Trimmed proof-build logs |
| `LICENSE` | Apache-2.0 |
| `NOTICE` | Attribution, including the Anthropic PBC line |

This repository does not vendor the Rattle compiler. There is no GitHub
Actions workflow.

## License

Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
