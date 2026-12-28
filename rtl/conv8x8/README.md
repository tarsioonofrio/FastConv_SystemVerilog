# conv8x8: streaming `trunc-column` para F(8x8, 3x3)

Saída 8x8, entrada 10x10, kernel 3x3, com o controle comum de `../stream-column`: `NUM_MULT` = 14 (uma linha
Hadamard por ciclo) e prefetch das 8 colunas novas do próximo tile (`prefetch80` = 8 colunas x 10 palavras).

| Algoritmo | Identidade | Produtos 1-D | Escala dos pesos (2-D) | R² do dataset | RTL |
| --- | --- | ---: | ---: | ---: | --- |
| `bsn64` | bit-shift-ternária: pesos com 1, 1/2, 1/4; entrada e saída em {-1, 0, 1} | 14 | 16 | 0,99984 | `conv-bsn64-i180-h23-t28-o64-m14-stream28-prefetch80-rowconst14-trunc-column.sv` |

Origem: `matrices.get("bsel", 8)` do piloto de precisão (hub, `frentes/precisao-quantizada/piloto/matrices.py`),
`info` = `menor erro sintético (0.02177) com 14 produtos, results/searches/compoe-20261208/melhores-entrada.json`
(caminho relativo a `submodules/winograd-identities/`). A conversão para o `build.json` e as conferências estão em
`../conv6x6/README.md`; os scripts são os de lá.

## Como foi gerado

Na raiz do `FastConv_SystemVerilog`:

```bash
bash rtl/conv6x6/gera.sh conv8x8 bsn64 bsel 8
/tmp/fcr-venv/bin/python rtl/conv6x6/valida.py rtl/conv8x8/data/bsn64
```

Resultado da conferência: as matrizes do `build.json` dão exatamente a correlação direta (200 pares aleatórios); o
`s.txt` difere da correlação direta em no máximo 66 códigos (média 13,06, só pelo piso dos pesos transformados) e o
modelo bit a bit do contrato do RTL reproduz o `s.txt` sem nenhuma diferença.

## Simulação e síntese (Paxos)

Aqui só rodou `make lint-stream-column CONFIG=bsn64 STREAM_COLUMN_NUM_MULT=14` (sem erros). Na Paxos:

```bash
cd rtl/conv8x8
make run-stream-column CONFIG=bsn64 STREAM_COLUMN_NUM_MULT=14
```

## Dataset de 16 bits e config ASIC (2026-12-28)

`sim-042-16-16-l10c1-trunc-nbits16` (ResNet-18 layer1.0.conv1, 42×42, 16 × 16 canais, piso): erro máximo de 211 códigos,
médio de 45,75, R² 0,99123, 0 diferenças no modelo bit a bit. Geração, limites da comparação com o 4×4 e o motivo do
`NADDR = 17` (`testbench_stream_column_naddr.sv`): `../conv6x6/README.md`. Na raiz, na Paxos, dentro do tmux:

```bash
C=conv-bsn64-i180-h23-t28-o64-m14-stream28-prefetch80-rowconst14-trunc-column-nbits16-cin16-cout16-l10c1-s42
F="ARCH=conv4x4 CONFIG=../../conv8x8/synthesis/$C"
scripts/sim-config.sh conv8x8 $C && make synth $F && make gate-sim $F && make power $F
```
