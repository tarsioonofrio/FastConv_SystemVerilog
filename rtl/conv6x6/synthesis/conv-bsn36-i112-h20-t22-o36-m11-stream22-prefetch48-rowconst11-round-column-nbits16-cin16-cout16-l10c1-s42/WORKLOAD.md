# ASIC workload: ResNet-18 l10c1 at full size (42×42 with padding, output 40×40), Cin=16, Cout=16, NBITS=16, nearest rounding (round-column)

Source RTL: `rtl/conv6x6/conv-bsn36-i112-h20-t22-o36-m11-stream22-prefetch48-rowconst11-round-column.sv`.

Workload package: `rtl/conv6x6/data/bsn36/sim/sim-042-16-16-l10c1-trunc-frac0-extra0-round-nbits16/pack_data.sv` (`rtl/conv6x6/gen_real_workload_local.py --data-dir rtl/conv6x6/data/bsn36 --rounding floor --nbits 16 --side 0`: the hub's gen_real_workload.workload, channel crop 16 × 16 of layer1.0.conv1, scaled by the maximum to the ISCAS 2027 dataset range, Q8).

Top overrides: `NUM_MULT=11`, `NBITS=16`, `N_CHANNEL_IN=16`, `N_CHANNEL_OUT=16`, `FEAT_INPUT_SIZE=42`, `FEAT_INPUT_WIDTH=42`.

Package words: 61504 (feature maps, reserved 16·16·11² transformed weights, raw weights): NADDR = 16.

Written by `rtl/conv6x6/make_configs.py`; flow scripts copied from `conv-bsn16-i60-h16-t14-o16-m07-stream14-prefetch24-rowconst7-round-column-frac0-extra0-nbits16-cin16-cout16-l10c1-s42` (conv4x4). Synthesis was not run for this configuration.
