# Rodada 2: round-column 6x6/8x8, tsl16 e vetores dirigidos (2026-12-29)

Base: `origin/main` em `db78d937`, integrado neste branch por merge. Mesmo ambiente, critério de aprovação e
adaptação (`output_dump.sv`) de [`../README.md`](../README.md).

## Resultados

| Lote | Verilator 5.048 | Verilator 5.020 | Controles negativos (por configuração) | Tabelas |
| --- | --- | --- | --- | --- |
| 4 núcleos `round-column` (`rtl/conv6x6/configs-round.txt`) | 4 passaram | 3 passaram, `bsn64` não suportado (`BLKLOOPINIT`) | 4/4; no 5.020, 3/3 | `round-*` |
| 15 configurações `tsl16` | 15 passaram | 15 passaram | 15/15 nas duas | `tsl16-*` |
| Vetores dirigidos, 16 núcleos x 4 conjuntos | 64 passaram | não executado | 16/16 núcleos | `vectors-5.048*` |

## tsl16

**Goldens versionados.** Os 4 passam em `rtl/conv6x6/valida.py --rounding nearest` (0 diferenças no modelo bit a
bit) e os 4 falham com `--rounding floor` (384, 1.569, 6.265 e 14.247 diferenças), como deviam.

**Golden 42x42.** Gerado por [`gen_golden.py`](gen_golden.py), sem o pacote privado `fast-convolution-rtl`, a partir
de `d.txt`/`g.txt` do `trn16` e do `build.json` do `tsl16`. Nenhum `pack_data.sv` serve de molde. Antes de usar, o
gerador reproduziu **byte a byte** `pack_data.sv` e `s.txt` dos 4 goldens do `tsl16`. Como conferência extra, fez o
mesmo com os 5 do `trn16` de 16x16 canais (inclui o 42x42), os 5 do `bsl16` e o 42x42 de `bsn36`, `trn36`, `sfc36` e
`bsn64`. O 42x42 novo passa no `valida.py` com nearest e falha com floor (25.379 diferenças). Um `build.json` errado
(o do `trn16` contra um golden do `tsl16`) não reproduz.

Limites do gerador: só Cin = Cout = 16, NBITS 16, QUANT 8, F = G = 0. Ele grava `pack_data.sv`, `s.txt`,
`generation.json` e copia `d.txt`, `g.txt`, `s_default_quant*.txt`. **Não** grava `d_default.txt`, `g_default.txt`,
`s_default.txt`, `sim.txt` nem `winocnn/`, que vêm da biblioteca; nenhum deles é usado pelas configurações.

**Configurações.** [`gera_configs_tsl16.sh`](gera_configs_tsl16.sh) executa só o passo 3 do `gera.sh`, lido do
próprio arquivo. São 15 (as do `trn16` sem a `cin3-cout12`, que o passo exclui). Pré-voo
(`scripts/preflight_configs.py`): 15 configurações, 0 com problemas. Os `WORKLOAD.md` das 3 configurações `-s42`
ganharam uma nota dizendo que o pacote 42x42 veio do `gen_golden.py`.

## Vetores dirigidos

[`vectors.py`](vectors.py) gera 4 conjuntos por núcleo (`empates`: valores em [-300, 300]; `extremos`: sorteio entre
-32768, -32767, -1, 0, 1, 32766, 32767; `uniforme`: int16 inteiro; `construido`: kernels e tiles que maximizam cada
coeficiente transformado, nos dois sinais). Imagem de 4x4 tiles, 16x16 canais, sementes fixas. Os 16 núcleos são:
os 4 round-column 6x6/8x8; `bsl16` rowconst e subexpression com 7, 14 e 28 multiplicadores e as 3 `cset*`; `tsl16` com
8, 16 e 32. Contadores, limites e mutantes estão em [`vectors-5.048.md`](vectors-5.048.md).

- **Empates positivos e negativos** ocorreram na transformada de pesos (escalas 16 e 36) e no produto (todos os
  núcleos).
- **Extremos** -32768 e 32767 ocorreram em `d` e em `g`.
- **Estouro** (volta em 16 bits) ocorreu na entrada, no produto, na inversa e na soma dos canais, em todos.
- **Saturação não existe** nesses RTLs: não há lógica de `satur`/`clamp`, todo estouro dá a volta. Os mutantes com
  saturação em cada estágio divergem do RTL, onde há estouro.

Casos inalcançáveis:

- **Empate na transformada de pesos em `trn36` e `tsl16`:** a escala é 1, o numerador é inteiro e não há
  arredondamento.
- **Estouro do peso transformado em `sfc36` e `bsl16`:** o numerador é linear em `G`, então o máximo se obtém com
  32767 nos coeficientes positivos e -32768 nos negativos (o contrário para o mínimo). O resultado exato, sobre
  todos os kernels int16, fica em [-32768, 32767] para os dois.
- **Estouro interno do numerador dos pesos**, antes da divisão: `(max L1 das linhas)^2 * 32768 + escala/2` cabe em
  `TRANSFORM_WIDTH` nos 6 algoritmos (o maior é 1.179.666 num limite de 4.194.303).

**Como ler os contadores.** Eles vêm do modelo de referência, sobre os mesmos dados entregues ao RTL, e não de sondas
dentro do RTL. A evidência de que o RTL trata cada caso como o contrato manda é: a saída bate bit a bit, e cada
modelo mutante (piso; empate positivo ou negativo para baixo; saturação por estágio) diverge do RTL em pelo menos um
conjunto. O `modelo com contadores` é conferido contra o `gen_golden.py` em cada execução.

## Comandos

Na raiz do repositório, com o `verilator` desejado no `PATH`:

```bash
R=report/verilator-cloud-20261229/rodada2
python3 $R/run2.py --name round rtl/conv6x6/configs-round.txt
python3 $R/gen_golden.py check rtl/conv4x4/data/tsl16 rtl/conv4x4/data/tsl16/sim/sim-0{07,12,22,32}-16-16-*
N=sim-042-16-16-l10c1-trunc-frac0-extra0-round-nbits16
python3 $R/gen_golden.py generate rtl/conv4x4/data/tsl16 rtl/conv4x4/data/trn16/sim/$N rtl/conv4x4/data/tsl16/sim/$N
python3 rtl/conv6x6/valida.py rtl/conv4x4/data/tsl16 --dataset $N --rounding nearest
bash $R/gera_configs_tsl16.sh
python3 scripts/preflight_configs.py rtl/conv4x4/data/tsl16/configs.txt   # depois de git add
python3 $R/run2.py --name tsl16 rtl/conv4x4/data/tsl16/configs.txt
python3 $R/vectors.py
```

## O que não foi coberto

- Simulação de portas, síntese e potência.
- Verilator 5.052; vetores dirigidos no 5.020.
- `F` ou `G` diferentes de zero: o arredondamento de `f_extra_shift` não é exercitado nestas configurações.
- Nos vetores dirigidos a imagem é múltipla do tile, então a borda parcial só é exercitada pelos datasets reais.
- `cin3-cout12` do `tsl16` (sem configuração e sem golden).
