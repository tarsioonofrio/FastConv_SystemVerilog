#!/usr/bin/env bash
# Gera tudo o que o bsl16 precisa para a campanha ASIC de 16 bits (mesma do bsn16/bsh16 na tabela de hardware do artigo),
# sem ferramentas EDA e sem compilar C/C++. Receita do bsh16 (data/bsh16/gera.sh), com a base do rtl/conv6x6/gera.sh.
# Rode na raiz do FastConv_SystemVerilog (no tmux):  bash rtl/conv4x4/data/bsl16/gera.sh
# BASE=0 pula o passo 0 (a base versionada em ffc32a1a fica como está).
set -euo pipefail
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
R=$PWD; HUB=$(cd ../.. && pwd)
test -f "$R/rtl/conv6x6/gera.sh" || { echo "rode na raiz do FastConv_SystemVerilog" >&2; exit 1; }
FC=${FC:-/tmp/fcr-venv/bin}                                       # CLI fast-conv (fast-convolution-rtl b10428b)
PY=${PY:-$HUB/frentes/precisao-quantizada/piloto/.venv/bin/python}  # matrices.py e scripts do RTL
WI=${WI:-$HUB/submodules/winograd-identities/.venv/bin/python}      # ortools (variante cset)
D=$R/rtl/conv4x4/data/bsl16; L=$R/rtl/conv4x4
N=conv-bsl16-i60-h16-t14-o16-m07-stream14-prefetch24-rowconst7
BSN=conv-bsn16-i60-h16-t14-o16-m07-stream14-prefetch24-rowconst7-round-column.sv

# 0. base: matrizes bsel F(4,3) do piloto -> config/, build/, sv/, clib/, dataset nbits20 e RTL trunc-column
#    (o gera.sh do conv6x6 recria data/bsl16 do zero: os scripts desta pasta são guardados e devolvidos)
if [[ ${BASE:-1} == 1 ]]; then
  K=$(mktemp -d); cp "$D"/{gera.sh,derive_rtl.py,derive_configs.sh,cset.py,README.md} "$K/"
  bash rtl/conv6x6/gera.sh conv4x4 bsl16 bsel 4
  cp "$K"/* "$D/"; rm -rf "$K"
fi
for p in mult-matrices mux-mult pack-param; do mkdir -p "$L/$p/bsl16"; done
cp "$D"/sv/mult_matrices.sv "$D"/sv/mult_matrices_csa.sv "$L/mult-matrices/bsl16/"
cp "$D"/sv/mux_mult_*.sv "$L/mux-mult/bsl16/"
cp "$D"/sv/pack_param.sv "$L/pack-param/bsl16/"

# 1. RTL rowconst round (tabelas do bsn16 round trocadas) e subexpression
cd "$L"
"$PY" "$D/derive_rtl.py" "$BSN" "$D/make_custom_build.py" "$N-round-column.sv"
"$PY" ../stream-column/gen_subexpression.py "$N-round-column.sv" > /dev/null

# 2. goldens de 16 bits, arredondamento ao mais próximo, F = G = 0 (os mesmos parâmetros dos do bsn16/bsh16):
#    aleatório cin3-cout12 (32x32) e ResNet-18 com 16x16 canais: l10c1 recortada em 32x32 e as 4 camadas inteiras
cd "$D"
P=sim-032-3-12-normal-trunc-frac0-extra0-round-nbits16
rm -rf sim/sim "sim/$P"
K=$(mktemp -d); cp -r clib "$K/"   # o CLI reescreve clib/data*/ (versionados, do dataset nbits20 da base): devolvidos
"$FC/fast-conv" -p . sim normal --image-side 32 -i 3 -o 12 -d 0 --truncated-weight-transform --rounding nearest \
  --weight-frac-bits 0 --extra-frac-bits 0 --nbits 16 > /dev/null
mv sim/sim "sim/$P"
rm -rf clib; cp -r "$K/clib" clib; rm -rf "$K"
# linhas longas do pack_data.sv quebradas: o Verilator recusa mais de 40.000 tokens por linha (o do bsh16 não foi quebrado)
python3 -c "
import sys; sys.path.insert(0, '$R/scripts')
from pathlib import Path
from prepare_cin3_cout12_campaign import wrap_long_vector_lines
wrap_long_vector_lines(Path('sim/$P/pack_data.sv'))"
cd "$R"
G="$FC/python rtl/conv6x6/gen_real_workload_local.py --data-dir $D --nbits 16"
$G --layer layer1.0.conv1
$G --side 0 --layer layer1.0.conv1
$G --side 0 --layer layer2.1.conv1
$G --side 0 --layer layer3.1.conv1
$G --side 0 --layer layer4.1.conv1
rm -f "$D"/sim/*/winocnn/*.bin   # ignorados pelo git (*.bin), regeneráveis

# 3. configs ASIC copiadas das irmãs (bsn16, bsh16)
bash "$D/derive_configs.sh"

# 4. variante cset (grafos de somadores do CP-SAT nas transformadas de entrada) e multiplicadores boothd/boothdse.
#    gen_mult.py com argumentos sobrescreve data/bsp/flow.list (versionado, de outro núcleo): guardado e devolvido.
rm -f "$L/$N-subexpression-round-column-cset.sv" "$L/mult-matrices/bsl16cse/mult_matrices.sv"
"$WI" "$D/cset.py"
F=$L/data/bsp/flow.list; K=$(mktemp); cp "$F" "$K"
python3 "$L/data/bs16m/gen_mult.py" boothd bsl16
python3 "$L/data/bs16m/gen_mult.py" boothdse bsl16
cp "$K" "$F"; rm -f "$K"

# 5. conferência independente dos goldens (modelo bit a bit do contrato round-column, F = G = 0)
for ds in "$P" sim-032-16-16-l10c1-trunc-frac0-extra0-round-nbits16 sim-042-16-16-l10c1-trunc-frac0-extra0-round-nbits16 \
          sim-022-16-16-l21c1-trunc-frac0-extra0-round-nbits16 sim-012-16-16-l31c1-trunc-frac0-extra0-round-nbits16 \
          sim-007-16-16-l41c1-trunc-frac0-extra0-round-nbits16; do
  "$FC/python" rtl/conv6x6/valida.py "$D" --dataset "$ds" --rounding nearest
done
echo "GERA OK"
