# Aritmética do tcn36 que calcula a convolução (núcleos `-frac`, 2026-12-29)

## Previsão (commitada antes de varrer, gerar RTL ou simular)

Base: `main` (`987a94b4`). Antes deste commit houve só leitura do repositório e a conta analítica de
[`previsao.py`](previsao.py) (saída em [`previsao.log`](previsao.log)). Ela usa a matriz `A`, `E[V²]` das cargas e a
variância da convolução de referência, com erros de arredondamento modelados como ruído uniforme independente.
Não calcula nenhuma saída do núcleo.

### Combinação prevista

**F = 12 bits fracionários no peso, P = 6 no produto, arredondamento ao mais próximo** (empate para cima) no peso,
no produto e na retirada dos P bits. R² mínimo previsto nas 6 cargas: 0,998.

1. F ≤ 8 não chega a 0,99 com nenhum P (teto previsto 0,81, na pior carga).
2. P = 0 não chega a 0,99 com nenhum F (o ruído do produto é amplificado pela inversa; colunas de `A` somam até 69
   em módulo, nos dois eixos).
3. F = 10 com P = 6 ou 8 fica no limite (0,987 a 0,988) e F = 12 com P = 4 também (0,987).
4. Piso é mais caro que arredondar: precisa de P = 8 onde o mais próximo precisa de P = 6, porque o viés de −1/2 LSB
   do produto soma em todos os canais.
5. Dentro da grade pedida, o menor custo (F + P) com R² ≥ 0,99 é (12, 6).

**Onde o modelo pode errar:** os únicos números externos são os exploratórios de
`report/larguras-20261229/README.md` (P = 0, mais próximo). Com F = 10 o modelo acerta o cin3-cout12 (0,89) e é
pessimista no l10c1 32×32 (observado 0,50). Se for pessimista também com P > 0, F = 10 pode bastar.

### Regra declarada

Com `W = (QB) g (QB)ᵀ` exato e `V = Cᵀ X C` exato:

- peso `W~ = floor((num·2^F + escala/2) / escala)` (`escala = 129600`, a mesma regra do tcn16);
- produto `M = (V·W~ + 2^(q−1)) >> q`, com `q = 8 + F − P`;
- inversa exata de `M` (com P bits fracionários);
- por canal de entrada, `(Aᵀ M A + 2^(P−1)) >> P`, e só então a soma com a memória de saída.

Os P bits são retirados **por canal**, não depois da soma dos canais. Assim a palavra da memória de saída não cresce,
ao custo de um erro de no máximo 1/2 LSB por canal (desvio de cerca de 1,2 código em 16 canais).

### Larguras previstas (bits com sinal, pior caso de `faixas.py`, `|d| ≤ 811`, `|g| ≤ 973`, 512 canais)

| nó | `-wide` (F = 0, P = 0) | `-frac` previsto (F = 12, P = 6) |
|---|---|---|
| V | 22 | 22 |
| W | 7 | 19 |
| produto M | 20 | 26 |
| inversa dentro da janela (um canal) | 33 (usados 42) | 39 |
| soma entre canais / memória de saída | 42 | 42 |

Também prevejo os **mesmos ciclos** do tcn36 original nas 6 cargas (só o caminho de dados muda).

### O tcn16 serve de referência de erro?

**Só como referência de nível de qualidade, não para escolher F e P.** O tcn16 wide tem R² ≥ 0,994 (erro máximo de
200 a 532 códigos) com F = 6 e P = 0 nas mesmas cargas, mas é outro algoritmo: ladrilho 6×6, saída 4×4, escala 576 e
matrizes de inversa com ganho muito menor. O mesmo F = 6 no tcn36 dá R² negativo (números exploratórios). O erro
absoluto do tcn16 não é um limite para o tcn36; a referência de erro é a convolução exata.

---

## Resultado (2026-12-29/30)

A seção acima é a previsão, sem alterações desde o commit dela (anterior à varredura e ao RTL).

