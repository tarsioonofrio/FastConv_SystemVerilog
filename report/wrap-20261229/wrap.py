#!/usr/bin/env python3
"""Conta os estouros de faixa (wrap) em cada no do datapath, nos datasets sim/* de rtl/*/data/*.

Dois caminhos sobre os mesmos dados:
  * rtl:   contrato do RTL (mesma semantica de rtl/conv6x6/valida.py, com os bits extras F/E das variantes
           round-column/frac6), com wrap em cada no. Tem de reproduzir s.txt palavra por palavra.
  * exato: os mesmos arredondamentos, sem nenhum wrap (pesos, produtos e somas com a largura que precisarem).
Por no: ``fora_exato`` = valores do caminho exato fora da faixa; ``fora_rtl`` = valores que de fato estouram no
caminho do RTL (a operacao exata sobre as entradas ja reduzidas) e sao truncados.

Uso: wrap.py <raiz-do-repo> <dir-de-saida>      roda todos os datasets
     wrap.py --controle <raiz-do-repo> <dir>    controle negativo sintetico (cria o dataset em <dir>)
"""
import csv
import json
import math
import re
import sys
from fractions import Fraction
from pathlib import Path

import numpy as np

NOS = ["V_eixo1", "V_eixo2", "W", "produto", "inv_eixo1", "inv_eixo2", "soma_parcial", "soma_final", "shift_final"]


def wrap(x, bits):
    half = 1 << (bits - 1)
    return ((x + half) & ((1 << bits) - 1)) - half


def bits_signed(lo, hi):
    return max((-lo - 1).bit_length() if lo < 0 else 0, hi.bit_length() if hi > 0 else 0) + 1


def load_build(algo):
    b = json.loads((algo / "config/build.json").read_text())
    mat = lambda k: [np.array([[int(v) for v in r] for r in b[k][ax]], dtype=np.int64) for ax in (0, 1)]
    c, bw, a = mat("c"), mat("b"), mat("a")
    q = [[Fraction(p, s) for p, s in b["q"][ax]] for ax in (0, 1)]
    num, den = [], []
    for ax in (0, 1):
        s = math.lcm(*(v.denominator for v in q[ax]))
        num.append(np.array([[int(q[ax][t] * s * int(v)) for v in bw[ax][t]] for t in range(len(q[ax]))], dtype=np.int64))
        den.append(s)
    return c, num, a, den[0] * den[1]


def read_params(sim):
    pack = (sim / "pack_data.sv").read_text()

    def const(name, default=None):
        m = re.search(rf"localparam int {name} = (\d+);", pack)
        if m is None and default is None:
            raise ValueError(f"{sim}: {name} ausente em pack_data.sv")
        return int(m.group(1)) if m else default

    p = {k: const(k) for k in ("NBITS", "QUANT_BITS", "N_CHANNEL_IN", "N_CHANNEL_OUT", "FEAT_INPUT_SIZE",
                               "WEIGHT_TRANSFORM_SCALE")}
    p["F"] = const("WEIGHT_TRANSFORM_FRAC_BITS", 0)
    p["E"] = const("EXTRA_FRAC_BITS", 0)
    p["nearest"] = "-round-" in sim.name
    return p


