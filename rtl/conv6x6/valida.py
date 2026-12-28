#!/usr/bin/env python3
"""Independent checks of a streaming dataset/build (does not import fast_convolution).

For each ``data/<algo>`` directory given:

(a) Exactness of the build: with the matrices of ``config/build.json`` (C, Q, B, A), the nested 2-D form
    Y = Aᵀ [ ((QB) G (QB)ᵀ) ⊙ (Cᵀ X C) ] A, in exact rational arithmetic, must equal the direct 3x3
    correlation for random integer tiles X and kernels G.
(b) Golden of ``sim/<dataset>``: s.txt against the direct correlation of d.txt and g.txt (both Q8, so the
    exact result is in Q16 and is floor-shifted by 8, which is s_default_quant.txt >> 8).  The difference
    comes only from the floor-truncated transformed weights; reported as max/mean absolute error in output
    codes and R².  In addition, a bit-exact re-implementation of the RTL contract (transformed weights
    floor(numerator / scale) wrapped to NBITS, input transform wrapped to NBITS after each axis, product
    floor-shifted by QUANT and wrapped, inverse wrapped after each axis, sum over input channels wrapped,
    tiles at the border zero-padded) must reproduce s.txt word for word.
    ``--rounding nearest`` (2026-12-27) checks the ``round-column`` contract with F = G = 0 instead (the 16-bit
    ResNet-18 layer datasets ``...-trunc-frac0-extra0-round-nbits16``): transformed weights
    floor((numerator + scale/2) / scale) and products (v*w + 2^(QUANT-1)) >> QUANT, the rest unchanged.

Usage: valida.py <data-dir> [<data-dir> ...] [--dataset NAME] [--trials N] [--rounding floor|nearest]
"""
from __future__ import annotations

import argparse
import json
import math
import random
from fractions import Fraction
from pathlib import Path

import numpy as np


def load(path):
    b = json.loads((Path(path) / "config/build.json").read_text())
    c = [[int(v) for v in r] for r in b["c"][0]]
    bw = [[int(v) for v in r] for r in b["b"][0]]
    a = [[int(v) for v in r] for r in b["a"][0]]
    q = [Fraction(p, d) for p, d in b["q"][0]]
    assert b["c"][0] == b["c"][1] and b["b"][0] == b["b"][1] and b["a"][0] == b["a"][1] and b["q"][0] == b["q"][1]
    return c, q, bw, a


def matmul(X, Y):
    return [[sum(X[i][k] * Y[k][j] for k in range(len(Y))) for j in range(len(Y[0]))] for i in range(len(X))]


def T(X):
    return [list(r) for r in zip(*X)]


def exact_check(c, q, bw, a, trials, rng):
    n, R, m = len(c), len(bw), len(a[0])
    qb = [[q[t] * bw[t][i] for i in range(3)] for t in range(R)]
    for _ in range(trials):
        X = [[rng.randint(-1000, 1000) for _ in range(n)] for _ in range(n)]
        G = [[rng.randint(-1000, 1000) for _ in range(3)] for _ in range(3)]
        W = matmul(matmul(qb, G), T(qb))
        V = matmul(matmul(T(c), X), c)
        M = [[W[i][j] * V[i][j] for j in range(R)] for i in range(R)]
        Y = matmul(matmul(T(a), M), a)
        D = [[sum(G[u][v] * X[i + u][j + v] for u in range(3) for v in range(3)) for j in range(m)] for i in range(m)]
        if Y != D:
            return False
    return True


def wrap(x, bits):
    mod, sign = 1 << bits, 1 << (bits - 1)
    x = x % mod
    return x - mod if x >= sign else x


