#!/usr/bin/env python3
"""Confere se cada algoritmo em rtl/conv*/data calcula mesmo a convolução (2026-12-12). A simulação RTL não vê esse erro: o
golden sai das mesmas matrizes do RTL. Dois testes independentes:
1. identidade exata, em frações, das matrizes de config/build.json: sum_p q_p B[p][j] A[p][o] C[i][p] = [i == o + j];
2. R² do golden contra a convolução direta, gravado pelo fast-conv em sim/*/sim.txt (limite 0,99).
O tcn16 com pouca precisão (16 bits ou pesos sem frações) fica abaixo do limite por arredondamento, com a identidade certa.
Uso: python3 scripts/confere_identidades.py   (sai com 1 se alguma identidade estiver errada)"""
import json
import re
import sys
from fractions import Fraction as Fr
from pathlib import Path

R = Path(__file__).resolve().parents[1]
ruim = False
for f in sorted(R.glob("rtl/conv*/data/*/config/build.json")):
    d, alg = json.loads(f.read_text()), f.parents[1]
    certo = True
    for C, Q, B, A in zip(d["c"], d["q"], d["b"], d["a"]):
        fr = lambda M: [[Fr(str(x)) if not isinstance(x, list) else Fr(*x) for x in r] for r in M]
        C, B, A, q = fr(C), fr(B), fr(A), [Fr(*x) if isinstance(x, list) else Fr(str(x)) for x in Q]
        nb, na = len(B[0]), len(A[0])
        def ok(inv):
            return all(sum(q[p] * B[p][j] * A[p][o] * C[i][p] for p in range(len(q)))
                       == (i == o + (nb - 1 - j if inv else j)) for i in range(len(C)) for j in range(nb) for o in range(na))
        certo &= ok(False) or ok(True)
    r2 = {s.parent.name: float(m.group(1)) for s in sorted(alg.glob("sim/*/sim.txt"))
          if (m := re.search(r"^R2: (\S+)", s.read_text(), re.M))}
    baixo = [f"{k} {v:.3f}" for k, v in r2.items() if v < 0.99]
    ruim |= not certo
    print(f"{alg.relative_to(R / 'rtl')}: identidade {'certa' if certo else 'ERRADA'}; R2 mínimo "
          f"{min(r2.values(), default=float('nan')):.6f}" + (f"; abaixo de 0,99: {', '.join(baixo)}" if baixo else ""))
sys.exit(ruim)
