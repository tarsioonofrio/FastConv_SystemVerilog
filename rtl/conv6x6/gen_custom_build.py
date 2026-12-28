#!/usr/bin/env python3
"""Write ``make_custom_build.py`` for one algorithm of the precision pilot's ``matrices.py``.

``matrices.py`` (hub, ``frentes/precisao-quantizada/piloto``) uses the convention

    y = Bᵀ [ (A g) ⊙ (Cᵀ x) ]        A: R x r (weights), B: R x m (output), C: n x R (input)

while ``build.json`` of ``fast-convolution-rtl`` stores (C, Q, B, A) with

    C (n x R, input)   diag(Q) B (R x r, weights)   A (R x m, output)

Mapping, per product t (the same as ``rtl/conv4x4/data/trn16/README.md``):

* build C column t = matrices C column t times f_c, the factor that makes it integer and primitive;
* build A row t    = matrices B row t times f_b, the factor that makes it integer and primitive;
* build B row t    = the primitive integer row of matrices A row t (first non-zero positive);
* Q[t]             = matrices A row t / (f_c * f_b * build B row t), a rational.

Signs of C and of the output rows stay as in ``matrices.py``; every scale and sign goes to Q, as in
``tcn16``/``bsn16``.  For Toom-Cook (key ``tc``) the sign of each C column is chosen like the CLI
constructor ``fast_convolution.build`` does (C columns are the coefficients of a monic polynomial, so the
last non-zero entry is positive).  The sign matters: Q is applied with a floor in the truncated datapath.
Checks: ``bitshift`` F(4,3) gives exactly ``rtl/conv4x4/data/bsn16`` and ``tc`` F(4,3) exactly ``tcn16``.  The result is the same bilinear algorithm (the rank-1 terms are unchanged); the
script checks this exactly before writing.  The written file keeps the matrices explicit, like
``rtl/conv4x4/data/bsn16/make_custom_build.py``, so the build does not depend on the hub afterwards.

Usage (piloto venv):  gen_custom_build.py <matrices-key> <m> <algo-name> <output make_custom_build.py>
"""
from __future__ import annotations

import math
import sys
from fractions import Fraction
from pathlib import Path

HUB = Path(__file__).resolve().parents[4]
sys.path.insert(0, str(HUB / "frentes/precisao-quantizada/piloto"))


def primitive(vec):
    """Return (integer primitive vector, factor f) with vec * f = integer vector."""
    den = math.lcm(*(v.denominator for v in vec))
    ints = [int(v * den) for v in vec]
    g = math.gcd(*ints)
    return [i // g for i in ints], Fraction(den, g)


def convert(A, B, C, monic_c=False):
    n, R = len(C), len(A)
    Cb = [[Fraction(0)] * R for _ in range(n)]
    Ab, Bb, Q = [], [], []
    for t in range(R):
        col, fc = primitive([C[k][t] for k in range(n)])
        if monic_c and next(v for v in reversed(col) if v != 0) < 0:
            col, fc = [-v for v in col], -fc
        for k in range(n):
            Cb[k][t] = col[k]
        out, fb = primitive(B[t])
        Ab.append(out)
        w, fw = primitive([v / (fc * fb) for v in A[t]])
        lead = next(v for v in w if v != 0)
        if lead < 0:
            w, fw = [-v for v in w], -fw
        Bb.append(w)
        Q.append(1 / fw)
    Cb = [[int(v) for v in row] for row in Cb]
    return Cb, Q, Bb, Ab


def check(A, B, C, Cb, Q, Bb, Ab):
    """Rank-1 terms of the build equal those of matrices.py, product by product."""
    n, R = len(C), len(A)
    for t in range(R):
        for i in range(len(A[0])):
            for j in range(len(B[0])):
                for k in range(n):
                    lhs = A[t][i] * B[t][j] * C[k][t]
                    rhs = Q[t] * Bb[t][i] * Ab[t][j] * Cb[k][t]
                    assert lhs == rhs, (t, i, j, k, lhs, rhs)


def fmt(M):
    return "[\n" + "".join(f"    {list(row)},\n" for row in M) + "]"


TEMPLATE = '''#!/usr/bin/env python3
"""Materialise the {algo} F({m},3) build from explicit matrices.

Origin: matrices.get("{key}", {m}) of the precision pilot (hub, frentes/precisao-quantizada/piloto/matrices.py),
info = {info}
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

C = {C}
Q = {Q}
B = {B}
A = {A}


def main() -> None:
    repo = Repo(Path(__file__).resolve().parent)
    dim, c_len, b_len, a_len = read_init(repo)
    if (dim, c_len, b_len, a_len) != (2, [{n}, {n}], [3, 3], [{m}, {m}]):
        raise SystemExit("run `fast-conv init 2d -o {m} -w 3` first")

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
        json.dump({{"generator": "{gen}"}}, handle, indent=4)


if __name__ == "__main__":
    main()
'''


def main():
    if len(sys.argv) != 5:
        raise SystemExit(__doc__)
    key, m, algo, output = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4]
    import matrices

    A, B, C, info = matrices.get(key, m)
    Cb, Q, Bb, Ab = convert(A, B, C, monic_c=(key == "tc"))
    check(A, B, C, Cb, Q, Bb, Ab)
    text = TEMPLATE.format(
        algo=algo, key=key, m=m, n=m + 2, info=info,
        C=fmt(Cb), Q=str([[q.numerator, q.denominator] for q in Q]), B=fmt(Bb), A=fmt(Ab),
        gen=f"manual_{key}_f{m}_3",
    )
    Path(output).write_text(text)
    scale = math.lcm(*(q.denominator for q in Q)) ** 2
    print(f"{algo}: {key} F({m},3), R={len(A)}, weight scale {scale}, {info} -> {output}")


if __name__ == "__main__":
    main()
