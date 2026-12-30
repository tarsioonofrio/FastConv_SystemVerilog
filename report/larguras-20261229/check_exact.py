#!/usr/bin/env python3
"""Conferencia independente dos nucleos -wide, so com inteiros do Python e Fraction (sem numpy, sem wrap.py,
sem gen_wide.py).

Para cada um dos 114 datasets de report/wrap-20261229/datasets.csv e para os vetores de V maximo, com os dois
nucleos: calcula a saida exata sob a regra de arredondamento declarada, sem nenhum wrap; conta, em cada no, os
valores que nao cabem na largura informada; compara com a convolucao verdadeira (soma g*d / 256) e confere o
limite de arredondamento pixel a pixel. Tambem compara com o s.txt dos datasets -wide (gerados por gen_wide.py)
da mesma carga. Cargas (d, g) repetidas sao calculadas uma vez.

Uso: check_exact.py [--old]     --old usa as larguras antigas (controle negativo: deve acusar estouros)
Grava check.csv (ou check-old.csv) ao lado deste arquivo. Sai com 1 se houver estouro, limite violado ou s.txt
diferente (com --old, sai com 0 somente se houver estouro nos dois nucleos).
"""
import csv
import hashlib
import json
import random
import sys
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
NODES = ["d", "g", "V_eixo1", "V", "W", "produto", "inv_eixo1", "inv", "soma"]
CORES = {
    "tcn16": dict(arch="conv4x4", nbits=16, frac=6, nearest=True, wide=dict(V=18, M=20, ACC=37)),
    "tcn36": dict(arch="conv6x6", nbits=20, frac=0, nearest=False, wide=dict(V=22, M=20, ACC=42)),
}


def widths(core, old):
    k = CORES[core]
    nb = k["nbits"]
    w = dict(V=nb, M=nb, ACC=nb) if old else k["wide"]
    return {"d": nb, "g": nb, "V_eixo1": w["V"], "V": w["V"], "W": nb + k["frac"], "produto": w["M"],
            "inv_eixo1": w["ACC"], "inv": w["ACC"], "soma": w["ACC"]}


def matmul(x, y):
    cols = list(zip(*y))
    return [[sum(a * b for a, b in zip(row, col)) for col in cols] for row in x]


def transpose(x):
    return [list(r) for r in zip(*x)]


def matrices(core):
    b = json.loads((ROOT / "rtl" / CORES[core]["arch"] / "data" / core / "config/build.json").read_text())
    c, bw, a = ([[int(v) for v in r] for r in b[key][0]] for key in "cba")
    q = [Fraction(p, s) for p, s in b["q"][0]]
    qb = [[q[t] * v for v in bw[t]] for t in range(len(q))]
    return c, qb, a


def identity_check(core, trials=50):
    """A^T [ (QB g QB^T) . (C^T X C) ] A == correlacao 3x3 de X com g, exatamente."""
    c, qb, a = matrices(core)
    n, m = len(c), len(a[0])
    rng = random.Random(1)
    for _ in range(trials):
        x = [[rng.randint(-811, 811) for _ in range(n)] for _ in range(n)]
        g = [[rng.randint(-973, 973) for _ in range(3)] for _ in range(3)]
        w = matmul(matmul(qb, g), transpose(qb))
        v = matmul(matmul(transpose(c), x), c)
        y = matmul(matmul(transpose(a), [[p * q for p, q in zip(r, s)] for r, s in zip(w, v)]), a)
        ref = [[sum(g[i][j] * x[r + i][s + j] for i in range(3) for j in range(3)) for s in range(m)]
               for r in range(m)]
        assert y == ref, (core, "identidade falhou")


