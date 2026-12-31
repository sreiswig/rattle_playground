# Path confinement

`confine(base, requested)` joins a base directory with a requested relative
path and returns either a normalized path or a rejection.

This is a pure function of bytes. It does **no filesystem IO** and **does not
resolve symbolic links**. A later `open` of the returned path can still escape
through a symlink; that is outside this claim.

## What it accepts and rejects

- Empty `base` is rejected.
- An absolute `requested` path (leading `/`, including `//`) is rejected.
- `.`, `..`, repeated separators, and empty segments are handled by splitting
  on `/` and walking a stack of names.
- `..` that would climb above the normalized base is rejected, including
  `../` and `a/../../etc`.
- A base that itself contains `..` is normalized before the request is walked.
- On success the result is the normalized base followed only by normal
  segments (nonempty names that are not `.` or `..`).
- `/a/b` and a request `bc` produce `/a/b/bc`. A string prefix is not treated
  as a path prefix.

## Byte policy

`/` (byte 47) is the only separator. These bytes are ordinary name bytes and
are preserved, not rejected and not decoded:

- NUL (0)
- backslash (92)
- `%` (37), so `%2e%2e` is a normal segment, not `..`

A segment is `.` or `..` only when its bytes are exactly those names.

## Contract

The contract in [`src/lib.rt`](src/lib.rt) states three things:

1. **Value.** The result equals the spec function `specs.confined`.
2. **Safety.** Every `Ok` path stays under the normalized base.
3. **Completeness.** A nonempty base that normalizes, plus a relative request
   with no `..` segment, is accepted.

The doc comment on `confine` matches that completeness clause. It does not
claim that every request whose `..` segments stay inside the base is accepted.

## Proof status

**Not passed.** The last `bazel build` exited 1. The lemmas `scan_ok` and
`walk_extends` check. Closed goals: `apply_segments` `apply-init`,
`collect_segments` `returns`, and `join_segments` `returns`. Still open:
`collect_segments` `skip-preserved`, `scan-preserved`, and `scan-smaller`;
`apply_segments` `returns-else-root`, `apply-preserved`, `returns`, and
`returns-else-floor-len`; `join_segments` `join-preserved`; and `confine`
`returns-clause-safe` and `returns-clause-complete`. Run `make check` after
building the compiler. The proof counts as passed only when that command
exits 0. See `docs/build-logs/2026-12-31-round3.txt`.

`make model-cases` checks the edge cases above against a Python model of the
spec. That model is not the AnTT proof.

## Relation to property tests

A Python service already property-tests the same idea: absolute paths and
`..` escapes are refused, and any accepted result stays under the root.
Hypothesis samples many paths; a Rattle proof is meant to cover every byte
string the function accepts. The Python check also resolves real paths, so it
sees symlinks. This example deliberately stops at the lexical claim.
