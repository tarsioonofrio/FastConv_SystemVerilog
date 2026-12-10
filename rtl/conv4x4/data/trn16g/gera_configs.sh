#!/bin/bash
# Cria as configs de síntese das variantes de glitch do trn16 (padrão: invreg, booth; ou as dadas como argumentos) a partir da config do trn16
# subexpression com a carga real l10c1: copia só os arquivos de entrada (scripts, listas, run.sh), troca o RTL do topo
# e escreve WORKLOAD.md. Uso (da raiz do repositório): bash rtl/conv4x4/data/trn16g/gera_configs.sh [variante ...]
set -euo pipefail
S=rtl/conv4x4/synthesis
BASE=conv-trn16-i60-h17-t16-o16-m08-stream16-prefetch24-rowconst8-subexpression-round-column
CARGA=frac0-extra0-nbits16-cin16-cout16-l10c1
ORIG=$S/$BASE-$CARGA
VARS=("$@"); [ $# -eq 0 ] && VARS=(invreg booth)
for v in "${VARS[@]}"; do
  N=$S/$BASE-$v-$CARGA
  mkdir -p "$N"/{logical,power,scripts,sim}
  for f in list-define.txt testbench-file.txt top-module.txt top-parameters.txt logical/run.sh \
           logical/logical_synthesis.tcl power/power.tcl power/run.sh sim/args.txt sim/run.sh sim/sdf_cmd.cmd; do
    cp "$ORIG/$f" "$N/$f"
  done
  cp "$ORIG"/scripts/* "$N/scripts/"
  sed "s|rtl/conv4x4/$BASE.sv|rtl/conv4x4/$BASE-$v.sv|" "$ORIG/list-file.txt" > "$N/list-file.txt"
  sed "s|rtl/conv4x4/$BASE.sv|rtl/conv4x4/$BASE-$v.sv|" "$ORIG/rtl-top-file.txt" > "$N/rtl-top-file.txt"
  sed "s|rtl/conv4x4/$BASE.sv|rtl/conv4x4/$BASE-$v.sv|; s|Synthesis was not run for this configuration.|Variante de glitch do trn16 ($v): ver rtl/conv4x4/data/trn16g/README.md.|" \
    "$ORIG/WORKLOAD.md" > "$N/WORKLOAD.md"
  grep -q "$BASE-$v.sv" "$N/list-file.txt" "$N/rtl-top-file.txt"
  echo "$N"
done
