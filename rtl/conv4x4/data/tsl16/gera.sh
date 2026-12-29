#!/usr/bin/env bash
# tsl16: F(4,3) ternária de 8 produtos com a identidade ``tsel`` do estudo de precisão (o trn16 usa outra).
# Mesmo controlador round-column do trn16 (transplante no wpn16), configs pareadas com as dele e goldens com as mesmas
# entradas. Sem EDA e sem compilar C/C++. Na raiz do FastConv_SystemVerilog:  bash rtl/conv4x4/data/tsl16/gera.sh
set -euo pipefail
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
R=$PWD; FC=${FC:-/tmp/fcr-venv/bin}; PY=${PY:-$R/../../frentes/precisao-quantizada/piloto/.venv/bin/python}
D=$R/rtl/conv4x4/data/tsl16; L=$R/rtl/conv4x4
ST=stream16-prefetch24-rowconst8
TR=conv-trn16-i60-h17-t16-o16-m08-$ST
TS=conv-tsl16-i60-h17-t16-o16-m08-$ST
test -f "$R/rtl/conv6x6/gera.sh" || { echo "rode na raiz do FastConv_SystemVerilog" >&2; exit 1; }

# 0. base (matrizes tsel -> config/, build/, sv/, clib/, dataset nbits20, RTL trunc-column)
if [[ ${BASE:-1} == 1 ]]; then
  K=$(mktemp -d); cp "$D"/{gera.sh,derive_rtl.py} "$K/"
  bash rtl/conv6x6/gera.sh conv4x4 tsl16 tsel 4
  cp "$K"/* "$D/"; rm -rf "$K"
fi
for p in mult-matrices mux-mult pack-param; do mkdir -p "$L/$p/tsl16"; done
cp "$D"/sv/mult_matrices.sv "$D"/sv/mult_matrices_csa.sv "$L/mult-matrices/tsl16/"
cp "$D"/sv/mux_mult_*.sv "$L/mux-mult/tsl16/"
cp "$D"/sv/pack_param.sv "$L/pack-param/tsl16/"

# 1. RTL rowconst round: identidade transplantada no wpn16 round
"$PY" "$D/derive_rtl.py" "$L"/conv-wpn16-i60-h17-t16-o16-m08-$ST-round-column.sv "$L"/$TS-trunc-column.sv "$L/$TS-round-column.sv"

# 2. goldens round com as mesmas entradas dos do trn16 (d.txt e g.txt conferidos byte a byte)
for src in "$L"/data/trn16/sim/sim-0??-16-16-*-round-nbits16; do
  n=${src##*/}
  "$FC/python" rtl/conv6x6/gen_round_from_trunc.py "$D" "$src" > /dev/null
  rm -f "$D/sim/$n"/winocnn/*.bin
  "$FC/python" rtl/conv6x6/valida.py "$D" --dataset "$n" --rounding nearest
done

# 3. configs: as entradas das configs rowconst-round do trn16 (sem cin3-cout12), nome do algoritmo trocado
S=rtl/conv4x4/synthesis
KEEP='^(WORKLOAD\.md|list-define\.txt|list-file\.txt|rtl-top-file\.txt|top-module\.txt|top-parameters\.txt|testbench-file\.txt|logical/run\.sh|logical/logical_synthesis\.tcl|power/power\.tcl|power/run\.sh|sim/args\.txt|sim/run\.sh|sim/sdf_cmd\.cmd|scripts/[^/]+)$'
: > "$D/configs.txt"
for s in $(git ls-files "$S" | grep "/$TR-round-column-.*cin16-cout16-" | cut -d/ -f4 | sort -u); do
  d=$S/${s//trn16/tsl16}; rm -rf "$d"
  git ls-files "$S/$s" | sed "s|^$S/$s/||" | grep -E "$KEEP" |
  while read -r f; do mkdir -p "$d/$(dirname "$f")"; cp "$S/$s/$f" "$d/$f"; done
  grep -rl trn16 "$d" | xargs -r sed -i 's/trn16/tsl16/g'
  sed -i '/^Copied from/d' "$d/WORKLOAD.md"
  printf '\nInputs copied from `%s` by `rtl/conv4x4/data/tsl16/gera.sh`.\n' "$s" >> "$d/WORKLOAD.md"
  echo "conv4x4 ${d##*/}" >> "$D/configs.txt"
done
echo "GERA OK ($(wc -l < "$D/configs.txt") configs)"
