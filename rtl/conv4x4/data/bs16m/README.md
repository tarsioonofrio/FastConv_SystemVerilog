# `bs16m`: multiplicadores `boothd` e `boothdse` sobre a `cset` da família `bs*16` (M2)

Pergunta do M2 (hub, `frentes/chaveamento-cpsat`): a escolha do multiplicador é separável da identidade? Se a ordem e o
ganho relativo medidos no `trn16` (`../trn16g/README.md`) se repetem nas identidades `bs*16`, a busca pode escolher o
multiplicador por uma tabela calibrada, sem rodar o fluxo para cada combinação de identidade e multiplicador.

- Base: a variante `cset` de cada identidade (`../bs16g`, `../bso16g`), com as transformadas do CP-SAT.
- `boothd`: Booth radix-4 explícito codificando o dado (o melhor em energia no `trn16`: −7,0%).
- `boothdse`: Booth radix-4 sobre o dado com linhas estreitas (−6,4% no `trn16`, com +0,7% de área por multiplicador
  contra +16% do `boothd`).

`gen_mult.py` reusa os geradores de `../trn16g/gen_variantes.py` (mesmos parâmetros: NBITS = 16, QUANT = 8,
ROUND = 1), confere a netlist das linhas estreitas em 200.036 pares e escreve os 8 topos e configs. `flow-mult.list` lista
as 8. Fluxo na paxos: `PREFIXO=1 DADOS=rtl/conv4x4/data/bs16m LISTA=flow-mult.list bash frentes/chaveamento-cpsat/variantes/envia.sh roda`
(rótulos `bsn16-cset-boothd` etc.).

## Previsão (registrada em 2026-12-10, antes da síntese)

Tabela calibrada no `trn16` (multiplicadores com SDF): `boothd` 0,808 × e `boothdse` 0,829 × a potência dos
multiplicadores do Genus. Aplicada à `cset` de cada identidade, em mW:

| | `bso16` | `bsn16` | `bsc16` | `bsh16` |
|---|---:|---:|---:|---:|
| multiplicadores na `cset` | 0,677 | 0,764 | 0,858 | 0,820 |
| previsto com `boothd` | 0,547 | 0,618 | 0,693 | 0,663 |
| previsto com `boothdse` | 0,562 | 0,634 | 0,712 | 0,680 |

- A ordem `boothd` < `boothdse` < Genus nos multiplicadores, nas 4 identidades.
- A potência total cai pelo menos o que caem os multiplicadores (no `trn16` o resto também caiu): −3 a −4% contra a
  `cset`.
- Área de um multiplicador: +16% no `boothd`, +1% no `boothdse`.

Critério de separabilidade: razão medida dos multiplicadores dentro de ±0,04 da tabela (0,77 a 0,85 no `boothd`,
0,79 a 0,87 no `boothdse`) e a mesma ordem nas 4 identidades. Se falhar, a tabela precisa depender da identidade (por
exemplo, da atividade dos operandos) e a escolha do multiplicador entra na busca junto com o resto.

## Resultado (2026-12-10)

As 8 configs passaram pelo fluxo completo (simulação de portas aprovada em todas), com os mesmos ciclos da `cset`.
Tabelas: `m2_compara.py` no hub (`frentes/chaveamento-cpsat/m2_compara.md`).

| | `bso16` | `bsn16` | `bsc16` | `bsh16` |
|---|---:|---:|---:|---:|
| multiplicadores, razão `boothd` (previsto 0,808) | 1,022 | 0,946 | 0,866 | 0,900 |
| multiplicadores, razão `boothdse` (previsto 0,829) | 1,051 | 0,953 | 0,850 | 0,888 |
| total `boothd` contra a `cset` | −0,7% | −2,5% | −3,8% | −2,9% |
| total `boothdse` contra a `cset` | +0,1% | −2,0% | −4,2% | −3,3% |

- **A previsão falhou.** Nenhuma razão caiu na faixa da tabela, e a ordem mudou: no `bso16` o multiplicador do Genus é o
  melhor, e no `bsc16` e no `bsh16` o `boothdse` ganha do `boothd`.
