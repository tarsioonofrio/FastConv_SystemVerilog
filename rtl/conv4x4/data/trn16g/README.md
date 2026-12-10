# `trn16g`: variantes do `trn16` para reduzir glitch

Mesma identidade e mesmas matrizes do `trn16` (subexpression, carga real `cin16-cout16-l10c1`). Só muda o datapath.
Contexto: o diagnóstico do hub (`frentes/chaveamento-cpsat/README.md`, passo 2) mostrou que o glitch é 23% da
potência do `trn16`, com 45% da potência dos multiplicadores e 34% da inversa.

| Variante | RTL (`rtl/conv4x4/`) | Mudança |
|---|---|---|
| `invreg` | `conv-trn16-...-subexpression-round-column-invreg.sv` | registrador de 4 × 16 bits entre a `InverseRow` (soma de 3 termos) e o acumulador, e um estado `INVERSE2` para esvaziá-lo |
| `booth` | `conv-trn16-...-subexpression-round-column-booth.sv` | multiplicador Booth radix-4 explícito (`MultipBooth4Weight`), codificando o peso, que alterna menos que o dado (4,7 contra 5,6 trocas de bit por ciclo); produtos parciais e arredondamento numa única soma |

O `invreg` acrescenta 1 ciclo por tile (INVERSE2), então a comparação é por energia por saída, não só por potência.

`gera_configs.sh` cria as duas configs a partir da do `trn16`, e `flow.list` lista as duas. O fluxo roda na paxos
(`frentes/chaveamento-cpsat/variantes/` no hub).

## Previsão (registrada em 2026-12-10, antes da síntese)

Referência `trn16`, com SDF: inversa 0,383 mW (glitch 0,129), multiplicadores 0,991 mW (glitch 0,450), total
3,596 mW, 125,6 pJ por saída.

- **`invreg`.** O glitch da inversa cai cerca de metade (−0,06 mW), porque a soma de 3 termos deixa de alimentar o
  acumulador no mesmo ciclo. Os 64 flip-flops novos, sem clock gating útil (mudam todo ciclo), custam cerca de
  +0,05 mW. Resultado esperado: potência quase igual, energia por saída um pouco pior pelo ciclo a mais. Critério: o
  glitch da inversa cair pelo menos 0,04 mW.
- **`booth`.** Incerto. Se o Genus já usava Booth sobre o peso, nada muda; se usava outro operando ou outra árvore, o
  glitch dos multiplicadores pode cair 10 a 20% (−0,05 a −0,09 mW). Critério: a potência dos multiplicadores com SDF
  cair pelo menos 0,04 mW, com área dos multiplicadores no máximo 5% maior.

## Resultado

(a preencher)
