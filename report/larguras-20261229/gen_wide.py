#!/usr/bin/env python3
"""Gera os datasets dos nucleos -wide: pack_data.sv e s.txt (e d.txt/g.txt dos vetores de V maximo).

Gerador local (o pacote fast_convolution nao esta neste ambiente). A aritmetica e a do RTL sem nenhum wrap, em
numpy int64, com o arredondamento declarado; a conferencia independente e check_exact.py, que nao importa este
arquivo. O layout de const_data e o de report/tc-varreduras-20261229/gen_pack.py (mapas transpostos, pesos
transformados, pesos 3x3 brutos). Grava em rtl/<arch>/data/<algo>/sim-wide/ (fora de sim/*, para nao alterar o que
wrap.py e faixas.py varrem).

Uso (de qualquer diretorio): python3 gen_wide.py
"""
import json
import math
import sys
from fractions import Fraction
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
QUANT = 8
D_MAX, G_MAX = 811, 973  # dominio declarado

CORES = {
    "tcn16": dict(arch="conv4x4", nbits=16, frac=6, nearest=True, V=18, M=20, ACC=37),
    "tcn36": dict(arch="conv6x6", nbits=20, frac=0, nearest=False, V=22, M=20, ACC=42),
}
SRC = ROOT / "rtl/conv4x4/data/tcn16/sim"
WORKLOADS = {  # nome: dataset versionado de onde vem d.txt e g.txt (os mesmos dos dois nucleos)
    "l10c1-s32": "sim-032-16-16-l10c1-trunc-frac6-extra0-round-nbits20",
    "l10c1-s42": "sim-042-16-16-l10c1-trunc-frac6-extra0-round-nbits20",
    "l21c1-s22": "sim-022-16-16-l21c1-trunc-frac6-extra0-round-nbits20",
    "l31c1-s12": "sim-012-16-16-l31c1-trunc-frac6-extra0-round-nbits20",
    "l41c1-s7": "sim-007-16-16-l41c1-trunc-frac6-extra0-round-nbits20",
    "cin3-cout12": "sim-032-3-12-normal-trunc-frac6-round-nbits20",
}


def load_build(algo):
    b = json.loads((ROOT / "rtl" / CORES[algo]["arch"] / "data" / algo / "config/build.json").read_text())
    c, a, bw = (np.array([[int(v) for v in r] for r in b[k][0]], dtype=np.int64) for k in "cab")
    q = [Fraction(p, s) for p, s in b["q"][0]]
    s1 = math.lcm(*(v.denominator for v in q))
    num = np.array([[int(q[t] * s1 * int(v)) for v in bw[t]] for t in range(len(q))], dtype=np.int64)
    return c, num, a, s1 * s1


def load_dg(sim):
    pack = (sim / "pack_data.sv").read_text()
    const = lambda n: int(pack.split(f"localparam int {n} = ")[1].split(";")[0])
    cin, cout, side = const("N_CHANNEL_IN"), const("N_CHANNEL_OUT"), const("FEAT_INPUT_SIZE")
    d = np.loadtxt(sim / "d.txt", dtype=np.int64).reshape(cin, side, side)
    g = np.loadtxt(sim / "g.txt", dtype=np.int64)
    assert not g[:-cout * cin * 9].any()
    return d, g[-cout * cin * 9:].reshape(cout, cin, 3, 3)


def vmax_vector(algo):
    """4 canais de entrada e 2 de saida: |V| atinge o maximo (+ e -) na posicao de maior ganho.

    Posicao (p, p): p e a ultima coluna de C com soma de modulos maxima, que tambem e a linha de maior ganho dos
    pesos (linha [0 0 1] de B). Canal 0: D*sinal(C[:,p] C[:,p]^T) repetido; canal 1: o oposto; canal 2: +-D
    aleatorio; canal 3: +D. Saida 0: todos os pesos +G; saida 1: sinais aleatorios com magnitude G.
    """
    c, _, a, _ = load_build(algo)
    n, m = c.shape[0], a.shape[1]
    gain = np.abs(c).sum(0)
    p = int(np.flatnonzero(gain == gain.max())[-1])
    side = m * 2 + 2
    reps = math.ceil(side / m) + 1
    pat = np.where(np.outer(c[:, p], c[:, p]) < 0, -D_MAX, D_MAX)
    big = np.zeros((reps * m + n, reps * m + n), dtype=np.int64)
    big[:n, :n] = pat
    for r in range(reps):
        for k in range(reps):
            if r or k:
                big[r * m + 2:r * m + n, k * m + 2:k * m + n] = pat[2:, 2:]
    rng = np.random.default_rng(20261229)
    d = np.stack([big[:side, :side], -big[:side, :side], rng.choice([-D_MAX, D_MAX], (side, side)),
                  np.full((side, side), D_MAX)])
    g = np.stack([np.full((4, 3, 3), G_MAX), rng.choice([-G_MAX, G_MAX], (4, 3, 3))])
    return d, g


