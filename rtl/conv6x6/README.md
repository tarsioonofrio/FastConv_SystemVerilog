# conv6x6: streaming `trunc-column` para F(6x6, 3x3)

Saída 6x6, entrada 8x8, kernel 3x3. O controle é o mesmo do 3x3 e do 4x4 (`../stream-column`): o RTL sai do
`gen_stream_column.py` a partir do `build.json` de cada algoritmo, com `NUM_MULT` igual à dimensão Hadamard 1-D (uma
linha por ciclo) e prefetch das 6 colunas novas do próximo tile (`prefetch48` = 6 colunas x 8 palavras).

| Algoritmo | Identidade | Produtos 1-D | Escala dos pesos (2-D) | R² do dataset | RTL |
| --- | --- | ---: | ---: | ---: | --- |
| `bsn36` | bit-shift-ternária: pesos com 1, 1/2, 1/4; entrada e saída em {-1, 0, 1} | 11 | 16 | 0,99991 | `conv-bsn36-i112-h20-t22-o36-m11-stream22-prefetch48-rowconst11-trunc-column.sv` |
| `trn36` | ternária: tudo em {-1, 0, 1} | 11 | 1 | 0,99998 | `conv-trn36-i112-h20-t22-o36-m11-stream22-prefetch48-rowconst11-trunc-column.sv` |
| `tcn36` | Toom-Cook, pontos 0, ±1, ±2, ±1/2, ∞ | 8 | 129.600 | -22.288 (ver abaixo) | `conv-tcn36-i112-h17-t16-o36-m08-stream16-prefetch48-rowconst8-trunc-column.sv` |
| `sfc36` | SFC-6 F(6,3) corrigido (He et al., ICML 2024) | 10 | 36 | 0,99851 | `conv-sfc36-i112-h19-t20-o36-m10-stream20-prefetch48-rowconst10-trunc-column.sv` |

## Origem das matrizes

Todas vêm do `matrices.py` do piloto de precisão (hub, `frentes/precisao-quantizada/piloto/matrices.py`). A string
`info` de `matrices.get` (os caminhos são relativos a `submodules/winograd-identities/`):

- `bsn36` = `matrices.get("bsel", 6)`: `menor erro sintético (0.02053) com 11 produtos, results/searches/reducao-20261105/F6-3-bs-cost11.result.json`
- `trn36` = `matrices.get("tsel", 6)`: `menor erro sintético (0.08583) com 11 produtos, results/searches/ternario-cnf-20261212/valida-F6-3-n11-f2.json`
- `tcn36` = `matrices.get("tc", 6)`: `points: 0, 1, -1, 2, -2, 1/2, -1/2, ∞`
- `sfc36` = `matrices.get("sfc", 6)`: `SFC-6 F(6,3) corrigido, results/searches/sfc-20261226/compara_sfc.py`

`gen_custom_build.py` converte a convenção do `matrices.py`, y = Bᵀ[(A g) ⊙ (Cᵀ x)], para o `(C, Q, B, A)` do
`build.json`: `C` do build é o `C` (entrada), o `A` do build é o `B` (saída) e `diag(Q)·B` do build é o `A` (pesos).
Cada coluna de `C` e cada linha de saída viram inteiros primitivos, e o fator vai para `Q`; o sinal das colunas de `C`
do Toom-Cook segue o construtor da CLI. O script confere termo a termo que o algoritmo não mudou, e o
`make_custom_build.py` de cada pasta guarda as matrizes por extenso (não depende mais do hub). Conferência do
conversor: `matrices.get("bitshift", 4)` gera exatamente o `C`, `Q`, `B`, `A` (inclusive a ordem) do
`../conv4x4/data/bsn16`, e `matrices.get("tc", 4)` exatamente os do `tcn16`. O `bsel` F(4,3) **não** é o `bsn16`: é
outra identidade de 7 produtos (`f53prova-20261109/F4-3-a8b3.json`).

A CLI tem construtor de Toom-Cook (`build 2d toom-cook`), mas só aceita pontos inteiros; por isso o `tcn36`, com ±1/2,
também passa pelo `make_custom_build.py`. O conversor com a mesma regra reproduz o `tcn16` da CLI, como dito acima.

