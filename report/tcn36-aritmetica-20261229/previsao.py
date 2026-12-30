#!/usr/bin/env python3
"""Previsao analitica do R2 do tcn36 por (F, P, regra), ANTES de simular.

Nao calcula nenhuma saida do nucleo (nenhum arredondamento, nenhum produto V*W). Usa so: a matriz A, a transformada
de entrada V = C^T X C (para E[V^2] por posicao) e a variancia da convolucao de referencia sum(g*d)/256.

Modelo: erro de arredondamento uniforme, independente, de variancia 1/12 LSB no peso (F bits) e no produto (P bits),
mais o arredondamento final de cada canal de entrada (1/12). Com piso, soma-se o vies -1/2 LSB do produto
(coerente em todos os canais); o vies do piso do peso depende do sinal de V e fica de fora (a previsao com piso e
portanto otimista).
"""
import importlib.util
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
spec = importlib.util.spec_from_file_location("gw", ROOT / "report/larguras-20261229/gen_wide.py")
gw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gw)

c, _, a, _ = gw.load_build("tcn36")
n, m = c.shape[0], a.shape[1]
a2 = (a.astype(float) ** 2).mean(1)     # E_a[A_ja^2] sobre as colunas a da saida
asum = a.astype(float).sum(0)           # soma de cada coluna de A (vies do piso)

stats = {}
for name, src in gw.WORKLOADS.items():
    d, g = gw.load_dg(gw.SRC / src)
    cin, side = d.shape[:2]
    out = side - 2
    tiles = (out + m - 1) // m
    pad = np.zeros((cin, tiles * m + 2, tiles * m + 2), dtype=np.int64)
    pad[:, :side, :side] = d
    v2 = np.zeros((n, n))
    for r in range(tiles):
        for t in range(tiles):
            v = c.T @ pad[:, r * m:r * m + n, t * m:t * m + n] @ c
            v2 += (v.astype(float) ** 2).mean(0)
    v2 /= tiles * tiles
    win = np.lib.stride_tricks.sliding_window_view(d, (3, 3), axis=(1, 2))
    ref = np.einsum("irsuv,oiuv->ors", win, g) / 256
    stats[name] = (cin, v2, ref.var())


def r2(name, f, p, floor=False):
    cin, v2, var = stats[name]
    mse = cin * (a2.sum() ** 2 / 12 / 4 ** p                       # produto
                 + a2 @ (v2 / 256 ** 2) @ a2 / 12 / 4 ** f         # peso
                 + (1 / 12 if p else 0))                           # arredondamento final por canal
    if floor:
        mse += (cin * 0.5 / 2 ** p) ** 2 * np.mean(np.outer(asum, asum) ** 2)
    return 1 - mse / var


if __name__ == "__main__":
    for name, (cin, v2, var) in stats.items():
        print(f"{name}: canais={cin} desvio_ref={var ** 0.5:.0f} rms_V_max={v2.max() ** 0.5:.0f}")
    for floor in (False, True):
        print("\nregra:", "piso" if floor else "mais proximo", "(minimo de R2 previsto nas 6 cargas)")
        print("F\\P " + " ".join(f"{p:>9}" for p in (0, 2, 4, 6, 8, 10, 12)))
        for f in (0, 4, 6, 8, 10, 12, 14):
            print(f"{f:<3} " + " ".join(f"{min(r2(k, f, p, floor) for k in stats):9.3g}" for p in (0, 2, 4, 6, 8, 10, 12)))
