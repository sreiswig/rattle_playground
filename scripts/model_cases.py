#!/usr/bin/env python3
# Copyright 2026 Sam Reiswig
# SPDX-License-Identifier: Apache-2.0

"""Byte-level model of the path-confinement spec.

This is not the AnTT proof. It checks the documented edge cases against the
same rules as specs/Lib.antt: split only on '/', preserve NUL, backslash, and
percent-encoded names, reject an empty base, an absolute request, and a '..'
that climbs above the normalized base.
"""

from __future__ import annotations

SLASH = 47
DOT = 46


def segments(path: bytes) -> list[bytes]:
    names: list[bytes] = []
    cur = bytearray()
    for b in path:
        if b == SLASH:
            if cur:
                names.append(bytes(cur))
                cur.clear()
        else:
            cur.append(b)
    if cur:
        names.append(bytes(cur))
    return names


def is_absolute(path: bytes) -> bool:
    return len(path) > 0 and path[0] == SLASH


def walk(floor: int, root: bool, stack: list[bytes], names: list[bytes]) -> list[bytes] | None:
    for seg in names:
        if seg == b".":
            continue
        if seg == b"..":
            if len(stack) == floor:
                if root:
                    continue
                return None
            if floor < len(stack):
                stack = stack[:-1]
                continue
            return None
        stack = stack + [seg]
    return stack


def join(absolute: bool, segs: list[bytes]) -> bytes:
    if absolute:
        return b"/" + b"/".join(segs)
    if not segs:
        return b"."
    return b"/".join(segs)


def confined(base: bytes, requested: bytes) -> tuple[str, bytes | str]:
    if len(base) == 0:
        return ("err", "EmptyBase")
    if is_absolute(requested):
        return ("err", "Absolute")
    base_stack = walk(0, is_absolute(base), [], segments(base))
    if base_stack is None:
        return ("err", "Escape")
    walked = walk(len(base_stack), False, list(base_stack), segments(requested))
    if walked is None:
        return ("err", "Escape")
    return ("ok", join(is_absolute(base), walked))


CASES = [
    ("empty base", b"", b"a", ("err", "EmptyBase")),
    ("absolute request", b"/base", b"/etc", ("err", "Absolute")),
    ("double slash request", b"/base", b"//etc", ("err", "Absolute")),
    ("parent escape", b"/base", b"../", ("err", "Escape")),
    ("climb then etc", b"/base", b"a/../../etc", ("err", "Escape")),
    ("dot and repeats", b"/base", b"./a//b/", ("ok", b"/base/a/b")),
    ("trailing slash", b"/base/", b"c/", ("ok", b"/base/c")),
    ("prefix trap stays under /a/b", b"/a/b", b"bc", ("ok", b"/a/b/bc")),
    ("base containing ..", b"/a/../b", b"c", ("ok", b"/b/c")),
    ("nul preserved", b"/base", b"a\x00b", ("ok", b"/base/a\x00b")),
    ("backslash preserved", b"/base", b"a\\b", ("ok", b"/base/a\\b")),
    ("encoded dots preserved", b"/base", b"%2e%2e", ("ok", b"/base/%2e%2e")),
    ("relative base", b"repo", b"src", ("ok", b"repo/src")),
]


def main() -> int:
    failed = 0
    for name, base, requested, expected in CASES:
        got = confined(base, requested)
        if got != expected:
            print(f"FAIL {name}: got {got!r}, expected {expected!r}")
            failed += 1
        else:
            print(f"ok   {name}")
    # The prefix trap: a string prefix is not a path prefix.
    if b"/a/bc".startswith(b"/a/b") and confined(b"/a/b", b"bc") != ("ok", b"/a/b/bc"):
        print("FAIL prefix trap")
        failed += 1
    if failed:
        print(f"{failed} case(s) failed")
        return 1
    print(f"{len(CASES)} model cases passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