## Precisão do `tcn36`

O dataset do `tcn36` não é utilizável com `NBITS = 20`: a transformada de entrada `Cᵀ X C` chega a 702.843 neste
workload (limite 2^19 = 524.288) e dá a volta, e os pesos transformados, divididos por 129.600 com piso, quase todos
viram 0 ou -1. É propriedade do algoritmo nessa largura (mesmo fenômeno do `tcn16`, R² 0,71, só que pior), não do
RTL: o golden segue o contrato de ponto fixo, e o RTL tem de bater com ele palavra a palavra. Para medir o TC F(6,3) a
sério seria preciso mais bits de datapath e bits fracionários nos pesos (como o `tcn16` frac6).

## Como foi gerado

Na raiz do `FastConv_SystemVerilog` (CLI `fast-conv` em `/tmp/fcr-venv`, Python do piloto para o `matrices.py`):

```bash
bash rtl/conv6x6/gera.sh conv6x6 bsn36 bsel 6
bash rtl/conv6x6/gera.sh conv6x6 trn36 tsel 6
bash rtl/conv6x6/gera.sh conv6x6 tcn36 tc 6
bash rtl/conv6x6/gera.sh conv6x6 sfc36 sfc 6
```

`gera.sh` recria `data/<algo>/` e faz o mesmo fluxo do `bsn16`/`trn16`: `gen_custom_build.py` →
`fast-conv init 2d -o 6 -w 3` → `fast-conv quant shift -b 8` → `make_custom_build.py` →
`fast-conv build 2d bind nest` (com o `gen.json` trocado por `tolimlin_4x3` durante o comando) →
`fast-conv sim normal --image-side 32 -i 3 -o 12 -d 0 --truncated-weight-transform --nbits 20 -n trunc-nbits20`
(renomeado para `sim/sim-032-3-12-normal-trunc-nbits20`, linhas longas do `pack_data.sv` quebradas como no
`prepare_cin3_cout12_campaign.py`) → `gen_stream_column.py <build.json> <algo> <rtl> <H> 6`. O pacote instalado da
CLI não traz `template/makefile`, então o `bind nest` para nos Makefiles do `clib/make/`, que não dependem do
algoritmo e são copiados do `bsn16`. Não há `metrics.json` (é escrito pela campanha ASIC).

Conferência independente (não importa o `fast_convolution`):

```bash
/tmp/fcr-venv/bin/python rtl/conv6x6/valida.py rtl/conv6x6/data/{bsn36,trn36,tcn36,sfc36} rtl/conv8x8/data/bsn64
```

(a) as matrizes do `build.json` aplicadas a 200 pares aleatórios de tile/kernel inteiros, na forma aninhada 2-D, dão
exatamente a correlação direta; (b) a correlação direta de `d.txt`/`g.txt` é igual a `s_default_quant.txt`, o erro de
`s.txt` contra ela (deslocada de 8 bits) vem só do piso dos pesos transformados, e um modelo bit a bit do contrato do
RTL (pesos com piso e volta a NBITS, transformadas com volta a NBITS a cada eixo, produto deslocado de QUANT, bordas
com zeros) reproduz o `s.txt` sem nenhuma diferença. O mesmo script passa no `bsn16` e no `tcn16`.

| Algoritmo | Erro máx. vs. direta (códigos) | Erro médio | Modelo bit a bit |
| --- | ---: | ---: | --- |
| `bsn36` | 66 | 9,06 | 0 diferenças |
| `trn36` | 28 | 3,83 | 0 diferenças |
| `tcn36` | 525.692 | 149.178 | 0 diferenças |
| `sfc36` | 219 | 41,05 | 0 diferenças |

## Simulação e síntese (Paxos)

Aqui só rodou `make lint-stream-column` (Verilator 5.052, sem erros). A simulação Verilator e a síntese ficam para a
Paxos:

