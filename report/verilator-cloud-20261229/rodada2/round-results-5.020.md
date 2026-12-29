# Resultados (gerado por run2.py)

Verilator: Verilator 5.020 2024-01-01 rev (Debian 5.020-1)
Ultimo commit em rtl/, contrib/, scripts/: 56fe7e77b00dadcff14686de1d9087c94051841c
Total: 4 (NAO_SUPORTADO: 1, PASSOU: 3)

| config | status | compared | diffs | cycles | warnings | detail | reference | seconds |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| conv-bsn36-i112-h20-t22-o36-m11-stream22-prefetch48-rowconst11-round-column-nbits16-cin16-cout16-l10c1-s42 | PASSOU | 25600 | 0 | 256047 | 16 |  | rtl/conv6x6/data/bsn36/sim/sim-042-16-16-l10c1-trunc-frac0-extra0-round-nbits16/s.txt | 30.4 |
| conv-trn36-i112-h20-t22-o36-m11-stream22-prefetch48-rowconst11-round-column-nbits16-cin16-cout16-l10c1-s42 | PASSOU | 25600 | 0 | 256047 | 16 |  | rtl/conv6x6/data/trn36/sim/sim-042-16-16-l10c1-trunc-frac0-extra0-round-nbits16/s.txt | 30.2 |
| conv-sfc36-i112-h19-t20-o36-m10-stream20-prefetch48-rowconst10-round-column-nbits16-cin16-cout16-l10c1-s42 | PASSOU | 25600 | 0 | 243503 | 19 |  | rtl/conv6x6/data/sfc36/sim/sim-042-16-16-l10c1-trunc-frac0-extra0-round-nbits16/s.txt | 30.5 |
| conv-bsn64-i180-h23-t28-o64-m14-stream28-prefetch80-rowconst14-round-column-nbits16-cin16-cout16-l10c1-s42 | NAO_SUPORTADO | 0 |  |  | 17 | %Error-BLKLOOPINIT: rtl/conv8x8/conv-bsn64-i180-h23-t28-o64-m14-stream28-prefetch80-rowconst14-round-column.sv:610:21: Unsupported: Delayed assignment to array inside for loops (non-delayed is ok - see docs) | rtl/conv8x8/data/bsn64/sim/sim-042-16-16-l10c1-trunc-frac0-extra0-round-nbits16/s.txt | 14.6 |
