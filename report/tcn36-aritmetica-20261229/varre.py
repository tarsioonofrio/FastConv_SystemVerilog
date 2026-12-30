#!/usr/bin/env python3
"""Varredura da aritmetica do tcn36: bits fracionarios do peso F, do produto P, mais proximo x piso.

Independente de qualquer gerador e do wrap.py. Inteiros exatos: int64 com o limite de cada operacao conferido em
inteiros do Python (bound()), e os coeficientes dos pesos derivados em Fraction. As cargas sao os pares (d, g)
distintos dos datasets de report/wrap-20261229/datasets.csv.

Regra por (F, P): W~ = floor((num*2^F + meio) / escala); M = (V*W~ + meio) >> (8+F-P); Y = A^T M A;
por canal de entrada (Y + meio) >> P; soma. "meio" = metade do divisor (mais proximo) ou 0 (piso).

Uso: varre.py     grava cargas.csv, varredura.csv e varredura.md ao lado deste arquivo.
"""
import csv
import hashlib
import json
from fractions import Fraction
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
FS, PS = (0, 4, 6, 8, 10, 12), (0, 2, 4, 6, 8)

b = json.loads((ROOT / "rtl/conv6x6/data/tcn36/config/build.json").read_text())
C, B, A = ([[int(v) for v in r] for r in b[k][0]] for k in "cba")
q = [Fraction(p, s) for p, s in b["q"][0]]
QB = [[q[t] * v for v in B[t]] for t in range(len(q))]
DEN = 360
assert all((x * DEN).denominator == 1 for r in QB for x in r)
NUM = np.array([[int(x * DEN) for x in r] for r in QB], dtype=np.int64)
SCALE = DEN * DEN
C, A = np.array(C, dtype=np.int64), np.array(A, dtype=np.int64)
N, M_OUT = C.shape[0], A.shape[1]


def bound(x):
    assert x < 2 ** 62, x
    return x


def load(sim, cin, cout, side):
    d = np.array((sim / "d.txt").read_text().split(), dtype=np.int64).reshape(cin, side, side)
    g = np.array((sim / "g.txt").read_text().split(), dtype=np.int64)[-cout * cin * 9:].reshape(cout, cin, 3, 3)
    return d, g


def workloads():
    """(rotulo, d, g, numero de datasets que a usam)"""
    found = {}
    rows = list(csv.DictReader((ROOT / "report/wrap-20261229/datasets.csv").open()))
    for r in rows:
        arch, algo = r["nucleo"].split("/")
        sim = ROOT / "rtl" / arch / "data" / algo / "sim" / r["dataset"]
        d, g = load(sim, int(r["cin"]), int(r["cout"]), int(r["side"]))
        h = hashlib.sha1(d.tobytes() + b"|" + g.tobytes()).hexdigest()[:8]
        if h not in found:
            found[h] = [f"{d.shape[0]}x{g.shape[0]}-lado{d.shape[1]}", h, d, g, 0]
        found[h][4] += 1
    assert len(rows) == 114
    return sorted(found.values(), key=lambda w: (w[0], w[1]))


def prepare(d, g):
    """V de cada ladrilho, numerador dos pesos e convolucao verdadeira (sum g*d, sem dividir)."""
    cin, side = d.shape[:2]
    out = side - 2
    tiles = (out + M_OUT - 1) // M_OUT
    pad = np.zeros((cin, tiles * M_OUT + 2, tiles * M_OUT + 2), dtype=np.int64)
    pad[:, :side, :side] = d
    x = np.stack([np.stack([pad[:, r * M_OUT:r * M_OUT + N, t * M_OUT:t * M_OUT + N] for t in range(tiles)], 1)
                  for r in range(tiles)], 1)  # cin, T, T, n, n
    v = C.T @ x @ C
    wnum = np.einsum("ri,oxij,kj->oxrk", NUM, g, NUM)
    conv = np.zeros((g.shape[0], out, out), dtype=np.int64)
    for u in range(3):
        for w in range(3):
            conv += np.einsum("oi,irs->ors", g[:, :, u, w], d[:, u:u + out, w:w + out])
    return v, wnum, conv


