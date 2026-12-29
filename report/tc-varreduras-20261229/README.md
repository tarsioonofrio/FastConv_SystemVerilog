# Toom-Cook F(4,3) (tcn16) nas varreduras de vazão e de camadas (2026-12-29)

## Previsão (commitada antes de gerar dataset ou rodar qualquer simulação)

- é possível montar as configs de tcn16 pareadas com as de bsn16 (mesmos NUM_MULT de 1/2/4 linhas do Hadamard e
  as 4 camadas) reaproveitando os `d.txt`/`g.txt` existentes;
- 0 divergências na simulação bit a bit;
- os ciclos de tcn16 são iguais aos do bsn16 de mesmo paralelismo (diferença de ciclos deve ser explicada).

Ressalva conhecida: com NBITS=16 o tcn16 dá wrap (ver `report/wrap-20261229`); o pareamento principal usa
NBITS=20.

Nota de ordem: antes deste commit houve só leitura do repositório. Essa leitura já mostrou que o núcleo
`...rowconst6-trunc-frac6-round-column.sv` tem `$error` para `NUM_MULT != 6`, o que contraria a primeira parte da
previsão para 2 e 4 linhas. A previsão fica registrada como foi dada.
