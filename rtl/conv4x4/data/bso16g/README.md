# `bso16g`: variantes do `bso16` geradas pela ferramenta de menor consumo (M1)

Mesma identidade, mesmas matrizes e mesma carga real (`cin16-cout16-l10c1`) do `bso16` subexpression. Só muda a
estrutura dos somadores. Gerador e relatório no hub: `frentes/chaveamento-cpsat/m1/gera_cse.py` e
`frentes/chaveamento-cpsat/m1/bso16cse.md`.

| Variante | Arquivos | Mudança |
|---|---|---|
| `cse` | `mult-matrices/bso16cse/mult_matrices.sv`, `conv-bso16-...-subexpression-round-column-cse.sv` | MatrixC0, MatrixC1 e InverseRow com grafos de somadores do CP-SAT (nós compartilhados, profundidade 2 nas transformadas e 3 na InverseRow), escolhidos pelas trocas de bit medidas nos traços da simulação RTL |

Somadores por instância: passo 1 da transformada 15 → 10, passo 2 15 → 10, InverseRow 14 → 10 (contando cada linha
como uma árvore sozinha). Custo de chaveamento no modelo: −19%, −32% e −28%. `flow-cse.list` lista a config; o fluxo
roda na paxos (`frentes/chaveamento-cpsat/variantes/envia.sh` com `DADOS=rtl/conv4x4/data/bso16g LISTA=flow-cse.list`).

## Previsão (registrada em 2026-12-10, antes da síntese)

Referência `bso16`, com SDF: transformada de entrada 0,396 mW, inversa 0,690 mW (InverseRow e acumulador), total
3,992 mW.

- Se o Genus não compartilha subexpressões entre as linhas, a transformada de entrada cai 20 a 30% (−0,08 a
  −0,12 mW) e a inversa uns 10% (−0,05 a −0,07 mW, só a parte da InverseRow muda). Total: −3 a −5%.
- Se o Genus já compartilha, o ganho fica perto de zero; o grafo do CP-SAT ainda pode ganhar pela profundidade fixa.
- Critério: potência total com SDF pelo menos 1% menor que a do `bso16`, com área total no máximo igual.

## Resultado da `cse` (2026-12-10)

Tabela completa em `frentes/chaveamento-cpsat/m1_compara.md` no hub (gerada por `m1_compara.py`). Fluxo completo
aprovado (RTL, síntese, portas com SDF).

- **Transformada de entrada: a previsão valeu.** Potência 0,396 → 0,272 mW (−31%), área −28%.
- **InverseRow: piorou.** 0,116 → 0,131 mW (+13%) apesar de 18% menos área; 43% da potência dela é glitch. O grafo tem
  cadeias desequilibradas (`n8 = n4 − n3`, com `n4` na profundidade 2 e `n3` na 1), e cada nó compartilhado vira um
  somador com propagação de vai-um, enquanto a soma de 5 termos original o Genus faz numa árvore só.
- **Total:** 3,992 → 3,896 mW (−2,4%), área total −8,7%, mesmos ciclos. Passa no critério (≥ 1%).

## Segunda rodada: `cset` e `cseb` (previsão registrada em 2026-12-10, antes da síntese)

- `cset`: transformadas da `cse` e InverseRow original. Previsão: total perto de 3,87 mW (−3%), somando o ganho da
  transformada sem a perda da InverseRow.
- `cseb`: transformadas da `cse` e InverseRow com o termo de desequilíbrio no objetivo (`gera_cse.py bso16 bso 2 3 cseb
  10`): 12 somadores, desequilíbrio total 2 (a `cse` tinha 10 e 4). Previsão incerta: se o desequilíbrio explica o
  glitch, a InverseRow fica abaixo de 0,116 mW; se o problema é partir a soma em vários somadores com vai-um, fica
  acima, como na `cse`.

## Resultado da segunda rodada (2026-12-10)

Fluxo completo aprovado nas duas. Tabela em `frentes/chaveamento-cpsat/m1_compara.md` no hub.

| | `bso16` | `cse` | `cset` | `cseb` |
|---|---:|---:|---:|---:|
| InverseRow (mW) | 0,116 | 0,131 | 0,116 | 0,126 |
| glitch da InverseRow (mW) | — | 0,056 | 0,027 | 0,043 |
| potência total (mW) | 3,992 | 3,896 (−2,4%) | 3,874 (−2,9%) | 3,886 (−2,6%) |
| área total (µm²) | 30.083 | −8,7% | −8,3% | −8,5% |

- **`cset` é o melhor ponto:** −2,9% de potência e −8,3% de área, só com as transformadas do CP-SAT. A previsão
  (perto de 3,87 mW) valeu.
- **O desequilíbrio explica parte do glitch da InverseRow, não tudo.** A `cseb` recupera um terço da perda (glitch
  0,056 → 0,043 mW), mas ainda fica acima da InverseRow original (0,027). Compartilhar nós numa soma de 5 termos alimentada
  por registradores custa mais glitch do que economiza em somadores: cada nó compartilhado vira um somador com vai-um, e a
  soma original o Genus faz numa árvore só. Na transformada de entrada a conta fecha a favor do compartilhamento
  (15 → 10 somadores, profundidade 2 equilibrada).
