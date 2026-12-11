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

## Resultado (2026-12-10)

As 8 configs passaram pelo fluxo completo (simulação de portas aprovada em todas), com os mesmos ciclos da `cset`.
Tabelas: `m2_compara.py` no hub (`frentes/chaveamento-cpsat/m2_compara.md`).

| | `bso16` | `bsn16` | `bsc16` | `bsh16` |
|---|---:|---:|---:|---:|
| multiplicadores, razão `boothd` (previsto 0,808) | 1,022 | 0,946 | 0,866 | 0,900 |
| multiplicadores, razão `boothdse` (previsto 0,829) | 1,051 | 0,953 | 0,850 | 0,888 |
| total `boothd` contra a `cset` | −0,7% | −2,5% | −3,8% | −2,9% |
| total `boothdse` contra a `cset` | +0,1% | −2,0% | −4,2% | −3,3% |

- **A previsão falhou.** Nenhuma razão caiu na faixa da tabela, e a ordem mudou: no `bso16` o multiplicador do Genus é o
  melhor, e no `bsc16` e no `bsh16` o `boothdse` ganha do `boothd`.
- **O que varia é o multiplicador do Genus, não o Booth.** Por multiplicador, o `boothdse` gasta de 0,1016 a 0,1042 mW
  nas 5 identidades (com o `trn16`), e o `boothd` de 0,0989 a 0,1061. Já o Genus vai de 0,0967 a 0,1239 mW, com a
  mesma área (597 µm²). Uma razão contra o Genus herda essa variação. Um custo absoluto por multiplicador Booth não.
- O `bso16` e o `bsn16` têm o mesmo operando de dado (mesmo traço, mesma transformada de entrada: 6,14 trocas por
  palavra por amostra), e mesmo assim o Genus gasta 0,0967 num e 0,1092 no outro. A causa fica entre o operando de
  peso (diferente nas duas, não captado no traço) e a implementação que o Genus escolhe em cada síntese.
- Contra a versão feita à mão (`bs*16` subexpression), o melhor ponto de cada identidade fica em: `bso16` −3,6%
  (`cset-boothd`), `bsn16` −4,7% (`cset-boothd`), `bsc16` −6,1% (`cset-boothdse`), `bsh16` −4,6% (`cset-boothdse`).
