# Convolução streaming `trunc-column` para outros tamanhos

Esta pasta contém o método usado para replicar, nos tamanhos 3x3 e 4x4, a linha
`trunc-column` do `conv2x2` (ver `../conv2x2/doc/history.md`, §13). O que muda
de um algoritmo para outro é gerado a partir do `build.json` dele; o controle é
comum.

| Arquivo | Função |
| ------- | ------ |
| `conv_stream_column_core.svtmpl` | Módulo `Conv` genérico (FSMs de entrada, convolução e saída, prefetch, pipeline). |
| `gen_stream_column.py` | Gera o RTL de um algoritmo: instancia o núcleo e escreve `WeightTransformRowConst`, `InverseRow` e `InverseRowAccumulate` a partir do `build.json`. |
| `testbench_stream_column.sv` | Testbench de colunas para qualquer tamanho, com o golden do pacote de dados. |

Os RTL gerados ficam na pasta do tamanho, com o algoritmo no nome:

| Algoritmo | Tile de entrada | Hadamard | Saída | MACs | Escala dos pesos | Arquivo |
| --------- | --------------: | -------: | ----: | ---: | ---------------: | ------- |
| `tcn9` | 5x5 | 5x5 | 3x3 | 5 | 36 | `../conv3x3/conv-tcn9-i40-h14-t10-o9-m05-stream10-prefetch15-rowconst5-trunc-column.sv` |
| `ifn9` | 5x5 | 6x6 | 3x3 | 6 | 1 | `../conv3x3/conv-ifn9-i40-h15-t12-o9-m06-stream12-prefetch15-rowconst6-trunc-column.sv` |
| `tcn16` | 6x6 | 6x6 | 4x4 | 6 | 576 | `../conv4x4/conv-tcn16-i60-h15-t12-o16-m06-stream12-prefetch24-rowconst6-trunc-column.sv` |
| `wpn16` | 6x6 | 8x8 | 4x4 | 8 | 4 | `../conv4x4/conv-wpn16-i60-h17-t16-o16-m08-stream16-prefetch24-rowconst8-trunc-column.sv` |
| `bsn36` | 8x8 | 11x11 | 6x6 | 11 | 16 | `../conv6x6/conv-bsn36-i112-h20-t22-o36-m11-stream22-prefetch48-rowconst11-trunc-column.sv` |
| `trn36` | 8x8 | 11x11 | 6x6 | 11 | 1 | `../conv6x6/conv-trn36-i112-h20-t22-o36-m11-stream22-prefetch48-rowconst11-trunc-column.sv` |
| `tcn36` | 8x8 | 8x8 | 6x6 | 8 | 129600 | `../conv6x6/conv-tcn36-i112-h17-t16-o36-m08-stream16-prefetch48-rowconst8-trunc-column.sv` |
| `sfc36` | 8x8 | 10x10 | 6x6 | 10 | 36 | `../conv6x6/conv-sfc36-i112-h19-t20-o36-m10-stream20-prefetch48-rowconst10-trunc-column.sv` |
| `bsn64` | 10x10 | 14x14 | 8x8 | 14 | 16 | `../conv8x8/conv-bsn64-i180-h23-t28-o64-m14-stream28-prefetch80-rowconst14-trunc-column.sv` |

Os tamanhos 6x6 e 8x8 (2026-12-27) vêm do `matrices.py` do piloto de precisão; origem, geração e conferências em
`../conv6x6/README.md` e `../conv8x8/README.md`. Até agora só passaram no lint; a simulação Verilator fica para a Paxos.

### Conv3x3 variants with a 10-word prefetch bank

The 3x3 RTL also keeps variants that prefetch two new columns (`2 * 5 = 10`
words), alongside the existing three-column, 15-word variants. The `i35` field
counts the 25-word input tile plus this 10-word prefetch bank. These are
separate generated RTLs; they do not replace the `i40`/`prefetch15` files.

