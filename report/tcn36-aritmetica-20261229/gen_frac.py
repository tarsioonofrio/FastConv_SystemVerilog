#!/usr/bin/env python3
"""Gera os datasets dos nucleos tcn36 -frac: pack_data.sv e s.txt (e d.txt/g.txt do vetor de V maximo).

Gerador local (o pacote fast_convolution nao esta neste ambiente), derivado de report/larguras-20261229/gen_wide.py,
de onde reusa a leitura de d/g, as matrizes, a lista de cargas e o vetor de V maximo. A aritmetica (regra -frac) e
propria, em numpy int64 sem wrap; a conferencia independente e check_frac.py, que nao importa este arquivo.
Grava em rtl/conv6x6/data/tcn36/sim-frac/.
"""
import importlib.util
import json
from pathlib import Path

import numpy as np

import larguras

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
spec = importlib.util.spec_from_file_location("gw", ROOT / "report/larguras-20261229/gen_wide.py")
gw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gw)

NBITS, QUANT, F, P = 20, 8, larguras.F, larguras.P
W = larguras.widths()
CORE = dict(V_NBITS=W["V"], M_NBITS=W["M"], ACC_NBITS=W["ACC"], WEIGHT_NBITS=W["W"], INV_NBITS=W["INV"],
            WEIGHT_FRAC_BITS=F, PRODUCT_FRAC_BITS=P)
DATA_NBITS = NBITS + F  # largura de const_data (pesos transformados + entradas)


def compute(d, g):
    c, num, a, scale = gw.load_build("tcn36")
    cin, side = d.shape[:2]
    cout, n, m = g.shape[0], c.shape[0], a.shape[1]
    out = side - 2
    tiles = (out + m - 1) // m

    def fits(x, bits, what):
        assert -(1 << (bits - 1)) <= int(x.min()) and int(x.max()) < (1 << (bits - 1)), (what, bits)
        return x

    w = fits(((np.einsum("ri,oxij,kj->oxrk", num, g, num) << F) + scale // 2) // scale, W["W"], "W")
    pad = np.zeros((cin, tiles * m + 2, tiles * m + 2), dtype=np.int64)
    pad[:, :side, :side] = fits(d, NBITS, "d")
    x = np.stack([np.stack([pad[:, r * m:r * m + n, t * m:t * m + n] for t in range(tiles)], 1)
                  for r in range(tiles)], 1)
    v = fits(c.T @ x @ c, W["V"], "V")
    q = QUANT + F - P
    acc = 0
    for i in range(cin):
        prod = fits((v[i][None] * w[:, i][:, None, None] + (1 << (q - 1))) >> q, W["M"], "M")
        y = fits(a.T @ fits(prod @ a, W["INV"], "parcial"), W["INV"], "inversa")
        acc = fits(acc + (fits(y + (1 << (P - 1)), W["INV"], "vies") >> P), W["ACC"], "soma")
    s = acc.transpose(0, 1, 3, 2, 4).reshape(cout, tiles * m, tiles * m)[:, :out, :out]
    return w, s, scale


def pack_text(d, g, w, s, scale):
    cin, side = d.shape[:2]
    cout = g.shape[0]
    out = side - 2
    feat_out = s.transpose(0, 2, 1).ravel().tolist()
    lines = [row.tolist() for ch in d.transpose(0, 2, 1) for row in ch] + w.reshape(cout * cin, -1).tolist() \
        + g.reshape(-1, 9).tolist()

    def flat(name, bits, rows):
        body = ",\n".join("    " + ", ".join(map(str, r)) for r in rows)
        return f"  const logic signed [{bits - 1}:0] {name}[{sum(len(r) for r in rows)}] = '{{\n{body}\n  }};\n"

    consts = dict(NBITS=NBITS, **CORE, QUANT_BITS=QUANT, WEIGHT_TRANSFORM_SCALE=scale, EXACT_SCALED_WEIGHTS=0,
                  TRUNCATED_WEIGHT_TRANSFORM=0, WEIGHT_TRANSFORM_FRAC_BITS=F, EXTRA_FRAC_BITS=0,
                  RAW_SPATIAL_WEIGHTS=1, FIN2_SIZE=64, FOUT2_SIZE=36, FEAT_INPUT_SIZE=side, FEAT_OUTPUT_SIZE=out,
                  N_WINDOW=out // 6, N_CHANNEL_IN=cin, N_CHANNEL_OUT=cout)
    return ("package pack_data;\n\n  timeunit 1ns;\n  timeprecision 1ps;\n\n"
            + "".join(f"  localparam int {k} = {v};\n" for k, v in consts.items())
            + flat("const_data", DATA_NBITS, lines)
            + flat("const_feat_out", W["ACC"], [feat_out[i:i + 16] for i in range(0, len(feat_out), 16)])
            + "\nendpackage\n")


def main():
    items = [(name, *gw.load_dg(gw.SRC / src), src) for name, src in gw.WORKLOADS.items()]
    items.append(("vmax", *gw.vmax_vector("tcn36"), None))
    for name, d, g, src in items:
        w, s, scale = compute(d, g)
        cin, side = d.shape[:2]
        dst = ROOT / "rtl/conv6x6/data/tcn36/sim-frac" / \
            f"sim-{side:03d}-{cin}-{g.shape[0]}-{name}-frac{F}-p{P}-nbits{NBITS}"
        dst.mkdir(parents=True, exist_ok=True)
        (dst / "pack_data.sv").write_text(pack_text(d, g, w, s, scale))
        (dst / "s.txt").write_text("".join(f"{v}\n" for v in s.ravel()))
        if src is None:
            (dst / "d.txt").write_text("".join(f"{v}\n" for v in d.ravel()))
            (dst / "g.txt").write_text("".join(f"{v}\n" for v in g.ravel()))
        meta = {"generator": "report/tcn36-aritmetica-20261229/gen_frac.py (sem fast_convolution)",
                "inputs": str((gw.SRC / src).relative_to(ROOT)) if src else "d.txt/g.txt deste diretorio",
                "nbits": NBITS, "core": CORE, "rounding": "nearest", "channel_in": int(cin),
                "channel_out": int(g.shape[0]), "image_side": int(side)}
        (dst / "generation.json").write_text(json.dumps(meta, indent=2) + "\n")
        print(dst.relative_to(ROOT), "max|s| =", int(np.abs(s).max()))


if __name__ == "__main__":
    main()
