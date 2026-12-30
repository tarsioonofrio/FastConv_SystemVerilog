# Larguras corrigidas para tcn16 e tcn36 (2026-12-29)

## Previsão (commitada antes de gerar RTL ou simular)

Antes deste commit houve só leitura do repositório e a conta analítica de limites abaixo (matrizes de
`config/build.json`); nenhum RTL foi escrito e nada foi simulado.

1. Os núcleos novos (`-wide`) terão os **mesmos ciclos** (`cycles_to_end`) dos originais na mesma carga: só as
   larguras mudam, as máquinas de estado não.
2. **Nenhum estouro**, em nenhum nó, nos 114 datasets de `report/wrap-20261229` (usando `d` e `g` de cada um como
   entrada de cada um dos dois núcleos).
3. A saída será **igual à convolução calculada em inteiros exatos sob a regra de arredondamento declarada**, e
   diferirá da convolução verdadeira (`Σ g·d / 256`) só pelo arredondamento, dentro do limite da seção abaixo.
4. O controle negativo (larguras antigas) falhará.

### Domínio declarado

`|d| ≤ 811`, `|g| ≤ 973` (os máximos que `report/overflow-20261229/faixas.py` usa), até 512 canais de entrada,
`QUANT = 8`.

### Regra de arredondamento declarada

A de cada núcleo original (não muda). `W = QB·g·(QB)ᵀ` exato, `V = Cᵀ·X·C` exato (inteiro).

| núcleo | peso guardado | produto | observação |
|---|---|---|---|
| tcn16 (round-column, F = 6) | `W~ = floor(64·W + 1/2)` | `M = floor(V·W~ / 2^14 + 1/2)` | mais próximo, empate para cima |
| tcn36 (trunc-column, F = 0) | `W~ = floor(W)` | `M = floor(V·W~ / 2^8)` | piso; **não** é a regra dos round-column |

`Y = Aᵀ·M·A`, somado sobre os canais de entrada.

### Limite da diferença para a convolução verdadeira

Por pixel `(a,b)` da saída e por canal, com `|V_ij| ≤ 811·c_i·c_j` (`c` = soma dos módulos da coluna de `C`):
`Σ_ij |A_ia|·|A_jb|·(e_p + |V_ij|·e_w/256)`, com `e_p = 1/2`, `e_w = 1/128` (tcn16) e `e_p = 1`, `e_w = 1`
(tcn36). Multiplica-se pelo número de canais. Para o tcn36 esse limite é muito folgado (o piso sem bits
fracionários num peso de no máximo 61 é um erro grande); prevejo erro observado alto no tcn36, só por isso.

### Larguras previstas (bits com sinal)

Pior caso de `faixas.py` (produto de máximos; é um limite superior, mais folgado que o limite elemento a elemento).

| nó | tcn16 necessário | tcn16 original | tcn16 wide | tcn36 necessário | tcn36 original | tcn36 wide |
|---|---|---|---|---|---|---|
| entrada `d`, `g` | 11 | 16 | 16 | 11 | 20 | 20 |
| V (entrada transformada) | 18 | 16 | 18 | 22 | 20 | 22 |
| W (peso; tcn16 com +6 fracionários) | 17 | 22 | 22 | 7 | 20 | 20 |
| produto M | 20 | 16 | 20 | 20 | 20 | 20 |
| inversa / acumulador / palavra de saída (512 canais) | 37 | 16 | 37 | 42 | 20 | 42 |

A palavra da memória de saída passa a ter 37 (tcn16) e 42 (tcn36) bits, porque o acumulador entre canais fica
nela. Isso muda a interface de saída; a de entrada não muda. Sem saturação em nenhum ponto.

---

## Resultado (2026-12-29)

A seção acima é a previsão, sem alterações desde o commit `853d7468`.

| previsão | resultado |
|---|---|
| 1. ciclos iguais aos originais | **confirmada** nas 12 cargas (6 por núcleo), contra o núcleo e o testbench originais |
| 2. nenhum estouro nos 114 datasets | **confirmada**: 0 valores fora da largura, em todos os nós, nos dois núcleos |
| 3. saída = convolução exata sob a regra declarada; diferença só de arredondamento, dentro do limite | **confirmada**: 0 violações do limite; RTL igual ao golden bit a bit. **Mas no tcn36 essa regra não serve para nada** (ver abaixo) |
| 4. controle negativo falha | **confirmada**, com as mesmas contagens de `report/wrap-20261229` |

### O que o tcn36 wide **não** resolve

O estouro sumiu, mas a saída continua sem relação com a convolução: **R² entre −216.000 e −50.000 nas seis cargas reais**
(erro de até 3,19 milhões de códigos para um sinal de no máximo 5.715). A causa é o piso sem bits fracionários no
peso (`|W| ≤ 61`, quase tudo vira 0 ou −1), já descrita em `rtl/conv6x6/README.md`. Sem o wrap o R² até piora
(cin3: −22.288 no original, −67.382 no wide), porque o wrap limitava a magnitude do erro.

Cálculo exploratório em Python, **sem RTL e fora desta tarefa** (R² contra a convolução verdadeira):

