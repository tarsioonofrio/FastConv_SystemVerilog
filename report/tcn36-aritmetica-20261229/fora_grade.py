#!/usr/bin/env python3
"""Informativo: pontos impares ao redor da escolha (fora da grade pedida; nao muda a escolha)."""
import varre as v

data = [(v.prepare(d, g), d.shape[1] - 2) for _, _, d, g, _ in v.workloads()]
print("F P menor_r2 maior_erro  (mais proximo)")
for f in (10, 11, 12, 13):
    for p in (4, 5, 6, 7):
        res = [v.metrics(v.run(x, w, f, p, True, o)[0], c) for (x, w, c), o in data]
        print(f, p, f"{min(r for r, _ in res):.5f}", f"{max(e for _, e in res):.0f}")
