Largura (bits, com sinal) que o pior caso exige em cada no, com |d| e |g| = maximos observados, contra NBITS; sem saturacao, o RTL dá wrap.
| nucleo | NBITS | V | W | produto | inversa | soma em 512 canais | nos acima de NBITS |
|---|---|---|---|---|---|---|---|
| conv2x2/tcn4 | 20 | 13 | 13 | 16 | 19 | 28 | S |
| conv3x3/ifn9 | 20 | 14 | 13 | 18 | 21 | 30 | Y, S |
| conv3x3/tcn9 | 20 | 16 | 13 | 19 | 25 | 34 | Y, S |
| conv4x4/bsc16 | 16 | 15 | 13 | 18 | 23 | 32 | M, Y, S |
| conv4x4/bsh16 | 16 | 15 | 13 | 18 | 23 | 32 | M, Y, S |
| conv4x4/bsl16 | 16 | 15 | 11 | 17 | 22 | 31 | M, Y, S |
| conv4x4/bsn16 | 16 | 15 | 13 | 18 | 23 | 32 | M, Y, S |
| conv4x4/bso16 | 16 | 15 | 15 | 20 | 25 | 34 | M, Y, S |
| conv4x4/bsp01 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsp02 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsp03 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsp05 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsp06 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsp07 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsp09 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsp10 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsp11 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsp12 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsp13 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsp14 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsp15 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsq06 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsq07 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsq12 | 20 | 15 | 11 | 17 | 22 | 31 | Y, S |
| conv4x4/bsq13 | 20 | 15 | 11 | 17 | 22 | 31 | Y, S |
| conv4x4/bsq14 | 20 | 15 | 13 | 19 | 24 | 33 | Y, S |
| conv4x4/bsq15 | 20 | 15 | 13 | 19 | 24 | 33 | Y, S |
| conv4x4/bsr16 | 16 | 15 | 13 | 18 | 23 | 32 | M, Y, S |
| conv4x4/bst16 | 16 | 15 | 13 | 18 | 23 | 32 | M, Y, S |
| conv4x4/bsv01 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsv02 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsv03 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsv04 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsv05 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsv06 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsv07 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsv08 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/bsv09 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv4x4/dcn16 | 16 | 11 | 11 | 13 | 16 | 25 | S |
| conv4x4/tcn16 | 16 | 18 | 11 | 20 | 28 | 37 | V, M, Y, S |
| conv4x4/trn16 | 16 | 13 | 15 | 18 | 21 | 30 | M, Y, S |
| conv4x4/tro16 | 16 | 13 | 15 | 18 | 21 | 30 | M, Y, S |
| conv4x4/tsl16 | 16 | 13 | 15 | 18 | 21 | 30 | M, Y, S |
| conv4x4/wpn16 | 16 | 15 | 13 | 18 | 23 | 32 | M, Y, S |
| conv6x6/bsn36 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |
| conv6x6/sfc36 | 20 | 16 | 11 | 18 | 25 | 34 | Y, S |
| conv6x6/tcn36 | 20 | 22 | 7 | 20 | 33 | 42 | V, Y, S |
| conv6x6/trn36 | 20 | 15 | 15 | 20 | 25 | 34 | Y, S |
| conv8x8/bsn64 | 20 | 15 | 13 | 18 | 23 | 32 | Y, S |

Maior |d| (codigos) que cabe em cada no, com |g| = maximo observado e 512 canais; minimo entre os nos = dominio de entrada que garante ausencia de wrap.
| nucleo | NBITS | d max observado | V | produto | inversa | soma | limite geral | cabe? |
|---|---|---|---|---|---|---|---|---|
| conv2x2/tcn4 | 20 | 811 | 131072 | 15326 | 1702 | 3 | 3 | NAO |
| conv3x3/ifn9 | 20 | 811 | 58254 | 3831 | 425 | 0 | 0 | NAO |
| conv3x3/tcn9 | 20 | 811 | 14563 | 1702 | 34 | 0 | 0 | NAO |
| conv4x4/bsc16 | 16 | 811 | 2048 | 239 | 9 | 0 | 0 | NAO |
| conv4x4/bsh16 | 16 | 811 | 2048 | 239 | 6 | 0 | 0 | NAO |
| conv4x4/bsl16 | 16 | 811 | 2048 | 538 | 14 | 0 | 0 | NAO |
| conv4x4/bsn16 | 16 | 811 | 2048 | 239 | 9 | 0 | 0 | NAO |
| conv4x4/bso16 | 16 | 811 | 2048 | 59 | 2 | 0 | 0 | NAO |
| conv4x4/bsp01 | 20 | 811 | 32768 | 3831 | 106 | 0 | 0 | NAO |
| conv4x4/bsp02 | 20 | 811 | 32768 | 3831 | 106 | 0 | 0 | NAO |
| conv4x4/bsp03 | 20 | 811 | 32768 | 3831 | 106 | 0 | 0 | NAO |
| conv4x4/bsp05 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsp06 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsp07 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsp09 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsp10 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsp11 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsp12 | 20 | 811 | 32768 | 3831 | 106 | 0 | 0 | NAO |
| conv4x4/bsp13 | 20 | 811 | 32768 | 3831 | 106 | 0 | 0 | NAO |
| conv4x4/bsp14 | 20 | 811 | 32768 | 3831 | 106 | 0 | 0 | NAO |
| conv4x4/bsp15 | 20 | 811 | 32768 | 3831 | 106 | 0 | 0 | NAO |
| conv4x4/bsq06 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsq07 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsq12 | 20 | 811 | 32768 | 8621 | 239 | 0 | 0 | NAO |
| conv4x4/bsq13 | 20 | 811 | 32768 | 8621 | 239 | 0 | 0 | NAO |
| conv4x4/bsq14 | 20 | 811 | 32768 | 2155 | 59 | 0 | 0 | NAO |
| conv4x4/bsq15 | 20 | 811 | 32768 | 2155 | 59 | 0 | 0 | NAO |
| conv4x4/bsr16 | 16 | 811 | 2048 | 239 | 9 | 0 | 0 | NAO |
| conv4x4/bst16 | 16 | 811 | 2048 | 239 | 9 | 0 | 0 | NAO |
| conv4x4/bsv01 | 20 | 811 | 32768 | 3831 | 106 | 0 | 0 | NAO |
| conv4x4/bsv02 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsv03 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsv04 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsv05 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsv06 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsv07 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsv08 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/bsv09 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv4x4/dcn16 | 16 | 811 | 32768 | 8621 | 957 | 1 | 1 | NAO |
| conv4x4/tcn16 | 16 | 811 | 327 | 86 | 0 | 0 | 0 | NAO |
| conv4x4/trn16 | 16 | 811 | 8192 | 239 | 26 | 0 | 0 | NAO |
| conv4x4/tro16 | 16 | 811 | 8192 | 239 | 26 | 0 | 0 | NAO |
| conv4x4/tsl16 | 16 | 811 | 8192 | 239 | 26 | 0 | 0 | NAO |
| conv4x4/wpn16 | 16 | 811 | 2048 | 239 | 9 | 0 | 0 | NAO |
| conv6x6/bsn36 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
| conv6x6/sfc36 | 20 | 811 | 14563 | 3831 | 31 | 0 | 0 | NAO |
| conv6x6/tcn36 | 20 | 811 | 209 | 882 | 0 | 0 | 0 | NAO |
| conv6x6/trn36 | 20 | 811 | 32768 | 957 | 38 | 0 | 0 | NAO |
| conv8x8/bsn64 | 20 | 811 | 32768 | 3831 | 153 | 0 | 0 | NAO |