| Algorithm | MACs | RTL |
| --- | ---: | --- |
| TCN9 | 5 | `../conv3x3/conv-tcn9-i35-h14-t10-o9-m05-stream10-prefetch10-rowconst5-trunc-column.sv` |
| IFN9 | 6 | `../conv3x3/conv-ifn9-i35-h15-t12-o9-m06-stream12-prefetch10-rowconst6-trunc-column.sv` |
| IFN9 | 12 | `../conv3x3/conv-ifn9-i35-h21-t24-o9-m12-stream12-prefetch10-rowconst6-trunc-column.sv` |
| IFN9 | 18 | `../conv3x3/conv-ifn9-i35-h27-t36-o9-m18-stream12-prefetch10-rowconst6-trunc-column.sv` |

Run the RTL check with `make run-stream-column CONFIG=ifn9
STREAM_COLUMN_NUM_MULT=6 STREAM_COLUMN_PREFETCH_COLUMNS=2` (adjust the
algorithm and MAC count for the other rows). The default remains three columns.

### Variantes IFN9 com mais MACs

As variantes m12 e m18 processam duas e três linhas de Hadamard por ciclo. No
3x3, todas as versões antecipam as três colunas novas do próximo tile, ou 15
palavras no banco de prefetch (`3 colunas * 5 linhas`).

| Variante | MACs | Linhas Hadamard/ciclo | Arquivo |
| --- | ---: | ---: | --- |
| IFN9 m06 | 6 | 1 | `../conv3x3/conv-ifn9-i40-h15-t12-o9-m06-stream12-prefetch15-rowconst6-trunc-column.sv` |
| IFN9 m12 | 12 | 2 | `../conv3x3/conv-ifn9-i40-h21-t24-o9-m12-stream12-prefetch15-rowconst6-trunc-column.sv` |
| IFN9 m18 | 18 | 3 | `../conv3x3/conv-ifn9-i40-h27-t36-o9-m18-stream12-prefetch15-rowconst6-trunc-column.sv` |

### Variantes TCN16 com mais MACs

O gerador aceita múltiplos inteiros da dimensão Hadamard. Para TCN16, as
variantes m12 e m18 processam duas e três linhas de Hadamard por ciclo,
respectivamente; elas mantêm a mesma geometria, algoritmo, workload e interface
de colunas do baseline m06.

| Variante | MACs | Linhas Hadamard/ciclo | Arquivo |
| --- | ---: | ---: | --- |
| TCN16 m06 | 6 | 1 | `../conv4x4/conv-tcn16-i60-h15-t12-o16-m06-stream12-prefetch24-rowconst6-trunc-column.sv` |
| TCN16 m12 | 12 | 2 | `../conv4x4/conv-tcn16-i60-h21-t24-o16-m12-stream12-prefetch24-rowconst6-trunc-column.sv` |
| TCN16 m18 | 18 | 3 | `../conv4x4/conv-tcn16-i60-h27-t36-o16-m18-stream12-prefetch24-rowconst6-trunc-column.sv` |

O nome segue a convenção do 2x2: `i` são as palavras de entrada guardadas (banco
do tile mais banco de prefetch), `h` as palavras de pesos registradas (nove
pesos espaciais mais `NUM_MULT` pesos transformados, portanto `9 + NUM_MULT`),
`t` as palavras registradas na fronteira de transformação (features e produtos,
`2 * NUM_MULT`), `o` as palavras de saída e `m` os MACs. `streamNN` identifica
`2 * HADAMARD_SIZE`; por isso permanece constante quando aumentam os MACs de uma
mesma família. O número de MACs é uma linha de Hadamard por ciclo na configuração
padrão (`HADAMARD_SIZE`). Variantes com mais MACs processam um número inteiro
maior de linhas Hadamard em paralelo.

### Variantes WPN16 com mais MACs

As variantes abaixo mantêm o mesmo workload, datapath matemático e interface de
colunas. `m16` processa 2 linhas Hadamard por ciclo e `m32` processa 4. Como
cada lane adicional recebe um produto distinto, também crescem os bancos
registrados de pesos, features transformadas e produtos Hadamard.

| Variante | MACs | Linhas Hadamard/ciclo | Arquivo |
| --- | ---: | ---: | --- |
| WPN16 m08 | 8 | 1 | `../conv4x4/conv-wpn16-i60-h17-t16-o16-m08-stream16-prefetch24-rowconst8-trunc-column.sv` |
| WPN16 m16 | 16 | 2 | `../conv4x4/conv-wpn16-i60-h25-t32-o16-m16-stream16-prefetch24-rowconst8-trunc-column.sv` |
| WPN16 m32 | 32 | 4 | `../conv4x4/conv-wpn16-i60-h41-t64-o16-m32-stream16-prefetch24-rowconst8-trunc-column.sv` |

