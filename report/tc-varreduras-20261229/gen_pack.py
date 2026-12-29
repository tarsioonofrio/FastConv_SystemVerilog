#!/usr/bin/env python3
"""Monta pack_data.sv e s.txt a partir de d.txt/g.txt versionados, sem o pacote fast_convolution.

A aritmetica e a de report/wrap-20261229/wrap.py (contrato dos RTLs round-column, arredondamento nearest, sem bits
extras de produto). O layout do pacote foi conferido byte a byte contra pacotes versionados (--check).

    gen_pack.py --check                       regrava em memoria os pacotes versionados e compara byte a byte
    gen_pack.py --layers                      cria os datasets tcn16 NBITS=20 das camadas a partir dos d/g do bsn16
"""
import argparse
import json
import re
import shutil
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "report/wrap-20261229"))
from wrap import load_build, wrap  # noqa: E402

DATA = ROOT / "rtl/conv4x4/data"
LAYERS = ("022-16-16-l21c1", "012-16-16-l31c1", "007-16-16-l41c1", "042-16-16-l10c1")


def compute(algo, d, g, nbits, frac):
    """d: (cin, side, side), g: (cout, cin, 3, 3). Devolve pesos, s (orientacao do s.txt) e o bsn/tcn H^2."""
    c, num, a, scale = load_build(algo)
    cin, side = d.shape[:2]
    cout = g.shape[0]
    n, m = c[0].shape[0], a[0].shape[1]
    tiles = (side - 2 + m - 1) // m
    w = ((np.einsum("ri,oxij,kj->oxrk", num[0], g, num[1]) << frac) + scale // 2) // scale
    assert np.array_equal(w, wrap(w, nbits + frac)), "peso fora de NBITS+F"
    pad = np.zeros((cin, tiles * m + 2, tiles * m + 2), dtype=np.int64)
    pad[:, :side, :side] = d
    X = np.stack([np.stack([pad[:, r * m:r * m + n, k * m:k * m + n] for k in range(tiles)], 1)
                  for r in range(tiles)], 1)
    V = wrap(np.matmul(wrap(np.matmul(c[0].T, X), nbits), c[1]), nbits)
    pq = 8 + frac
    acc = 0
    for x in range(cin):
        M = wrap((V[x][None] * w[:, x][:, None, None] + (1 << (pq - 1))) >> pq, nbits)
        P = wrap(np.matmul(M, a[1]), nbits)
        acc = wrap(acc + wrap(np.matmul(a[0].T, P), nbits), nbits)
    s = acc.transpose(0, 1, 3, 2, 4).reshape(cout, tiles * m, tiles * m)[:, :side - 2, :side - 2]
    return w, s, scale


def pack_text(d, g, w, s, scale, nbits, frac):
    cin, side = d.shape[:2]
    cout = g.shape[0]
    out, m, n = side - 2, 4, 6
    tiles = (out + m - 1) // m
    h2 = w.shape[2] * w.shape[3]
    x = d.transpose(0, 2, 1)  # o pacote guarda cada mapa transposto
    fo = s.transpose(0, 2, 1)
    pad = np.zeros((cin, tiles * m + 2, tiles * m + 2), dtype=np.int64)
    pad[:, :side, :side] = x
    fin = np.array([pad[c, r * m:r * m + n, k * m:k * m + n].ravel()
                    for c in range(cin) for k in range(tiles) for r in range(tiles)])
    opad = np.zeros((cout, tiles * m, tiles * m), dtype=np.int64)
    opad[:, :out, :out] = fo
    fob = np.array([opad[c, r * m:r * m + m, k * m:k * m + m].T.ravel()
                    for c in range(cout) for k in range(tiles) for r in range(tiles)])

    def flat(name, bits, *blocks):
        size = sum(len(v) for lines in blocks for v in lines)
        body = ",\n\n".join(",\n".join("    " + ", ".join(map(str, v)) for v in lines) for lines in blocks)
        return f"  const logic signed [{bits - 1}:0] {name}[{size}] = '{{\n{body}\n  }};\n"

    def table(name, bits, rows):
        body = ",\n".join("    '{" + ", ".join(map(str, v)) + "}" for v in rows)
        return f"  const logic signed [{bits - 1}:0] {name}[{len(rows)}][{len(rows[0])}] = '{{\n{body}\n  }};\n"

    wbits = nbits + frac
    wflat = w.reshape(cout * cin, h2)
    data_blocks = ([row.tolist() for ch in x for row in ch], wflat.tolist(), g.reshape(-1, 9).tolist())
    fo_flat = fo.ravel().tolist()
    consts = dict(NBITS=nbits, WEIGHT_NBITS=wbits, QUANT_BITS=8, WEIGHT_TRANSFORM_SCALE=scale,
                  EXACT_SCALED_WEIGHTS=0, TRUNCATED_WEIGHT_TRANSFORM=1, WEIGHT_TRANSFORM_FRAC_BITS=frac,
                  EXTRA_FRAC_BITS=0, RAW_SPATIAL_WEIGHTS=1, FIN1_SIZE=len(fin), FIN2_SIZE=n * n,
                  FOUT1_SIZE=len(fob), FOUT2_SIZE=m * m, FEAT_INPUT_SIZE=side, FEAT_OUTPUT_SIZE=out,
                  N_WINDOW=out // m, N_CHANNEL_IN=cin, N_CHANNEL_OUT=cout)
    return ("package pack_data;\n\n  timeunit 1ns;\n  timeprecision 1ps;\n\n"
            + "".join(f"  localparam int {k} = {v};\n" for k, v in consts.items())
            + flat("const_data", wbits, *data_blocks)
            + table("const_weight", wbits, wflat.tolist())
            + table("const_feat_in", nbits, fin.tolist())
            + table("const_feat_out_batch", nbits, fob.tolist())
            + flat("const_feat_out", nbits, [fo_flat[i:i + 16] for i in range(0, len(fo_flat), 16)])
            + "\nendpackage\n")


def read_inputs(sim):
    j = json.loads((sim / "generation.json").read_text())["workload"]
    side, cin, cout = j["image_side"], j["channel_in"], j["channel_out"]
    d = np.loadtxt(sim / "d.txt", dtype=np.int64).reshape(cin, side, side)
    g = np.loadtxt(sim / "g.txt", dtype=np.int64)
    assert not g[:-cout * cin * 9].any()
    return j, d, g[-cout * cin * 9:].reshape(cout, cin, 3, 3)


def build(algo, source, nbits, frac):
    j, d, g = read_inputs(source)
    w, s, scale = compute(algo, d, g, nbits, frac)
    return j, pack_text(d, g, w, s, scale, nbits, frac), "".join(f"{v}\n" for v in s.ravel())


def numbers(pack):
    """Valores dos arrays, ignorando larguras, cabecalho e quebras de linha."""
    return {m[0]: re.findall(r"-?\d+", m[1])
            for m in re.findall(r"(const_\w+)(?:\[\d+\])+ = '\{(.*?)\n  \};", pack, re.S)}


def check():
    targets = [(a, p) for a, pat in (("bsn16", "*-trunc-frac0-extra0-round-nbits16"),
                                     ("tcn16", "*-trunc-frac6*-round-nbits20"))
               for p in sorted((DATA / a / "sim").glob("sim-" + pat))]
    bad = 0
    for algo, sim in targets:
        j = json.loads((sim / "generation.json").read_text())["workload"]
        _, pack, s = build(DATA / algo, sim, j["nbits"], j.get("weight_transform_frac_bits", 0))
        ref = (sim / "pack_data.sv").read_text()
        # pacotes do gerador antigo (sem EXTRA_FRAC_BITS no cabecalho): so os valores dos arrays sao comparaveis
        old = "EXTRA_FRAC_BITS" not in ref
        ok_pack = numbers(pack) == numbers(ref) if old else pack == ref
        ok_s = s.split() == (sim / "s.txt").read_text().split()
        bad += not (ok_pack and ok_s)
        kind = "valores dos arrays (formato antigo)" if old else "byte a byte"
        print(f"{algo} {sim.name}: pack_data {kind}={'igual' if ok_pack else 'DIFERENTE'} "
              f"s.txt={'igual' if ok_s else 'DIFERENTE'}")
    print(f"{len(targets)} pacotes, {bad} diferentes")
    return bad or not targets


def layers():
    for tag in LAYERS:
        src = DATA / "bsn16/sim" / f"sim-{tag}-trunc-frac0-extra0-round-nbits16"
        dst = DATA / "tcn16/sim" / f"sim-{tag}-trunc-frac6-extra0-round-nbits20"
        j, pack, s = build(DATA / "tcn16", src, 20, 6)
        dst.mkdir(exist_ok=True)
        for f in ("d.txt", "g.txt"):
            shutil.copyfile(src / f, dst / f)
        (dst / "pack_data.sv").write_text(pack)
        (dst / "s.txt").write_text(s)
        j.update(nbits=20, weight_transform_frac_bits=6, weight_transform_scale=576)
        meta = {"generator": {"method": "report/tc-varreduras-20261229/gen_pack.py --layers",
                              "inputs": str(src.relative_to(ROOT)),
                              "note": "sem fast_convolution; pacote conferido por gen_pack.py --check"},
                "workload": j}
        (dst / "generation.json").write_text(json.dumps(meta, indent=2) + "\n")
        print(dst.relative_to(ROOT))


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--layers", action="store_true")
    args = ap.parse_args()
    sys.exit(check() if args.check else layers())
