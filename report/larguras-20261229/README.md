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