### Colunas antecipadas do próximo tile

No 3x3, as configurações ativas já antecipam as três colunas novas do próximo
tile (`3 * 5 = 15` palavras). No 4x4, gerei também variantes que antecipam
somente três das quatro colunas novas (`3 * 6 = 18` palavras); a coluna restante
é lida pelo estado `READ_IN` depois do commit, antes de iniciar a convolução.
Os RTL 4x4 existentes com `prefetch24` antecipam as quatro colunas. A geometria,
os pesos e a interface vetorial permanecem iguais.

| Algoritmo | MACs | 3 colunas: arquivo | 4 colunas: arquivo |
| --- | ---: | --- | --- |
| TCN16 | 6 | `../conv4x4/conv-tcn16-i54-h15-t12-o16-m06-stream12-prefetch18-rowconst6-trunc-column.sv` | `../conv4x4/conv-tcn16-i60-h15-t12-o16-m06-stream12-prefetch24-rowconst6-trunc-column.sv` |
| TCN16 | 12 | `../conv4x4/conv-tcn16-i54-h21-t24-o16-m12-stream12-prefetch18-rowconst6-trunc-column.sv` | `../conv4x4/conv-tcn16-i60-h21-t24-o16-m12-stream12-prefetch24-rowconst6-trunc-column.sv` |
| TCN16 | 18 | `../conv4x4/conv-tcn16-i54-h27-t36-o16-m18-stream12-prefetch18-rowconst6-trunc-column.sv` | `../conv4x4/conv-tcn16-i60-h27-t36-o16-m18-stream12-prefetch24-rowconst6-trunc-column.sv` |
| WPN16 | 8 | `../conv4x4/conv-wpn16-i54-h17-t16-o16-m08-stream16-prefetch18-rowconst8-trunc-column.sv` | `../conv4x4/conv-wpn16-i60-h17-t16-o16-m08-stream16-prefetch24-rowconst8-trunc-column.sv` |
| WPN16 | 16 | `../conv4x4/conv-wpn16-i54-h25-t32-o16-m16-stream16-prefetch18-rowconst8-trunc-column.sv` | `../conv4x4/conv-wpn16-i60-h25-t32-o16-m16-stream16-prefetch24-rowconst8-trunc-column.sv` |
| WPN16 | 32 | `../conv4x4/conv-wpn16-i54-h41-t64-o16-m32-stream16-prefetch18-rowconst8-trunc-column.sv` | `../conv4x4/conv-wpn16-i60-h41-t64-o16-m32-stream16-prefetch24-rowconst8-trunc-column.sv` |

Simulei as configurações ativas do 3x3 com 3 colunas e todas as combinações
4x4 acima com 3 e 4 colunas, usando Verilator, o pacote truncado canônico
(seed 0, `NBITS=20`, `QUANT=8`) e comparação de cada palavra com o golden:

| Tamanho | Algoritmo | MACs | Colunas | Ciclos até `p_end` | Tiles inversos | Escritas válidas | Golden |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- |
| 3x3 | IFN9 | 6 | 3 | 11.078 | 900 | 8.100 | PASS |
| 3x3 | IFN9 | 12 | 3 | 8.378 | 900 | 8.100 | PASS |
| 3x3 | IFN9 | 18 | 3 | 7.478 | 900 | 8.100 | PASS |
| 3x3 | TCN9 | 5 | 3 | 10.178 | 900 | 8.100 | PASS |
| 4x4 | TCN16 | 6 | 3 / 4 | 7.731 | 576 | 8.100 | PASS |
| 4x4 | TCN16 | 12 | 3 / 4 | 6.003 | 576 | 8.100 | PASS |
| 4x4 | TCN16 | 18 | 3 / 4 | 5.427 | 576 | 8.100 | PASS |
| 4x4 | WPN16 | 8 | 3 / 4 | 8.883 | 576 | 8.100 | PASS |
| 4x4 | WPN16 | 16 | 3 / 4 | 6.579 | 576 | 8.100 | PASS |
| 4x4 | WPN16 | 32 | 3 / 4 | 5.427 | 576 | 8.100 | PASS |

