# ASIC workload: ResNet-18 l21c1 at full size (22×22 with padding, output 20×20), Cin=16, Cout=16, NBITS=16, F=0, G=0, nearest rounding

Source RTL: `rtl/conv4x4/conv-bsl16-i60-h16-t14-o16-m07-stream14-prefetch24-rowconst7-subexpression-round-column.sv`.

Workload package: `rtl/conv4x4/data/bsl16/sim/sim-022-16-16-l21c1-trunc-frac0-extra0-round-nbits16/pack_data.sv` (fast-conv hub, `rtl/conv6x6/gen_real_workload_local.py --data-dir rtl/conv4x4/data/bsl16 --nbits 16 --side 0`: channel crop 16 × 16 of the layer, scaled by the maximum to the ISCAS 2027 dataset range, Q8).

Top overrides: `NUM_MULT=14`, `NBITS=16`, `N_CHANNEL_IN=16`, `N_CHANNEL_OUT=16`, `WEIGHT_FRAC_BITS=0`, `EXTRA_FRAC_BITS=0`, `ROUND=1`, `FEAT_INPUT_SIZE=22`, `FEAT_INPUT_WIDTH=22`.


Same as `conv-bsl16-i60-h16-t14-o16-m07-stream14-prefetch24-rowconst7-round-column-frac0-extra0-nbits16-mult14-cin16-cout16-l21c1-s22` with the subexpression RTL (`rtl/conv4x4/data/bsl16/derive_configs.sh`).
