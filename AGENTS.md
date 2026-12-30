# Working in this repository

This playground tries Anthropic's Rattle language. Rattle looks like Rust, but
functions carry contracts and the build fails unless a machine-checked AnTT
proof shows those contracts hold. Rattle is a research preview: unaudited, not
for production.

**Proof status.** The path-confinement proof has not passed. The last
`bazel build //examples/path_confinement:path_confinement` exited 1. Do not
claim that it passed unless a local `make check` exits 0. Open goals and
refused lemmas are recorded in `docs/build-logs/`.

Read these before writing any Rattle or AnTT:

1. [skills/rattle/SKILL.md](skills/rattle/SKILL.md)
2. [skills/antt/SKILL.md](skills/antt/SKILL.md)
3. The upstream language guide, after cloning the pinned
   `anthropics/rattle` commit named in the README

## Rules

- Write the contract and the `specs/` definitions before the implementation
  and before the proof. The contract is the claim.
- Never weaken a contract, strengthen a `requires`, or mark a crate or module
  `proved = False` / `unproved` in order to make a proof pass. If a claim
  cannot be proved, leave the goal open and say which goal is open and why.
- Do not claim a proof passed unless a local `make check` (or the equivalent
  `bazel build` of the crate) actually succeeded.
- Never push to `main`.
- Never merge a pull request.
- Never enable paid features.
- Never add GitHub Actions workflows or other CI config.

## Layout

- `examples/path_confinement/` — first example: pure path confinement
- `skills/` — upstream Agent Skills, Apache-2.0, with attribution
- `Makefile` — bare `make` and `make check` run the local proof check
- `docs/build-logs/` — trimmed proof-build logs

There is no GitHub Actions workflow in this repository.