Nas variantes 4x4, antecipar três em vez de quatro colunas não alterou os ciclos
observados neste workload: a coluna remanescente foi lida no caminho direto sem
atrasar a conclusão. Isso é resultado de simulação RTL, não uma conclusão de
timing, área ou potência FPGA/ASIC. Os testes também exigiram zero eventos de
inversa terminal; em 4x4, os beats/palavras recortados nas bordas foram 432/1.116,
conforme esperado pelo mapeamento de saída física.

## Como usar

Regerar um RTL (não editar os arquivos gerados à mão):

```bash
python3 stream-column/gen_stream_column.py <tamanho>/data/<algoritmo>/config/build.json \
        <algoritmo> <tamanho>/<arquivo>.sv [num-mult] [prefetch-columns]
```

O argumento opcional `num-mult` deve ser múltiplo da dimensão Hadamard. Para
WPN16, passe `16` ou `32` para gerar as variantes acima; sem esse argumento o
gerador mantém o padrão de 8 MACs.
`prefetch-columns` controla quantas colunas novas do próximo tile são lidas
antecipadamente; qualquer coluna restante é carregada pelo caminho direto
`READ_IN`. O padrão é a largura do tile de saída: três colunas para 3x3 e
quatro para 4x4. O número `prefetchNN` no nome do RTL continua contando
palavras (`colunas * altura do tile`), não colunas.

Exemplo para TCN16 m06 com três colunas antecipadas (18 palavras no banco):

```bash
python3 stream-column/gen_stream_column.py conv4x4/data/tcn16/config/build.json \
        tcn16 conv4x4/conv-tcn16-i54-h15-t12-o16-m06-stream12-prefetch18-rowconst6-trunc-column.sv 6 3
```

Simular (Verilator; a partir de `conv3x3/` ou `conv4x4/`):

```bash
make run-stream-column CONFIG=<algoritmo>     # constroi, roda e checa o golden
make lint-stream-column CONFIG=<algoritmo>
make clean-stream-column CONFIG=<algoritmo>   # apaga o obj_dir (AGENTS.md, 2.3)

# 4x4: validar três colunas antecipadas ou as quatro do padrão
make run-stream-column CONFIG=tcn16 STREAM_COLUMN_NUM_MULT=6 STREAM_COLUMN_PREFETCH_COLUMNS=3
make run-stream-column CONFIG=tcn16 STREAM_COLUMN_NUM_MULT=6 STREAM_COLUMN_PREFETCH_COLUMNS=4

# WPN16 com mais paralelismo:
make run-stream-column CONFIG=wpn16 STREAM_COLUMN_NUM_MULT=16
make run-stream-column CONFIG=wpn16 STREAM_COLUMN_NUM_MULT=32

# TCN16 com duas e três linhas Hadamard por ciclo:
make run-stream-column CONFIG=tcn16 STREAM_COLUMN_NUM_MULT=12
make run-stream-column CONFIG=tcn16 STREAM_COLUMN_NUM_MULT=18
```

O dataset é `data/<algoritmo>/sim/sim-032-3-3-normal-trunc/pack_data.sv` (pesos
truncados, com os nove pesos espaciais anexados). Ele é gerado pela biblioteca
`fast-convolution-rtl`:

```bash
python -m fast_convolution.cli -p <diretorio-com-config> sim normal --image-side 32 \
       -i 3 -o 3 -d 0 --truncated-weight-transform --no-c -n trunc
```

## O que muda em relação ao `conv2x2` m04

O controle parte do `conv-i24-h13-t08-o4-m04-...-trunc-column.sv`, generalizado
para `CONV_INPUT_SIZE = CONV_OUTPUT_SIZE + CONV_KERNEL_SIZE - 1` e
`HADAMARD_SIZE` independente:

- **Banco de features e prefetch.** O banco tem `IN*IN` palavras, indexadas por
  `lane*IN + beat`. Janelas consecutivas compartilham as duas colunas mais à
  direita (`KEEP_COLUMNS = K-1`) e buscam `NEW_COLUMNS = M` colunas novas. O
  prefetch guarda `PREFETCH_COLUMNS*IN` palavras (por padrão, `M*IN`); colunas
  novas não antecipadas são carregadas depois por `READ_IN`. O atalho de deslocamento e o commit do
  prefetch são laços em vez de máscaras fixas de 16 bits.