def run(core, d, g, old):
    """d[cin][lado][lado], g[cout][cin][3][3] em int."""
    k = CORES[core]
    c, qb, a = matrices(core)
    ct, at = transpose(c), transpose(a)
    aabs = [[abs(v) for v in r] for r in a]
    aabst = transpose(aabs)
    bits = widths(core, old)
    lim = {no: 1 << (bits[no] - 1) for no in NODES}
    over = dict.fromkeys(NODES, 0)
    peak = dict.fromkeys(NODES, 0)

    def node(no, rows):
        h = lim[no]
        for row in rows:
            for v in row:
                if not -h <= v < h:
                    over[no] += 1
                if abs(v) > peak[no]:
                    peak[no] = abs(v)
        return rows

    cin, cout, side = len(d), len(g), len(d[0])
    n, m = len(c), len(a[0])
    out = side - 2
    tiles = (out + m - 1) // m
    span = tiles * m + 2
    pad = [[[d[i][r][s] if r < side and s < side else 0 for s in range(span)] for r in range(span)]
           for i in range(cin)]
    for i in range(cin):
        node("d", d[i])
    frac, pq = k["frac"], 8 + k["frac"]
    half = Fraction(1, 2) if k["nearest"] else Fraction(0)
    weights = {}
    for o in range(cout):
        for i in range(cin):
            node("g", g[o][i])
            exact = matmul(matmul(qb, g[o][i]), transpose(qb))
            weights[o, i] = node("W", [[((x * (1 << frac)) + half).__floor__() for x in r] for r in exact])
    pb = (1 << (pq - 1)) if k["nearest"] else 0
    s = [[[0] * (tiles * m) for _ in range(tiles * m)] for _ in range(cout)]
    err_max = 0  # max |256*y - conv|
    bound_max = 0  # limite correspondente (na mesma unidade)
    bound_viol = 0
    pairs = []  # (saida, soma g*d) dos pixels validos, para o R2
    for tr in range(tiles):
        for tc in range(tiles):
            v = []
            for i in range(cin):
                x = [row[tc * m:tc * m + n] for row in pad[i][tr * m:tr * m + n]]
                v.append(node("V", matmul(node("V_eixo1", matmul(ct, x)), c)))
            # limite: 128*|256y - conv| <= |A|^T (128*128 + |V|) |A| (tcn16); |256y - conv| <= |A|^T (256+|V|) |A|
            unit = 128 if k["nearest"] else 1
            add = 128 * 128 if k["nearest"] else 256
            bsum = [[0] * m for _ in range(m)]
            for i in range(cin):
                t = matmul(matmul(aabst, [[add + abs(z) for z in r] for r in v[i]]), aabs)
                bsum = [[p + q for p, q in zip(r1, r2)] for r1, r2 in zip(bsum, t)]
            for o in range(cout):
                acc = [[0] * m for _ in range(m)]
                for i in range(cin):
                    prod = node("produto", [[(p * q + pb) >> pq for p, q in zip(r1, r2)]
                                            for r1, r2 in zip(v[i], weights[o, i])])
                    y = node("inv", matmul(at, node("inv_eixo1", matmul(prod, a))))
                    acc = node("soma", [[p + q for p, q in zip(r1, r2)] for r1, r2 in zip(acc, y)])
                for r in range(m):
                    for q in range(m):
                        row, col = tr * m + r, tc * m + q
                        s[o][row][col] = acc[r][q]
                        if row < out and col < out:
                            conv = sum(g[o][i][u][w] * pad[i][row + u][col + w]
                                       for i in range(cin) for u in range(3) for w in range(3))
                            err = abs(256 * acc[r][q] - conv)
                            err_max = max(err_max, err)
                            bound_max = max(bound_max, Fraction(bsum[r][q], unit))
                            bound_viol += unit * err > bsum[r][q]
                            pairs.append((acc[r][q], conv))
    mean = sum(c / 256 for _, c in pairs) / len(pairs)
    r2 = 1 - (sum((y - c / 256) ** 2 for y, c in pairs) / sum((c / 256 - mean) ** 2 for _, c in pairs))
    flat = [s[o][r][q] for o in range(cout) for r in range(out) for q in range(out)]
    need = {no: (peak[no].bit_length() + 1) for no in NODES}
    return {"r2": r2, "max_ref": max(abs(c) for _, c in pairs) / 256, "over": over, "need": need, "peak": peak, "bits": bits, "s": flat,
            "err_codes": err_max / 256, "bound_codes": float(bound_max) / 256, "bound_viol": bound_viol}


def read_ints(path):
    return [int(x) for x in path.read_text().split()]


def load(sim, cin=None, cout=None, side=None):
    d = read_ints(sim / "d.txt")
    g = read_ints(sim / "g.txt")[-cout * cin * 9:]
    d = [[[d[(i * side + r) * side + s] for s in range(side)] for r in range(side)] for i in range(cin)]
    g = [[[[g[((o * cin + i) * 3 + u) * 3 + w] for w in range(3)] for u in range(3)] for i in range(cin)]
         for o in range(cout)]
    return d, g