**O núcleo `-round-column-frac` com F = 12 e P = 6 calcula a convolução:** R² de 0,99857 a 0,99968 nas 6 cargas
reais (o `-wide` dava de −216.000 a −50.000), erro máximo de 208 códigos para um sinal de até 5.715, nenhum estouro
nos 114 datasets, RTL igual ao golden bit a bit e os mesmos ciclos do tcn36 original. **Não foi sintetizado.**

| previsão | resultado |
|---|---|
| 1. F ≤ 8 não chega a 0,99 (teto 0,81) | **confirmada** (teto observado 0,819) |
| 2. P = 0 não chega a 0,99 | **confirmada** (melhor caso −0,88) |
| 3. (10, 6), (10, 8) e (12, 4) ficam no limite, 0,987 a 0,988 | **confirmada** (0,9890, 0,9894 e 0,9885) |
| 4. piso precisa de P = 8 onde o mais próximo precisa de P = 6 | **refutada**: com piso nenhum ponto da grade chega a 0,99 (melhor 0,983 em F = 12, P = 8) |
| 5. menor custo na grade é (12, 6), R² 0,998 | **confirmada** (0,99857) |
| larguras V/W/M/inversa/memória = 22/19/26/39/42 | **confirmada** (`larguras.py`); W e M são atingidos nos dados |
| mesmos ciclos do original | **confirmada** (7 cargas) |

A ressalva de que o modelo podia ser pessimista (F = 10 bastar) não se realizou.

### Varredura

[`varredura.md`](varredura.md) e `varredura.csv` têm R² e erro máximo de cada ponto, com piso e mais próximo, por
carga. Menor R² nas 6 cargas, mais próximo:

| F \ P | 0 | 2 | 4 | 6 | 8 |
|---|---|---|---|---|---|
| 0 | −162 | −162 | −162 | −162 | −162 |
| 4 | −31,9 | −31,7 | −31,7 | −31,7 | −31,7 |
| 6 | −2,93 | −1,78 | −1,70 | −1,69 | −1,69 |
| 8 | −1,01 | 0,678 | 0,804 | 0,819 | 0,818 |
| 10 | −0,880 | 0,822 | 0,980 | 0,9890 | 0,9894 |
| 12 | −0,917 | 0,826 | 0,9885 | **0,99857** | 0,99927 |

Só duas combinações da grade atingem 0,99: (12, 6), custo F + P = 18, e (12, 8), custo 20.

**Fora da grade pedida há opção mais barata:** F = 11 com P = 5 dá R² mínimo 0,99498 (erro máximo 432), 2 bits a
menos ([`fora_grade.log`](fora_grade.log)). Não foi a escolhida, porque a tarefa fixou a grade. O núcleo é
parametrizado em F e P, mas golden, larguras, configs e simulação existem só para (12, 6).

### Regra implementada

A declarada na previsão: peso e produto como no tcn16 (mais próximo, empate para cima), e os P bits retirados **por
canal de entrada**, na escrita da saída. A palavra da memória de saída continua com 42 bits.

### Aceite (a): bits necessários e disponíveis

"Pior caso" é o domínio declarado, com os ganhos de `faixas.py` ([`larguras.py`](larguras.py)); "observado" é o máximo
de `check_frac.py` nos 114 datasets e no vetor de V máximo. Bits com sinal.

| nó | pior caso | observado | disponível |
|---|---|---|---|
| `d`, `g` | 11 | 11 | 20 |
| V, 1º eixo | ≤ 22 | 17 | 22 |
| V | 22 | 22 | 22 |
| W | 19 | 19 | 19 |
| produto | 26 | 26 | 26 |
| inversa de um canal, parcial `M·A` | ≤ 39 | 24 | 39 |
| inversa de um canal, final | 39 | 22 | 39 |
| soma entre canais / memória de saída | 42 (512 canais) | 17 (≤ 16 canais) | 42 |

