# ASIC workload: Cin=16, Cout=16, NBITS=16, F=0, G=0, nearest rounding

Source RTL: `rtl/conv4x4/conv-bsl16-i60-h16-t14-o16-m07-stream14-prefetch24-rowconst7-round-column.sv` with `ROUND=1`, `WEIGHT_FRAC_BITS=0`, `EXTRA_FRAC_BITS=0`, `ROUND=1`.

Workload package: `rtl/conv4x4/data/bsl16/sim/sim-032-16-16-l10c1-trunc-frac0-extra0-round-nbits16/pack_data.sv`
(fast-convolution-rtl `--rounding nearest`; transformed weights keep 0 fractional bits and
0 deferred bits are removed by the final output shift).

Top overrides: `NUM_MULT=14`, `NBITS=16`, `N_CHANNEL_IN=16`, `N_CHANNEL_OUT=16`,
`WEIGHT_FRAC_BITS=0`, `EXTRA_FRAC_BITS=0`, `ROUND=1`.

This is a separate configuration so the original netlist, simulation and power evidence remain
unchanged. Synthesis was not run for this configuration.

Throughput sweep: same RTL with `NUM_MULT=14` (Hadamard rows per cycle =
`NUM_MULT / HADAMARD_SIZE` = 2; the 7 Hadamard rows are streamed in 4 batches of 2+2+2+1,
with the last batch partial).

Inputs copied from `conv-bsn16-i60-h16-t14-o16-m07-stream14-prefetch24-rowconst7-round-column-frac0-extra0-nbits16-mult14-cin16-cout16-l10c1` by `rtl/conv4x4/data/bsl16/derive_configs.sh`.
