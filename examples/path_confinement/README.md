# Path confinement

`confine(base, requested)` joins a base directory with a requested relative
path and returns either a normalized path or a rejection.

This is a pure function of bytes. It does **no filesystem IO** and **does not
resolve symbolic links**. A later `open` of the returned path can still escape
through a symlink; that is outside this claim.

## What it accepts and rejects

- Empty `base` is rejected.
- An absolute `requested` path (leading `/`) is rejected.
- `.`, `..`, repeated separators, and empty segments are handled by splitting
  on `/` and walking a stack of names.
- `..` that would climb above the normalized base is rejected.
- On success the result is the normalized base followed only by normal
  segments (nonempty names that are not `.` or `..`).

The contract in [`src/lib.rt`](src/lib.rt) states three things:

1. **Value.** The result equals the spec function `specs.confined`.
2. **Safety.** Every `Ok` path stays under the normalized base.
3. **Completeness.** A nonempty base that normalizes, plus a relative request
   with no `..` segment, is accepted.

## Proof status

**Not passed.** The compiler was built, and the crate was submitted to
`bazel build`. AnTT refused some lemmas in `proofs/Paths.antt`, and the
default tactic left goals open on `collect_segments`, `apply_segments`, and
`join_segments`. Run `make check` after building the compiler. The proof
counts as passed only when that command exits 0.

## Relation to property tests

Sam's AI_Dispatch dispatcher already property-tests the same idea in Python
(`GitService.resolve_repo_path`): absolute paths and `..` escapes raise, and
any accepted result stays under the repo root. Hypothesis samples many paths;
a Rattle proof is meant to cover every byte string the function accepts. The
Python check also calls `realpath`, so it sees symlinks. This example
deliberately stops at the lexical claim.
