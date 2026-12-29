# Ensaio da fila do dia 2027-01-04, sem Cadence (2026-12-29)

## Previsão (registrada antes de rodar o ensaio)

Commit de partida: `ed2acfa5`. Fila: as 58 configurações de `rtl/conv4x4/data/{bsl16,tsl16}/configs.txt` e
`rtl/conv6x6/configs{,-round}.txt` (inclui a 8x8).

Num clone limpo, com stubs no lugar das ferramentas:

1. a fila inteira vai dos arquivos de configs à tabela final sem intervenção;
2. um job que falha não interrompe os demais e continua na tabela com status `FALHA`;
3. relançar não repete os jobs concluídos;
4. o pré-voo acusa 100% das configurações OK.

Ressalva sobre o item 4: o pré-voo foi rodado uma vez na árvore de trabalho durante o levantamento, antes deste
registro (58 configurações, 0 com problemas). Para ele, a previsão não é cega.

Interpretação de "relatórios fora dos diretórios results": os `run.sh` e `run_configs.sh` testam caminhos fixos
(SDF em `logical/results/`, `power/power_evaluation.txt`). Os arquivos fictícios serão gravados fisicamente numa
pasta fora do clone; o clone descartável recebe apenas links simbólicos para ela.
