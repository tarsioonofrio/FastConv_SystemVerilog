# Simulação RTL com Verilator dos núcleos de convolução rápida (2026-12-29)

## Pergunta

A simulação RTL de cada configuração reproduz, bit a bit, a saída de referência `s.txt` versionada em
`rtl/*/data/*/sim/`? Até aqui só o golden em software e o lint tinham passado.

## Resultado

| Verilator | Passou | Falhou | Não suportado | Tabela |
| --- | ---: | ---: | ---: | --- |
| 5.048 | 75 | 0 | 0 | [`results-5.048.md`](results-5.048.md) |
| 5.020 | 74 | 0 | 1 (`bsn64`) | [`results-5.020.md`](results-5.020.md) |

As 75 configurações:

- 39 configurações novas: 35 do `bsl16` (16 rowconst e 19 subexpression, estas incluindo as 3 `cset*`), de
  `rtl/conv4x4/data/bsl16/configs.txt`, e `bsn36`, `trn36`, `sfc36`, `bsn64`, de `rtl/conv6x6/configs.txt`;
- 18 configurações do `conv2x2` `tcn4` sem subexpression (`rtl/conv2x2/synthesis/conv-tcn4-*-round-column-*`);
- as mesmas 18 com o núcleo `...-subexpression-round-column.sv`. Esse núcleo não tem configuração de síntese
  própria, então o script troca só o arquivo do RTL no `list-file.txt` (marcadas "(derivada)").

No 5.048 são 816.400 palavras comparadas, de 18 datasets distintos, com 0 diferenças. Nas 74 configurações que
simulam nas duas versões, a contagem de ciclos (`cycles_to_end`) é idêntica.

Única falha de suporte, no 5.020:

    %Error-BLKLOOPINIT: rtl/conv8x8/conv-bsn64-...-trunc-column.sv:610:21: Unsupported: Delayed assignment to
    array inside for loops (non-delayed is ok - see docs)

É limitação dessa versão: o mesmo RTL, sem alteração, compila e passa no 5.048. Não há indício de bug no RTL.

## Como uma configuração é julgada

Ela só passa se as duas verificações passarem:

1. o testbench original imprime `simulation passed` (ele compara com o `const_feat_out` do `pack_data.sv`);
2. a memória de saída do testbench, gravada ao final por `output_dump.sv`, é igual ao `s.txt` do mesmo dataset,
   com número de palavras comparadas maior que zero (coluna `compared`).

`status`: `PASSOU`, `FALHOU` (`detail` traz a primeira diferença), `NAO_SUPORTADO` (`detail` traz a mensagem),
`ERRO_BUILD` ou `ERRO`.

**Ordem do `s.txt`:** ele está em (canal, **coluna, linha**), enquanto o `const_feat_out` e a memória do
testbench estão em (canal, linha, coluna). Ou seja, o `s.txt` é a transposta, por canal. A relação foi conferida
em 20 datasets (9 do `tcn4`, 7 do `bsl16` e um de cada de `bsn36`, `trn36`, `sfc36` e `bsn64`). A primeira
versão da comparação supunha (linha, coluna) e acusou diferença; o erro era da comparação, não do RTL.

## Controles negativos

`run.py --negative` usa uma configuração de cada uma das 8 famílias:

- uma cópia do `s.txt` com a última palavra somada de 1 tem de ser acusada como exatamente 1 diferença;
- uma cópia do `pack_data.sv` com a primeira palavra do `const_feat_out` somada de 1, recompilada, tem de fazer
  o testbench falhar com `ERROR COLUMN WRITE GOLDEN`.

No 5.048 os dois controles foram detectados nas 8 famílias ([`negative-5.048.md`](negative-5.048.md)). No 5.020
foram detectados em 7; o `bsn64` não compila e por isso não foi executado
([`negative-5.020.md`](negative-5.020.md)).

## Adaptações para o Verilator

Nenhum arquivo original de RTL, testbench ou configuração foi alterado. A única adição é `output_dump.sv`, ligado
ao testbench por `bind`, que grava a memória de saída. Arquivos, defines, parâmetros `-G` e `NBITS` seguem a mesma
receita de `scripts/sim-config.sh`. O `sim/args.txt` das configurações é do fluxo de portas (Xcelium com SDF) e
não é usado aqui; o `-define ASIC_CAPTURE_SHM` é descartado. O script também confere se `NBITS`, número de canais,
tamanho do mapa e `NUM_MULT` do `top-parameters.txt` batem com o `pack_data.sv` e os defines.

## Ambiente e comandos

- Commit do RTL, testbenches e configurações: `0eb2bb10d2eccfcb76709cee7e3f907c84a0ae60`.
- Ubuntu 24.04.5, g++ 13.3.0, Python 3.13.18, 4 CPUs.
- Verilator 5.020 (`5.020-1`, pacote do Ubuntu 24.04).
- Verilator 5.048, compilado do código-fonte do pacote Debian/Ubuntu (o repositório usa a 5.052, que não foi
  testada aqui).

Instalação (como root, a partir de um diretório vazio fora do repositório):

```bash
apt-get update && apt-get install -y verilator                       # 5.020
apt-get install -y autoconf flex bison libfl-dev help2man zlib1g-dev
curl -O http://archive.ubuntu.com/ubuntu/pool/universe/v/verilator/verilator_5.048.orig.tar.gz
sha256sum verilator_5.048.orig.tar.gz   # conferido aqui pelo SHA-512 do índice Sources da release "stonking"
tar xzf verilator_5.048.orig.tar.gz && cd verilator-5.048
autoconf && ./configure --prefix="$HOME/verilator-5.048-inst" && make -j4 && make install
```

Campanha, na raiz do repositório (o script usa o `verilator` do `PATH`):

```bash
# 5.020
python3 report/verilator-cloud-20261229/run.py
python3 report/verilator-cloud-20261229/run.py --negative
# 5.048
PATH="$HOME/verilator-5.048-inst/bin:$PATH" python3 report/verilator-cloud-20261229/run.py
PATH="$HOME/verilator-5.048-inst/bin:$PATH" python3 report/verilator-cloud-20261229/run.py --negative
```

Opções: `--only REGEX` (subconjunto), `--jobs N` (padrão 4), `--work DIR` (build, logs e a linha de comando exata
de cada configuração em `command.txt`; padrão `$TMPDIR/fastconv-verilator`, nada é versionado). A campanha leva
poucos minutos em 4 CPUs.

## O que não foi coberto

- Simulação de portas com SDF, síntese e potência (não há ferramentas Cadence aqui).
- Um único dataset por configuração, o do `list-file.txt`. Não há estímulo aleatório, variação de latência de
  memória nem reinício no meio do processamento.
- O golden não foi revalidado aqui contra `d.txt`/`g.txt` (`rtl/conv6x6/valida.py` não foi executado): a
  conferência é RTL contra a referência versionada.
- Núcleos e configurações fora da lista acima (outras identidades do `conv4x4`, `conv3x3`, `contrib/`, as
  variantes `trunc-column` e `pretransformed` do `conv2x2`). As variantes `cse`, `auto` e `auto2` do `bsl16` não
  foram geradas no repositório.
- Os controles negativos são por família, não por configuração.
- FPGA e Verilator 5.052.

## Rodada 2

Round-column 6x6/8x8, `tsl16` e vetores dirigidos: [`rodada2/README.md`](rodada2/README.md).
