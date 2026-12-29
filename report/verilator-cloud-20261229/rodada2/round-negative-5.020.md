# Controles negativos (gerado por run2.py)

Verilator: Verilator 5.020 2024-01-01 rev (Debian 5.020-1)
Ultimo commit em rtl/, contrib/, scripts/: 56fe7e77b00dadcff14686de1d9087c94051841c
Os dois controles detectados em 3 de 4 configuracoes

| config | baseline | s_txt_alterado | pack_data_alterado |
| --- | --- | --- | --- |
| conv-bsn36-i112-h20-t22-o36-m11-stream22-prefetch48-rowconst11-round-column-nbits16-cin16-cout16-l10c1-s42 | PASSOU | detectado (1 de 25600: ch=15 row=39 col=39 got=-113 expected=-112) | detectado: ERROR COLUMN WRITE GOLDEN: time=30161000 ch=0 row=0 col=0 got=-771 expected=-770 |
| conv-trn36-i112-h20-t22-o36-m11-stream22-prefetch48-rowconst11-round-column-nbits16-cin16-cout16-l10c1-s42 | PASSOU | detectado (1 de 25600: ch=15 row=39 col=39 got=-114 expected=-113) | detectado: ERROR COLUMN WRITE GOLDEN: time=30161000 ch=0 row=0 col=0 got=-771 expected=-770 |
| conv-sfc36-i112-h19-t20-o36-m10-stream20-prefetch48-rowconst10-round-column-nbits16-cin16-cout16-l10c1-s42 | PASSOU | detectado (1 de 25600: ch=15 row=39 col=39 got=-114 expected=-113) | detectado: ERROR COLUMN WRITE GOLDEN: time=28689000 ch=0 row=0 col=0 got=-797 expected=-796 |
| conv-bsn64-i180-h23-t28-o64-m14-stream28-prefetch80-rowconst14-round-column-nbits16-cin16-cout16-l10c1-s42 | NAO_SUPORTADO | nao executado: %Error-BLKLOOPINIT: rtl/conv8x8/conv-bsn64-i180-h23-t28-o64-m14-stream28-prefetch80-rowconst14-round-column.sv:610:21: Unsupported: Delayed assignment to array inside for loops (non-delayed is ok - see docs) | nao executado: %Error-BLKLOOPINIT: rtl/conv8x8/conv-bsn64-i180-h23-t28-o64-m14-stream28-prefetch80-rowconst14-round-column.sv:610:21: Unsupported: Delayed assignment to array inside for loops (non-delayed is ok - see docs) |
