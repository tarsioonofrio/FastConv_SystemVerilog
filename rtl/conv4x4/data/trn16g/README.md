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

## Resultado (2026-12-10)

O fluxo completo rodou na paxos para as duas variantes: simulação RTL, síntese com folga positiva, simulação de portas
(as duas passaram) e potência com e sem atrasos. As tabelas saem de `compara_variantes.py` no hub
(`frentes/chaveamento-cpsat/compara_variantes.md`).

| | `trn16` | `invreg` | `booth` |
|---|---:|---:|---:|
| ciclos | 251.397 | 265.734 (+5,7%) | 251.397 |
| área total (µm²) | 22.037 | 22.303 (+1,2%) | 22.689 (+3,0%) |
| área de um multiplicador (µm²) | 597 | 597 | 694 (+16%) |
| multiplicadores com SDF (mW) | 0,991 | 0,939 | 0,859 (−0,132) |
| glitch dos multiplicadores (mW) | 0,450 | 0,426 | 0,333 (−26%) |
| inversa com SDF (mW) | 0,383 | 0,355 | 0,383 |
| glitch da inversa (mW) | 0,129 | 0,116 (−0,013) | 0,129 |
| resto com SDF (mW) | 2,022 | 2,122 (+0,100) | 1,971 |
| potência total com SDF (mW) | 3,596 | 3,602 | 3,414 (−5,1%) |
| energia por saída (pJ) | 125,6 | 132,9 (+5,9%) | 119,2 (−5,1%) |

- **`invreg`: a previsão falhou.** O glitch da inversa caiu só 0,013 mW (critério: 0,04). A maior parte dele nasce no
  próprio acumulador (somador/subtrator e mux), não na soma de 3 termos da `InverseRow`. O registrador novo custou
  0,10 mW no resto, e o ciclo a mais piorou a energia por saída em 5,9%. Um registrador na inversa não compensa.
- **`booth`: ganho de energia confirmado, critério de área não.** A potência dos multiplicadores caiu 0,132 mW (13%),
  quase toda em glitch (−26%). A energia por saída caiu 5,1%, sem mudar ciclos nem a função. Mas cada multiplicador
  ficou 16% maior (critério: no máximo 5%), e a área total subiu 3,0%. O ganho de energia vem com custo
  de área.

## Segunda rodada: `boothd`, `boothse`, `dadda` (2026-12-10)

Geradas por `gen_variantes.py`, que confere a netlist de cada multiplicador contra a fórmula de referência em 200.036
pares antes de escrever o RTL. Configs em `flow2.list`. As três passaram na simulação RTL e na de portas, com folga de
250 ps.

| | `trn16` | `booth` | `boothd` | `boothse` | `dadda` |
|---|---:|---:|---:|---:|---:|
| Booth codifica | — (Genus) | peso | dado | peso | peso |
| árvore | Genus | Genus, linhas largas | Genus, linhas largas | Genus, linhas estreitas | Dadda à mão, linhas estreitas |
| área de um multiplicador (µm²) | 597 | 694 (+16%) | 695 (+16%) | 601 (+0,7%) | 608 (+1,8%) |
| área total | 22.037 | +3,0% | +3,0% | −0,3% | −0,1% |
| multiplicadores com SDF (mW) | 0,991 | 0,859 | 0,801 | 0,878 | 0,916 |
| glitch dos multiplicadores (mW) | 0,450 | 0,333 | 0,286 | 0,375 | 0,425 |
| energia por saída (pJ) | 125,6 | 119,2 (−5,1%) | 116,7 (−7,0%) | 120,0 (−4,4%) | 121,3 (−3,4%) |

- **Codificar o dado é melhor que codificar o peso**, ao contrário da hipótese: −7,0% contra −5,1% de energia, com a
  mesma área. O peso alterna menos (4,7 contra 5,6 trocas de bit por ciclo), mas a regra "codificar o operando menos
  ativo" não valeu aqui.
- **As linhas estreitas recuperam a área:** o `boothse` tem 0,7% a mais de área por multiplicador e área total 0,3%
  menor que o `trn16`, com 4,4% menos energia. É o primeiro ponto que ganha do `trn16` nas duas métricas.
- **A árvore Dadda à mão perde para a árvore do Genus** em glitch (0,425 contra 0,375 mW com as mesmas linhas). Sem
  atrasos ela é a de menor potência (2,676 mW no total), mas com atrasos fica atrás. É mais um caso em que a ordem sem
  atrasos não é a ordem real.
- **Próximo ponto natural:** linhas estreitas com Booth sobre o dado (combinar `boothd` e `boothse`).

## `boothdse` (2026-12-10)

Booth sobre o dado com linhas estreitas (`gen_variantes.py`; a conferência bit a bit agora cobre também os papéis
trocados). Simulação de portas aprovada, folga de 250 ps.

| | `trn16` | `boothd` | `boothse` | `boothdse` |
|---|---:|---:|---:|---:|
| área de um multiplicador (µm²) | 597 | 695 (+16%) | 601 (+0,7%) | 601 (+0,7%) |
| área total | 22.037 | +3,0% | −0,3% | −0,3% |
| energia por saída (pJ) | 125,6 | 116,7 (−7,0%) | 120,0 (−4,4%) | 117,6 (−6,4%) |

As duas ideias se somam: o `boothdse` fica com quase todo o ganho do `boothd` (−6,4% contra −7,0%) e a área do
`boothse`. É o melhor ponto em energia e área juntas. A área sai igual à do `boothse`, o que é coerente com a estrutura
simétrica: dado e peso têm 16 bits, e só troca qual operando passa pela codificação.

