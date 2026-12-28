#!/usr/bin/env python3
"""Materialise the tcn36 F(6,3) build from explicit matrices.

Origin: matrices.get("tc", 6) of the precision pilot (hub, frentes/precisao-quantizada/piloto/matrices.py),
info = {'points': ['0', '1', '-1', '2', '-2', '1/2', '-1/2', None]}
Converted by rtl/conv6x6/gen_custom_build.py (C columns and output rows integer and primitive, scales in Q).

The upstream CLI has no constructor for arbitrary (C, q, B, A) matrices, so this helper performs only the
constructor-side work that ``build 2d <generator>`` would normally do: write ``config/build.json``, the LaTeX
decomposition, the C headers and ``sv/pack_param.sv``.  The subsequent ``fast-conv build 2d bind nest`` step
is run through the unmodified CLI.  Same structure as rtl/conv4x4/data/bsn16/make_custom_build.py.
"""
from __future__ import annotations

import json
from pathlib import Path

import sympy as sy

from fast_convolution.build import build2d
from fast_convolution.config import header_init, read_init
from fast_convolution.repo import Repo

C = [
    [-4, 0, 0, 0, 0, 0, 0, 0],
    [0, 4, -4, 2, -2, 4, -4, -4],
    [21, 4, 4, 1, 1, 8, 8, 0],
    [0, -17, 17, -10, 10, -5, 5, 21],
    [-21, -17, -17, -5, -5, -10, -10, 0],
    [0, 4, -4, 8, -8, 1, -1, -21],
    [4, 4, 4, 4, 4, 2, 2, 0],
    [0, 0, 0, 0, 0, 0, 0, 4],
]
Q = [[-1, 4], [-1, 18], [-1, 18], [1, 360], [1, 360], [1, 360], [1, 360], [1, 4]]
B = [
    [1, 0, 0],
    [1, 1, 1],
    [1, -1, 1],
    [1, 2, 4],
    [1, -2, 4],
    [4, 2, 1],
    [4, -2, 1],
    [0, 0, 1],
]
A = [
    [1, 0, 0, 0, 0, 0],
    [1, 1, 1, 1, 1, 1],
    [1, -1, 1, -1, 1, -1],
    [1, 2, 4, 8, 16, 32],
    [1, -2, 4, -8, 16, -32],
    [32, 16, 8, 4, 2, 1],
    [32, -16, 8, -4, 2, -1],
    [0, 0, 0, 0, 0, 1],
]


def main() -> None:
    repo = Repo(Path(__file__).resolve().parent)
    dim, c_len, b_len, a_len = read_init(repo)
    if (dim, c_len, b_len, a_len) != (2, [8, 8], [3, 3], [6, 6]):
        raise SystemExit("run `fast-conv init 2d -o 6 -w 3` first")

    q = sy.Matrix([sy.Rational(num, den) for num, den in Q])
    build2d(
        repo,
        [1],
        [1],
        sy.Matrix(A),
        sy.Matrix(B),
        sy.Matrix(C),
        q,
        sy.Matrix(A),
        sy.Matrix(B),
        sy.Matrix(C),
        q,
        b_len,
        c_len,
    )
    header_init(repo, dim, a_len[0], b_len[0], c_len[0], len(Q))
    with open(repo.file_gen, "w", encoding="utf-8") as handle:
        json.dump({"generator": "manual_tc_f6_3"}, handle, indent=4)


if __name__ == "__main__":
    main()