def golden_check(path, dataset, c, q, bw, a, rounding="floor"):
    sim = Path(path) / "sim" / dataset
    pack = (sim / "pack_data.sv").read_text()
    const = lambda name: int(pack.split(f"localparam int {name} = ")[1].split(";")[0])
    nbits, quant, cin, cout, side = (const(k) for k in ("NBITS", "QUANT_BITS", "N_CHANNEL_IN", "N_CHANNEL_OUT",
                                                        "FEAT_INPUT_SIZE"))
    out_side = side - 2
    d = np.loadtxt(sim / "d.txt", dtype=np.int64).reshape(cin, side, side)
    gall = np.loadtxt(sim / "g.txt", dtype=np.int64)
    g = gall[-cout * cin * 9:].reshape(cout, cin, 3, 3)  # leading entries are zero padding
    assert not gall[:-cout * cin * 9].any()
    s = np.loadtxt(sim / "s.txt", dtype=np.int64).reshape(cout, out_side, out_side)

    # direct correlation, exact, Q16 -> Q8 with floor
    y = np.zeros((cout, out_side, out_side), dtype=np.int64)
    for o in range(cout):
        for i in range(cin):
            for u in range(3):
                for v in range(3):
                    y[o] += g[o, i, u, v] * d[i, u:u + out_side, v:v + out_side]
    sq = np.loadtxt(sim / "s_default_quant.txt", dtype=np.int64).reshape(y.shape)
    direct_ok = np.array_equal(y, sq)
    ref = y >> quant
    err = s - ref
    r2 = 1 - float(((s - ref) ** 2).sum()) / float(((ref - ref.mean()) ** 2).sum())

    # bit-exact model of the truncated datapath
    n, R, m = len(c), len(bw), len(a[0])
    s1 = math.lcm(*(v.denominator for v in q))
    scale = s1 * s1
    num = [[int(q[t] * s1 * bw[t][k]) for k in range(3)] for t in range(R)]  # (s1*Q*B), integer
    cT = T(c)
    aT = T(a)
    tiles = (out_side + m - 1) // m
    model = np.zeros((cout, tiles * m, tiles * m), dtype=object)
    wt = {}
    for o in range(cout):
        for i in range(cin):
            W = matmul(matmul(num, g[o, i].tolist()), T(num))
            wb = scale // 2 if rounding == "nearest" else 0
            wt[o, i] = [[wrap((W[r][col] + wb) // scale, nbits) for col in range(R)] for r in range(R)]
    pad = np.zeros((cin, tiles * m + 2, tiles * m + 2), dtype=np.int64)
    pad[:, :side, :side] = d
    pb = (1 << (quant - 1)) if rounding == "nearest" and quant > 0 else 0
    for tr in range(tiles):
        for tc in range(tiles):
            V = []
            for i in range(cin):
                X = pad[i, tr * m:tr * m + n, tc * m:tc * m + n].tolist()
                P = [[wrap(v, nbits) for v in row] for row in matmul(cT, X)]
                V.append([[wrap(v, nbits) for v in row] for row in matmul(P, c)])
            for o in range(cout):
                acc = [[0] * m for _ in range(m)]
                for i in range(cin):
                    M = [[wrap((V[i][r][col] * wt[o, i][r][col] + pb) >> quant, nbits) for col in range(R)]
                         for r in range(R)]
                    P = [[wrap(v, nbits) for v in row] for row in matmul(aT, M)]
                    Y = [[wrap(v, nbits) for v in row] for row in matmul(P, a)]
                    acc = [[wrap(acc[r][col] + Y[r][col], nbits) for col in range(m)] for r in range(m)]
                model[o, tr * m:(tr + 1) * m, tc * m:(tc + 1) * m] = acc
    model = model[:, :out_side, :out_side].astype(np.int64)
    bit_exact = np.array_equal(model, s)
    return {
        "dataset": dataset, "rounding": rounding, "nbits": nbits, "quant": quant, "weight_scale": scale,
        "direct_equals_s_default_quant": bool(direct_ok),
        "max_abs_err_codes": int(np.abs(err).max()), "mean_abs_err_codes": float(np.abs(err).mean()),
        "r2_vs_direct": r2, "model_bit_exact": bool(bit_exact),
        "model_mismatches": int((model != s).sum()),
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("dirs", nargs="+")
    ap.add_argument("--dataset", default="sim-032-3-12-normal-trunc-nbits20")
    ap.add_argument("--trials", type=int, default=200)
    ap.add_argument("--rounding", choices=["floor", "nearest"], default="floor")
    args = ap.parse_args()
    rng = random.Random(0)
    fail = 0
    for path in args.dirs:
        c, q, bw, a = load(path)
        ok_a = exact_check(c, q, bw, a, args.trials, rng)
        res = golden_check(path, args.dataset, c, q, bw, a, args.rounding)
        ok = ok_a and res["direct_equals_s_default_quant"] and res["model_bit_exact"]
        fail += not ok
        print(f"{'OK  ' if ok else 'FAIL'} {path}: R={len(bw)} (a) exact={ok_a} ({args.trials} trials) "
              f"(b) {json.dumps(res)}")
    raise SystemExit(fail)


if __name__ == "__main__":
    main()
