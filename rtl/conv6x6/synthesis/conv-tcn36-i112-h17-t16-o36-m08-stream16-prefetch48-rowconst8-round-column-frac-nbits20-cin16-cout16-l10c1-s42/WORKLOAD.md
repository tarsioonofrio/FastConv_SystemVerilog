# ASIC workload (tcn36 frac): ResNet-18 layer1.0.conv1, map 42x42, NBITS=20 inputs, F=12, P=6, V/W/M/INV/ACC = 22/19/26/39/42 bits

Source RTL: `rtl/conv6x6/conv-tcn36-i112-h17-t16-o36-m08-stream16-prefetch48-rowconst8-round-column-frac.sv`. Output memory words are 42 bits.

Workload package: `rtl/conv6x6/data/tcn36/sim-frac/sim-042-16-16-l10c1-s42-frac12-p6-nbits20/pack_data.sv` (report/tcn36-aritmetica-20261229/gen_frac.py, not fast-conv).

Flow scripts copied from `rtl/conv6x6/synthesis/conv-tcn36-i112-h17-t16-o36-m08-stream16-prefetch48-rowconst8-trunc-column-wide-nbits20-cin16-cout16-l10c1-s42`. Synthesis and gate-level simulation were not run for this configuration.
