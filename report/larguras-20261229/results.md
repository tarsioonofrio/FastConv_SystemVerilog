# Resultados (gerado por run.py)

Verilator 5.048 2026-04-26 rev vUNKNOWN-built20261229

| grupo | nucleo | carga | variante | status | ciclos_job | cycles_to_end | comparadas | diferencas | detalhe | palavras_erradas |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| wide | tcn16 | l10c1-s32 | larguras novas | PASSOU | 218629 | 218669 | 14400 | 0 |  |  |
| antigas | tcn16 | l10c1-s32 | V=M=ACC antigas | FALHOU | 218629 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=25923000 ch=0 row=24 col=0 got=-3446 expected=-1546 | 256/14400 |
| original | tcn16 | l10c1-s32 | nucleo original | FALHOU | 218629 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=25923000 ch=0 row=24 col=0 got=-3446 expected=-1546 | 256/14400 |
| wide | tcn16 | l10c1-s42 | larguras novas | PASSOU | 339461 | 339501 | 25600 | 0 |  |  |
| antigas | tcn16 | l10c1-s42 | V=M=ACC antigas | FALHOU | 339461 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=42247000 ch=0 row=32 col=32 got=396041125 expected=-3183 | 256/25600 |
| original | tcn16 | l10c1-s42 | nucleo original | FALHOU | 339461 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=42247000 ch=0 row=32 col=32 got=396041125 expected=-3183 | 256/25600 |
| wide | tcn16 | l21c1-s22 | larguras novas | PASSOU | 87301 | 87341 | 6400 | 0 |  |  |
| antigas | tcn16 | l21c1-s22 | V=M=ACC antigas | PASSOU | 87301 | 87341 | 6400 | 0 |  |  |
| original | tcn16 | l21c1-s22 | nucleo original | PASSOU | 87301 | 87341 | 6400 | 0 |  |  |
| wide | tcn16 | l31c1-s12 | larguras novas | PASSOU | 33029 | 33069 | 1600 | 0 |  |  |
| antigas | tcn16 | l31c1-s12 | V=M=ACC antigas | PASSOU | 33029 | 33069 | 1600 | 0 |  |  |
| original | tcn16 | l31c1-s12 | nucleo original | PASSOU | 33029 | 33069 | 1600 | 0 |  |  |
| wide | tcn16 | l41c1-s7 | larguras novas | PASSOU | 15877 | 15917 | 400 | 0 |  |  |
| antigas | tcn16 | l41c1-s7 | V=M=ACC antigas | PASSOU | 15877 | 15917 | 400 | 0 |  |  |
| original | tcn16 | l41c1-s7 | nucleo original | PASSOU | 15877 | 15917 | 400 | 0 |  |  |
| wide | tcn16 | cin3-cout12 | larguras novas | PASSOU | 30749 | 30789 | 10800 | 0 |  |  |
| antigas | tcn16 | cin3-cout12 | V=M=ACC antigas | FALHOU | 30749 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=3621000 ch=0 row=11 col=3 got=-24834 expected=510 | 12/10800 |
| original | tcn16 | cin3-cout12 | nucleo original | FALHOU | 30749 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=3621000 ch=0 row=11 col=3 got=-24834 expected=510 | 12/10800 |
| wide | tcn16 | vmax | larguras novas | PASSOU | 501 | 541 | 128 | 0 |  |  |
| antigas | tcn16 | vmax | V=M=ACC antigas | FALHOU | 501 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=519000 ch=0 row=0 col=0 got=-22825 expected=18495 | 128/128 |
| antigas | tcn16 | vmax | so V antiga | FALHOU | 501 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=519000 ch=0 row=0 col=0 got=8619483967039191 expected=18495 | 128/128 |
| antigas | tcn16 | cin3-cout12 | so V antiga | FALHOU | 30749 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=3621000 ch=0 row=11 col=3 got=-24834 expected=510 | 12/10800 |
| identidade | tcn16 | sim-032-3-12-normal-trunc-frac6-round-nbits16 | -wide, larguras antigas | PASSOU | 30749 | 30789 | 10800 | 0 |  |  |
| identidade | tcn16 | sim-032-16-16-l10c1-trunc-frac6-extra0-round-nbits16 | -wide, larguras antigas | PASSOU | 218629 | 218669 | 14400 | 0 |  |  |
| wide | tcn36 | l10c1-s32 | larguras novas | PASSOU | 112903 | 112943 | 14400 | 0 |  |  |
| antigas | tcn36 | l10c1-s32 | V=M=ACC antigas | FALHOU | 112903 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=13453000 ch=0 row=17 col=0 got=1074180764 expected=-609636 | 407/14400 |
| original | tcn36 | l10c1-s32 | nucleo original | FALHOU | 112903 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=13453000 ch=0 row=17 col=0 got=1074180764 expected=-609636 | 407/14400 |
| wide | tcn36 | l10c1-s42 | larguras novas | PASSOU | 218375 | 218415 | 25600 | 0 |  |  |
| antigas | tcn36 | l10c1-s42 | V=M=ACC antigas | FALHOU | 218375 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=25915000 ch=0 row=30 col=0 got=163957076 expected=-669356 | 593/25600 |
| original | tcn36 | l10c1-s42 | nucleo original | FALHOU | 218375 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=25915000 ch=0 row=30 col=0 got=163957076 expected=-669356 | 593/25600 |
| wide | tcn36 | l21c1-s22 | larguras novas | PASSOU | 73223 | 73263 | 6400 | 0 |  |  |
| antigas | tcn36 | l21c1-s22 | V=M=ACC antigas | FALHOU | 73223 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=8735000 ch=0 row=0 col=0 got=1219805649 expected=-736815 | 332/6400 |
| original | tcn36 | l21c1-s22 | nucleo original | FALHOU | 73223 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=8735000 ch=0 row=0 col=0 got=1219805649 expected=-736815 | 332/6400 |
| wide | tcn36 | l31c1-s12 | larguras novas | PASSOU | 19975 | 20015 | 1600 | 0 |  |  |
| antigas | tcn36 | l31c1-s12 | V=M=ACC antigas | FALHOU | 19975 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=2495000 ch=0 row=5 col=0 got=435881 expected=1484457 | 82/1600 |
| original | tcn36 | l31c1-s12 | nucleo original | FALHOU | 19975 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=2495000 ch=0 row=5 col=0 got=435881 expected=1484457 | 82/1600 |
| wide | tcn36 | l41c1-s7 | larguras novas | PASSOU | 6407 | 6447 | 400 | 0 |  |  |
| antigas | tcn36 | l41c1-s7 | V=M=ACC antigas | FALHOU | 6407 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=905000 ch=0 row=0 col=0 got=717699507 expected=-575053 | 18/400 |
| original | tcn36 | l41c1-s7 | nucleo original | FALHOU | 6407 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=905000 ch=0 row=0 col=0 got=717699507 expected=-575053 | 18/400 |
| wide | tcn36 | cin3-cout12 | larguras novas | PASSOU | 15883 | 15923 | 10800 | 0 |  |  |
| antigas | tcn36 | cin3-cout12 | V=M=ACC antigas | FALHOU | 15883 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=1919000 ch=0 row=5 col=0 got=3758126727 expected=-1018233 | 1157/10800 |
| original | tcn36 | cin3-cout12 | nucleo original | FALHOU | 15883 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=1919000 ch=0 row=5 col=0 got=3758126727 expected=-1018233 | 1157/10800 |
| wide | tcn36 | vmax | larguras novas | PASSOU | 631 | 671 | 288 | 0 |  |  |
| antigas | tcn36 | vmax | V=M=ACC antigas | FALHOU | 631 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=623000 ch=0 row=0 col=0 got=3529765825 expected=279489 | 288/288 |
| antigas | tcn36 | vmax | so V antiga | FALHOU | 631 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=623000 ch=0 row=0 col=0 got=-2579269560808770623 expected=279489 | 288/288 |
| antigas | tcn36 | cin3-cout12 | so V antiga | FALHOU | 15883 |  | 0 |  | ERROR COLUMN WRITE GOLDEN: time=2021000 ch=0 row=23 col=0 got=3236962232942009 expected=826809 | 373/10800 |
| identidade | tcn36 | sim-032-3-12-normal-trunc-nbits20 | -wide, larguras antigas | PASSOU | 15883 | 15923 | 10800 | 0 |  |  |