| regra de peso e produto | cin3-cout12 | l10c1 32×32 |
|---|---|---|
| piso, F = 0 (atual) | −67.382 | −49.934 |
| mais próximo, F = 0 | −162 | −9,5 |
| mais próximo, F = 6 | −0,23 | −0,09 |
| mais próximo, F = 8 | 0,83 | 0,47 |
| mais próximo, F = 10 | 0,89 | 0,50 |

Só bits de peso não bastam: provavelmente faltam também bits fracionários no produto (não testado). **Não use
números de precisão nem de PPA do tcn36 wide como se fosse um núcleo utilizável.**

O tcn16 wide, por outro lado, tem R² ≥ 0,994 nas seis cargas.

### Aceite (a): bits necessários e disponíveis

"Pior caso" é o de `faixas.py` (domínio declarado); "observado" é o máximo medido por `check_exact.py` nos 114
datasets e nos vetores de V máximo. Bits com sinal.

| nó | tcn16 pior caso | observado | disponível | tcn36 pior caso | observado | disponível |
|---|---|---|---|---|---|---|
| `d`, `g` | 11 | 11 | 16 | 11 | 11 | 20 |
| V, 1º eixo | ≤ 18 | 14 | 18 | ≤ 22 | 17 | 22 |
| V | 18 | 18 | 18 | 22 | 22 | 22 |
| W | 17 | 17 | 22 | 7 | 7 | 20 |
| produto | 20 | 20 | 20 | 20 | 20 | 20 |
| inversa, 1º eixo | ≤ 37 | 17 | 37 | ≤ 42 | 19 | 42 |
| inversa | 28 | 16 | 37 | 33 | 24 | 42 |
| soma em 512 canais / palavra de saída | 37 | 17 (≤ 16 canais) | 37 | 42 | 24 (≤ 16 canais) | 42 |

- O pior caso de `faixas.py` é um produto de máximos, mais folgado que o limite elemento a elemento. Pela conta
  elemento a elemento, 33 bits (tcn16) e 34 (tcn36) bastariam para a soma em 512 canais. Segui `faixas.py`, como
  pedido; isso custa área (a saída passa de 16 para 37 e de 20 para 42 bits).
- **A garantia só vale no domínio declarado.** Não vale para a faixa inteira das portas de entrada. Com as larguras
  escolhidas, o tcn36 suporta `|d| ≤ 838` (limitado por V); o tcn16, `|d| ≤ 1.310` (limitado por V; o produto iria
  até cerca de 1.379 com `|g| = 973`). Entradas maiores dão wrap, sem aviso.

### Aceite (b): vetor de V máximo

`sim-wide/*-vmax-*` (4 canais de entrada, 2 de saída): |V| chega a 81.100 (tcn16) e 2.027.500 (tcn36), nos dois
sinais. Passa nos núcleos wide (128 e 288 palavras) e erra **todas** as palavras com V na largura antiga, mesmo
com o produto e o acumulador já largos.

### Aceite (c): 114 datasets

`check_exact.py` usa só inteiros do Python e `Fraction`; não importa o gerador nem o `wrap.py`. Para cada um dos
114 datasets, roda os dois núcleos sobre o `d` e o `g` do dataset, mesmo os de outros algoritmos (228 linhas, mais
2 dos vetores). Os 114 contêm **só 6 cargas `(d, g)` distintas**, todas com `|d| ≤ 811` e `|g| ≤ 973`. A cobertura
real de dados é essa, não 114.

Diferença para a convolução verdadeira (códigos de saída; limite calculado pixel a pixel com o `|V|` de cada carga):

| núcleo | erro máximo nas 6 cargas | limite correspondente |
|---|---|---|
| tcn16 | 200 a 532 | 714 a 3.114 |
| tcn36 | 1,6 a 3,2 milhões | 3,6 a 7,4 milhões |

O limite é respeitado em todos os pixels (`limite_violado = 0` em `check.csv`).

### Aceite (d): controles negativos

Saídas erradas contra o golden exato, contadas na memória de saída do RTL:

| carga | tcn16 em 16 bits | tcn36 em 20 bits |
|---|---|---|
| cin3-cout12 | **12** / 10.800 | **1.157** / 10.800 |
| l10c1 32×32 | **256** / 14.400 | 407 / 14.400 |
| l10c1 42×42 | 256 / 25.600 | 593 / 25.600 |
| l21c1 | 0 / 6.400 | 332 / 6.400 |
| l31c1 | 0 / 1.600 | 82 / 1.600 |
| l41c1 | 0 / 400 | 18 / 400 |
| vetor de V máximo | 128 / 128 | 288 / 288 |
| só V antiga, cin3-cout12 | 12 / 10.800 | 373 / 10.800 |

Os três valores em negrito são os de `report/wrap-20261229`. As cargas l21c1, l31c1 e l41c1 do tcn16 **não**
detectam nada porque não há estouro nesses dados em 16 bits. `check_exact.py --old` também acusa estouro nos dois
núcleos.

### Aceite (e): Verilator

