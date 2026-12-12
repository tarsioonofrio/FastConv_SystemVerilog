# `bsp01` a `bsp15`: as 13 identidades do pool F4-3-bs7 que não tinham RTL (2026-12-12)

Entradas do `F4-3-bs7.pool.json` (winograd-identities, `results/searches/pool-20261108`), F(4,3) bit-shift-ternary com 7
produtos. As entradas 0, 4 e 8 são o `bsh16`, o `bsc16` e o `bsn16`. Servem para testar se o custo do hub ordena identidades
que ele nunca viu: `frentes/chaveamento-cpsat/README.md`, seção "Identidades novas".

- `gera.py`: matrizes, RTL subexpression, golden de carga real e config. `python3 gera.py --confere` reproduz o `bsh16`
  (`confere.log`). Só a carga `cin16-cout16-l10c1`; `clib/` não é guardado.
- `orbitas.py`: quais identidades são equivalentes (`orbitas.md`).
- As variantes `cset` e `cset-boothdse` vêm do hub (`m1/gera_novas.sh`, que usa `../bs16m/gen_mult.py`).
- `flow.list`: as 13 configs `cset-boothdse`, sintetizadas por `novas/envia.sh` do hub.
