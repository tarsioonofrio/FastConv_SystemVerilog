# Resultados (gerado por run.py)

Verilator 5.048 2026-04-26 rev vUNKNOWN-built20261230

| grupo | nucleo | carga | variante | status | ciclos_job | cycles_to_end | comparadas | diferencas | detalhe | palavras_erradas |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| frac | tcn36 | l10c1-s32 | larguras novas | PASSOU | 112903 | 112943 | 14400 | 0 |  |  |
| original | tcn36 | l10c1-s32 | nucleo original | FALHOU | 112903 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=13385000 ch=0 row=0 col=0 got=-416998 expected=-976 | 14400/14400 |
| wide | tcn36 | l10c1-s32 | larguras do -wide | FALHOU | 112903 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=41817000 ch=2 row=11 col=6 got=70368744194762 expected=714 | 46/14400 |
| frac | tcn36 | l10c1-s42 | larguras novas | PASSOU | 218375 | 218415 | 25600 | 0 |  |  |
| original | tcn36 | l10c1-s42 | nucleo original | FALHOU | 218375 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=25745000 ch=0 row=0 col=0 got=-322536 expected=-776 | 25600/25600 |
| wide | tcn36 | l10c1-s42 | larguras do -wide | FALHOU | 218375 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=27125000 ch=0 row=30 col=30 got=70830539061345878 expected=-426 | 52/25600 |
| frac | tcn36 | l21c1-s22 | larguras novas | PASSOU | 73223 | 73263 | 6400 | 0 |  |  |
| original | tcn36 | l21c1-s22 | nucleo original | FALHOU | 73223 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=8735000 ch=0 row=0 col=0 got=1219805649 expected=-221 | 6400/6400 |
| wide | tcn36 | l21c1-s22 | larguras do -wide | FALHOU | 73223 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=8919000 ch=0 row=11 col=11 got=-17145 expected=-761 | 100/6400 |
| frac | tcn36 | l31c1-s12 | larguras novas | PASSOU | 19975 | 20015 | 1600 | 0 |  |  |
| original | tcn36 | l31c1-s12 | nucleo original | FALHOU | 19975 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=2495000 ch=0 row=0 col=0 got=-366544 expected=1112 | 1600/1600 |
| wide | tcn36 | l31c1-s12 | larguras do -wide | FALHOU | 19975 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=4991000 ch=1 row=5 col=0 got=70368744194530 expected=482 | 13/1600 |
| frac | tcn36 | l41c1-s7 | larguras novas | PASSOU | 6407 | 6447 | 400 | 0 |  |  |
| original | tcn36 | l41c1-s7 | nucleo original | FALHOU | 6407 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=905000 ch=0 row=0 col=0 got=717699507 expected=368 | 400/400 |
| wide | tcn36 | l41c1-s7 | larguras do -wide | FALHOU | 6407 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=3305000 ch=3 row=0 col=0 got=69744221573119732 expected=-268 | 24/400 |
| frac | tcn36 | cin3-cout12 | larguras novas | PASSOU | 15883 | 15923 | 10800 | 0 |  |  |
| original | tcn36 | cin3-cout12 | nucleo original | FALHOU | 15883 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=1919000 ch=0 row=0 col=0 got=194229520 expected=-1714 | 10800/10800 |
| wide | tcn36 | cin3-cout12 | larguras do -wide | FALHOU | 15883 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=1929000 ch=0 row=0 col=5 got=-50322 expected=-1170 | 2765/10800 |
| 1-bit | tcn36 | cin3-cout12 | V_NBITS=20 | FALHOU | 15883 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=2021000 ch=0 row=23 col=0 got=-59978 expected=438 | 382/10800 |
| 1-bit | tcn36 | cin3-cout12 | WEIGHT_NBITS=18 | FALHOU | 15883 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=4565000 ch=1 row=5 col=0 got=-92317 expected=172 | 100/10800 |
| 1-bit | tcn36 | cin3-cout12 | M_NBITS=23 | FALHOU | 15883 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=4991000 ch=1 row=12 col=17 got=-4631142976061261 expected=179 | 10/10800 |
| 1-bit | tcn36 | cin3-cout12 | INV_NBITS=19 | FALHOU | 15883 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=2197000 ch=0 row=18 col=7 got=-4630 expected=3562 | 2/10800 |
| 1-bit | tcn36 | cin3-cout12 | ACC_NBITS=13 | FALHOU | 15883 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=2163000 ch=0 row=14 col=7 got=-3876 expected=4316 | 34/10800 |
| parcial | tcn36 | cin3-cout12 | INV_NBITS=21 | PASSOU | 15883 | 15923 | 10800 | 0 |  |  |
| frac | tcn36 | vmax | larguras novas | PASSOU | 631 | 671 | 288 | 0 |  |  |
| original | tcn36 | vmax | nucleo original | FALHOU | 631 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=623000 ch=0 row=0 col=0 got=3529765825 expected=24555 | 288/288 |
| wide | tcn36 | vmax | larguras do -wide | FALHOU | 631 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=623000 ch=0 row=0 col=0 got=-683953407081193493 expected=24555 | 256/288 |
| 1-bit | tcn36 | vmax | V_NBITS=21 | FALHOU | 631 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=657000 ch=0 row=11 col=0 got=2251799814214019 expected=30595 | 16/288 |
| 1-bit | tcn36 | vmax | WEIGHT_NBITS=18 | FALHOU | 631 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=623000 ch=0 row=0 col=0 got=-734869591540332667 expected=24555 | 127/288 |
| 1-bit | tcn36 | vmax | M_NBITS=25 | FALHOU | 631 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=657000 ch=0 row=11 col=0 got=2322168558417795 expected=30595 | 4/288 |
| 1-bit | tcn36 | vmax | INV_NBITS=21 | FALHOU | 631 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=623000 ch=0 row=0 col=0 got=-8213 expected=24555 | 156/288 |
| 1-bit | tcn36 | vmax | ACC_NBITS=16 | FALHOU | 631 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=623000 ch=0 row=4 col=0 got=-28558 expected=36978 | 48/288 |
| parcial | tcn36 | vmax | INV_NBITS=23 | PASSOU | 631 | 671 | 288 | 0 |  |  |
