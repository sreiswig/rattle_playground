# Working in this repository

This playground tries Anthropic's Rattle language. Rattle looks like Rust, but
functions carry contracts and the build fails unless a machine-checked AnTT
proof shows those contracts hold. Rattle is a research preview: unaudited, not
for production.

Read these before writing any Rattle or AnTT:

1. [skills/rattle/SKILL.md](skills/rattle/SKILL.md)
2. [skills/antt/SKILL.md](skills/antt/SKILL.md)
3. The upstream language guide, after cloning https://github.com/anthropics/rattle

## Contracts come first

Write the contract and the `specs/` definitions before the implementation and
before the proof. The contract is the claim. The code and the proof exist to
meet that claim.

Never weaken a contract, strengthen a `requires`, or mark a crate or module
`proved = False` / `unproved` in order to make a proof pass. If a claim cannot
be proved, leave the goal open and say which goal is open and why.

Do not claim a proof passed unless a local `make check` (or the equivalent
`bazel build` of the crate) actually succeeded.

## Layout

- `examples/path_confinement/` — first example: pure path confinement
- `skills/` — upstream Agent Skills, Apache-2.0, with attribution
- `Makefile` — `make check` runs the local proof check

There is no GitHub Actions workflow in this repository.