- **Uma única fase `READ_IN`.** Os quatro estados `READ_IN_10A/10B/8C/8D` viraram
  um estado com um contador de beat. O estado `WAIT_PREFETCH` não era alcançável
  pelo fluxo de estados (conclusão da leitura do código, não de uma prova formal)
  e foi removido; os quatro casos passam sem ele.
- **Ponteiro de endereço.** `r_input_addr_feat` aponta sempre para a última
  coluna carregada. O `TRANSFER` avança uma coluna; o commit avança as colunas
  antecipadas, e `READ_IN` busca qualquer restante. O prefetch usa um endereço
  corrente em vez de `fase * FEAT_INPUT_WIDTH`, sem multiplicador.
- **Pesos por linha.** Há um `WeightTransformRowConst` por linha de Hadamard. O
  valor transformado é o piso da soma inteira dividida pela escala dos pesos:
  deslocamento aritmético quando a escala é potência de 2 e divisão por constante
  (com correção para piso, pois `/` do SystemVerilog trunca em direção a zero)
  quando não é. A síntese decide a implementação da divisão; a alternativa por
  recíproco em ponto fixo fica para um experimento posterior.
- **Inversa por linha.** `InverseRow` calcula uma linha de `M * A1` e
  `InverseRowAccumulate` soma `A0[linha][i]` vezes essa linha à linha `i` da saída.
- **Saída física.** A memória de saída é uma grade de janelas inteiras
  (`OUTPUT_PHYSICAL_SIZE = janelas * M`): 30 no 3x3 e 32 no 4x4. O canto de 30x30
  é o resultado lógico; as amostras além dele (4x4) são recortadas no testbench.

## Verificação

Todas as execuções abaixo são do Verilator, com o dataset `sim-032-3-3-normal-trunc`
(32x32, 3 canais de entrada e 3 de saída, seed 0, NBITS = 20, QUANT = 8), e o
testbench compara cada palavra escrita com o golden. Os quatro casos terminam com
zero divergências, 8.100 escritas válidas e o número esperado de tiles inversos
(900 no 3x3, 576 no 4x4). Depois de `p_end`, não há inversa terminal, novo acesso
às memórias nem FSM presa fora de `WAIT_*`. Os transcritos estão em `../conv3x3/report/` e
`../conv4x4/report/` (`stream-column-<algoritmo>-verilator.log`).

| Algoritmo | MACs | Ciclos até `p_end` (streaming) | Base `std`: MACs / ciclos | Variação de ciclos |
| --------- | ---: | ------------------------------: | ------------------------- | -----------------: |
| `ifn9` | 6 | 11.046 | 6 / 17.564 | -37,1% |
| `tcn9` | 5 | 10.146 | 5 / 17.464 | -41,9% |
| `tcn16` | 6 | 7.699 | 18 / 19.262 | -60,0% |
| `wpn16` | 8 | 8.851 | 64 / 19.274 | -54,1% |

As variantes WPN16 com 16 e 32 MACs também passaram o testbench de colunas
Verilator no mesmo pacote truncado: ambas tiveram 576 tiles inversos, 8.100
escritas válidas e zero divergências contra o golden.

| Variante | MACs | Linhas/ciclo | Ciclos até `p_end` | Redução vs m08 |
| --- | ---: | ---: | ---: | ---: |
| WPN16 m08 | 8 | 1 | 8.851 | — |
| WPN16 m16 | 16 | 2 | 6.547 | 26,0% |
| WPN16 m32 | 32 | 4 | 5.395 | 39,0% |

Esses são resultados de simulação RTL/Verilator, não de implementação FPGA.
Como a inversa acumula várias linhas por ciclo nas variantes m16/m32, ainda é
necessário medir timing, utilização e power no Vivado antes de comparar PPA.

Esses ciclos não comparam só o controle: a base `std` usa interface escalar e
os pesos já transformados na memória, e a nova usa interface de colunas e pesos
espaciais. As bases contam cerca de 20 ciclos de espera final que o número de
ciclos até `p_end` não inclui (diferença menor que 0,3%).

