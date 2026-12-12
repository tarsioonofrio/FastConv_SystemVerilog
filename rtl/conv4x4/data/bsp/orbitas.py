#!/usr/bin/env python3
"""Agrupa as identidades do pool F4-3-bs7 e as 4 já sintetizadas (bso16, bsn16, bsc16, bsh16) por equivalência.
Nível 1 ("mesma"): mesmos produtos a menos da ordem e dos sinais (o RTL muda, o algoritmo não).
Nível 2 ("grupo"): também a menos de espelhar os polinômios (i -> 2-i, j -> 3-j) e de trocar x por -x.
Escreve orbitas.md e orbitas.json. Uso: python3 orbitas.py"""
import ast
import json
from fractions import Fraction as Fr
from pathlib import Path

AQUI = Path(__file__).resolve().parent
POOL = AQUI.parents[5] / "submodules/winograd-identities/results/searches/pool-20261108/F4-3-bs7.pool.json"


def norm(v):
    """Vetor a menos de escala (sinal incluído)."""
    p = next(x for x in v if x)
    return tuple(Fr(x) / p for x in v)


def do_build(alg):
    m = {}
    for no in ast.parse((AQUI.parent / alg / "make_custom_build.py").read_text()).body:
        if isinstance(no, ast.Assign) and getattr(no.targets[0], "id", None) in ("C", "Q", "B", "A"):
            m[no.targets[0].id] = ast.literal_eval(no.value)
    return m["B"], m["A"], list(zip(*m["C"]))


def do_pool(s):
    m = {k: [[Fr(x) for x in r] for r in v] for k, v in s["matrices"].items()}
    return m["A"], m["B"], list(zip(*m["C"]))


def chave(W, O, I, esp=False, alt=False):
    t = []
    for w, o, i in zip(W, O, I):
        v = [list(w), list(o), list(i)]
        if alt:
            v = [[x * (-1) ** k for k, x in enumerate(u)] for u in v]
        if esp:
            v = [u[::-1] for u in v]
        t.append(tuple(norm(u) for u in v))
    return tuple(sorted(t))


ids = {a: do_build(a) for a in ("bso16", "bsn16", "bsc16", "bsh16")}
pool = json.loads(POOL.read_text())["solutions"]
ids.update({f"bsp{i:02d}": do_pool(s) for i, s in enumerate(pool)})
custo = {f"bsp{i:02d}": s["custo"] for i, s in enumerate(pool)}
mesma, grupo, out = {}, {}, {}
L = ["# Equivalência entre as identidades F(4,3) de 7 produtos", "", "Gerado por `orbitas.py`. Mesma = a menos da ordem e "
     "dos sinais dos produtos; grupo = também a menos de espelho e de x → −x.", "",
     "| identidade | custo hw | não nulos (pesos, saída, entrada) | mesma | grupo |", "|---|---:|---|---:|---:|"]
for a, t in ids.items():
    m = mesma.setdefault(chave(*t), len(mesma) + 1)
    g = grupo.setdefault(min(chave(*t, e, s) for e in (0, 1) for s in (0, 1)), len(grupo) + 1)
    nz = tuple(sum(1 for r in M for x in r if x) for M in t)
    out[a] = {"mesma": m, "grupo": g, "nao_nulos": nz}
    L.append(f"| {a} | {custo.get(a, '')} | {nz} | {m} | {g} |")
(AQUI / "orbitas.md").write_text("\n".join(L) + "\n")
(AQUI / "orbitas.json").write_text(json.dumps(out, indent=1) + "\n")
print("\n".join(L[4:]))
