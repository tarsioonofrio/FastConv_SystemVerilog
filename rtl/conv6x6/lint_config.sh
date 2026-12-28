#!/usr/bin/env bash
# Verilator lint (--lint-only, no C++ build) of one ASIC configuration with exactly the inputs that
# scripts/sim-config.sh would simulate: list-file.txt + testbench-file.txt, list-define.txt (without ASIC_CAPTURE_SHM),
# the top parameters the testbench declares as -G, NBITS as a define.  Works for any rtl/<arch>/synthesis/<config>.
#   bash rtl/conv6x6/lint_config.sh <arch> <configuration-directory>      (from the FastConv_SystemVerilog root)
# Prints "<config>: lint ok" or the Verilator errors (exit 1).  Warnings are counted, not fatal (-Wno-fatal as in the
# Makefiles).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ARCH=$1 CONFIG=$2
C="$ROOT/rtl/$ARCH/synthesis/$CONFIG"
[[ -d "$C" ]] || { echo "no configuration $C" >&2; exit 2; }
defs=$(sed -n 's/^-define \(.*\)/+define+\1/p' "$C/list-define.txt" | grep -v CAPTURE_SHM || true)
tbs=$(sed "s|^|$ROOT/|" "$C/testbench-file.txt")
tbtop=$(grep -h -o -E '^module +tb[a-z0-9_]*' $tbs | awk '{print $2; exit}')
pars=""
while IFS='=' read -r k v; do
  [[ -n "$k" && "$k" != NBITS ]] && grep -q -E "parameter[^;=]*\b$k\b" $tbs && pars+="-G$k=$v "
done < "$C/top-parameters.txt"
nbits=$(grep -E '^NBITS=' "$C/top-parameters.txt" || true)
cd "$ROOT"
out=$(verilator -DSIMULATION --top-module "$tbtop" $pars ${nbits:++define+$nbits} $defs -Wno-fatal --timing --lint-only \
  $(cat "$C/list-file.txt" "$C/testbench-file.txt") 2>&1) || { echo "$out" | grep -E '%Error' | head -20; echo "$CONFIG: LINT FAILED"; exit 1; }
nw=$(echo "$out" | grep -c '%Warning' || true)
echo "$CONFIG: lint ok ($nw warnings)"
