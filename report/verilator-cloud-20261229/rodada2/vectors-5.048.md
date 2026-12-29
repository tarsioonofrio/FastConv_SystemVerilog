# Vetores dirigidos (gerado por vectors.py)

Verilator: Verilator 5.048 2026-04-26 rev vUNKNOWN-built20261229
Simulacoes: 64, PASSOU: 64
Controles negativos detectados: 16 de 16 nucleos
Mutantes nao distinguidos por nenhum vetor: nenhum

## Contadores por nucleo (soma dos 4 conjuntos)

| nucleo | d=-32768 | d=32767 | empate_peso_neg | empate_peso_pos | empate_produto_neg | empate_produto_pos | estouro_acumulador | estouro_entrada | estouro_inversa | estouro_peso | estouro_produto | g=-32768 | g=32767 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| bsn36 | 1747 | 1722 | 14192 | 15553 | 7951 | 7834 | 58740 | 42436 | 265740 | 2232 | 910966 | 870 | 861 |
| trn36 | 1859 | 1834 | 0 | 0 | 8383 | 8315 | 57819 | 52043 | 211419 | 27874 | 731310 | 736 | 727 |
| sfc36 | 2131 | 2106 | 2704 | 2436 | 6068 | 6128 | 93765 | 49761 | 578312 | 0 | 544640 | 862 | 853 |
| bsn64 | 2832 | 2779 | 19916 | 21608 | 12826 | 12573 | 105445 | 74235 | 503479 | 2148 | 1469826 | 940 | 896 |
| bsl16 rowconst m7 | 1027 | 1033 | 2681 | 2980 | 3144 | 3251 | 25191 | 21430 | 129179 | 0 | 356696 | 901 | 877 |
| bsl16 rowconst m14 | 1027 | 1033 | 2681 | 2980 | 3144 | 3251 | 25191 | 21430 | 129179 | 0 | 356696 | 901 | 877 |
| bsl16 rowconst m28 | 1027 | 1033 | 2681 | 2980 | 3144 | 3251 | 25191 | 21430 | 129179 | 0 | 356696 | 901 | 877 |
| bsl16 subexpression m7 | 1027 | 1033 | 2681 | 2980 | 3144 | 3251 | 25191 | 21430 | 129179 | 0 | 356696 | 901 | 877 |
| bsl16 subexpression m14 | 1027 | 1033 | 2681 | 2980 | 3144 | 3251 | 25191 | 21430 | 129179 | 0 | 356696 | 901 | 877 |
| bsl16 subexpression m28 | 1027 | 1033 | 2681 | 2980 | 3144 | 3251 | 25191 | 21430 | 129179 | 0 | 356696 | 901 | 877 |
| bsl16 cset m7 | 1027 | 1033 | 2681 | 2980 | 3144 | 3251 | 25191 | 21430 | 129179 | 0 | 356696 | 901 | 877 |
| bsl16 cset-boothd m7 | 1027 | 1033 | 2681 | 2980 | 3144 | 3251 | 25191 | 21430 | 129179 | 0 | 356696 | 901 | 877 |
| bsl16 cset-boothdse m7 | 1027 | 1033 | 2681 | 2980 | 3144 | 3251 | 25191 | 21430 | 129179 | 0 | 356696 | 901 | 877 |
| tsl16 m8 | 851 | 857 | 0 | 0 | 4497 | 4334 | 25266 | 14038 | 84416 | 14402 | 399106 | 721 | 697 |
| tsl16 m16 | 851 | 857 | 0 | 0 | 4497 | 4334 | 25266 | 14038 | 84416 | 14402 | 399106 | 721 | 697 |
| tsl16 m32 | 851 | 857 | 0 | 0 | 4497 | 4334 | 25266 | 14038 | 84416 | 14402 | 399106 | 721 | 697 |

## Palavras da saida em que cada modelo mutante difere do RTL (soma dos 4 conjuntos)