A garantia vale para `|d| ≤ 838` (limitado por V) e `|g| ≤ 973`. Fora disso há wrap, sem aviso.

### Aceite (b) e (c): vetor de V máximo e 114 datasets

`check_frac.py` usa só inteiros do Python e `Fraction`, sem importar gerador, `wrap.py` ou `varre.py`. Os 114
datasets contêm **só 6 cargas `(d, g)` distintas**; o vetor de V máximo é a sétima. Resultado: 0 estouros, 0
violações do limite, golden do gerador igual em 7/7 ([`check.log`](check.log), `check.csv`).

Limite numérico da diferença para a convolução verdadeira, por pixel `(a,b)`, somado nos canais de entrada:
`Σ_jk |A_ja·A_kb|·(2^−6/2 + |V_jk|·2^−12/512) + 1/2`.

| carga | R² tcn36 `-frac` | erro máx. (códigos) | limite | R² tcn16 `-wide` | erro máx. tcn16 | R² tcn36 `-wide` |
|---|---|---|---|---|---|---|
| l10c1 32×32 | 0,99956 | 139 | 1.038 | 0,9980 | 402 | −49.934 |
| l10c1 42×42 | 0,99939 | 169 | 1.088 | 0,9962 | 395 | −51.641 |
| l21c1 | 0,99873 | 208 | 1.494 | 0,9943 | 532 | −143.977 |
| l31c1 | 0,99857 | 155 | 1.200 | 0,9954 | 338 | −216.331 |
| l41c1 | 0,99949 | 128 | 1.084 | 0,9983 | 287 | −85.743 |
| cin3-cout12 | 0,99968 | 192 | 669 | 0,9997 | 200 | −67.382 |
| vetor de V máximo | 1,00000 | 239 | 1.736 | | | |

As colunas do tcn16 e do tcn36 `-wide` vêm de `report/larguras-20261229/check.csv`.

### Aceite (d): controles negativos

17 controles, todos detectados (saídas erradas na memória do RTL; [`results.md`](results.md)):

| largura reduzida | cin3-cout12 | vetor de V máximo |
|---|---|---|
| V um bit abaixo do medido | 382 / 10.800 | 16 / 288 |
| W um bit abaixo | 100 / 10.800 | 127 / 288 |
| produto um bit abaixo | 10 / 10.800 | 4 / 288 |
| inversa (final) um bit abaixo | 2 / 10.800 | 156 / 288 |
| soma um bit abaixo | 34 / 10.800 | 48 / 288 |

Com as larguras do `-wide` (W/M/inversa/soma = 20/20/42/42) falham as 7 cargas (de 13 a 2.765 palavras erradas).
`check_frac.py --old` também acusa estouro em todas as linhas.

**Falha da primeira rodada** ([`run-primeira.log`](run-primeira.log)): 2 dos 17 controles não foram detectados. Eles
reduziam `INV_NBITS` para um bit abaixo do máximo do valor **parcial** `M·A` (21 e 23 bits). Isso não é erro: a
inversa só soma e multiplica por constantes, é modular, e um estouro intermediário se cancela quando o valor final
(20 e 22 bits) cabe. O controle estava errado; agora reduz abaixo do valor final, e os dois casos antigos ficaram
como grupo `parcial`, que deve passar (e passa). O RTL não mudou.

### Aceite (e) e (f): Verilator e ciclos

- 7 cargas no `-frac`: todas passam, 0 diferenças contra o `s.txt`.
- O golden vem de **datasets criados por gerador local** (`gen_frac.py`, em `rtl/conv6x6/data/tcn36/sim-frac/`),
  porque o `fast_convolution` não está neste ambiente. `d` e `g` são os de datasets versionados do tcn16 (exceto o
  vetor de V máximo).
- Ciclos (`ciclos_job`) iguais aos do núcleo e testbench originais: 112.903 (l10c1), 218.375 (42×42), 73.223
  (l21c1), 19.975 (l31c1), 6.407 (l41c1), 15.883 (cin3-cout12), 631 (vetor).