Teste de mutação: trocar o piso pela divisão que trunca em direção a zero no
`tcn9` gera divergências já na primeira janela (por exemplo `got=-1674
expected=-1613`), então o testbench de fato detecta erro numérico.

## Achados durante o trabalho

1. **O golden legado de 3x3 reproduzia um defeito do RTL antigo.** A biblioteca
   (`simulation.py`, commit `a538e58`, "align 3x3 simulation with legacy RTL")
   fazia `bg_quant[:, :, :3] = bg_quant[0, 0, :3]` para saída 3x3: os três
   primeiros coeficientes transformados ficavam com os do primeiro par de canais.
   Por isso o R² dos datasets `ifn9` e `tcn9` era negativo (-0,578 e -1,14) e o
   RTL `std` passava contra um golden que não é a convolução correta. O contrato
   de pesos espaciais (`--truncated-weight-transform` e `--exact-scaled`) não
   herda mais esse defeito; o R² dos datasets `trunc` passou a 0,99991 (`ifn9`)
   e 0,99862 (`tcn9`). Os datasets sem truncamento e as bases `std` do 3x3
   continuam com o comportamento legado.
2. **Precisão do `tcn16` com QUANT = 8.** O R² do dataset é 0,741 (contra 0,9998
   do `wpn16`), embora o golden coincida com o modelo de ponto fixo. Os pesos
   transformados ficam divididos por 576 e perdem bits fracionários. É uma
   propriedade do algoritmo com essa largura, não do RTL.
3. **Tile terminal (corrigido).** A FSM agora reconhece o limite depois da
   última combinação de canal de entrada/saída antes de avançar os contadores ou
   iniciar outra leitura. O testbench exige zero eventos inversos terminais,
   ausência de acessos às memórias após `p_end` e retorno das FSMs a `WAIT_*`.
4. **Reemissão do prefetch.** O gatilho do prefetch corrigido no commit
   `4184991c` do 2x2 (só emitir se estiver ocioso e sem `full`) já nasce
   corrigido aqui.
5. **Fluxo ModelSim do 3x3.** O testbench do 3x3 passou a importar
   `pack_mux_mult` e o `sim.tcl` não compilava o arquivo de mux. Habilitei
   `mux_mult_06.sv` no `sim.tcl`; a base `ifn9` roda de novo no ModelSim (900 tiles,
   17.564 ciclos, zero erros).

## Limitações

- Só há simulação RTL em Verilator, com um seed e `NBITS = 20`. Não há síntese
  lógica, Xcelium, Vivado nem potência para estes RTL, e a largura de 16 bits
  não foi testada.
- O testbench usa referências hierárquicas ao `Conv` (`w_input_read_weights`,
  `r_input_channel_counter_input` e outros), como o testbench do 2x2.
- O sinal de depuração novo `w_input_read_weights` ainda não está no `wave.do`.
- As alterações na biblioteca `fast-convolution-rtl` (divisão por piso para
  escala qualquer, `--nbits`, o gate do defeito legado e os testes
  `test_simulation_nbits.py` e `test_simulation_3x3_truncated.py`) estão no
  working tree daquele repositório e não foram commitadas.

## Transformada de pesos subexpression

`gen_subexpression.py` deriva de um RTL rowconst uma variante `subexpression`, com a transformada separável e hardware compartilhado
entre as linhas. A saída é idêntica bit a bit à da rowconst. Com `--magic`, o Toom-Cook troca a divisão por 576 por um
recíproco exato (`subexpressionmagic`). O método está no cabeçalho do script, e os resultados e o roteiro de reprodução estão no
hub, em `frentes/precisao-quantizada/piloto/subexpression.md` e `REPRODUZIR-subexpression.md`.

Nome antigo: até 2026-11-13 a variante se chamava `twopass` (duas passadas), o gerador `gen_twopass.py` e o módulo
`WeightTransformTwoPass`. Os logs, netlists e relatórios das ferramentas (`*.log`, `*.v`, `Conv_area.rpt`,
`power_evaluation.txt`) gerados antes disso ficam como saíram e ainda trazem o nome antigo; as pastas das configs foram
renomeadas.
