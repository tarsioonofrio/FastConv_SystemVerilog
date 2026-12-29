#!/usr/bin/env python3
"""Gerador alternativo do golden round-column (nearest, F = G = 0), sem o pacote privado fast-convolution-rtl.

Entradas: config/build.json do algoritmo e d.txt / g.txt de um dataset de mesmas entradas. Nenhum pack_data.sv e
usado como molde. So cobre Cin = Cout = 16. As saidas sao calculadas pelo modelo bit a bit de rtl/conv6x6/valida.py (piso com +metade da
escala na transformada de pesos, produto com +2^(QUANT-1), volta a NBITS apos cada eixo e na soma dos canais).

    gen_golden.py generate <dir-do-algoritmo> <dataset-fonte> <dir-de-saida>
    gen_golden.py check <dir-do-algoritmo> <dataset-versionado> [...]   # refaz e compara byte a byte

Grava pack_data.sv, s.txt, generation.json e copia d.txt, g.txt, s_default_quant.txt, s_default_quant_relu.txt
(estes dependem so das entradas). Os arquivos de ponto flutuante da biblioteca (d_default, g_default, s_default,
sim.txt, winocnn/) nao sao gerados.
"""
from __future__ import annotations

import hashlib
import json
import math
import shutil
import sys
import tempfile
from fractions import Fraction
from pathlib import Path

import numpy as np

NBITS, QUANT, CIN, COUT = 16, 8, 16, 16
COPIED = ("d.txt", "g.txt", "s_default_quant.txt", "s_default_quant_relu.txt")


def wrap(x):
    return ((x + (1 << (NBITS - 1))) % (1 << NBITS)) - (1 << (NBITS - 1))


def load_build(alg_dir):
    b = json.loads((Path(alg_dir) / "config/build.json").read_text())
    assert all(b[k][0] == b[k][1] for k in "cbaq"), "algoritmo nao separavel igual nos dois eixos"
    c, bw, a = (np.array(b[k][0], dtype=np.int64) for k in "cba")
    q = [Fraction(p, d) for p, d in b["q"][0]]
    s1 = math.lcm(*(v.denominator for v in q))
    num = np.array([[int(q[t] * s1 * int(bw[t, k])) for k in range(bw.shape[1])] for t in range(len(q))],
                   dtype=np.int64)
    return c, num, s1 * s1, a


