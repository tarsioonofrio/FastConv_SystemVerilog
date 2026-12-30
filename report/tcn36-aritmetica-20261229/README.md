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
