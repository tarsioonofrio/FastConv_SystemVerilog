# Wrap em NBITS nos datasets reais (2026-12-29)

## Previsão (registrada antes de rodar qualquer medição)

Nos datasets das configs da fila:

- **nenhum nó dá wrap** nos núcleos de transformada ternária/shift: bsl16, bsn16, trn16, tsl16, wpn16, bsn36, trn36,
  sfc36, bsn64 e tcn4;
- **há wraps em V** (entrada transformada) em tcn16 e tcn36.

## Resultado

**Previsão confirmada, com duas ressalvas.** 114 datasets medidos; o modelo do RTL bate com o `s.txt` palavra por
palavra em todos (0 divergências).

| previsão | resultado |
|---|---|
| sem wrap em bsl16, bsn16, trn16, tsl16, wpn16, bsn36, trn36, sfc36, bsn64, tcn4 | **confirmada**: 0 em todos os nós |
| wraps em V em tcn36 | **confirmada**: 13 valores de V (NBITS=20). Ressalva 1: não é só V |
| wraps em V em tcn16 | **confirmada só com NBITS=16**: 1 valor de V por dataset. Ressalva 2: 0 com NBITS=20 |

Os demais núcleos (não citados na previsão: bsc16, bsh16, bso16, bsp\*, bsq\*, bsr16, bst16, bsv\*, dcn16, tro16, ifn9,
tcn9) também não têm wrap.

### Onde há wrap

`fora_exato` = valores fora da faixa no cálculo sem wrap; `fora_rtl` = estouros que ocorrem de fato no RTL.

| núcleo | dataset | nó | largura | fora_exato | fora_rtl | máx. abs. exato | bits |
|---|---|---|---|---|---|---|---|
| tcn16 | 032-16-16-l10c1-trunc-frac6-extra0-round-nbits16 | V_eixo2 | 16 | 1 | 1 | 36288 | 17 |
| tcn16 | 032-3-12-normal-trunc-frac6-nbits16 | V_eixo2 | 16 | 1 | 1 | 33093 | 17 |
| tcn16 | 032-3-12-normal-trunc-frac6-nbits16 | produto | 16 | 22 | 22 | 60111 | 17 |
| tcn16 | 032-3-12-normal-trunc-frac6-nbits16 | inv_eixo1 | 16 | 0 | 23 | 13243 | 15 |
| tcn16 | 032-3-12-normal-trunc-frac6-round-nbits16 | V_eixo2 | 16 | 1 | 1 | 33093 | 17 |
| tcn16 | 032-3-12-normal-trunc-frac6-round-nbits16 | produto | 16 | 22 | 22 | 60110 | 17 |
| tcn16 | 032-3-12-normal-trunc-frac6-round-nbits16 | inv_eixo1 | 16 | 0 | 23 | 13240 | 15 |
| tcn16 | 032-3-12-normal-trunc-nbits16 | V_eixo2 | 16 | 1 | 1 | 33093 | 17 |
| tcn16 | 032-3-12-normal-trunc-nbits16 | produto | 16 | 22 | 22 | 60111 | 17 |
| tcn16 | 032-3-12-normal-trunc-nbits16 | inv_eixo1 | 16 | 0 | 23 | 13257 | 15 |
| tcn36 | 032-3-12-normal-trunc-nbits20 | V_eixo2 | 20 | 13 | 13 | 702843 | 21 |
| tcn36 | 032-3-12-normal-trunc-nbits20 | inv_eixo2 | 20 | 828 | 829 | 2221086 | 23 |
| tcn36 | 032-3-12-normal-trunc-nbits20 | soma_parcial | 20 | 1889 | 794 | 3189973 | 23 |
| tcn36 | 032-3-12-normal-trunc-nbits20 | soma_final | 20 | 924 | 0 | 3189973 | 23 |

### Saídas de `s.txt` afetadas

Uma saída conta como afetada quando difere do cálculo com os mesmos arredondamentos e sem nenhum wrap.

