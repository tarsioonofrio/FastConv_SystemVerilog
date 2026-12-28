#!/usr/bin/env bash
# Cria as configs ASIC do bsl16 copiando só as entradas (nunca resultados, logs ou evidência de EDA) das configs irmãs
# versionadas, com o nome do algoritmo trocado. Receita do bsh16/bsc16 (derive_configs.sh deles), com lista explícita de
# arquivos em vez de filtro por exclusão (o filtro antigo deixaria passar sim/xrun.filtered.log).
#
#   do bsn16: rowconst round em cin3-cout12, l10c1 (32x32) e l10c1 com mult14/mult28 (vazão); a varredura de camadas
#             (l10c1-s42, l21c1-s22, l31c1-s12, l41c1-s7) com 7, 14 e 28 MACs, que é a tabela de hardware do artigo;
#             subexpression em cin3-cout12 e l10c1;
#   do próprio bsl16: a varredura de camadas com o RTL subexpression (linhas "CSE" da tabela, como wpn16-sub e
#             trn16-sub no prep_camadas.py do hub; o bsn16 não tem);
#   do bsh16: subexpression com 28 MACs (mult28) em cin3-cout12 e l10c1.
# As variantes cset, cset-boothd e cset-boothdse saem depois, de gera_cse.py/gen_mult.py (ver gera.sh).
#
# Uso, na raiz do FastConv_SystemVerilog: bash rtl/conv4x4/data/bsl16/derive_configs.sh [pasta de destino]
set -eu
S=rtl/conv4x4/synthesis
OUT=${1:-$S}
KEEP='^(WORKLOAD\.md|list-define\.txt|list-file\.txt|rtl-top-file\.txt|top-module\.txt|top-parameters\.txt|testbench-file\.txt|logical/run\.sh|logical/logical_synthesis\.tcl|power/power\.tcl|power/run\.sh|sim/args\.txt|sim/run\.sh|sim/sdf_cmd\.cmd|scripts/[^/]+)$'
ST=stream14-prefetch24-rowconst7
L=frac0-extra0-nbits16

copia() {  # copia <alg de origem> <nome da config de origem>
  local from=$1 s=$2 d
  d=$OUT/${s//$from/bsl16}
  [[ -d $S/$s ]] || { echo "falta a config de origem $S/$s" >&2; exit 1; }
  rm -rf "$d"
  git ls-files "$S/$s" | sed "s|^$S/$s/||" | grep -E "$KEEP" |
  while read -r r; do mkdir -p "$d/$(dirname "$r")"; cp "$S/$s/$r" "$d/$r"; done
  grep -rl "$from" "$d" | xargs -r sed -i "s/$from/bsl16/g"
  # os textos das irmãs citam o gen_real_workload.py do hub (que não conhece o bsl16) e, nas mult28, NUM_MULT=7
  sed -i 's|`frentes/precisao-quantizada/piloto/gen_real_workload.py --alg bsl16|`rtl/conv6x6/gen_real_workload_local.py --data-dir rtl/conv4x4/data/bsl16|' "$d/WORKLOAD.md"
  sed -i "s/\`NUM_MULT=[0-9]*\`/\`$(grep '^NUM_MULT=' "$d/top-parameters.txt")\`/" "$d/WORKLOAD.md"
  sed -i '/^Copied from/d' "$d/WORKLOAD.md"
  printf '\nInputs copied from `%s` by `rtl/conv4x4/data/bsl16/derive_configs.sh`.\n' "$s" >> "$d/WORKLOAD.md"
  echo "${d##*/}"
}

camada_sub() {  # camada_sub <config rowconst do bsl16>: a mesma config com o RTL subexpression
  local s=$1 d
  d=${s/rowconst7-round/rowconst7-subexpression-round}
  rm -rf "$OUT/$d"; cp -r "$OUT/$s" "$OUT/$d"
  grep -rl rowconst7-round "$OUT/$d" | xargs sed -i 's/rowconst7-round/rowconst7-subexpression-round/g'
  sed -i "s/^Inputs copied from .*/Same as \`$s\` with the subexpression RTL (\`rtl\/conv4x4\/data\/bsl16\/derive_configs.sh\`)./" "$OUT/$d/WORKLOAD.md"
  echo "$d"
}

BN=conv-bsn16-i60-h16-t14-o16-m07-$ST
for load in cin3-cout12 cin16-cout16-l10c1 mult14-cin16-cout16-l10c1 mult28-cin16-cout16-l10c1; do
  copia bsn16 "$BN-round-column-$L-$load"
done
for m in "" -mult14 -mult28; do for lay in l10c1-s42 l21c1-s22 l31c1-s12 l41c1-s7; do
  copia bsn16 "$BN-round-column-$L$m-cin16-cout16-$lay"
  camada_sub "conv-bsl16${BN#conv-bsn16}-round-column-$L$m-cin16-cout16-$lay"
done; done
for load in cin3-cout12 cin16-cout16-l10c1; do
  copia bsn16 "$BN-subexpression-round-column-$L-$load"
  copia bsh16 "conv-bsh16-i60-h16-t14-o16-m07-$ST-subexpression-round-column-$L-mult28-$load"
done
