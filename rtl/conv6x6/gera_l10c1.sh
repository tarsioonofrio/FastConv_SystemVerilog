#!/usr/bin/env bash
# 16-bit ResNet-18 l10c1 datasets (42x42, 16x16 channels, floor) of bsn36, trn36, sfc36 and bsn64, their independent
# check, and the ASIC configurations.  No EDA tools, no C++ build, one thread.  From the FastConv_SystemVerilog root:
#   bash rtl/conv6x6/gera_l10c1.sh
# tcn36 is left out on purpose: its transforms do not fit 16 (nor 20) bits, see README.md.
set -euo pipefail
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
FC=${FC:-/tmp/fcr-venv/bin}
DS=sim-042-16-16-l10c1-trunc-nbits16
for d in rtl/conv6x6/data/bsn36 rtl/conv6x6/data/trn36 rtl/conv6x6/data/sfc36 rtl/conv8x8/data/bsn64; do
  "$FC/python" rtl/conv6x6/gen_real_workload_local.py --data-dir "$d" --rounding floor --nbits 16 --side 0
  rm -f "$d/sim/$DS"/winocnn/*.bin
  "$FC/python" rtl/conv6x6/valida.py "$d" --dataset "$DS"
done
python3 rtl/conv6x6/make_configs.py
echo "GERA OK"