def main():
    old = "--old" in sys.argv[1:]
    for core in CORES:
        identity_check(core)
    print("identidade exata (A, B, C, Q) conferida para tcn16 e tcn36")
    wide = {}  # (core, hash da carga) -> (dir, s.txt)
    jobs = []  # (rotulo, cin, cout, side, dir de d/g, cores)
    for r in csv.DictReader((ROOT / "report/wrap-20261229/datasets.csv").open()):
        arch, algo = r["nucleo"].split("/")
        jobs.append((f"{r['nucleo']}/{r['dataset']}", int(r["cin"]), int(r["cout"]), int(r["side"]),
                     ROOT / "rtl" / arch / "data" / algo / "sim" / r["dataset"], tuple(CORES)))
    n_wrap = len(jobs)
    for core, k in CORES.items():
        for sim in sorted((ROOT / "rtl" / k["arch"] / "data" / core / "sim-wide").iterdir()):
            meta = json.loads((sim / "generation.json").read_text())
            src = sim if meta["inputs"].startswith("d.txt") else ROOT / meta["inputs"]
            key = (core, hashlib.sha1((" ".join((src / "d.txt").read_text().split()) + "|" +
                                       " ".join((src / "g.txt").read_text().split())).encode()).hexdigest())
            wide[key] = (sim, read_ints(sim / "s.txt"))
            if "-vmax-" in sim.name:
                jobs.append((f"{core}/{sim.name}", meta["channel_in"], meta["channel_out"], meta["image_side"], sim,
                             (core,)))
    cache, rows, compared = {}, [], set()
    for label, cin, cout, side, sim, cores in jobs:
        h = hashlib.sha1((" ".join((sim / "d.txt").read_text().split()) + "|" +
                          " ".join((sim / "g.txt").read_text().split())).encode()).hexdigest()
        for core in cores:
            key = (core, h)
            if key not in cache:
                res = run(core, *load(sim, cin, cout, side), old)
                res["s_txt"] = "-"
                if key in wide:
                    res["s_txt"] = "igual" if res["s"] == wide[key][1] else "DIFERENTE"
                    compared.add(key)
                cache[key] = res
                print(f"{core} carga {h[:8]} ({cin}x{cout}, lado {side}): estouros={sum(res['over'].values())} "
                      f"erro_max={res['err_codes']:.3f} limite={res['bound_codes']:.1f} max_ref={res['max_ref']:.0f} "
                      f"r2={res['r2']:.4f} s.txt={res['s_txt']}",
                      flush=True)
            res = cache[key]
            rows.append({"dataset": label, "nucleo_testado": core, "carga": h[:8],
                         "estouros": sum(res["over"].values()),
                         "nos_com_estouro": " ".join(no for no in NODES if res["over"][no]),
                         **{f"bits_{no}": f"{res['need'][no]}/{res['bits'][no]}" for no in NODES},
                         "max_V": res["peak"]["V"], "erro_max_codigos": f"{res['err_codes']:.4f}",
                         "limite_codigos": f"{res['bound_codes']:.2f}", "limite_violado": res["bound_viol"], "max_ref_codigos": f"{res['max_ref']:.0f}", "r2": f"{res['r2']:.4f}",
                         "s_txt_wide": res["s_txt"]})
    with (HERE / ("check-old.csv" if old else "check.csv")).open("w", newline="") as fh:
        w = csv.DictWriter(fh, rows[0].keys(), lineterminator="\n")
        w.writeheader()
        w.writerows(rows)
    over = {core: sum(r["estouros"] > 0 for r in rows if r["nucleo_testado"] == core) for core in CORES}
    viol = sum(r["limite_violado"] for r in rows)
    diff = sum(r["s_txt_wide"] == "DIFERENTE" for r in rows)
    print(f"datasets de wrap={n_wrap} linhas={len(rows)} linhas_com_estouro={over} "
          f"limite_violado={viol} s_txt_diferente={diff} datasets_wide_comparados={len(compared)}/{len(wide)}")
    if old:
        return 0 if all(over.values()) else 1
    return 1 if any(over.values()) or viol or diff or len(compared) != len(wide) else 0


if __name__ == "__main__":
    sys.exit(main())
