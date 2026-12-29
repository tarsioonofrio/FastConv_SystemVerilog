#!/usr/bin/env bash
# Executa somente o passo 3 (configs) de rtl/conv4x4/data/tsl16/gera.sh, extraido do proprio arquivo, sem os
# passos que exigem o fast-conv. Na raiz do repositorio:
#   bash report/verilator-cloud-20261229/rodada2/gera_configs_tsl16.sh
set -euo pipefail
test -f rtl/conv4x4/data/tsl16/gera.sh || { echo "rode na raiz do repositorio" >&2; exit 1; }
G=rtl/conv4x4/data/tsl16/gera.sh
# cabecalho (variaveis, sem efeitos) + do marcador "# 3." ate o fim
source <(sed -n '/^R=\$PWD/,/^test -f/{/^test -f/!p}' "$G"; sed -n '/^# 3\./,$p' "$G")