- **O que varia é o multiplicador do Genus, não o Booth.** Por multiplicador, o `boothdse` gasta de 0,1016 a 0,1042 mW
  nas 5 identidades (com o `trn16`), e o `boothd` de 0,0989 a 0,1061. Já o Genus vai de 0,0967 a 0,1239 mW, com a
  mesma área (597 µm²). Uma razão contra o Genus herda essa variação. Um custo absoluto por multiplicador Booth não.
- O `bso16` e o `bsn16` têm o mesmo operando de dado (mesmo traço, mesma transformada de entrada: 6,14 trocas por
  palavra por amostra), e mesmo assim o Genus gasta 0,0967 num e 0,1092 no outro. A causa fica entre o operando de
  peso (diferente nas duas, não captado no traço) e a implementação que o Genus escolhe em cada síntese.
- Contra a versão feita à mão (`bs*16` subexpression), o melhor ponto de cada identidade fica em: `bso16` −3,6%
  (`cset-boothd`), `bsn16` −4,7% (`cset-boothd`), `bsc16` −6,1% (`cset-boothdse`), `bsh16` −4,6% (`cset-boothdse`).

## Correção e explicação (2026-12-10, depois da captura dos operandos)

O item acima sobre o `bso16` e o `bsn16` estava errado. As duas transformadas de entrada têm as mesmas linhas, mas em
outra ordem e com outros sinais. A conta de 6,14 trocas media todas as saídas da transformada juntas, não a sequência
que cada multiplicador recebe. Com os operandos captados na entrada dos multiplicadores (hub:
`frentes/chaveamento-cpsat/m1/traco/dump_mult.sv`, `m2_operandos.md`), o dado troca 0,207 bits por ciclo por
multiplicador no `bso16` e 0,255 no `bsn16`. (Corrigido: 2,03 e 2,51. A primeira versão lia o ciclo do traço como
hexadecimal, o que dividia as trocas por ciclo por cerca de 10; as conclusões não mudam.)

A potência do multiplicador do Genus segue as trocas somadas dos dois operandos: α = 0,0240 mW por troca por ciclo, com
±2,6% nas 5 identidades (incluindo o `trn16`). O `boothdse` fica quase constante (0,103 mW). O Genus ganha quando as
trocas somadas ficam abaixo de 4,31 por ciclo, o que só acontece no `bso16`. A escolha sai certa nas 5, com α calibrado
nesses mesmos pontos.

## A ferramenta numa chamada: variante `auto` (2026-12-10)

Hub: `frentes/chaveamento-cpsat/m1/gera_auto.sh`, que chama
`gera_cse.py <alg> <rótulo> 2 3 auto --comp 2.4 --mult auto` para cada identidade. Faz três coisas:
- grafos do CP-SAT nas transformadas;
- InverseRow com a penalidade de nó compartilhado, mantendo a original quando o grafo escolhido não compartilha nada;
- multiplicador escolhido pelo traço dos operandos, entre o do Genus e o `boothdse`.

Saída, sem intervenção:

| identidade | multiplicador escolhido | InverseRow | RTL igual a |
|---|---|---|---|
| `bso16` | Genus (3,99 trocas por ciclo) | original | `cset` |
| `bsn16` | `boothdse` | original | `cset-boothdse` |
| `bsc16` | `boothdse` | original | `cset-boothdse` |
| `bsh16` | `boothdse` | grafo com 1 nó compartilhado, 14 somadores | (novo) |

As transformadas saíram iguais às de `mult-matrices/<alg>cse` (o script para se forem diferentes).

No `bso16` a ferramenta não chega ao melhor ponto medido. A `cset-boothd` tem 0,7% menos potência total que a `cset`,
porque o Booth baixou o resto do circuito, embora o multiplicador tenha ficado 2% mais caro. A regra do multiplicador só
olha o bloco do multiplicador.

**`bsh16-auto` (previsão, antes da síntese):** a InverseRow com 1 nó compartilhado fica 4 µW abaixo da
`cset-boothdse` (`penal.md`). É menos do que a variação entre sínteses, então o esperado é empate: total de
3,765 ± 0,02 mW. `flow-auto.list`.

### Resultado do `bsh16-auto` (2026-12-10)

O fluxo completo passou, com simulação de portas aprovada. Comparação com a `cset-boothdse` (mesmo multiplicador e
mesmas transformadas; muda só a InverseRow, que ganhou 1 nó compartilhado):

