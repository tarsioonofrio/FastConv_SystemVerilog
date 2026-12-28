# `bsl16`: F(4,3) bit-shift-ternary com a identidade `bsel` do estudo de precisão

Mesma forma do `bsn16`/`bsh16` (7 produtos, pesos com fatores 1 e 1/4, entrada e saída em -1, 0, 1), com a identidade de
menor erro sintético do piloto de precisão: `matrices.get("bsel", 4)` (hub, `frentes/precisao-quantizada/piloto/matrices.py`;
origem `winograd-identities/results/searches/f53prova-20261109/F4-3-a8b3.json`, erro sintético 0,0201). É a identidade das
tabelas de acurácia do artigo; o `bsn16` da tabela de hardware é outra (`bitshift`). O `bsl16` existe para que as duas
tabelas usem a mesma identidade.

## Como foi gerado (2026-12-27)

Na raiz do `FastConv_SystemVerilog`, no tmux: `bash rtl/conv4x4/data/bsl16/gera.sh` (`BASE=0` pula o passo 0). Python:
`/tmp/fcr-venv` (CLI `fast-conv`, fast-convolution-rtl b10428b = origin/master), o `.venv` do piloto (passo 1) e o
`.venv` do `winograd-identities` (ortools, passo 4). Uma thread (`OMP_NUM_THREADS=1`, CP-SAT com 1 worker).

0. Base (commit ffc32a1a): `rtl/conv6x6/gera.sh conv4x4 bsl16 bsel 4` (matrizes → `config/`, `build/`, `sv/`, `clib/`,
   dataset `sim-032-3-12-normal-trunc-nbits20`, RTL `...-trunc-column.sv`) e cópia do `sv/` para `mult-matrices/bsl16`,
   `mux-mult/bsl16` e `pack-param/bsl16`. Refeito do zero, reproduz todos os arquivos versionados byte a byte.
1. `derive_rtl.py` (cópia do do `bsh16`, nome trocado): RTL rowconst round = o do `bsn16` com as tabelas QN, QD, B e A
   trocadas; `gen_subexpression.py` dá a variante subexpression (mesma saída bit a bit). Conferência cruzada: a
   transformada de pesos e a InverseRow do RTL round são as mesmas do RTL trunc-column, que vem de outro gerador
   (`gen_stream_column.py`, a partir do `build.json`).
2. Goldens de 16 bits, `--rounding nearest`, F = G = 0 (os parâmetros do `bsn16`/`bsh16`): `fast-conv sim normal`
   (`sim-032-3-12-normal-trunc-frac0-extra0-round-nbits16`) e, com `rtl/conv6x6/gen_real_workload_local.py` (a receita
   do `gen_real_workload.py` do hub, importado, com a pasta do algoritmo como argumento), a ResNet-18 com 16 × 16 canais:
   `sim-032-16-16-l10c1` (recorte 32×32), `sim-042-16-16-l10c1`, `sim-022-16-16-l21c1`, `sim-012-16-16-l31c1` e
   `sim-007-16-16-l41c1` (camadas inteiras, `--side 0`). Conferência do wrapper: refeito numa cópia do `bsn16`, o
   `sim-022-16-16-l21c1` sai idêntico byte a byte ao versionado (só muda o texto `method` do `generation.json`).
   As linhas longas do `pack_data.sv` do `cin3-cout12` são quebradas (o Verilator recusa mais de 40.000 tokens por
   linha; o `cin3-cout12` do `bsh16` ainda tem esse problema). O `clib/` (do dataset nbits20) é guardado e devolvido, porque o CLI o reescreve.
3. `derive_configs.sh`: 32 configs copiadas das irmãs (só as entradas, por lista explícita; nome trocado):
   do `bsn16`, rowconst em `cin3-cout12`, `l10c1`, `mult14-l10c1`, `mult28-l10c1`, a varredura de camadas
   (`l10c1-s42`, `l21c1-s22`, `l31c1-s12`, `l41c1-s7`) com 7, 14 e 28 MACs e subexpression em `cin3-cout12` e `l10c1`;
   do `bsh16`, subexpression `mult28` em `cin3-cout12` e `l10c1`; e a mesma varredura de camadas com o RTL
   subexpression (12 configs), que o `bsn16` não tem, para as linhas "CSE" da tabela (como WP e ternária).
