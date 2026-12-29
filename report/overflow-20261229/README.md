# Faixa dos nós do datapath contra NBITS (2026-12-29, pedido do Opus)

**Pergunta:** o overflow (wrap, sem saturação) pode ocorrer nos nós dos núcleos? **Previsão do Opus:** nenhum nó excede a
largura. **Resultado: refutada no pior caso.** `faixas.py` (sem dependências além da biblioteca padrão; roda em ~1 s) lê
`config/build.json` de cada núcleo e calcula, com normas L1, a largura exigida em cada nó (V entrada transformada, W peso
transformado, produto, inversa, soma em 512 canais) para |d| e |g| iguais aos máximos observados nos `d.txt`/`g.txt` das
simulações (811 e 973 códigos). Saída: `faixas.md`.

- **Entrada transformada V:** só `tcn16` (18 bits em 16) e `tcn36` (22 em 20) excedem; todos os outros cabem. O ganho de
  Toom-Cook (100 e 2500) é a causa: o limite de |d| sem estouro é 328 e 210 contra 811 observado.
- **Produto, inversa e soma:** o pior caso excede NBITS em quase todos (produto em 16 bits; inversa em 20 bits nos 6×6/8×8;
  soma em 512 canais em todos). É um limite superior muito folgado (todos os valores no máximo, no mesmo sinal); **não prova**
  que ocorra overflow nos dados reais, e o passe nos vetores dirigidos não prova que não ocorre.
- Os cálculos usam o máximo de todos os datasets de cada núcleo, inclusive de outras larguras; é conservador.

**Conclusão e o que falta:** a garantia "sem overflow" só vale sob um domínio de entrada declarado. Falta medir, nos
datasets reais de cada config da fila, **quantas vezes cada nó de fato dá wrap** (instrumentando o modelo bit a bit de
`valida.py`; tarefa para uma VM) e conferir se o estudo de precisão satura onde o RTL dá wrap. Até lá, o artigo não deve
afirmar ausência de overflow para tcn16 e tcn36. O RTL e o golden coincidem bit a bit (ambos em wrap), então a simulação
continua válida como verificação de implementação.

## Limite exato por nó (rodada 4, item 2)

`faixas.py` agora imprime uma segunda tabela: o maior |d| que cabe em cada nó (V, produto, inversa, soma em 512 canais) com
|g| igual ao máximo observado (973), e o mínimo entre os nós. **Nenhum núcleo tem garantia de ausência de wrap** para
|d| = 811 (o máximo observado): a soma sobre 512 canais no pior caso (todos os termos no máximo e do mesmo sinal) só deixa
|d| ≤ 3 em tcn4 e ≤ 1 em dcn16; nos demais, 0. Ou seja, o pior caso por si só não distingue T/WS de Toom-Cook. O que
distingue é o **nó V**: o limite de |d| é 2.048 em bsn16/wpn16, 8.192 em trn16/tsl16 e **327** em tcn16 (**209** em tcn36),
abaixo do 811 observado. Nos demais nós a folga é de pior caso muito pessimista.

Consequência: "pior caso cabe em todos os nós" (critério do Opus para a correção de larguras) é inatingível com 512 canais
em qualquer núcleo sem acumulador de ~32 bits. Para a correção do tcn16/tcn36 vale o critério no nó V (e nos nós que ele
alimenta, contra as larguras do núcleo de comparação) mais a medição nos 114 datasets e nos vetores dirigidos; a garantia
geral exige declarar o domínio de entrada (|d| e número de canais) ou medir o intervalo real.