```bash
cd rtl/conv6x6
make run-stream-column CONFIG=bsn36 STREAM_COLUMN_NUM_MULT=11
make run-stream-column CONFIG=trn36 STREAM_COLUMN_NUM_MULT=11
make run-stream-column CONFIG=tcn36 STREAM_COLUMN_NUM_MULT=8
make run-stream-column CONFIG=sfc36 STREAM_COLUMN_NUM_MULT=10
```

O `Makefile` é a seção stream-column do `../conv4x4/Makefile`, com o dataset padrão
`sim-032-3-12-normal-trunc-nbits20` e `PARAM`/`MATRICES` lidos direto de `data/<algo>/sv/`.

## Datasets de 16 bits (ResNet-18 l10c1) e configs ASIC (2026-12-28)

`bash rtl/conv6x6/gera_l10c1.sh` (na raiz; uma thread, sem EDA e sem C++) gera, para `bsn36`, `trn36`, `sfc36` e `bsn64`,
o dataset `sim-042-16-16-l10c1-trunc-nbits16` (layer1.0.conv1 inteira, 42×42 com padding, 16 × 16 canais, piso), confere
com o `valida.py` e cria as configs (`make_configs.py`). O `tcn36` fica de fora.

| Algoritmo | erro máx. (códigos) | erro médio | R² vs. direta | Modelo bit a bit | maior transformada de entrada (limite 32.767) |
| --- | ---: | ---: | ---: | --- | ---: |
| `bsn36` | 188 | 36,08 | 0,99467 | 0 diferenças | 5.902 |
| `trn36` | 95 | 11,97 | 0,99907 | 0 diferenças | 2.280 |
| `sfc36` | 374 | 93,94 | 0,97124 | 0 diferenças | 13.279 |
| `bsn64` | 211 | 45,75 | 0,99123 | 0 diferenças | 6.455 |

O erro é do piso, que tem viés e soma 16 canais. **Não compare com a tabela do 4×4**, que usa os RTLs `round-column`
(arredondamento ao mais próximo). Para comparar falta o `round-column` 6×6/8×8: no `gen_stream_column.py` e no
`conv_stream_column_core.svtmpl`, `ROUND` no `WeightTransformRowConst` (somar metade da escala antes do deslocamento ou
da divisão) e `MultipWideWeight` com `ROUND` no lugar de `Multip`; depois, `gera_l10c1.sh` sem `--rounding floor`.

Configs em `rtl/conv6x6/synthesis/` e `rtl/conv8x8/synthesis/`, lista em `configs.txt`. Os scripts do fluxo são os do 4×4,
sem mudança (nada neles depende do tamanho do tile). O que era fixo no 4×4:

- o `Makefile` da raiz só aceita `ARCH` conv2x2, conv3x3 e conv4x4: use `ARCH=conv4x4 CONFIG=../../conv6x6/synthesis/<config>`
  (ou `../../conv8x8/...`), que resolve para a pasta certa, ou o `run_configs.sh`, que aceita qualquer arquitetura;
- `scripts/run_flow_list.sh` e `scripts/rtl_sim_config.sh` só leem o conv4x4: não use aqui;
- endereço: o pacote do `bsn64` tem 80.704 palavras e passa de 2^16. A config usa `NADDR = 17` e
  `../conv8x8/testbench_stream_column_naddr.sv`, cópia do testbench comum que respeita `ASIC_NADDR` na simulação de portas.

Na Paxos, no tmux (RTL e depois síntese, portas e potência de cada config; `DRY=1` só imprime):

```bash
bash -l rtl/conv6x6/run_configs.sh rtl/conv6x6/configs.txt <logs>
```

Etapas soltas de uma config, na raiz (`F="ARCH=conv4x4 CONFIG=../../conv6x6/synthesis/<config>"`):

```bash
scripts/sim-config.sh conv6x6 <config>   # simulação RTL (Verilator)
make synth $F                            # Genus
make gate-sim $F                         # Xcelium com SDF
make power $F                            # potência
```

Aqui só rodou o lint: `make lint-stream-column ... STREAM_COLUMN_DATASET=sim-042-16-16-l10c1-trunc-nbits16` e
`lint_config.sh <arch> <config>` (os arquivos e parâmetros da config), sem erros. O `valida.py --rounding nearest`
confere os datasets `round` do 4×4.