4. `cset.py`: o `gera_cse.py bsl16 bsh 2 0 cset` do hub (`frentes/chaveamento-cpsat/m1`) com o CP-SAT em 1 worker
   (grafos de somadores nas duas passadas da transformada de entrada, InverseRow original; relatório em
   `m1/bsl16cset.md` no hub). O traço do `bsh` serve porque a cset só usa o traço das features, que não depende da
   identidade (ver o docstring). Depois `data/bs16m/gen_mult.py boothd bsl16` e `boothdse bsl16` (o `data/bsp/flow.list`,
   que o script sobrescreve, é devolvido). Saem `mult-matrices/bsl16cse/`, `...-subexpression-round-column-cset{,-boothd,-boothdse}.sv`
   e as 3 configs `l10c1`.
5. `rtl/conv6x6/valida.py --rounding nearest` em cada dataset (resultado abaixo).

## Conferências (aqui, sem C++ nem EDA)

`valida.py --rounding nearest`, contra a correlação direta (códigos Q8; o erro é só do arredondamento):

| dataset | erro máx. | erro médio | R² | modelo bit a bit |
|---|---:|---:|---:|---|
| `sim-032-3-12-normal` | 36 | 7,13 | 0,999955 | 0 diferenças |
| `sim-032-16-16-l10c1` | 48 | 10,01 | 0,999782 | 0 diferenças |
| `sim-042-16-16-l10c1` | 47 | 7,77 | 0,999760 | 0 diferenças |
| `sim-022-16-16-l21c1` | 43 | 7,68 | 0,999793 | 0 diferenças |
| `sim-012-16-16-l31c1` | 41 | 8,28 | 0,999700 | 0 diferenças |
| `sim-007-16-16-l41c1` | 34 | 6,02 | 0,999932 | 0 diferenças |

- O modelo confere o golden e as matrizes, não o SystemVerilog: a primeira simulação do RTL é a da Paxos.
- Lint (`rtl/conv6x6/lint_config.sh`, Verilator `--lint-only` com os arquivos e parâmetros de cada config): 35 de 35 configs sem erros.
  O `make lint-stream-column` do conv4x4 só encontra RTL `trunc-column`, por isso os `round-column` usam esse script.
- Configs contra as irmãs (`bsh16` e `bsn16`): os arquivos do fluxo são idênticos; `list-file.txt` e `rtl-top-file.txt`
  mudam só no nome do algoritmo. O `WORKLOAD.md` muda também na proveniência.

## Na Paxos

Lista de configs (formato `<arch> <config>`): `configs.txt`. RTL (Verilator) de todas e depois o fluxo
(Genus, simulação de portas, potência), uma por vez, no tmux:

    tmux new-session -d -s fastconv-bsl16-20270104 "bash -l rtl/conv6x6/run_configs.sh rtl/conv4x4/data/bsl16/configs.txt <logs>"

Comando de cada job: hub, `tasks/open/2027-01-04-rtl-6x6-8x8-sim-sintese.md`. Por config, à mão: `JOBS=2 scripts/sim-config.sh conv4x4 <config>` (RTL) e `make flow ARCH=conv4x4 CONFIG=<config>`
(síntese, `gate-sim`, potência).

Não feitos aqui: as variantes `cse`, `auto` e `auto2` precisam do traço dos produtos (`bsl-prod`) ou dos operandos dos
multiplicadores (`bslm-mult`) do próprio `bsl16`, que sai de uma simulação Xcelium com bind
(`frentes/chaveamento-cpsat/m1/traco/envia.sh` com `CFG="bsl=<config subexpression l10c1>"`, e `DUMP=dump_mult.sv` para o
`bslm`); depois `gera_cse.py bsl16 bsl 2 3 cse`, `bsl16 bsl 2 3 auto --comp 2.4 --mult auto` e
`bsl16 bsl 2 0 auto2 --mult efetivo`, como em `m1/gera_auto*.sh`. A variante de 25 multiplicadores em 2 estados
(`bsh16/gen_m25.py`) é específica do `bsh16` e não foi refeita.
