# `bs16m`: multiplicadores `boothd` e `boothdse` sobre a `cset` da família `bs*16` (M2)

Pergunta do M2 (hub, `frentes/chaveamento-cpsat`): a escolha do multiplicador é separável da identidade? Se a ordem e o
ganho relativo medidos no `trn16` (`../trn16g/README.md`) se repetem nas identidades `bs*16`, a busca pode escolher o
multiplicador por uma tabela calibrada, sem rodar o fluxo para cada combinação de identidade e multiplicador.

- Base: a variante `cset` de cada identidade (`../bs16g`, `../bso16g`), com as transformadas do CP-SAT.
- `boothd`: Booth radix-4 explícito codificando o dado (o melhor em energia no `trn16`: −7,0%).
- `boothdse`: Booth radix-4 sobre o dado com linhas estreitas (−6,4% no `trn16`, com +0,7% de área por multiplicador
  contra +16% do `boothd`).

`gen_mult.py` reusa os geradores de `../trn16g/gen_variantes.py` (mesmos parâmetros: NBITS = 16, QUANT = 8,
ROUND = 1), confere a netlist das linhas estreitas em 200.036 pares e escreve os 8 topos e configs. `flow-mult.list` lista
as 8. Fluxo na paxos: `PREFIXO=1 DADOS=rtl/conv4x4/data/bs16m LISTA=flow-mult.list bash frentes/chaveamento-cpsat/variantes/envia.sh roda`
(rótulos `bsn16-cset-boothd` etc.).

## Previsão (registrada em 2026-12-10, antes da síntese)

Tabela calibrada no `trn16` (multiplicadores com SDF): `boothd` 0,808 × e `boothdse` 0,829 × a potência dos
multiplicadores do Genus. Aplicada à `cset` de cada identidade, em mW:

| | `bso16` | `bsn16` | `bsc16` | `bsh16` |
|---|---:|---:|---:|---:|
| multiplicadores na `cset` | 0,677 | 0,764 | 0,858 | 0,820 |
| previsto com `boothd` | 0,547 | 0,618 | 0,693 | 0,663 |
| previsto com `boothdse` | 0,562 | 0,634 | 0,712 | 0,680 |

- A ordem `boothd` < `boothdse` < Genus nos multiplicadores, nas 4 identidades.
- A potência total cai pelo menos o que caem os multiplicadores (no `trn16` o resto também caiu): −3 a −4% contra a
  `cset`.
- Área de um multiplicador: +16% no `boothd`, +1% no `boothdse`.

Critério de separabilidade: razão medida dos multiplicadores dentro de ±0,04 da tabela (0,77 a 0,85 no `boothd`,
0,79 a 0,87 no `boothdse`) e a mesma ordem nas 4 identidades. Se falhar, a tabela precisa depender da identidade (por
exemplo, da atividade dos operandos) e a escolha do multiplicador entra na busca junto com o resto.
