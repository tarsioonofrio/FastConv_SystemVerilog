#!/usr/bin/env python3
"""Conferencia independente dos nucleos tcn36 -frac, so com inteiros do Python e Fraction (sem numpy, sem wrap.py,
sem gen_frac.py, sem varre.py).

Para cada um dos 114 datasets de report/wrap-20261229/datasets.csv e para o vetor de V maximo: saida exata sob a
regra declarada (F = 12, P = 6, mais proximo), sem wrap; conta em cada no os valores que nao cabem na largura;
compara com a convolucao verdadeira (soma g*d / 256) e confere o limite numerico pixel a pixel; compara com o s.txt
dos datasets sim-frac da mesma carga. Cargas (d, g) repetidas sao calculadas uma vez.

Limite por pixel (a, b), somado nos canais: sum_jk |A_ja A_kb| (2^-P/2 + |V_jk| 2^-F/512) + 1/2.

Uso: check_frac.py [--old]   --old usa as larguras do -wide (V/W/M/inv/soma = 22/20/20/42/42; controle negativo)
Grava check.csv (ou check-old.csv).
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
F, P, QUANT = 12, 6, 8
WIDTHS = {"d": 20, "g": 20, "V_eixo1": 22, "V": 22, "W": 19, "produto": 26, "inv_eixo1": 39, "inv": 39, "soma": 42}
OLD = {"d": 20, "g": 20, "V_eixo1": 22, "V": 22, "W": 20, "produto": 20, "inv_eixo1": 42, "inv": 42, "soma": 42}


def matmul(x, y):
    cols = list(zip(*y))
    return [[sum(a * b for a, b in zip(row, col)) for col in cols] for row in x]


def transpose(x):
    return [list(r) for r in zip(*x)]


def matrices():
    b = json.loads((ROOT / "rtl/conv6x6/data/tcn36/config/build.json").read_text())
    c, bw, a = ([[int(v) for v in r] for r in b[key][0]] for key in "cba")
    q = [Fraction(p, s) for p, s in b["q"][0]]
    return c, [[q[t] * v for v in bw[t]] for t in range(len(q))], a


def identity_check(trials=50):
    """A^T [ (QB g QB^T) . (C^T X C) ] A == correlacao 3x3 de X com g, exatamente."""
    c, qb, a = matrices()
    rng = random.Random(1)
    for _ in range(trials):
        x = [[rng.randint(-811, 811) for _ in range(8)] for _ in range(8)]
        g = [[rng.randint(-973, 973) for _ in range(3)] for _ in range(3)]
        w = matmul(matmul(qb, g), transpose(qb))
        v = matmul(matmul(transpose(c), x), c)
        y = matmul(matmul(transpose(a), [[p * q for p, q in zip(r, s)] for r, s in zip(w, v)]), a)
        assert y == [[sum(g[i][j] * x[r + i][s + j] for i in range(3) for j in range(3)) for s in range(6)]
                     for r in range(6)], "identidade falhou"


def run(d, g, bits):
    """d[cin][lado][lado], g[cout][cin][3][3] em int."""
    c, qb, a = matrices()
    ct, at = transpose(c), transpose(a)
    aabs = [[abs(v) for v in r] for r in a]
    aabst = transpose(aabs)
    over = dict.fromkeys(bits, 0)
    peak = dict.fromkeys(bits, 0)

    def node(no, rows):
        h = 1 << (bits[no] - 1)
        for row in rows:
            for v in row:
                if not -h <= v < h:
                    over[no] += 1
                if abs(v) > peak[no]:
                    peak[no] = abs(v)
        return rows

    cin, cout, side = len(d), len(g), len(d[0])
    out = side - 2
    tiles = (out + 5) // 6
    span = tiles * 6 + 2
    pad = [[[d[i][r][s] if r < side and s < side else 0 for s in range(span)] for r in range(span)]
           for i in range(cin)]
    for i in range(cin):
        node("d", d[i])
    weights = {}
    for o in range(cout):
        for i in range(cin):
            node("g", g[o][i])
            exact = matmul(matmul(qb, g[o][i]), transpose(qb))
            weights[o, i] = node("W", [[(x * (1 << F) + Fraction(1, 2)).__floor__() for x in r] for r in exact])
    q = QUANT + F - P
    half_m, half_y = 1 << (q - 1), 1 << (P - 1)
    s = [[[0] * (tiles * 6) for _ in range(tiles * 6)] for _ in range(cout)]
    # limite em unidades de 1/SCALE codigos: SCALE = 512*2^F
    scale = 512 << F
    weight_term = 1                       # |V| * 2^-F / 512 = |V| / SCALE
    prod_term = scale >> (P + 1)          # 2^-P / 2
    err_max = bound_max = viol = 0
    pairs = []
    for tr in range(tiles):
        for tc in range(tiles):
            v = []
            for i in range(cin):
                x = [row[tc * 6:tc * 6 + 8] for row in pad[i][tr * 6:tr * 6 + 8]]
                v.append(node("V", matmul(node("V_eixo1", matmul(ct, x)), c)))
            bsum = [[0] * 6 for _ in range(6)]
            for i in range(cin):
                t = matmul(matmul(aabst, [[prod_term + weight_term * abs(z) for z in r] for r in v[i]]), aabs)
                bsum = [[p + z + scale // 2 for p, z in zip(r1, r2)] for r1, r2 in zip(bsum, t)]
            for o in range(cout):
                acc = [[0] * 6 for _ in range(6)]
                for i in range(cin):
                    prod = node("produto", [[(p * z + half_m) >> q for p, z in zip(r1, r2)]
                                            for r1, r2 in zip(v[i], weights[o, i])])
                    y = node("inv", matmul(at, node("inv_eixo1", matmul(prod, a))))
                    node("inv", [[z + half_y for z in r] for r in y])
                    acc = node("soma", [[p + ((z + half_y) >> P) for p, z in zip(r1, r2)] for r1, r2 in zip(acc, y)])
                for r in range(6):
                    for k in range(6):
                        row, col = tr * 6 + r, tc * 6 + k
                        s[o][row][col] = acc[r][k]
                        if row < out and col < out:
                            conv = sum(g[o][i][u][w] * pad[i][row + u][col + w]
                                       for i in range(cin) for u in range(3) for w in range(3))
                            err = abs(256 * acc[r][k] - conv)      # em 1/256 de codigo
                            err_max = max(err_max, err)
                            bound_max = max(bound_max, bsum[r][k])
                            viol += err * (scale // 256) > bsum[r][k]
                            pairs.append((acc[r][k], conv))
    n = len(pairs)
    total = sum(conv for _, conv in pairs)
    num = sum((256 * y - conv) ** 2 for y, conv in pairs)
    den = sum((n * conv - total) ** 2 for _, conv in pairs)
    return {"r2": 1 - float(Fraction(num * n * n, den)), "over": over, "peak": peak,
            "need": {k: peak[k].bit_length() + 1 for k in bits},
            "s": [s[o][r][k] for o in range(cout) for r in range(out) for k in range(out)],
            "err": err_max / 256, "bound": bound_max / scale, "viol": viol,
            "max_ref": max(abs(c) for _, c in pairs) / 256}


def load(sim, cin, cout, side):
    d = [int(x) for x in (sim / "d.txt").read_text().split()]
    g = [int(x) for x in (sim / "g.txt").read_text().split()][-cout * cin * 9:]
    d = [[[d[(i * side + r) * side + s] for s in range(side)] for r in range(side)] for i in range(cin)]
    g = [[[[g[((o * cin + i) * 3 + u) * 3 + w] for w in range(3)] for u in range(3)] for i in range(cin)]
         for o in range(cout)]
    return d, g


def digest(sim):
    return hashlib.sha1((" ".join((sim / "d.txt").read_text().split()) + "|" +
                         " ".join((sim / "g.txt").read_text().split())).encode()).hexdigest()


def main():
    old = "--old" in sys.argv[1:]
    bits = OLD if old else WIDTHS
    identity_check()
    print("identidade exata (A, B, C, Q) conferida")
    frac, jobs = {}, []
    for r in csv.DictReader((ROOT / "report/wrap-20261229/datasets.csv").open()):
        arch, algo = r["nucleo"].split("/")
        jobs.append((f"{r['nucleo']}/{r['dataset']}", int(r["cin"]), int(r["cout"]), int(r["side"]),
                     ROOT / "rtl" / arch / "data" / algo / "sim" / r["dataset"]))
    n_wrap = len(jobs)
    for sim in sorted((ROOT / "rtl/conv6x6/data/tcn36/sim-frac").iterdir()):
        meta = json.loads((sim / "generation.json").read_text())
        src = sim if meta["inputs"].startswith("d.txt") else ROOT / meta["inputs"]
        frac[digest(src)] = [int(x) for x in (sim / "s.txt").read_text().split()]
        if "-vmax-" in sim.name:
            jobs.append((f"tcn36/{sim.name}", meta["channel_in"], meta["channel_out"], meta["image_side"], sim))
    cache, rows, compared = {}, [], set()
    for label, cin, cout, side, sim in jobs:
        h = digest(sim)
        if h not in cache:
            res = run(*load(sim, cin, cout, side), bits)
            res["s_txt"] = "-"
            if h in frac:
                res["s_txt"] = "igual" if res["s"] == frac[h] else "DIFERENTE"
                compared.add(h)
            cache[h] = res
            print(f"carga {h[:8]} ({cin}x{cout}, lado {side}): estouros={sum(res['over'].values())} "
                  f"r2={res['r2']:.5f} erro_max={res['err']:.2f} limite={res['bound']:.1f} "
                  f"limite_violado={res['viol']} s.txt={res['s_txt']}", flush=True)
        res = cache[h]
        rows.append({"dataset": label, "carga": h[:8], "estouros": sum(res["over"].values()),
                     "nos_com_estouro": " ".join(k for k in bits if res["over"][k]),
                     **{f"bits_{k}": f"{res['need'][k]}/{bits[k]}" for k in bits},
                     "r2": f"{res['r2']:.5f}", "erro_max_codigos": f"{res['err']:.4f}",
                     "limite_codigos": f"{res['bound']:.2f}", "limite_violado": res["viol"],
                     "max_ref_codigos": f"{res['max_ref']:.0f}", "s_txt_frac": res["s_txt"]})
    with (HERE / ("check-old.csv" if old else "check.csv")).open("w", newline="") as fh:
        w = csv.DictWriter(fh, rows[0].keys(), lineterminator="\n")
        w.writeheader()
        w.writerows(rows)
    bad = sum(r["estouros"] > 0 for r in rows)
    viol = sum(r["limite_violado"] for r in rows)
    diff = sum(r["s_txt_frac"] == "DIFERENTE" for r in rows)
    print(f"datasets de wrap={n_wrap} linhas={len(rows)} cargas_distintas={len(cache)} linhas_com_estouro={bad} "
          f"limite_violado={viol} s_txt_diferente={diff} datasets_frac_comparados={len(compared)}/{len(frac)}")
    if old:
        return 0 if bad else 1
    return 1 if bad or viol or diff or len(compared) != len(frac) else 0


if __name__ == "__main__":
    sys.exit(main())
