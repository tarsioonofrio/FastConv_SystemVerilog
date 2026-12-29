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

## Resultado

Ensaio do commit `885289cc`, clone limpo, `failed checks: 0`.

| Previsão | Resultado |
|---|---|
| Fila vai dos configs à tabela sem intervenção | Confirmada com stubs: 58 jobs, 230 chamadas de ferramenta |
| Falha não interrompe e fica na tabela | Confirmada: 2 falhas injetadas, 56 `OK`, 2 `FALHA`, 58 linhas |
| Relançar não repete concluídos | Confirmada com `scripts/fila.py`: só os 2 falhos rodam; depois, nenhum |
| Pré-voo 100% OK | Confirmada: 58 configurações, 0 com problemas (não cega, ver acima) |

As previsões valem para `fila.py`, escrito para o ensaio. O repositório já tinha `rtl/conv6x6/run_configs.sh`, que
continua após falha e pula o que tem `power/power_evaluation.txt`, mas não gera manifesto nem tabela e não ordena.
Pela leitura do código (não ensaiado sozinho), ele relançado repete as simulações RTL dos concluídos e, se o `xrun`
sair com 0 num mismatch, roda a potência e passa a tratar o job como feito. `fila.py` chama esse script com um job
por vez e só dá `OK` com saída 0, `simulation passed` na simulação de portas e relatório de potência.

Falhas injetadas: `genus` sai com 1 na síntese (job 5) e mismatch com saída 0 na simulação de portas (job 10).

Ordem: fumaça (1; o primeiro `bsl16`), pares `bsl16`/`tsl16` (29; 15 pares contando a fumaça), round 6x6/8x8 (4),
resto (20), trunc (4). A fumaça não é uma barreira: se falhar, a fila segue.

## No dia 4

Na raiz do repositório, no commit a ser medido:

```bash
python3 scripts/preflight_configs.py rtl/conv4x4/data/{bsl16,tsl16}/configs.txt rtl/conv6x6/configs{-round,}.txt
python3 scripts/fila.py --dry-run
tmux new-session -d -s fastconv-fila-20270104 "bash -lc 'python3 scripts/fila.py --logs work/fila-20270104'"
```

Acompanhar em `work/fila-20270104/manifest.csv`; a tabela sai em `tabela.{csv,md}` na mesma pasta. Para relançar,
repetir o comando do `tmux` com a mesma `--logs`. `--tabela` refaz a tabela a partir do manifesto.

## Reproduzir o ensaio

```bash
python3 report/ensaio-dia4-20261229/ensaio.py <pasta nova vazia>
```

Versões: Ubuntu 24.04.5, Linux 6.18.44, Python 3.13.18, bash 5.2.21, git 2.43.0, tmux 3.4. Nenhuma ferramenta
Cadence nem Verilator. Leva cerca de 1 min.

Arquivos: `manifest.csv`, `tabela-FICTICIA-run1.csv` (com as 2 falhas), `tabela-FICTICIA-run3.csv` (após relançar).
**Área, potência, ciclos e energia são inventados pelos stubs.**

## O que o ensaio não cobre

- Licenças Cadence (espera, recusa, queda no meio de um job).
- Disco: `dut.shm` e `xcelium.d` têm cerca de 1 GB por config e só são apagados quando o fluxo sai com 0.
- Versões reais de Genus e Xcelium, `module` real, PDK em `/pdk/tsmc/...`, Tcl de síntese e potência.
- Formato real dos relatórios: a leitura de área e potência em `fila.py` só viu a saída dos stubs.
- O código de saída real do `xrun` com `$fatal`, e mensagens reais de erro das ferramentas.
- Verilator (`verilator/5.052`, `gcc-toolset-15`): foi stub, nenhum RTL foi simulado.
- Joules: nenhum script da fila o chama; a potência usa o Genus.
- Tempo de execução, memória, job travado (não há timeout), queda da máquina ou do `tmux`.
- Retomada de job interrompido no meio: há tratamento em `fila.py`, mas não foi testado.
- Duas filas ao mesmo tempo (`run_configs.sh` usa `/tmp/fastconv-sim-config` fixo).
