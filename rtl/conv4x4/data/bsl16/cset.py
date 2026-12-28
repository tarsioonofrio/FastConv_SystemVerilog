#!/usr/bin/env python3
"""Variante cset do bsl16: roda o gera_cse.py do hub (frentes/chaveamento-cpsat/m1) com o CP-SAT em 1 worker.

O gera_cse.py chama ``grafo.resolve`` com 4 workers fixos; aqui o orçamento é 1 thread, então ``resolve`` é trocado por
``functools.partial(resolve, workers=1)`` antes de importar o gera_cse (que faz ``from grafo import resolve``). O resto é
o script do hub, sem mudança: ``gera_cse.py bsl16 bsh 2 0 cset``.

Por que o traço do ``bsh``: na variante cset (D_inv = 0) só entra o traço ``<rótulo>-feat.txt.gz`` (palavras do tile de
entrada por ciclo, na simulação RTL da config subexpression l10c1); o ``-prod`` é lido mas não usado. Esse traço não
depende da identidade: o controle é o mesmo nos bs*16 de 7 MACs e as features do dataset l10c1 são as mesmas (os traços
feat do bsn, bsc, bso e bsh são idênticos byte a byte, e o d.txt do bsl16 l10c1 é igual ao do bsh16). As variantes cse,
auto e auto2 precisam do traço dos produtos ou dos operandos dos multiplicadores do próprio bsl16 (simulação na Paxos).

Rodar com o .venv do winograd-identities (ortools), da raiz do FastConv_SystemVerilog:
    <hub>/submodules/winograd-identities/.venv/bin/python rtl/conv4x4/data/bsl16/cset.py
"""
import functools
import sys
from pathlib import Path

M1 = Path(__file__).resolve().parents[6] / "frentes" / "chaveamento-cpsat" / "m1"
sys.path.insert(0, str(M1))
import grafo  # noqa: E402

grafo.resolve = functools.partial(grafo.resolve, workers=1)
import gera_cse  # noqa: E402

sys.argv = ["gera_cse.py", "bsl16", "bsh", "2", "0", "cset"]
gera_cse.main()