| | `cset-boothdse` | `auto` |
|---|---:|---:|
| inversa com SDF (mW) | 0,5454 | 0,5553 (+0,0099) |
| InverseRow / acumulador (mW) | 0,1231 / 0,4222 | 0,1264 / 0,4289 |
| glitch da inversa (mW) | 0,2211 | 0,2370 |
| total com SDF (mW) | 3,7652 | 3,7774 (+0,3%) |
| área total / InverseRow (µm²) | 27.338 / 628 | 27.296 / 586 |

Dentro da faixa de empate prevista (±0,02 mW), mas no sentido contrário: a previsão era −4 µW na inversa, e a medida
deu +10 µW. Mesmo 1 nó compartilhado aumenta o glitch que chega ao acumulador. A penalidade de 2,4 está baixa para
esse caso. Em 6 de 6 medidas, compartilhar na InverseRow não compensou em potência.

## Variante `auto2` (2026-12-11)

Hub: `frentes/chaveamento-cpsat/m1/gera_auto2.sh` (`gera_cse.py <alg> <rótulo> 2 0 auto2 --mult efetivo`).
Mudanças em relação à `auto`:
- InverseRow original, sem compartilhar nós, pelas 6 de 6 medidas.
- Multiplicador escolhido pelo custo efetivo, que soma ao bloco o que ele muda nos registradores do topo
  (`m2_total.md`, `m3/regs.md` no hub).

| identidade | multiplicador escolhido | RTL igual a (exceto um comentário) | melhor total medido |
|---|---|---|---|
| `bso16` | `boothd` | `cset-boothd` | `cset-boothd` |
| `bsn16` | `boothd` | `cset-boothd` | `cset-boothd` |
| `bsc16` | `boothdse` | `cset-boothdse` | `cset-boothdse` |
| `bsh16` | `boothdse` | `cset-boothdse` | `cset-boothdse` |

Sem intervenção, a ferramenta chega ao melhor ponto medido nas 4 identidades. Os pontos já foram medidos e não
precisam de nova síntese. O acerto é dentro da amostra: deixando cada identidade de fora, a escolha acerta 3 de 4. No
`bsn16` os dois Booth ficam a 0,45% um do outro.

## Variante `ovl`: escrita da saída sobreposta (2026-12-11)

`conv-bsn16-...-cset-boothd-ovl.sv` é gerado pelo hub (`frentes/chaveamento-cpsat/m3/gera_ovl.py`) a partir da
`cset-boothd`, sem mexer no modelo `stream-column`. A variante:
- acrescenta um banco sombra do acumulador (`r_output_wb`, 256 flip-flops);
- deixa o tile seguinte transformar e multiplicar enquanto a saída escreve.

A simulação RTL passa contra o modelo de referência, com 178.437 ciclos contra 235.013 (1,32 vez a vazão). Previsão de
potência, área e energia no README do hub (M3, quarto passo). Fluxo: `flow-ovl.list`.

Resultado do fluxo (2026-12-11): simulação de portas aprovada e folga positiva. Contra a `cset-boothd`:
- ciclos: 178.437 contra 235.013 (−24%);
- potência: 4,846 contra 3,725 mW (+30%);
- energia por saída: 34,5 contra 34,9 pJ (−1,2%);
- área: 28.726 contra 28.079 µm² (+2,3%).

O ganho é de vazão; a energia por operação quase não muda. Análise no hub (M3, quarto passo).

## Variante `s0`: sinal do índice de Hadamard 0 trocado (2026-12-11)

`conv-bsn16-...-cset-boothd-s0.sv` é gerado pelo hub (`frentes/chaveamento-cpsat/m1/gera_sinal.py`). A variante nega
a linha 0 de A (InverseRow e acumulador) e nega o produto (m, n) quando exatamente um dos índices vale 0, no
registrador dos produtos. A função é a mesma, mas a coluna 0 de A passa a misturar sinais (4 grupos mistos, como no
`bso16`). Serve para medir o custo de um grupo misto na inversa.

A primeira versão negava o peso transformado e falhou na RTL: o arredondamento do produto não é simétrico.

Resultado (fluxo `flow-s0.list`, simulação de portas aprovada, 235.013 ciclos, área +1,1%):
- inversa: +0,045 mW;
- topo: +0,100 mW, quase tudo dos negadores;
- total: +0,157 mW.

Análise no hub.
