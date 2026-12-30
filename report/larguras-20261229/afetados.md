# Configs, tabelas e textos que usam tcn16 em 16 bits ou tcn36 em 20 bits

Levantamento por `git grep` e pelos descritores de síntese. **Nada abaixo foi alterado.** "Possivelmente afetado"
quer dizer que o número descreve um datapath que estoura no pior caso; se a saída fica errada depende do dado
(nos datasets medidos: tcn16 16 bits até 1,78 %, só em l10c1 e cin3-cout12; tcn36 20 bits em todas as cargas, de
2,8 % a 10,7 % das saídas).

## tcn16 com NBITS = 16

**Configs atuais com saídas de EDA** (`rtl/conv4x4/synthesis/conv-tcn16-i60-h15-t12-o16-m06-...`), 10, cada uma
para `cin16-cout16-l10c1` e `cin3-cout12`:

- `...rowconst6-trunc-frac6-round-column-nbits16-*`
- `...rowconst6-subexpression-trunc-frac6-round-column-nbits16-*`
- `...rowconst6-subexpressionmagic-trunc-frac6-round-column-nbits16-*`
- `...transformed-frac6-round-column-nbits16-*`
- `...transformed-tapwise-column-b8-e2-nbits16-*` (o nó V é o mesmo; tapwise não foi medido em wrap-20261229)

**Configs arquivadas** (`rtl/conv4x4/archive/synthesis/`), 18 com `nbits16`: rowconst6 `trunc-column` (prefetch18 e
24, m06/m12/m18), `trunc-frac6-column`, `pretransformed(-frac6)-column` e `tcn16-std-nbits16-m06/m12/m18`.

**Tabelas em `report/`** (linhas com config tcn16 nbits16, contadas por `grep -cE "tcn16[^,|]*nbits16"`):

| arquivo | linhas |
|---|---|
| `merged.csv`, `logical.csv`, `power.csv`, `time.csv`, `timing-summary.csv`, `throughput.csv`, `pareto.csv`, `energy-per-op.csv`, `flow-status.csv`, `register-budget.csv`, `mac-scaling.csv` | 10 cada |
| `area-hierarchy.csv` | 124 |
| `power-breakdown.csv` | 80 |
| `report.md` | 317 |
| `functional-quality.csv` (linhas 32 e 35, grupos de configs) | 2 |
| `metrics-sim-032-normal.csv`/`.txt` (pretransformed-column nbits16 arquivada) | 1 |

**FPGA** (tcn16 `trunc-column`, `NBITS=16`): manifests `tcn16*.rtl` e READMEs/números de
`rtl/conv4x4/fpga_zcu104/` e `rtl/stream-column/fpga_zcu104/`.

**Textos:** `report/wrap-20261229`, `report/overflow-20261229` e `report/tc-varreduras-20261229` já registram o
problema.

## tcn36 com NBITS = 20

Não há config de síntese nem número de EDA.

- RTL `conv6x6/conv-tcn36-...-trunc-column.sv` e dataset `conv6x6/data/tcn36/sim/sim-032-3-12-normal-trunc-nbits20`.
- `rtl/conv6x6/README.md`: tabela de algoritmos (R² −22.288), seção "Precisão do tcn36" (já diz que o dataset não é
  utilizável) e tabela de erro (525.692 / 149.178).
- `rtl/stream-column/README.md` (tabela de variantes).

## Fora da lista

- `TCff`/`TCpre` do artigo (`README.md`, `report/iscas2027/`) usam palavras de 20 bits: não são tcn16 de 16 bits.
- A fila de `report/ensaio-dia4-20261229/manifest.csv` não tem config tcn16.
- `contrib/synthesis/*tcn16*` (18 `list-define.txt`) usam `NBITS=20`. O restante de `contrib/` e
  `report/legacy/` não foi verificado.
