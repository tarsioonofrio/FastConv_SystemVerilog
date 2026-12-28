#!/usr/bin/env python3
"""Materialise the bsn64 F(8,3) build from explicit matrices.

Origin: matrices.get("bsel", 8) of the precision pilot (hub, frentes/precisao-quantizada/piloto/matrices.py),
info = {'origem': 'menor erro sintético (0.02177) com 14 produtos, results/searches/compoe-20261208/melhores-entrada.json'}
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
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1],
    [0, -1, 0, 1, 0, -1, 0, 1, 0, 1, 0, 0, 0, 0],
    [0, 0, 0, 1, 0, 1, 0, 1, 0, 0, 0, -1, 0, 0],
    [0, 0, 0, -1, 0, -1, 0, 1, 0, -1, 0, 0, 0, 0],
    [0, 0, 0, -1, 0, 1, 0, 1, 0, 0, 0, 1, 1, -1],
    [-1, 1, 1, 0, -1, 0, 1, 0, 1, 0, 0, 0, 0, 0],
    [0, 0, 1, 0, 1, 0, 1, 0, 0, 0, -1, 0, 0, 0],
    [0, 0, -1, 0, -1, 0, 1, 0, -1, 0, 0, 0, 0, 0],
    [0, 0, -1, 0, 1, 0, 1, 0, 0, 0, 1, 0, -1, 0],
    [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
]
Q = [[1, 1], [1, 1], [1, 2], [1, 2], [1, 4], [1, 4], [1, 4], [1, 4], [1, 2], [1, 2], [1, 2], [1, 2], [1, 1], [1, 1]]
B = [
    [0, 0, 1],
    [0, 0, 1],
    [0, 1, 0],
    [0, 1, 0],
    [1, -1, 1],
    [1, -1, 1],
    [1, 1, 1],
    [1, 1, 1],
    [1, -1, -1],
    [1, -1, -1],
    [1, 1, -1],
    [1, 1, -1],
    [1, 0, 0],
    [1, 0, 0],
]
A = [
    [0, 0, 0, 0, 0, 0, 0, 1],
    [0, 0, 0, 1, 0, 0, 0, 0],
    [0, 0, 0, 0, 1, 1, -1, -1],
    [1, 1, -1, -1, 0, 0, 0, 0],
    [0, 0, 0, 0, 1, -1, 1, -1],
    [1, -1, 1, -1, 0, 0, 0, 0],
    [0, 0, 0, 0, 1, 1, 1, 1],
    [1, 1, 1, 1, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 1, 0, -1],
    [0, 1, 0, -1, 0, 0, 0, 0],
    [0, 0, 0, 0, 1, 0, -1, 0],
    [1, 0, -1, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 1, 0, 0, 0],
    [1, 0, 0, 0, 0, 0, 0, 0],
]


def main() -> None:
    repo = Repo(Path(__file__).resolve().parent)
    dim, c_len, b_len, a_len = read_init(repo)
    if (dim, c_len, b_len, a_len) != (2, [10, 10], [3, 3], [8, 8]):
        raise SystemExit("run `fast-conv init 2d -o 8 -w 3` first")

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
        json.dump({"generator": "manual_bsel_f8_3"}, handle, indent=4)


if __name__ == "__main__":
    main()
