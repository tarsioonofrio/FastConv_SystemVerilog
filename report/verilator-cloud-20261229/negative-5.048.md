# Controles negativos (gerado por run.py)

Verilator: Verilator 5.048 2026-04-26 rev vUNKNOWN-built20261229
Ultimo commit em rtl/, contrib/, scripts/: 0eb2bb10d2eccfcb76709cee7e3f907c84a0ae60

| family | config | baseline | s_txt_alterado | pack_data_alterado |
| --- | --- | --- | --- | --- |
| conv4x4-bsl16-rowconst | conv-bsl16-i60-h16-t14-o16-m07-stream14-prefetch24-rowconst7-round-column-frac0-extra0-nbits16-cin16-cout16-l10c1 | PASSOU | detectado (1 de 14400: ch=15 row=29 col=29 got=-837 expected=-836) | detectado: ERROR COLUMN WRITE GOLDEN: time=27689000 ch=0 row=0 col=0 got=-1014 expected=-1013 |
| conv4x4-bsl16-subexpression | conv-bsl16-i60-h16-t14-o16-m07-stream14-prefetch24-rowconst7-subexpression-round-column-cset-boothd-frac0-extra0-nbits16-cin16-cout16-l10c1 | PASSOU | detectado (1 de 14400: ch=15 row=29 col=29 got=-837 expected=-836) | detectado: ERROR COLUMN WRITE GOLDEN: time=27689000 ch=0 row=0 col=0 got=-1014 expected=-1013 |
| conv6x6-bsn36 | conv-bsn36-i112-h20-t22-o36-m11-stream22-prefetch48-rowconst11-trunc-column-nbits16-cin16-cout16-l10c1-s42 | PASSOU | detectado (1 de 25600: ch=15 row=39 col=39 got=-131 expected=-130) | detectado: ERROR COLUMN WRITE GOLDEN: time=30161000 ch=0 row=0 col=0 got=-810 expected=-809 |
| conv6x6-sfc36 | conv-sfc36-i112-h19-t20-o36-m10-stream20-prefetch48-rowconst10-trunc-column-nbits16-cin16-cout16-l10c1-s42 | PASSOU | detectado (1 de 25600: ch=15 row=39 col=39 got=-143 expected=-142) | detectado: ERROR COLUMN WRITE GOLDEN: time=28689000 ch=0 row=0 col=0 got=-776 expected=-775 |
| conv6x6-trn36 | conv-trn36-i112-h20-t22-o36-m11-stream22-prefetch48-rowconst11-trunc-column-nbits16-cin16-cout16-l10c1-s42 | PASSOU | detectado (1 de 25600: ch=15 row=39 col=39 got=-115 expected=-114) | detectado: ERROR COLUMN WRITE GOLDEN: time=30161000 ch=0 row=0 col=0 got=-836 expected=-835 |
| conv8x8-bsn64 | conv-bsn64-i180-h23-t28-o64-m14-stream28-prefetch80-rowconst14-trunc-column-nbits16-cin16-cout16-l10c1-s42 | PASSOU | detectado (1 de 25600: ch=15 row=39 col=39 got=-129 expected=-128) | detectado: ERROR COLUMN WRITE GOLDEN: time=19401000 ch=0 row=0 col=0 got=-891 expected=-890 |
| conv2x2-tcn4-rowconst | conv-tcn4-i24-h13-t08-o4-m04-stream08-prefetch8-rowconst4-round-column-frac0-extra0-nbits16-cin16-cout16-l10c1 | PASSOU | detectado (1 de 14400: ch=15 row=29 col=29 got=-839 expected=-838) | detectado: ERROR COLUMN WRITE GOLDEN: time=61969000 ch=0 row=0 col=0 got=-993 expected=-992 |
| conv2x2-tcn4-subexpression | conv-tcn4-i24-h13-t08-o4-m04-stream08-prefetch8-rowconst4-subexpression-round-column-frac0-extra0-nbits16-cin16-cout16-l10c1 (derivada) | PASSOU | detectado (1 de 14400: ch=15 row=29 col=29 got=-839 expected=-838) | detectado: ERROR COLUMN WRITE GOLDEN: time=61969000 ch=0 row=0 col=0 got=-993 expected=-992 |
