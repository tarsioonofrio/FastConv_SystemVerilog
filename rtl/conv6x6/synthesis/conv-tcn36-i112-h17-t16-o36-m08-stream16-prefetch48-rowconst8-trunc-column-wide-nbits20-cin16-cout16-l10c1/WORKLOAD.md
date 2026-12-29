# ASIC workload (tcn36 wide): ResNet-18 layer1.0.conv1, map 32x32, NBITS=20 inputs, V/M/ACC = 22/20/42 bits

Source RTL: `rtl/conv6x6/conv-tcn36-i112-h17-t16-o36-m08-stream16-prefetch48-rowconst8-trunc-column-wide.sv`. Output memory words are 42 bits.

Workload package: `rtl/conv6x6/data/tcn36/sim-wide/sim-032-16-16-l10c1-s32-wide-nbits20/pack_data.sv` (report/larguras-20261229/gen_wide.py, not fast-conv).

Flow scripts copied from `rtl/conv6x6/synthesis/conv-bsn36-i112-h20-t22-o36-m11-stream22-prefetch48-rowconst11-trunc-column-nbits16-cin16-cout16-l10c1-s42`. Synthesis and gate-level simulation were not run for this configuration.
