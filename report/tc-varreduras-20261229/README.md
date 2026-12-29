# Toom-Cook F(4,3) (tcn16) nas varreduras de vazão e de camadas (2026-12-29)

## Previsão (commitada antes de gerar dataset ou rodar qualquer simulação)

- é possível montar as configs de tcn16 pareadas com as de bsn16 (mesmos NUM_MULT de 1/2/4 linhas do Hadamard e
  as 4 camadas) reaproveitando os `d.txt`/`g.txt` existentes;
- 0 divergências na simulação bit a bit;
- os ciclos de tcn16 são iguais aos do bsn16 de mesmo paralelismo (diferença de ciclos deve ser explicada).

Ressalva conhecida: com NBITS=16 o tcn16 dá wrap (ver `report/wrap-20261229`); o pareamento principal usa
NBITS=20.

Nota de ordem: antes deste commit houve só leitura do repositório. Essa leitura já mostrou que o núcleo
`...rowconst6-trunc-frac6-round-column.sv` tem `$error` para `NUM_MULT != 6`, o que contraria a primeira parte da
previsão para 2 e 4 linhas. A previsão fica registrada como foi dada.

## Resultado contra a previsão

| previsão | resultado |
|---|---|
| configs tcn16 pareadas em 1, 2 e 4 linhas e nas 4 camadas | **parcial**: 1 linha completa (5 pontos); 2 e 4 linhas **não** montáveis com o RTL atual |
| reaproveitar os `d.txt`/`g.txt` | confirmada (mas foi preciso um gerador local de `pack_data.sv`) |
| 0 divergências bit a bit | **confirmada** nos pontos simulados |
| ciclos tcn16 = ciclos bsn16 no mesmo paralelismo | **refutada**: tcn16 usa 6,0 a 7,0 % menos ciclos |

## O que existe e o que falta, por ponto

`m06`/`m07` = 1 linha do Hadamard por ciclo. Pontos tcn16 com NBITS=20.

| ponto | dataset tcn16 antes | config tcn16 antes | agora |
|---|---|---|---|
| l10c1 (32×32), 1 linha | existia | existia | nada a fazer |
| l10c1 42×42, l21c1, l31c1, l41c1, 1 linha | **não** | **não** | dataset e config criados |
| qualquer carga, 2 linhas (`NUM_MULT=12`) | (mesmos acima) | só cin3-cout12, floor | **falta RTL** |
| qualquer carga, 4 linhas (`NUM_MULT=24`) | (mesmos acima) | nenhuma | **falta RTL** |

Já existiam para tcn16: datasets l10c1 (NBITS 16 e 20) e cin3-cout12, com `d/g/s.txt`; configs `m06`
round-column (rowconst, subexpression, subexpressionmagic, transformed, tapwise) em l10c1 e cin3-cout12.

**Por que 2 e 4 linhas faltam.** O núcleo `...rowconst6-trunc-frac6-round-column.sv` fixa `NUM_MULT = 6`
(`$error` para outro valor). O de 2 linhas que existe (`m12`) é
`rtl/conv4x4/archive/...-trunc-frac6-column.sv`, sem o `round` no nome e com config só em cin3-cout12: não é o
mesmo contrato numérico do bsn16 round-column, por isso não foi pareado. Para 4 linhas não há núcleo nenhum
(há `m18`, 3 linhas). Fechar esses pontos exige RTL novo, ou parametrizar o `m06` como o bsn16
(`ROWS_PER_CYCLE`); é uma decisão de projeto, não feita aqui.

## Ciclos (`cycles_to_end`)

| ponto | tcn16, 1 linha | bsn16, 1 linha | diferença | bsn16, 2 linhas | bsn16, 4 linhas |
|---|---|---|---|---|---|
| l10c1 | 218669 | 235053 | 16384 | 185901 | 153133 |
| l10c1 42×42 | 339501 | 365101 | 25600 | 288301 | 237101 |
| l21c1 | 87341 | 93741 | 6400 | 74541 | 61741 |
| l31c1 | 33069 | 35373 | 2304 | 28461 | 23853 |
| l41c1 | 15917 | 16941 | 1024 | 13869 | 11821 |

**A diferença** é exatamente `16 × 16 × T²` (Cin × Cout × janelas; T = 8, 10, 5, 3, 2): **um ciclo por janela e par
de canais**. O Hadamard do tcn16 é 6×6 e o do bsn16 é 7×7; com uma linha por ciclo, o tcn16 gasta 6 ciclos e o
bsn16 gasta 7. Paralelismo "igual" em linhas não é igual em multiplicadores (6 contra 7).

