# ASIC workload: ResNet-18 layer3.1.conv1 (12x12 with padding, output 10x10), Cin=16, Cout=16, NBITS=20, F=6, nearest rounding

Source RTL: `rtl/conv4x4/conv-tcn16-i60-h15-t12-o16-m06-stream12-prefetch24-rowconst6-trunc-frac6-round-column.sv`.

Workload package: `rtl/conv4x4/data/tcn16/sim/sim-012-16-16-l31c1-trunc-frac6-extra0-round-nbits20/pack_data.sv`, built from the d.txt/g.txt of the bsn16 dataset of the same layer by `report/tc-varreduras-20261229/gen_pack.py` (not by fast-conv).

Copied from `conv-tcn16-i60-h15-t12-o16-m06-stream12-prefetch24-rowconst6-trunc-frac6-round-column-nbits20-cin16-cout16-l10c1` (layer sweep); only the workload and the image size differ. Synthesis was not run for this configuration.
