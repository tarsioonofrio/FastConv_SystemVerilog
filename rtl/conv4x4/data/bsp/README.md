# `bsp01` a `bsp15`: as 13 identidades do pool F4-3-bs7 que não tinham RTL (2026-12-12)

Entradas do `F4-3-bs7.pool.json` (winograd-identities, `results/searches/pool-20261108`), F(4,3) bit-shift-ternary com 7
produtos. As entradas 0, 4 e 8 são o `bsh16`, o `bsc16` e o `bsn16`. Servem para testar se o custo do hub ordena identidades
que ele nunca viu: `frentes/chaveamento-cpsat/README.md`, seção "Identidades novas".

- `gera.py`: matrizes, RTL subexpression, golden de carga real e config. `python3 gera.py --confere` reproduz o `bsh16`
  (`confere.log`). Só a carga `cin16-cout16-l10c1`; `clib/` não é guardado.
- `orbitas.py`: quais identidades são equivalentes (`orbitas.md`).
- As variantes `cset` e `cset-boothdse` vêm do hub (`m1/gera_novas.sh`, que usa `../bs16m/gen_mult.py`).
- `flow.list`: as 13 configs `cset-boothdse`, sintetizadas por `novas/envia.sh` do hub.

## Errata (2026-12-12): `bsp06`, `07`, `12`, `13`, `14` e `15` têm o `Q` errado

O `from_result.py` não trocava o `Q` do molde, e essas seis não calculam a convolução (R² do golden de −11 a 0,96;
`confere_identidades.log`). As outras sete estão certas. O gerador foi corrigido e validado refazendo o `bsh16` e o `bsn16`
byte a byte (`confere2.log`). Versões certas, com nome novo:

- `bsq<ii>`: a entrada ii do pool; `bsr16`: o `bso16` certo; `bst16`: o `bsn16` só com a ordem do `bsr16`;
- `bsv01` a `06`: ordem e sinais de `variantes.json`, escritos por `blocos_custo.py busca` do hub (01 e 02 otimizadas, 03 a 06
  sorteadas);
- `flow-blocos.list`: as 14 configs `cset-boothdse` (`novas/gera_blocos.sh` do hub).

Para conferir todos os algoritmos do repositório: `python3 scripts/confere_identidades.py`.

**Resultado das 14** (`cset-boothdse`, carga real, SDF): todas passaram na simulação de portas, com folga de 11 a 16 ps no canto lento.
A de menor potência é a `bsv02` (3,637 mW, contra 3,742 do `bsn16` na mesma implementação). Tabelas no hub:
`frentes/chaveamento-cpsat/blocos_avalia.md` e `blocos_extra.md`.

## Segundo lote (2026-12-12): `bsv07` a `bsv09`

Ordem e sinais escolhidos por recozimento com a média de três camadas (hub `camadas_recoz.py`; `camadas_variantes.py` escreve em
`variantes.json`), gerados por `camadas/gera_rtl.sh` do hub. `flow-l2.list`: as três com `boothdse` e `boothd`, e o `bsv02` com `boothd`.

Resultado na `l10c1`: nenhuma nova ficou abaixo do `bsv02` com o mesmo multiplicador (`boothdse`: 3,646 a 3,699 mW, contra 3,637). O `boothd` baixa as
quatro (0,3 a 1,1%), e a menor potência passa a ser `bsv02` com `boothd`, 3,614 mW. Folga de 6 a 16 ps.