Nos 19 pontos que têm `sim/xrun.log` versionado (portas, Xcelium), o `cycles_to_end` é idêntico ao do Verilator.

## Simulação (Verilator 5.048, RTL)

- 21 configs, todas `PASSOU` com 0 diferenças: 5 tcn16 NBITS=20, 1 tcn16 NBITS=16 e 15 bsn16
  ([`results.md`](results.md)). Critério: o testbench passa **e** a memória de saída é igual ao `s.txt`.
- Controles negativos nos 5 pontos tcn16 NBITS=20 ([`negative.md`](negative.md)): `s.txt` com 1 palavra alterada
  acusa exatamente 1 diferença; `pack_data.sv` com 1 golden alterado faz o testbench falhar.
- Em l31c1 e l41c1 o `got=` impresso pelo testbench na falha do controle é um número sem sentido
  (1767900226, 101712144). A falha é uma só (`mismatch count: 1`) e a memória gravada tem o valor original
  (1090 e 272). É a mensagem, não a comparação; a causa não foi investigada.

## Datasets novos: de onde vêm e o que valem

`rtl/conv4x4/data/tcn16/sim/sim-{042,022,012,007}-16-16-*-trunc-frac6-extra0-round-nbits20/`: `d.txt` e `g.txt`
copiados do dataset bsn16 da mesma camada; `pack_data.sv` e `s.txt` gerados por [`gen_pack.py`](gen_pack.py),
porque o `fast_convolution` não está neste ambiente. A aritmética é a de `report/wrap-20261229/wrap.py`.

- `gen_pack.py --check`: regrava **byte a byte** 7 pacotes versionados (6 bsn16, lados 7 a 42, e o tcn16 l10c1) e
  os valores dos arrays do tcn16 cin3-cout12 (cabeçalho de um gerador mais antigo); os 8 `s.txt` saem iguais.
- Nos 4 datasets novos não há wrap em NBITS=20 (V usa até 17 bits).
- Só há `d/g/s.txt`, `pack_data.sv` e `generation.json`: sem `s_default*`, `metrics.json`, `sim.txt`, `winocnn/`.
  Não há, portanto, métrica de precisão (R², MAE) para esses 4 pontos.

## Ressalva NBITS=16

A config `...-nbits16-cin16-cout16-l10c1` passa na simulação (mesmos 218669 ciclos), mas o `s.txt` dela já contém
o wrap: 256 de 14400 saídas (1,78 %) diferem do cálculo sem wrap (`report/wrap-20261229`). Não usar no
pareamento. Não foram criadas configs de 16 bits para as camadas.

Nota do pareamento: o principal compara tcn16 NBITS=20 com bsn16 NBITS=16. Área e potência dessa comparação
incluem a diferença de largura, além da diferença de núcleo.

## Para 2027-01-04 em diante

1. Sintetizar as 4 configs novas (lista em [`configs.txt`](configs.txt); a l10c1 já tem saídas de EDA).
2. Regenerar os 4 datasets com o `fast-conv` oficial (hub, `gen_real_workload.py`, tcn16, NBITS=20, F=6) e conferir
   que `pack_data.sv` e `s.txt` saem iguais; isso também traz as métricas de precisão.
3. Decidir sobre 2 e 4 linhas do tcn16 (RTL novo) ou publicar a varredura de vazão do tcn16 só com 1 linha.

Nenhuma ativação de camada falta: os `d.txt`/`g.txt` das 4 camadas já estavam no repositório.

## Versões e comandos

Verilator 5.048 (compilado do fonte Ubuntu `verilator_5.048.orig.tar.gz`, SHA-512 conferido no índice Sources),
g++ 13.3.0, Python 3.13.18, NumPy 2.5.3, até 4 threads. Último commit nos RTLs e testbenches usados:
`56fe7e77`. Sem Cadence. Na raiz do repositório:

```sh
export OMP_NUM_THREADS=4 PYTHONDONTWRITEBYTECODE=1
python3 report/tc-varreduras-20261229/gen_pack.py --check
python3 report/tc-varreduras-20261229/gen_pack.py --layers
python3 report/tc-varreduras-20261229/gen_configs.py
git add rtl/conv4x4/data/tcn16/sim rtl/conv4x4/synthesis   # o preflight exige arquivos rastreados
python3 scripts/preflight_configs.py report/tc-varreduras-20261229/configs.txt   # 5 configurations, 0 with problems
python3 report/tc-varreduras-20261229/run.py                # com o verilator 5.048 no PATH
```
