# rattle_playground

Experiment with [Anthropic's Rattle](https://github.com/anthropics/rattle), a
Rust-like language published as a research preview on 2026-12-17. Functions
carry contracts. The build fails unless a machine-checked proof in AnTT shows
that those contracts hold.

> **Research preview.** Rattle is unaudited and not for production. Do not use
> it to verify untrusted code, and do not treat a passing check as a security
> audit. See the upstream [threat model](https://github.com/anthropics/rattle/blob/main/rattle/docs/THREAT_MODEL.md).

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

The same confinement rule is already property-tested in Python in
[AI_Dispatch](https://github.com/sreiswig/AI_Dispatch)
(`dispatcher/tests/test_path_confinement_properties.py`). Hypothesis samples
paths and checks that accepted results stay under the repo root. A Rattle
proof is meant to cover every input of the function, not a sample. The Python
check also calls `realpath`, so it sees symlinks; this example stops at the
lexical claim.

### Proof status

**The path-confinement proof has not passed.** A Rattle compiler was built
from source in the environment that first wrote this example, and
`bazel build //examples/path_confinement:path_confinement` was run. The build
failed: some AnTT lemmas were refused, and `collect_segments`,
`apply_segments`, and `join_segments` still have open goals. Do not treat the
proof as verified until `make check` exits 0.

## Build and check locally

These commands are for an x86-64 Linux machine (including NixOS) with AVX2,
Bazelisk installed as `bazel`, rustup, gcc, and about 32 GiB of memory.

```sh
# 1. Build the Rattle compiler (hours).
git clone https://github.com/anthropics/rattle.git
cd rattle/antt && rustup target add x86_64-unknown-linux-musl
cd ../rattle && ./bootstrap.sh
# result: rattle/build/rattle

# 2. Check this playground's example.
cd /path/to/rattle_playground
make check RATTLE_DIR=/path/to/rattle/rattle
```

`make check` builds `//examples/path_confinement:path_confinement`. A proved
Rattle build fails unless every proof checks.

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
| `Makefile` | `make check` |
| `LICENSE` | Apache-2.0 |
| `NOTICE` | Attribution for the copied skills |

This repository does not vendor the Rattle compiler. There is no GitHub
Actions workflow.

## License

Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