| núcleo | dataset | afetadas | fração | valor exato já não cabe em NBITS |
|---|---|---|---|---|
| tcn16 | 032-16-16-l10c1-trunc-frac6-extra0-round-nbits16 | 256 de 14400 | 1.778 % | 0 |
| tcn16 | 032-3-12-normal-trunc-frac6-nbits16 | 12 de 10800 | 0.111 % | 0 |
| tcn16 | 032-3-12-normal-trunc-frac6-round-nbits16 | 12 de 10800 | 0.111 % | 0 |
| tcn16 | 032-3-12-normal-trunc-nbits16 | 12 de 10800 | 0.111 % | 0 |
| tcn36 | 032-3-12-normal-trunc-nbits20 | 1157 de 10800 | 10.713 % | 924 |

Nos outros 109 datasets a fração é 0.

### Leitura

- **tcn36:** 10,7 % das saídas erradas. O principal não é V: em 924 das 10800 o resultado final exato pede 23 bits e não
  cabe em 20.
- **tcn16, NBITS=16:** 0,11 % (cin3) e 1,78 % (l10c1) das saídas erradas. No cin3 há também 22 wraps no produto. A fila de
  síntese do tcn16 tem configurações de 16 bits.
- **tcn16, NBITS=20:** nenhum wrap.
- Os estouros em `inv_eixo1`/`inv_eixo2`/`soma_parcial` são aritmética modular: sozinhos se cancelam se o valor final
  couber. O que corrompe a saída é wrap antes de um deslocamento (V, W, produto) ou o valor final fora da faixa.
- **Folga pequena:** muitos núcleos sem wrap usam quase toda a largura (1 bit de folga em vários; 0 em bso16, bsp12 e
  bsp15). Ver `bits_exigidos` contra `largura` em `nos.csv`. O zero vale para estes dados, não é garantia.

### O que não foi medido

- 6 datasets `tapwise-b8-e2` (bsn16, tcn16, wpn16) não têm `d.txt`/`g.txt`/`s.txt` (lista em `pulados.csv`).
- Os datasets `l10c1` são uma camada real reescalada para a faixa do dataset sintético normal (campo `scaling` do
  `generation.json` onde existe); outras imagens, camadas ou escalas podem dar outro resultado.
- Se o estudo de precisão satura onde o RTL dá wrap não foi verificado.

## Método

- `wrap.py` é uma cópia vetorizada do contrato de `rtl/conv6x6/valida.py` (que não foi alterado), estendida para os bits
  extras de peso (F) e de produto (E) e o deslocamento final das variantes `round-column`, e para frac6. Pesos têm largura
  NBITS+F; os demais nós, NBITS.
- Ordem dos eixos: V = (C0ᵀ X) C1; inversa como no RTL, (M A1) e depois A0ᵀ. Os contadores de nós intermediários dependem
  dessa ordem; a saída não.
- Os tiles de borda com zeros entram nas contagens. `soma_parcial` é o acumulador após cada canal de entrada.
- Colunas de `nos.csv`: `valores` é o número de valores examinados no nó; `bits_exigidos` é em complemento de dois.
- **Controle negativo:** bsl16 sintético com |d| = 30000 em NBITS=16. Detectados em V_eixo1/V_eixo2: 215/306, iguais aos
  calculados à parte com inteiros do Python; máx. |V| = 300000.

## Arquivos, versões e comandos

`nos.csv` (núcleo, dataset, nó, contagens, máximo, bits), `datasets.csv` (por dataset: parâmetros, divergências,
saídas afetadas), `pulados.csv`.

Python 3.13.18, NumPy 2.5.3, 1 processo; base: commit `a771c7e5`. Sem Cadence.

```sh
export OMP_NUM_THREADS=4 PYTHONDONTWRITEBYTECODE=1
python3 report/wrap-20261229/wrap.py . report/wrap-20261229            # código de saída = datasets divergentes (0)
python3 report/wrap-20261229/wrap.py --controle . /tmp/wrap-controle   # 0 = wrap detectado
```