def compute(algo, d, g):
    """Saida (cout, out, out) sem wrap e pesos transformados; confere que cada no cabe nas larguras do nucleo."""
    k = CORES[algo]
    c, num, a, scale = load_build(algo)
    cin, side = d.shape[:2]
    cout = g.shape[0]
    n, m, f = c.shape[0], a.shape[1], k["frac"]
    out = side - 2
    tiles = (out + m - 1) // m

    def fits(x, bits, what):
        assert -(1 << (bits - 1)) <= int(x.min()) and int(x.max()) < (1 << (bits - 1)), (algo, what, bits)
        return x

    fits(d, k["nbits"], "d")
    fits(g, k["nbits"], "g")
    bias = scale // 2 if k["nearest"] else 0
    w = ((np.einsum("ri,oxij,kj->oxrk", num, g, num) << f) + bias) // scale
    fits(w, k["nbits"] + f, "W")
    pad = np.zeros((cin, tiles * m + 2, tiles * m + 2), dtype=np.int64)
    pad[:, :side, :side] = d
    x = np.stack([np.stack([pad[:, r * m:r * m + n, t * m:t * m + n] for t in range(tiles)], 1)
                  for r in range(tiles)], 1)
    v = fits(np.matmul(fits(np.matmul(c.T, x), k["V"], "V eixo 1"), c), k["V"], "V")
    pq = QUANT + f
    pb = (1 << (pq - 1)) if k["nearest"] else 0
    acc = 0
    for i in range(cin):
        prod = fits((v[i][None] * w[:, i][:, None, None] + pb) >> pq, k["M"], "produto")
        partial = fits(np.matmul(prod, a), k["ACC"], "inversa eixo 1")
        acc = fits(acc + fits(np.matmul(a.T, partial), k["ACC"], "inversa"), k["ACC"], "soma")
    s = acc.transpose(0, 1, 3, 2, 4).reshape(cout, tiles * m, tiles * m)[:, :out, :out]
    return w, s, scale


def pack_text(algo, d, g, w, s, scale):
    k = CORES[algo]
    c, _, a, _ = load_build(algo)
    cin, side = d.shape[:2]
    cout = g.shape[0]
    n, m, nbits = c.shape[0], a.shape[1], k["nbits"]
    wbits = nbits + k["frac"]
    out = side - 2
    x = d.transpose(0, 2, 1)
    feat_out = s.transpose(0, 2, 1).ravel().tolist()
    wflat = w.reshape(cout * cin, -1)
    lines = [row.tolist() for ch in x for row in ch] + wflat.tolist() + g.reshape(-1, 9).tolist()

    def flat(name, bits, rows):
        body = ",\n".join("    " + ", ".join(map(str, r)) for r in rows)
        return f"  const logic signed [{bits - 1}:0] {name}[{sum(len(r) for r in rows)}] = '{{\n{body}\n  }};\n"

    consts = dict(NBITS=nbits, WEIGHT_NBITS=wbits, V_NBITS=k["V"], M_NBITS=k["M"], ACC_NBITS=k["ACC"],
                  QUANT_BITS=QUANT, WEIGHT_TRANSFORM_SCALE=scale, EXACT_SCALED_WEIGHTS=0,
                  TRUNCATED_WEIGHT_TRANSFORM=1, WEIGHT_TRANSFORM_FRAC_BITS=k["frac"], EXTRA_FRAC_BITS=0,
                  RAW_SPATIAL_WEIGHTS=1, FIN2_SIZE=n * n, FOUT2_SIZE=m * m, FEAT_INPUT_SIZE=side,
                  FEAT_OUTPUT_SIZE=out, N_WINDOW=out // m, N_CHANNEL_IN=cin, N_CHANNEL_OUT=cout)
    return ("package pack_data;\n\n  timeunit 1ns;\n  timeprecision 1ps;\n\n"
            + "".join(f"  localparam int {key} = {v};\n" for key, v in consts.items())
            + flat("const_data", wbits, lines)
            + flat("const_feat_out", k["ACC"], [feat_out[i:i + 16] for i in range(0, len(feat_out), 16)])
            + "\nendpackage\n")


def dataset_dir(algo, name, d, g):
    cin, side = d.shape[:2]
    tag = f"sim-{side:03d}-{cin}-{g.shape[0]}-{name}-wide-nbits{CORES[algo]['nbits']}"
    return ROOT / "rtl" / CORES[algo]["arch"] / "data" / algo / "sim-wide" / tag


def main():
    for algo, k in CORES.items():
        items = [(name, *load_dg(SRC / src), src) for name, src in WORKLOADS.items()]
        items.append(("vmax", *vmax_vector(algo), None))
        for name, d, g, src in items:
            w, s, scale = compute(algo, d, g)
            dst = dataset_dir(algo, name, d, g)
            dst.mkdir(parents=True, exist_ok=True)
            (dst / "pack_data.sv").write_text(pack_text(algo, d, g, w, s, scale))
            (dst / "s.txt").write_text("".join(f"{v}\n" for v in s.ravel()))
            if src is None:
                (dst / "d.txt").write_text("".join(f"{v}\n" for v in d.ravel()))
                (dst / "g.txt").write_text("".join(f"{v}\n" for v in g.ravel()))
            meta = {"generator": "report/larguras-20261229/gen_wide.py (sem fast_convolution)",
                    "inputs": str((SRC / src).relative_to(ROOT)) if src else "d.txt/g.txt deste diretorio",
                    "nbits": k["nbits"], "widths": {x: k[x] for x in ("V", "M", "ACC")},
                    "rounding": "nearest" if k["nearest"] else "floor", "weight_frac_bits": k["frac"],
                    "channel_in": int(d.shape[0]), "channel_out": int(g.shape[0]), "image_side": int(d.shape[1])}
            (dst / "generation.json").write_text(json.dumps(meta, indent=2) + "\n")
            print(dst.relative_to(ROOT), "max|s| =", int(np.abs(s).max()))


if __name__ == "__main__":
    sys.exit(main())
