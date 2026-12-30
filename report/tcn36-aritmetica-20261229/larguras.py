#!/usr/bin/env python3
"""Larguras (bits com sinal) do pior caso dos nucleos tcn36 -frac, com os ganhos de
report/overflow-20261229/faixas.py, no dominio |d| <= 811, |g| <= 973, 512 canais de entrada.

O faixas.py e um script (roda ao ser importado), por isso as formulas sao repetidas aqui: ganho L1 da entrada
(soma |coef| das colunas de C)^2, do peso (max soma |q*B|)^2, da inversa (soma |coef| das colunas de A)^2.
Somam-se os arredondamentos (1/2 LSB) antes de contar os bits.
"""
import json
import math
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
F, P, QUANT, D_MAX, G_MAX, CIN = 12, 6, 8, 811, 973, 512
b = json.loads((ROOT / "rtl/conv6x6/data/tcn36/config/build.json").read_text())
C, A, Bm = ([[Fraction(v) for v in r] for r in b[k][0]] for k in ("c", "a", "b"))
q = [Fraction(p, s) for p, s in b["q"][0]]
l1max = lambda m: max(sum(abs(v) for v in r) for r in m)
T = lambda m: [list(r) for r in zip(*m)]
gin = l1max(T(C)) ** 2
gw = max(sum(abs(q[t] * Bm[t][i]) for i in range(3)) for t in range(len(Bm))) ** 2
ga = l1max(T(A)) ** 2
bits = lambda x: math.floor(x).bit_length() + 1   # x = modulo maximo


def widths(f=F, p=P):
    v = gin * D_MAX
    w = math.floor(gw * G_MAX * 2 ** f + Fraction(1, 2))
    m = math.floor(v * w / Fraction(2) ** (QUANT + f - p) + Fraction(1, 2))
    y = m * ga + (2 ** (p - 1) if p else 0)         # um canal, com os P bits e o meio do arredondamento
    acc = CIN * math.floor(Fraction(m * ga, 2 ** p) + Fraction(1, 2))
    return {"V": bits(v), "W": bits(w), "M": bits(m), "INV": bits(y), "ACC": bits(acc)}


if __name__ == "__main__":
    print(f"ganhos: V {float(gin):.0f}, W {float(gw):.5f}, inversa {float(ga):.0f}")
    for f, p in ((0, 0), (11, 5), (F, P)):
        print(f"F={f} P={p}: {widths(f, p)}")
