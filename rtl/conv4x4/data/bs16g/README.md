# `bs16g`: `cset` e `cse` no `bsn16`, `bsc16` e `bsh16` (M1)

Repete no resto da família `bs*16` o que foi feito no `bso16` (`../bso16g/README.md`). Mesma carga real, mesmo gerador
(hub: `frentes/chaveamento-cpsat/m1/gera_cse.py <alg> <rótulo> 2 0 cset` e `... 2 3 cse`), traços capturados na
simulação RTL de cada config (`m1/traco/`).

- `cset`: MatrixC0 e MatrixC1 com o grafo do CP-SAT, InverseRow original.
- `cse`: as mesmas transformadas e a InverseRow também do CP-SAT.

Somadores por passo da transformada: `bsn16` 15 → 10, `bsc16` e `bsh16` 13 → 9. InverseRow na `cse`: 14 → 10 (`bsn16`,
`bsc16`) e 16 → 11 (`bsh16`), com desequilíbrio 4 ou 5. O fluxo roda na paxos com
`PREFIXO=1 DADOS=rtl/conv4x4/data/bs16g bash frentes/chaveamento-cpsat/variantes/envia.sh roda` (rótulos `bsn16-cset` etc.).

## Previsão (registrada em 2026-12-10, antes da síntese)

Referências com SDF (potencia_hier do piloto): transformada de entrada `bsn16` 0,365, `bsc16` 0,310, `bsh16` 0,309 mW;
totais 3,907, 4,026 e 3,946 mW.

- `cset`: a transformada de entrada cai 25 a 35%, como no `bso16` (−31%); o total cai 2 a 3%; a área total cai 6 a 9%.
- `cse`: a InverseRow sobe de novo (o `bso16` subiu 13%), e a `cse` fica pior que a `cset` em potência nas três.
  Se alguma `cse` ganhar da `cset`, a regra "não compartilhar na InverseRow" não é geral.

## Resultado (2026-12-10)

As 6 configs passaram pelo fluxo completo na paxos: simulação RTL, síntese, simulação de portas (todas aprovadas) e
potência com e sem atrasos. Os ciclos são os mesmos da referência (235.013). As tabelas saem de `m1_compara.py bsn16
bsc16 bsh16` no hub (`frentes/chaveamento-cpsat/m1_compara_<alg>.md`). Potência com SDF:

| | `bsn16` | `bsc16` | `bsh16` | `bso16` (`../bso16g`) |
|---|---:|---:|---:|---:|
| `cset`: transformada de entrada | −24,8% | −24,8% | −19,1% | −31% |
| `cset`: total | −2,2% | −2,0% | −1,3% | −2,9% |
| `cset`: área total | −6,1% | −6,1% | −3,6% | −8,3% |
| `cse`: total | −1,7% | −1,1% | −0,2% | −2,4% |
| `cse` − `cset`: inversa (mW) | +0,019 | +0,034 | +0,039 | +0,024 |
| dessa diferença, no acumulador (mW) | +0,021 | +0,021 | +0,024 | +0,009 |

- **`cset`: ganha nas três identidades, mas menos do que a previsão.** A transformada caiu 19 a 25% (previsão: 25 a
  35%), o total caiu 1,3 a 2,2% (previsão: 2 a 3%) e a área caiu 3,6 a 6,1% (previsão: 6 a 9%). A previsão extrapolou
  o `bso16`, que tem a transformada mais cara da família (15 somadores por passo contra 13 no `bsc16` e no `bsh16`).
- **`cse`: pior que a `cset` nas três, como previsto.** A regra "não compartilhar na InverseRow" valeu em 4 de 4
  identidades.
- **A perda da `cse` aparece sobretudo no acumulador, não na InverseRow.** No `bsn16` a InverseRow não muda de potência
  (0,122 mW), e mesmo assim o acumulador sobe 0,021 mW. O glitch criado pelos nós compartilhados se propaga para o
  bloco seguinte. Um custo que meça só o bloco reescrito não vê essa parte.
