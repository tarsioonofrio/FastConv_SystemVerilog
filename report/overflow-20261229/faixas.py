#!/usr/bin/env python3
"""Faixa exata (pior caso) de cada no do datapath dos nucleos RTL, contra NBITS (o RTL dá wrap, sem saturação).

Para cada data/<algo> (config/build.json): ganho L1 da transformada de entrada nos dois eixos (||C^T||_1^2 por linha),
dos pesos transformados (QB G (QB)^T, entrada de 8 bits tipicos ou o maximo observado em g.txt), do produto (>> QUANT),
da inversa (||A^T||_1^2) e da soma sobre canais. Informa a maior amplitude de entrada |d| que nao estoura cada no
e compara com o maximo observado nos d.txt/g.txt do dataset. Pior caso e conservador: so vale como prova se |d| <= limite.
Uso: python3 faixas.py <repo>/rtl > faixas.md
"""
import json, math, sys
from fractions import Fraction
from pathlib import Path

QUANT = 8
def l1max(M):  # maior soma de |linha| de M (nº de colunas = entradas)
    return max(sum(abs(Fraction(v)) for v in r) for r in M)
def T(M): return [list(r) for r in zip(*M)]
def obs(p):
    try:
        v = [int(x) for x in p.read_text().split()]
        return max(abs(x) for x in v)
    except Exception: return None
rows = []
for b in sorted(Path(sys.argv[1]).glob("conv*/data/*/config/build.json")):
    d = json.loads(b.read_text()); algo = b.parents[1]
    C = [[Fraction(v) for v in r] for r in d["c"][0]]; A = [[Fraction(v) for v in r] for r in d["a"][0]]
    Bm = [[Fraction(v) for v in r] for r in d["b"][0]]; q = [Fraction(p, s) for p, s in d["q"][0]]
    gin = l1max(T(C)) ** 2                      # V = C^T X C: cada eixo soma |coef| das colunas de C
    gW = max(sum(abs(q[t] * Bm[t][i]) for i in range(len(Bm[0]))) for t in range(len(Bm))) ** 2
    gA = l1max(T(A)) ** 2
    nb = 16 if "16" in algo.name else 20
    sims = sorted(algo.glob("sim/*"))
    dmax = max([x for s in sims if (x := obs(s / "d.txt"))] or [0]); gmax = max([x for s in sims if (x := obs(s / "g.txt"))] or [0])
    lim = 2 ** (nb - 1)
    # no V: |d| * gin < 2^(nb-1); no W: |g|*gW < 2^(nb-1); produto: |V|*|W| >> QUANT; inversa: |M|*gA
    lim_d = lim / float(gin)
    rows.append((algo.parent.parent.name + "/" + algo.name, nb, float(gin), float(gW), float(gA), lim_d, dmax, gmax, float(gW) * gmax))
CIN = 512  # maior numero de canais de entrada nas camadas estudadas (ResNet/VGG)
def bits(x): return math.ceil(math.log2(x + 1)) + 1
print("Largura (bits, com sinal) que o pior caso exige em cada no, com |d| e |g| = maximos observados, contra NBITS; sem saturacao, o RTL dá wrap.")
print("| nucleo | NBITS | V | W | produto | inversa | soma em %d canais | nos acima de NBITS |" % CIN)
print("|---|---|---|---|---|---|---|---|")
for r in rows:
    nome, nb, gin, gW, gA, lim_d, dmax, gmax, _ = r
    V = gin * dmax; W = gW * gmax; M = V * W / 2 ** QUANT; Y = M * gA; S = Y * CIN
    nodes = dict(V=bits(V), W=bits(W), M=bits(M), Y=bits(Y), S=bits(S))
    ruins = [k for k, v in nodes.items() if v > nb]
    print("| %s | %d | %d | %d | %d | %d | %d | %s |" % (nome, nb, nodes["V"], nodes["W"], nodes["M"], nodes["Y"], nodes["S"], ", ".join(ruins) or "-"))

# Segunda tabela: maior |d| (com |g| = maximo observado) que ainda cabe em cada no; "-" = nenhum |d| >= 1 cabe.
print()
print("Maior |d| (codigos) que cabe em cada no, com |g| = maximo observado e %d canais; minimo entre os nos = dominio de entrada que garante ausencia de wrap." % CIN)
print("| nucleo | NBITS | d max observado | V | produto | inversa | soma | limite geral | cabe? |")
print("|---|---|---|---|---|---|---|---|---|")
for r in rows:
    nome, nb, gin, gW, gA, lim_d, dmax, gmax, _ = r
    lim = 2 ** (nb - 1)
    W = gW * gmax
    lv = lim / gin
    lm = lim * 2 ** QUANT / (gin * W) if W else float("inf")
    ly = lm * 2 ** 0 / 1 if False else lim * 2 ** QUANT / (gin * W * gA) if W else float("inf")
    ls = ly / CIN
    geral = min(lv, lm, ly, ls)
    print("| %s | %d | %d | %d | %d | %d | %d | %d | %s |" % (nome, nb, dmax, lv, lm, ly, ls, geral, "sim" if dmax <= geral else "NAO"))