| nucleo | w_floor | w_empate_pos_abaixo | w_empate_neg_abaixo | p_floor | p_empate_pos_abaixo | p_empate_neg_abaixo | sat_peso | sat_entrada | sat_produto | sat_inversa | sat_acumulador |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| bsn36 | 35742 | 33438 | 32287 | 33291 | 12826 | 12954 | 19371 | 27542 | 27497 | 16061 | 15541 |
| trn36 | inalcancavel | inalcancavel | inalcancavel | 35538 | 14130 | 13816 | 27144 | 27387 | 27538 | 15895 | 15459 |
| sfc36 | 34842 | 29793 | 30458 | 36317 | 22478 | 22533 | inalcancavel | 27648 | 25909 | 25752 | 24744 |
| bsn64 | 63554 | 57892 | 56493 | 57149 | 24503 | 24442 | 27249 | 48611 | 48921 | 28672 | 27762 |
| bsl16 rowconst m7 | 15829 | 13983 | 13461 | 13904 | 6262 | 6379 | inalcancavel | 12261 | 12117 | 7168 | 6883 |
| bsl16 rowconst m14 | 15829 | 13983 | 13461 | 13904 | 6262 | 6379 | inalcancavel | 12261 | 12117 | 7168 | 6883 |
| bsl16 rowconst m28 | 15829 | 13983 | 13461 | 13904 | 6262 | 6379 | inalcancavel | 12261 | 12117 | 7168 | 6883 |
| bsl16 subexpression m7 | 15829 | 13983 | 13461 | 13904 | 6262 | 6379 | inalcancavel | 12261 | 12117 | 7168 | 6883 |
| bsl16 subexpression m14 | 15829 | 13983 | 13461 | 13904 | 6262 | 6379 | inalcancavel | 12261 | 12117 | 7168 | 6883 |
| bsl16 subexpression m28 | 15829 | 13983 | 13461 | 13904 | 6262 | 6379 | inalcancavel | 12261 | 12117 | 7168 | 6883 |
| bsl16 cset m7 | 15829 | 13983 | 13461 | 13904 | 6262 | 6379 | inalcancavel | 12261 | 12117 | 7168 | 6883 |
| bsl16 cset-boothd m7 | 15829 | 13983 | 13461 | 13904 | 6262 | 6379 | inalcancavel | 12261 | 12117 | 7168 | 6883 |
| bsl16 cset-boothdse m7 | 15829 | 13983 | 13461 | 13904 | 6262 | 6379 | inalcancavel | 12261 | 12117 | 7168 | 6883 |
| tsl16 m8 | inalcancavel | inalcancavel | inalcancavel | 15945 | 5358 | 5385 | 11853 | 12041 | 12236 | 6902 | 6793 |
| tsl16 m16 | inalcancavel | inalcancavel | inalcancavel | 15945 | 5358 | 5385 | 11853 | 12041 | 12236 | 6902 | 6793 |
| tsl16 m32 | inalcancavel | inalcancavel | inalcancavel | 15945 | 5358 | 5385 | 11853 | 12041 | 12236 | 6902 | 6793 |

## Limite exato do peso transformado antes da volta (intervalo int16: -32768 a 32767)

| algoritmo | escala | minimo | maximo | estouro_peso |
| --- | --- | --- | --- | --- |
| bsn36 | 16 | -73728 | 73727 | alcancavel (ocorreu) |
| trn36 | 1 | -294908 | 294908 | alcancavel (ocorreu) |
| sfc36 | 36 | -32768 | 32767 | inalcancavel |
| bsn64 | 16 | -73727 | 73727 | alcancavel (ocorreu) |
| bsl16 | 16 | -32768 | 32767 | inalcancavel |
| tsl16 | 1 | -294912 | 294903 | alcancavel (ocorreu) |

## Simulacoes