47 simulações; tudo em [`results.md`](results.md).

- 14 datasets nos núcleos wide (12 cargas e 2 vetores): todos passam, 0 diferenças contra o golden.
- 12 cargas no núcleo original: mesmos ciclos (`ciclos_job`).
- 3 datasets versionados dos originais no núcleo wide **com as larguras antigas**: saída igual ao `s.txt`
  versionado, inclusive o wrap. Ou seja, só as larguras mudaram.
- O restante são os controles negativos.

`cycles_to_end` do tcn16 wide: 218669 (l10c1), 339501 (42×42), 87341, 33069, 15917, iguais aos de
`report/tc-varreduras-20261229`.

**Aviso sobre os logs:** o `got=` impresso pelo testbench nas falhas pode ser um número impossível para a largura
(já notado em `tc-varreduras`, também no testbench original). Por isso as contagens acima vêm do despejo da memória,
obtido com `+STOP_CYCLES`. A causa da mensagem não foi investigada.

### Regra de arredondamento, contra os round-column (bsn16, tcn4)

- **tcn16: mesma regra** (peso `floor((num·2^F + escala/2)/escala)`, produto `(p + 2^(q−1)) >> q`, empate para
  cima, mesmo módulo de produto no original). Diferenças: F = 6 contra F = 0 (padrão do bsn16/tcn4); escala 576, que
  não é potência de 2 e por isso usa divisão inteira; e o tcn16 não tem `EXTRA_FRAC_BITS`.
- **tcn36: regra diferente.** Só existe `trunc-column`: piso no peso e no produto. Mantive a do original.

### Preflight

`python3 scripts/preflight_configs.py report/larguras-20261229/configs.txt` → `12 configurations, 0 with problems`.

### Números existentes possivelmente afetados

Em [`afetados.md`](afetados.md).

## O que foi criado

- `rtl/conv4x4/conv-tcn16-...-trunc-frac6-round-column-wide.sv` e
  `rtl/conv6x6/conv-tcn36-...-trunc-column-wide.sv`: cópias dos originais com `V_NBITS`, `M_NBITS`, `ACC_NBITS`
  (V/M/ACC = 18/20/37 e 22/20/42), extensão de sinal e um multiplicador próprio (`MultipNodes`).
- `rtl/stream-column/testbench_stream_column_wide.sv`: memória de saída e golden em `ACC_NBITS`.
- `rtl/*/data/{tcn16,tcn36}/sim-wide/`: **datasets criados por gerador local** (`gen_wide.py`), porque o
  `fast_convolution` não está neste ambiente. `d`/`g` são os de datasets versionados do tcn16 (exceto os vetores de
  V máximo). Ficam fora de `sim/` para não mudar o que `wrap.py` e `faixas.py` varrem.
- 12 configs em `synthesis/` ([`configs.txt`](configs.txt)), com os scripts de fluxo copiados.

Os originais não foram alterados nem apagados: o diff contra `main` só tem arquivos novos.

## Versões e comandos

Base `68ae0df2` (main). Verilator 5.048, compilado de `verilator_5.048.orig.tar.gz` (Ubuntu; SHA-512
`20f8b90d...808f60`, conferido no índice Sources), g++ 13.3.0, Python 3.13.18, NumPy 2.5.3, até 4 jobs com 1 thread
de compilação cada. Sem Cadence. Na raiz do repositório:

```sh
export OMP_NUM_THREADS=4 PYTHONDONTWRITEBYTECODE=1 MAKEFLAGS=-j1
export PATH="$HOME/verilator-5.048-inst/bin:$PATH"
python3 report/larguras-20261229/gen_wide.py
python3 report/larguras-20261229/check_exact.py         > report/larguras-20261229/check.log      # sai 0
python3 report/larguras-20261229/check_exact.py --old   > report/larguras-20261229/check-old.log  # sai 0 = estouro acusado
python3 report/larguras-20261229/make_configs.py
git add rtl/*/data/*/sim-wide rtl/*/synthesis/*-wide-*   # o preflight exige arquivos rastreados
python3 scripts/preflight_configs.py report/larguras-20261229/configs.txt
python3 report/larguras-20261229/run.py --jobs 4                                                  # sai 0
```

## O que não foi coberto

- Síntese, área, potência, timing e simulação de portas. **O efeito das larguras no caminho crítico a 500 MHz é
  desconhecido** (multiplicador de 18×22 e 22×20 bits, somadores de 37 e 42 bits).
- Só as variantes `rowconst` round-column (tcn16) e trunc-column (tcn36). As variantes `subexpression`,
  `subexpressionmagic`, `transformed` e `tapwise` do tcn16, as de 2, 3 linhas e as arquivadas continuam com V estreito.
- A palavra de saída de 37/42 bits não foi adaptada a nenhuma memória ou integração; só o testbench.
- 512 canais não foram simulados (máximo 16): a largura do acumulador vem da conta, não de medição.
- Só `|d| ≤ 811`, `|g| ≤ 973`; sem estímulo aleatório amplo, variação de latência de memória nem reinício.
- Precisão do tcn36: não corrigida.