def run(v, wnum, f, p, nearest, out):
    """Saida (cout, out, out) e o maximo absoluto de cada no, sem nenhum wrap."""
    cin, tiles = v.shape[0], v.shape[1]
    cout = wnum.shape[0]
    bound(int(np.abs(wnum).max()) << f)
    w = ((wnum << f) + (SCALE // 2 if nearest else 0)) // SCALE
    qs = 8 + f - p
    assert qs >= 0
    bound(int(np.abs(v).max()) * int(np.abs(w).max()) + (1 << qs))
    half_m = (1 << (qs - 1)) if nearest and qs else 0
    half_y = (1 << (p - 1)) if nearest and p else 0
    gain = int(np.abs(A).sum(0).max()) ** 2
    peak = {"V": int(np.abs(v).max()), "W": int(np.abs(w).max()), "M": 0, "inv": 0, "soma": 0}
    s = np.zeros((cout, tiles * M_OUT, tiles * M_OUT), dtype=np.int64)
    for o in range(cout):
        m = (v * w[o][:, None, None] + half_m) >> qs
        mmax = int(np.abs(m).max())
        bound(mmax * gain * cin + (1 << p))
        partial = m @ A
        y = A.T @ partial
        acc = np.cumsum((y + half_y) >> p, axis=0)
        peak["M"] = max(peak["M"], mmax)
        peak["inv"] = max(peak["inv"], int(np.abs(partial).max()), int(np.abs(y).max()) + half_y)
        peak["soma"] = max(peak["soma"], int(np.abs(acc).max()))
        s[o] = acc[-1].transpose(0, 2, 1, 3).reshape(tiles * M_OUT, tiles * M_OUT)
    return s[:, :out, :out], peak


def metrics(s, conv):
    ref = conv / 256
    err = s - ref
    return 1 - float((err ** 2).sum() / ((ref - ref.mean()) ** 2).sum()), float(np.abs(err).max())


def main():
    loads = workloads()
    with (HERE / "cargas.csv").open("w", newline="") as fh:
        out = csv.writer(fh, lineterminator="\n")
        out.writerow(["carga", "hash", "datasets"])
        out.writerows([w[0], w[1], w[4]] for w in loads)
    rows = []
    data = [(label, prepare(d, g), d.shape[1] - 2) for label, _, d, g, _ in loads]
    for nearest in (True, False):
        for f in FS:
            for p in PS:
                for label, (v, wnum, conv), o in data:
                    r2, emax = metrics(run(v, wnum, f, p, nearest, o)[0], conv)
                    rows.append({"regra": "proximo" if nearest else "piso", "F": f, "P": p, "carga": label,
                                 "r2": f"{r2:.6g}", "erro_max_codigos": f"{emax:.1f}"})
    with (HERE / "varredura.csv").open("w", newline="") as fh:
        out = csv.DictWriter(fh, rows[0].keys(), lineterminator="\n")
        out.writeheader()
        out.writerows(rows)

    cell = {}
    for r in rows:
        cell.setdefault((r["regra"], r["F"], r["P"]), []).append(r)
    md = ["# Varredura (gerado por varre.py)", ""]
    for rule in ("proximo", "piso"):
        for title, key, pick in (("menor R² nas 6 cargas", "r2", min), ("maior erro em códigos nas 6 cargas",
                                                                         "erro_max_codigos", max)):
            md += [f"## {'mais próximo' if rule == 'proximo' else 'piso'}: {title}", "",
                   "| F \\ P | " + " | ".join(map(str, PS)) + " |", "|" + " --- |" * (len(PS) + 1)]
            for f in FS:
                vals = [pick(float(r[key]) for r in cell[rule, f, p]) for p in PS]
                md.append(f"| {f} | " + " | ".join(f"{v:.5g}" if key == "r2" else f"{v:.0f}" for v in vals) + " |")
            md.append("")
    ok = sorted((f + p, f, p, rule) for (rule, f, p), rs in cell.items() if min(float(r["r2"]) for r in rs) >= 0.99)
    md += ["## Combinações com R² ≥ 0,99 nas 6 cargas (custo = F + P)", "",
           "| F + P | F | P | regra | menor R² | erro máx. |", "|" + " --- |" * 6]
    for cost, f, p, rule in ok:
        rs = cell[rule, f, p]
        md.append(f"| {cost} | {f} | {p} | {rule} | {min(float(r['r2']) for r in rs):.5f} | "
                  f"{max(float(r['erro_max_codigos']) for r in rs):.1f} |")
    md += ["", "## Por carga, mais próximo (R² / erro máximo em códigos)", "",
           "| F | P | " + " | ".join(w[0] + " " + w[1] for w in loads) + " |", "|" + " --- |" * (len(loads) + 2)]
    for f in FS:
        for p in PS:
            md.append(f"| {f} | {p} | " + " | ".join(
                f"{float(r['r2']):.4g} / {float(r['erro_max_codigos']):.0f}" for r in cell["proximo", f, p]) + " |")
    (HERE / "varredura.md").write_text("\n".join(md) + "\n")
    print("\n".join(md[:md.index('## Por carga, mais próximo (R² / erro máximo em códigos)')]))


if __name__ == "__main__":
    main()