def model(d, g, c, num, scale, a):
    """d: (CIN, S, S) e g: (COUT, CIN, 3, 3) como em d.txt/g.txt. Devolve (saida (COUT, OS, OS), pesos, tiles)."""
    side, n, R, m = d.shape[-1], c.shape[0], c.shape[1], a.shape[1]
    out_side = side - 2
    tiles = (out_side + m - 1) // m
    pad = np.zeros((CIN, tiles * m + n, tiles * m + n), dtype=np.int64)
    pad[:, :side, :side] = d
    wt = wrap((np.einsum("rk,oikl,sl->oirs", num, g, num) + scale // 2) // scale)
    out = np.zeros((COUT, tiles * m, tiles * m), dtype=np.int64)
    for tr in range(tiles):
        for tc in range(tiles):
            x = pad[:, tr * m:tr * m + n, tc * m:tc * m + n]
            v = wrap(wrap(c.T @ x) @ c)
            prod = wrap((v[None] * wt + (1 << (QUANT - 1))) >> QUANT)
            y = wrap(wrap(a.T @ prod) @ a)
            # soma com volta a cada canal equivale a volta da soma (aritmetica modular)
            out[:, tr * m:(tr + 1) * m, tc * m:(tc + 1) * m] = wrap(y.sum(axis=1))
    return out[:, :out_side, :out_side], wt, tiles


def rows(values):
    return ", ".join(str(int(v)) for v in values)


def pack_text(d, g, out, wt, tiles, n, m, scale):
    side, out_side = d.shape[-1], out.shape[-1]
    R = wt.shape[-1]
    head = dict(NBITS=NBITS, WEIGHT_NBITS=NBITS, QUANT_BITS=QUANT, WEIGHT_TRANSFORM_SCALE=scale,
                EXACT_SCALED_WEIGHTS=0, TRUNCATED_WEIGHT_TRANSFORM=1, WEIGHT_TRANSFORM_FRAC_BITS=0,
                EXTRA_FRAC_BITS=0, RAW_SPATIAL_WEIGHTS=1, FIN1_SIZE=CIN * tiles * tiles, FIN2_SIZE=n * n,
                FOUT1_SIZE=COUT * tiles * tiles, FOUT2_SIZE=m * m, FEAT_INPUT_SIZE=side, FEAT_OUTPUT_SIZE=out_side,
                N_WINDOW=out_side // m, N_CHANNEL_IN=CIN, N_CHANNEL_OUT=COUT)
    text = "package pack_data;\n\n  timeunit 1ns;\n  timeprecision 1ps;\n\n"
    text += "".join(f"  localparam int {k} = {v};\n" for k, v in head.items())

    def block(name, dims, body):
        shape = "".join(f"[{x}]" for x in dims)
        return f"  const logic signed [15:0] {name}{shape} = '{{\n{body}\n  }};\n"

    tw = wt.reshape(COUT * CIN, R * R)
    sections = [[rows(line) for line in d.transpose(0, 2, 1).reshape(CIN * side, side)],
                [rows(line) for line in tw],
                [rows(line) for line in g.reshape(COUT * CIN, 9)]]
    size = CIN * side * side + tw.size + g.size
    text += block("const_data", [size], ",\n\n".join(",\n".join("    " + l for l in s) for s in sections))
    matrix = lambda name, arr: block(name, list(arr.shape), ",\n".join("    '{" + rows(r) + "}" for r in arr))
    text += matrix("const_weight", tw)

    pad = np.zeros((CIN, tiles * m + n, tiles * m + n), dtype=np.int64)
    pad[:, :side, :side] = d
    feat_in = np.array([pad[i, r * m:r * m + n, k * m:k * m + n].T.reshape(-1)
                        for i in range(CIN) for r in range(tiles) for k in range(tiles)])
    text += matrix("const_feat_in", feat_in)
    full = np.zeros((COUT, tiles * m, tiles * m), dtype=np.int64)
    full[:, :out_side, :out_side] = out
    batch = np.array([full[o, r * m:(r + 1) * m, k * m:(k + 1) * m].reshape(-1)
                      for o in range(COUT) for r in range(tiles) for k in range(tiles)])
    text += matrix("const_feat_out_batch", batch)
    flat = out.transpose(0, 2, 1).reshape(-1)
    text += block("const_feat_out", [flat.size],
                  ",\n".join("    " + rows(flat[i:i + 16]) for i in range(0, flat.size, 16)))
    return text + "\nendpackage\n"


def generate(alg_dir, src, dest):
    src, dest = Path(src), Path(dest)
    c, num, scale, a = load_build(alg_dir)
    dv = np.loadtxt(src / "d.txt", dtype=np.int64)
    side = math.isqrt(dv.size // CIN)
    d = dv.reshape(CIN, side, side)
    gv = np.loadtxt(src / "g.txt", dtype=np.int64)
    assert not gv[:-COUT * CIN * 9].any()
    g = gv[-COUT * CIN * 9:].reshape(COUT, CIN, 3, 3)
    out, wt, tiles = model(d, g, c, num, scale, a)
    dest.mkdir(parents=True, exist_ok=True)
    (dest / "pack_data.sv").write_text(pack_text(d, g, out, wt, tiles, c.shape[0], a.shape[1], scale))
    (dest / "s.txt").write_text("".join(f"{v}\n" for v in out.reshape(-1)))
    for name in COPIED:
        shutil.copyfile(src / name, dest / name)
    meta = json.loads((src / "generation.json").read_text())
    meta["generator"] = {"method": f"report/verilator-cloud-20261229/rodada2/gen_golden.py (d.txt/g.txt de {src.name} "
                                   f"de {src.parents[1].name}; modelo bit a bit do valida.py, sem fast-conv)"}
    meta["workload"].update(rounding="nearest", weight_transform_scale=scale)
    (dest / "generation.json").write_text(json.dumps(meta, indent=2) + "\n")


def check(alg_dir, datasets):
    bad = 0
    for ref in map(Path, datasets):
        with tempfile.TemporaryDirectory() as tmp:
            generate(alg_dir, ref, tmp)
            res = []
            for name in ("pack_data.sv", "s.txt"):
                new, old = (Path(tmp) / name).read_bytes(), (ref / name).read_bytes()
                same = new == old
                bad += not same
                res.append(f"{name} {'identico' if same else 'DIFERE'} sha256={hashlib.sha256(old).hexdigest()[:16]}")
        print(f"{ref.parents[1].name}/{ref.name}: " + "; ".join(res))
    print("VALIDADO" if not bad and datasets else f"FALHOU ({bad} arquivos diferentes)")
    return 1 if bad or not datasets else 0


if __name__ == "__main__":
    if len(sys.argv) >= 4 and sys.argv[1] == "check":
        sys.exit(check(sys.argv[2], sys.argv[3:]))
    if len(sys.argv) == 5 and sys.argv[1] == "generate":
        generate(*sys.argv[2:])
    else:
        sys.exit(__doc__)
