#!/usr/bin/env bash
# Paxos: RTL simulation (Verilator, scripts/sim-config.sh) and then the ASIC flow (Genus synthesis, Xcelium gate-level
# simulation, Genus/Joules power) of a list of configurations, one "<arch> <config>" per line, for any rtl/<arch>
# (the repository Makefile only accepts conv2x2/conv3x3/conv4x4 in ARCH; the stages here are its asic_stage recipe,
# unchanged: module fallback, run.sh of each stage, resume_xrun_log.py after the gate-level run).
#
#   tmux new-session -d -s fastconv-<assunto>-<data> "bash -l rtl/conv6x6/run_configs.sh <list> <log-dir>"
#
# Order: all RTL simulations first (each one must print "simulation passed"); a configuration whose RTL simulation
# fails is not synthesized.  Then the flow, one configuration at a time (Genus uses 8 CPUs); configurations that already
# have power/power_evaluation.txt are skipped.  <log-dir>/status gets one line per step.  DRY=1 only prints the commands.
# RTL=0 skips the RTL simulations (flow only); FLOW=0 runs only the RTL simulations.
set -u
LIST=$1; LOGS=$2; R=$(cd "$(dirname "$0")/../.." && pwd)
mkdir -p "$LOGS"; LOGS=$(cd "$LOGS" && pwd); ST=$LOGS/status
cd "$R"
if [[ -z ${DRY:-} && ${RTL:-1} == 1 ]]; then
  module load verilator/5.052 > /dev/null 2>&1; source /opt/rh/gcc-toolset-15/enable 2> /dev/null || true
fi
stage() {  # stage <arch> <config> <logical|sim|power>
  local d="rtl/$1/synthesis/$2/$3"
  local cmd="cd $d && bash -lc 'if ! module is-avail cadence/genus/211 2>/dev/null; then module use $R/scripts/modulefiles; fi; bash run.sh'"
  if [[ -n ${DRY:-} ]]; then echo "( $cmd )"; return 0; fi
  ( eval "$cmd" ) < /dev/null
}
declare -A RTLOK
while read -r arch cfg; do
  [[ -z $arch || $arch == \#* ]] && continue
  if [[ ${RTL:-1} != 1 ]]; then RTLOK[$cfg]=1; continue; fi
  if [[ -n ${DRY:-} ]]; then echo "JOBS=2 WORK=/tmp/fastconv-sim-config scripts/sim-config.sh $arch $cfg"; RTLOK[$cfg]=1; continue; fi
  r=$(CCACHE_DISABLE=1 JOBS=2 WORK=/tmp/fastconv-sim-config scripts/sim-config.sh "$arch" "$cfg" < /dev/null 2>&1 | tail -1)
  echo "rtl $cfg: $r" >> "$ST"
  [[ $r == *"simulation passed"* ]] && RTLOK[$cfg]=1
done < "$LIST"
[[ ${FLOW:-1} == 1 ]] || { echo "RTL ALLDONE" >> "$ST"; exit 0; }
while read -r arch cfg; do
  [[ -z $arch || $arch == \#* ]] && continue
  [[ -n ${RTLOK[$cfg]:-} ]] || { echo "flow $cfg: skip (RTL failed)" >> "$ST"; continue; }
  C=rtl/$arch/synthesis/$cfg
  [[ -z ${DRY:-} && -s $C/power/power_evaluation.txt ]] && { echo "flow $cfg: skip (done)" >> "$ST"; continue; }
  out=$LOGS/flow-$cfg.log; if [[ -n ${DRY:-} ]]; then out=/dev/stdout; else : > "$out"; fi
  {
    stage "$arch" "$cfg" logical && {
      st=0; stage "$arch" "$cfg" sim || st=$?
      [[ -n ${DRY:-} ]] && echo "python3 scripts/resume_xrun_log.py $C/sim/xrun.log" \
        || python3 scripts/resume_xrun_log.py "$C/sim/xrun.log" || true
      [[ $st == 0 ]]; } && stage "$arch" "$cfg" power
  } >> "$out" 2>&1  # append: with DRY=1 the output may itself be a file
  r=$?
  [[ -n ${DRY:-} ]] && continue
  g=$(grep -h -E -i 'simulation passed|mismatch' "$C/sim/xrun.log" 2>/dev/null | head -1)
  echo "flow $cfg: exit $r | $g | $(date +%F_%H:%M)" >> "$ST"
  [[ $r == 0 ]] && rm -rf "$C/sim/dut.shm" "$C/sim/xcelium.d"  # ~1 GB per config; power already read it
done < "$LIST"
echo ALLDONE >> "$ST"