def analyze(algo, sim):
    c, num, a, scale = load_build(algo)
    p = read_params(sim)
    assert scale == p["WEIGHT_TRANSFORM_SCALE"], (sim, scale, p["WEIGHT_TRANSFORM_SCALE"])
    nb, F, E, near = p["NBITS"], p["F"], p["E"], p["nearest"]
    cin, cout, side = p["N_CHANNEL_IN"], p["N_CHANNEL_OUT"], p["FEAT_INPUT_SIZE"]
    pq = p["QUANT_BITS"] + F - E
    out = side - 2
    (n0, R0), (n1, R1) = c[0].shape, c[1].shape
    m0, m1 = a[0].shape[1], a[1].shape[1]
    assert m0 == m1 and n0 == n1 == m0 + 2 and num[0].shape[1] == num[1].shape[1] == 3
    m, n = m0, n0
    tiles = (out + m - 1) // m

    d = np.loadtxt(sim / "d.txt", dtype=np.int64).reshape(cin, side, side)
    gall = np.loadtxt(sim / "g.txt", dtype=np.int64)
    assert not gall[:-cout * cin * 9].any()
    g = gall[-cout * cin * 9:].reshape(cout, cin, 3, 3)
    s = np.loadtxt(sim / "s.txt", dtype=np.int64).reshape(cout, out, out)
    # raw inputs must already fit: the RTL reads NBITS words
    for x in (d, g):
        assert np.array_equal(x, wrap(x, nb)), (sim, "entrada fora de NBITS")

    pad = np.zeros((cin, tiles * m + 2, tiles * m + 2), dtype=np.int64)
    pad[:, :side, :side] = d
    X = np.stack([np.stack([pad[:, r * m:r * m + n, k * m:k * m + n] for k in range(tiles)], 1)
                  for r in range(tiles)], 1)  # cin, T, T, n, n

    st = {no: {"fora_exato": 0, "fora_rtl": 0, "lo": 0, "hi": 0, "n": 0, "bits": nb} for no in NOS}
    st["W"]["bits"] = nb + F  # o RTL guarda os pesos em NBITS+F

    def node(no, exact, rtl_raw):
        """registra o no; devolve (exato sem wrap, rtl com wrap)"""
        e = st[no]
        half = 1 << (e["bits"] - 1)
        e["fora_exato"] += int(((exact < -half) | (exact >= half)).sum())
        e["fora_rtl"] += int(((rtl_raw < -half) | (rtl_raw >= half)).sum())
        e["lo"], e["hi"] = min(e["lo"], int(exact.min())), max(e["hi"], int(exact.max()))
        e["n"] += exact.size
        assert max(-int(exact.min()), int(exact.max())) < 1 << 62
        return exact, wrap(rtl_raw, e["bits"])

    # pesos transformados: numerador exato, um unico deslocamento/divisao
    wnum = np.einsum("ri,oxij,kj->oxrk", num[0], g, num[1])
    w_ex = ((wnum << F) + (scale // 2 if near else 0)) // scale
    w_ex, w_rt = node("W", w_ex, w_ex)

    # V = C0^T X C1
    mm = lambda A, B: np.matmul(A, B)
    v1e, v1r = mm(c[0].T, X), mm(c[0].T, X)
    v1e, v1r = node("V_eixo1", v1e, v1r)
    Ve, Vr = node("V_eixo2", mm(v1e, c[1]), mm(v1r, c[1]))

    pb = (1 << (pq - 1)) if near and pq > 0 else 0
    acc_e = acc_r = 0
    for x in range(cin):  # ordem de acumulo dos canais de entrada
        Me = (Ve[x][None] * w_ex[:, x][:, None, None] + pb) >> pq
        Mr = (Vr[x][None] * w_rt[:, x][:, None, None] + pb) >> pq
        Me, Mr = node("produto", Me, Mr)
        # como no RTL: InverseRow (M A1) e depois InverseRowAccumulate (A0^T ...)
        Pe, Pr = node("inv_eixo1", mm(Me, a[1]), mm(Mr, a[1]))
        Ye, Yr = node("inv_eixo2", mm(a[0].T, Pe), mm(a[0].T, Pr))
        acc_e, acc_r = node("soma_parcial", acc_e + Ye, acc_r + Yr)
    acc_e, acc_r = node("soma_final", acc_e, acc_r)
    if E:
        off = (1 << (E - 1)) if near else 0
        acc_e, acc_r = node("shift_final", acc_e + off, acc_r + off)
        acc_e, acc_r = acc_e >> E, acc_r >> E

    def stitch(y):  # cout,T,T,m,m -> cout,out,out
        return y.transpose(0, 1, 3, 2, 4).reshape(cout, tiles * m, tiles * m)[:, :out, :out]

    exact, rtl = stitch(acc_e), stitch(acc_r)
    half = 1 << (nb - 1)
    return {
        "nbits": nb, "F": F, "E": E, "rounding": "nearest" if near else "floor", "cin": cin, "cout": cout, "side": side,
        "nos": st, "mismatch_s": int((rtl != s).sum()), "saidas": int(s.size),
        "saidas_afetadas": int((exact != s).sum()),
        "saidas_exatas_fora": int(((exact < -half) | (exact >= half)).sum()),
    }


def write_csv(path, rows):
    with open(path, "w", newline="") as fh:
        w = csv.writer(fh, lineterminator="\n")
        w.writerow(rows[0].keys())
        w.writerows(r.values() for r in rows)


def run_all(repo, outdir):
    nodes, summary, skipped = [], [], []
    for sim in sorted(repo.glob("rtl/*/data/*/sim/*")):
        algo = sim.parents[1]
        nucleo = f"{algo.parents[1].name}/{algo.name}"
        missing = [f for f in ("d.txt", "g.txt", "s.txt") if not (sim / f).is_file()]
        if missing:
            skipped.append({"nucleo": nucleo, "dataset": sim.name, "faltam": " ".join(missing)})
            continue
        r = analyze(algo, sim)
        for no in NOS:
            e = r["nos"][no]
            if not e["n"]:
                continue
            nodes.append({"nucleo": nucleo, "dataset": sim.name, "no": no, "largura": e["bits"], "valores": e["n"],
                          "fora_exato": e["fora_exato"], "fora_rtl": e["fora_rtl"],
                          "max_abs_exato": max(-e["lo"], e["hi"]), "bits_exigidos": bits_signed(e["lo"], e["hi"])})
        summary.append({"nucleo": nucleo, "dataset": sim.name,
                        **{k: r[k] for k in ("nbits", "F", "E", "rounding", "cin", "cout", "side", "saidas",
                                             "mismatch_s", "saidas_afetadas", "saidas_exatas_fora")},
                        "fracao_afetada": f"{r['saidas_afetadas'] / r['saidas']:.6f}"})
        print(f"{nucleo} {sim.name}: mismatch={r['mismatch_s']} afetadas={r['saidas_afetadas']}/{r['saidas']}",
              flush=True)
    write_csv(outdir / "nos.csv", nodes)
    write_csv(outdir / "datasets.csv", summary)
    write_csv(outdir / "pulados.csv", skipped)
    bad = sum(r["mismatch_s"] != 0 for r in summary)
    print(f"datasets={len(summary)} com_mismatch={bad} pulados={len(skipped)}")
    return bad


def control(repo, work):
    """bsl16 (sem wrap nos dados reais) com |d| grande em NBITS=16; o V esperado e recalculado em inteiros Python."""
    algo = repo / "rtl/conv4x4/data/bsl16"
    sim = work / "sim-controle-amplitude-nbits16"
    sim.mkdir(parents=True, exist_ok=True)
    c, _, _, scale = load_build(algo)
    cin, cout, side, nb = 1, 1, 14, 16
    rng = np.random.default_rng(0)
    d = rng.choice([-30000, 30000], size=(cin, side, side))
    g = rng.integers(-128, 128, size=(cout, cin, 3, 3))
    (sim / "pack_data.sv").write_text("".join(f"localparam int {k} = {v};\n" for k, v in dict(
        NBITS=nb, QUANT_BITS=8, N_CHANNEL_IN=cin, N_CHANNEL_OUT=cout, FEAT_INPUT_SIZE=side,
        WEIGHT_TRANSFORM_SCALE=scale).items()))
    np.savetxt(sim / "d.txt", d.reshape(-1), fmt="%d")
    np.savetxt(sim / "g.txt", g.reshape(-1), fmt="%d")
    np.savetxt(sim / "s.txt", np.zeros((side - 2) ** 2), fmt="%d")  # s.txt falso: aqui so importa a deteccao
    r = analyze(algo, sim)
    # contagem independente de V_eixo1/V_eixo2, em inteiros Python
    n, R = c[0].shape
    m = n - 2
    tiles = (side - 2 + m - 1) // m
    exp = [0, 0]
    for tr in range(tiles):
        for tc in range(tiles):
            X = [[int(d[0, tr * m + i, tc * m + j]) if tr * m + i < side and tc * m + j < side else 0
                  for j in range(n)] for i in range(n)]
            v1 = [[sum(int(c[0][i][t]) * X[i][j] for i in range(n)) for j in range(n)] for t in range(R)]
            v2 = [[sum(v1[t][j] * int(c[1][j][u]) for j in range(n)) for u in range(R)] for t in range(R)]
            for k, mat in enumerate((v1, v2)):
                exp[k] += sum(not -32768 <= v <= 32767 for row in mat for v in row)
    got = [r["nos"]["V_eixo1"]["fora_exato"], r["nos"]["V_eixo2"]["fora_exato"]]
    ok = got == exp and min(got) > 0
    print(f"controle: V_eixo1/V_eixo2 detectados={got} esperados={exp} "
          f"max_V={max(-r['nos']['V_eixo2']['lo'], r['nos']['V_eixo2']['hi'])} -> {'OK' if ok else 'FALHOU'}")
    return 0 if ok else 1


if __name__ == "__main__":
    args = sys.argv[1:]
    if args[:1] == ["--controle"]:
        raise SystemExit(control(Path(args[1]), Path(args[2])))
    Path(args[1]).mkdir(parents=True, exist_ok=True)
    raise SystemExit(run_all(Path(args[0]), Path(args[1])))