- O Verilator emite 19 avisos de largura no `-frac` e 19 no original (`WIDTHEXPAND`/`WIDTHTRUNC`); não foram
  tratados.
- O `got=` das mensagens de erro pode ser um número impossível para a largura (já notado em `larguras-20261229`); as
  contagens vêm do despejo da memória.

### Preflight

`python3 scripts/preflight_configs.py report/tcn36-aritmetica-20261229/configs.txt` → `6 configurations, 0 with
problems` ([`preflight.log`](preflight.log)).

### Custo (sem síntese)

| item | `-wide` | `-frac` |
|---|---|---|
| multiplicador (V × peso) | 22 × 20 | 22 × 19 |
| produto registrado | 20 | 26 |
| inversa e acumulador da janela | 42 | 39 |
| palavra da memória de saída | 42 | 42 |
| novo | | 36 somadores de arredondamento na saída; transformada dos pesos com 47 bits em vez de 34 |

O `-wide` usava a porta de peso com 20 bits, embora precisasse de 7; por isso o multiplicador não cresce aqui.

## Arquivos

- `rtl/conv6x6/conv-tcn36-...-rowconst8-round-column-frac.sv`, gerado por [`gen_rtl.py`](gen_rtl.py) a partir do
  `-wide`.
- `rtl/stream-column/testbench_stream_column_wide_frac.sv` (cópia do `-wide` que repassa os parâmetros novos).
- `rtl/conv6x6/data/tcn36/sim-frac/` (7 datasets) e 6 configs em `rtl/conv6x6/synthesis/`
  ([`configs.txt`](configs.txt)).

Nenhum arquivo existente foi alterado ou apagado.

## Versões e comandos

Base `987a94b4`. Verilator 5.048 compilado de `verilator_5.048.orig.tar.gz` (Ubuntu, SHA-512
`20f8b90d...808f60`), g++ 13.3.0, Python 3.13.18, NumPy 2.5.3, no máximo 4 threads. Sem Cadence. Na raiz:

```sh
export OMP_NUM_THREADS=4 PYTHONDONTWRITEBYTECODE=1 MAKEFLAGS=-j1
export PATH="$HOME/verilator-5.048-inst/bin:$PATH"
R=report/tcn36-aritmetica-20261229
python3 $R/previsao.py    > $R/previsao.log
python3 $R/varre.py
(cd $R && python3 fora_grade.py > fora_grade.log)
python3 $R/larguras.py    > $R/larguras.log
python3 $R/gen_rtl.py
python3 $R/gen_frac.py
python3 $R/check_frac.py       > $R/check.log       # sai 0
python3 $R/check_frac.py --old > $R/check-old.log   # sai 0 = estouro acusado
python3 $R/make_configs.py
git add rtl/conv6x6/data/tcn36/sim-frac rtl/conv6x6/synthesis/*-round-column-frac-*   # preflight exige rastreados
python3 scripts/preflight_configs.py $R/configs.txt | tee $R/preflight.log
python3 $R/run.py --jobs 4 > $R/run.log             # sai 0
```

## O que não foi coberto

- Síntese, área, potência, timing e simulação de portas. **O efeito no caminho crítico a 500 MHz é desconhecido**,
  em especial a transformada dos pesos (divisão por 129600 agora com 47 bits) e o arredondamento na saída.
- A escolha de (12, 6) usa as mesmas 6 cargas em que é avaliada; não há carga reservada para validação.
- R² medido contra a convolução dos `d` e `g` inteiros, não a acurácia da rede.
- Só `|d| ≤ 811`, `|g| ≤ 973`; sem estímulo aleatório amplo, latência de memória variável ou reinício.
- 512 canais não foram simulados (máximo 16): a largura da memória de saída vem da conta.
- (11, 5) e outros pontos fora da grade não têm RTL simulado.
- Só a variante `rowconst8` de coluna; os demais núcleos de 36 (bsn36, sfc36, trn36) não foram tocados.
