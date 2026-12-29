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