| nucleo | vetores | status | compared | diffs | cycles | warnings | detail |
| --- | --- | --- | --- | --- | --- | --- | --- |
| bsn36 | empates | PASSOU | 9216 | 0 | 85551 | 16 |  |
| bsn36 | extremos | PASSOU | 9216 | 0 | 85551 | 16 |  |
| bsn36 | uniforme | PASSOU | 9216 | 0 | 85551 | 16 |  |
| bsn36 | construido | PASSOU | 9216 | 0 | 85551 | 16 |  |
| trn36 | empates | PASSOU | 9216 | 0 | 85551 | 16 |  |
| trn36 | extremos | PASSOU | 9216 | 0 | 85551 | 16 |  |
| trn36 | uniforme | PASSOU | 9216 | 0 | 85551 | 16 |  |
| trn36 | construido | PASSOU | 9216 | 0 | 85551 | 16 |  |
| sfc36 | empates | PASSOU | 9216 | 0 | 81455 | 19 |  |
| sfc36 | extremos | PASSOU | 9216 | 0 | 81455 | 19 |  |
| sfc36 | uniforme | PASSOU | 9216 | 0 | 81455 | 19 |  |
| sfc36 | construido | PASSOU | 9216 | 0 | 81455 | 19 |  |
| bsn64 | empates | PASSOU | 16384 | 0 | 106033 | 17 |  |
| bsn64 | extremos | PASSOU | 16384 | 0 | 106033 | 17 |  |
| bsn64 | uniforme | PASSOU | 16384 | 0 | 106033 | 17 |  |
| bsn64 | construido | PASSOU | 16384 | 0 | 106033 | 17 |  |
| bsl16 rowconst m7 | empates | PASSOU | 4096 | 0 | 60973 | 22 |  |
| bsl16 rowconst m7 | extremos | PASSOU | 4096 | 0 | 60973 | 22 |  |
| bsl16 rowconst m7 | uniforme | PASSOU | 4096 | 0 | 60973 | 22 |  |
| bsl16 rowconst m7 | construido | PASSOU | 4096 | 0 | 60973 | 22 |  |
| bsl16 rowconst m14 | empates | PASSOU | 4096 | 0 | 48685 | 22 |  |
| bsl16 rowconst m14 | extremos | PASSOU | 4096 | 0 | 48685 | 22 |  |
| bsl16 rowconst m14 | uniforme | PASSOU | 4096 | 0 | 48685 | 22 |  |
| bsl16 rowconst m14 | construido | PASSOU | 4096 | 0 | 48685 | 22 |  |
| bsl16 rowconst m28 | empates | PASSOU | 4096 | 0 | 40493 | 22 |  |
| bsl16 rowconst m28 | extremos | PASSOU | 4096 | 0 | 40493 | 22 |  |
| bsl16 rowconst m28 | uniforme | PASSOU | 4096 | 0 | 40493 | 22 |  |
| bsl16 rowconst m28 | construido | PASSOU | 4096 | 0 | 40493 | 22 |  |
| bsl16 subexpression m7 | empates | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 subexpression m7 | extremos | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 subexpression m7 | uniforme | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 subexpression m7 | construido | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 subexpression m14 | empates | PASSOU | 4096 | 0 | 48685 | 19 |  |
| bsl16 subexpression m14 | extremos | PASSOU | 4096 | 0 | 48685 | 19 |  |
| bsl16 subexpression m14 | uniforme | PASSOU | 4096 | 0 | 48685 | 19 |  |
| bsl16 subexpression m14 | construido | PASSOU | 4096 | 0 | 48685 | 19 |  |
| bsl16 subexpression m28 | empates | PASSOU | 4096 | 0 | 40493 | 19 |  |
| bsl16 subexpression m28 | extremos | PASSOU | 4096 | 0 | 40493 | 19 |  |
| bsl16 subexpression m28 | uniforme | PASSOU | 4096 | 0 | 40493 | 19 |  |
| bsl16 subexpression m28 | construido | PASSOU | 4096 | 0 | 40493 | 19 |  |
| bsl16 cset m7 | empates | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 cset m7 | extremos | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 cset m7 | uniforme | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 cset m7 | construido | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 cset-boothd m7 | empates | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 cset-boothd m7 | extremos | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 cset-boothd m7 | uniforme | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 cset-boothd m7 | construido | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 cset-boothdse m7 | empates | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 cset-boothdse m7 | extremos | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 cset-boothdse m7 | uniforme | PASSOU | 4096 | 0 | 60973 | 19 |  |
| bsl16 cset-boothdse m7 | construido | PASSOU | 4096 | 0 | 60973 | 19 |  |
| tsl16 m8 | empates | PASSOU | 4096 | 0 | 65069 | 19 |  |
| tsl16 m8 | extremos | PASSOU | 4096 | 0 | 65069 | 19 |  |
| tsl16 m8 | uniforme | PASSOU | 4096 | 0 | 65069 | 19 |  |
| tsl16 m8 | construido | PASSOU | 4096 | 0 | 65069 | 19 |  |
| tsl16 m16 | empates | PASSOU | 4096 | 0 | 48685 | 19 |  |
| tsl16 m16 | extremos | PASSOU | 4096 | 0 | 48685 | 19 |  |
| tsl16 m16 | uniforme | PASSOU | 4096 | 0 | 48685 | 19 |  |
| tsl16 m16 | construido | PASSOU | 4096 | 0 | 48685 | 19 |  |
| tsl16 m32 | empates | PASSOU | 4096 | 0 | 40493 | 19 |  |
| tsl16 m32 | extremos | PASSOU | 4096 | 0 | 40493 | 19 |  |
| tsl16 m32 | uniforme | PASSOU | 4096 | 0 | 40493 | 19 |  |
| tsl16 m32 | construido | PASSOU | 4096 | 0 | 40493 | 19 |  |
