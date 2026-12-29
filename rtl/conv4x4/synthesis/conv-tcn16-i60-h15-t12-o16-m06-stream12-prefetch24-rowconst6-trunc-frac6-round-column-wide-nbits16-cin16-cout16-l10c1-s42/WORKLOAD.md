# ASIC workload (tcn16 wide): ResNet-18 layer1.0.conv1, map 42x42, NBITS=16 inputs, V/M/ACC = 18/20/37 bits

Source RTL: `rtl/conv4x4/conv-tcn16-i60-h15-t12-o16-m06-stream12-prefetch24-rowconst6-trunc-frac6-round-column-wide.sv`. Output memory words are 37 bits.

Workload package: `rtl/conv4x4/data/tcn16/sim-wide/sim-042-16-16-l10c1-s42-wide-nbits16/pack_data.sv` (report/larguras-20261229/gen_wide.py, not fast-conv).

Flow scripts copied from `rtl/conv4x4/synthesis/conv-tcn16-i60-h15-t12-o16-m06-stream12-prefetch24-rowconst6-trunc-frac6-round-column-nbits20-cin16-cout16-l10c1`. Synthesis and gate-level simulation were not run for this configuration.
