"""Gera as variantes de multiplicador do trn16g (2026-12-10) a partir do RTL do trn16 subexpression.

Todas calculam a mesma função de MultipWideWeight (rtl/multip/multip.sv): produto com sinal truncado a NBITS + QUANT
bits, mais o arredondamento 2^(QUANT−1), e os bits [NBITS+QUANT−1 : QUANT]. Só muda a estrutura:

- boothd:  Booth radix-4 como em `booth`, mas codificando o dado (feature) em vez do peso.
- boothse: Booth radix-4 sobre o peso com linhas estreitas (17 bits: o produto parcial em XOR com o sinal, o bit de
           sinal invertido e uma constante única que absorve as extensões de sinal e o arredondamento); a soma das
           linhas fica para o Genus (árvore CSA dele).
- boothdse: como o boothse, mas codificando o dado (o peso é o multiplicando).
- dadda:   as mesmas linhas do boothse, reduzidas por uma árvore Dadda escrita aqui (somadores completos e meios
           somadores explícitos) até duas linhas; o somador final fica para o Genus.

O gerador avalia em Python a mesma netlist que escreve (linhas, árvore e soma final) contra a fórmula de referência,
em todos os casos de borda e em 200.000 pares aleatórios, antes de escrever os arquivos.

Uso (da raiz do repositório): python3 rtl/conv4x4/data/trn16g/gen_variantes.py
"""
import random
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[4]
BASE = RAIZ / "rtl" / "conv4x4" / "conv-trn16-i60-h17-t16-o16-m08-stream16-prefetch24-rowconst8-subexpression-round-column.sv"
NB, WB, Q, ROUND = 16, 16, 8, 1  # a config da carga real (top-parameters.txt: NBITS=16, WEIGHT_FRAC_BITS=0, ROUND=1)
PW = NB + Q
ND = (WB + 1) // 2


def ref(f, w):
    f = f - (1 << NB) if f >> (NB - 1) else f
    w = w - (1 << WB) if w >> (WB - 1) else w
    p = (f * w + (1 << (Q - 1)) * ROUND) & ((1 << PW) - 1)
    return p >> Q


# ----------------------------------------------------------------------------------------------------------------
# linhas estreitas: lista de bits por coluna. Cada bit é ("x", i, k) = bit k de x_i = M_i ^ {17{neg_i}},
# ("nx", i) = ~bit 16 de x_i, ("neg", i) ou ("c", 1) (constante 1).
# ----------------------------------------------------------------------------------------------------------------
def colunas():
    cols = [[] for _ in range(PW)]
    const = (1 << (Q - 1)) * ROUND
    for i in range(ND):
        for k in range(17):
            pos = 2 * i + k
            if pos < PW:
                cols[pos].append(("x", i, k) if k < 16 else ("nx", i))
        if 2 * i + 16 < PW:
            const -= 1 << (2 * i + 16)
        cols[2 * i].append(("neg", i))
    const &= (1 << PW) - 1
    for pos in range(PW):
        if const >> pos & 1:
            cols[pos].append(("c", 1))
    return cols


def booth_digits(w):
    """(neg, um, dois) por dígito, a partir do peso como inteiro sem sinal de WB bits."""
    we = (w << 1)
    if w >> (WB - 1):
        we |= ((1 << (2 * ND + 1)) - 1) & ~((1 << (WB + 1)) - 1)
    out = []
    for i in range(ND):
        c = (we >> (2 * i)) & 7
        b2, b1, b0 = c >> 2, (c >> 1) & 1, c & 1
        out.append((b2 & (1 - (b1 & b0)), b1 ^ b0, int(c in (3, 4))))
    return out


def xrows(f, w):
    fs = f - (1 << NB) if f >> (NB - 1) else f
    rows = []
    for neg, um, dois in booth_digits(w):
        m = (fs if um else (2 * fs if dois else 0)) & 0x1FFFF
        rows.append((m ^ (0x1FFFF if neg else 0), neg))
    return rows


def valor(bit, xr):
    t = bit[0]
    if t == "x":
        return xr[bit[1]][0] >> bit[2] & 1
    if t == "nx":
        return 1 - (xr[bit[1]][0] >> 16 & 1)
    if t == "neg":
        return xr[bit[1]][1]
    return 1


def dadda(cols):
    """Árvore Dadda: devolve (lista de células, duas linhas finais). Célula: (tipo, entradas, saída soma, saída vai-um)."""
    alturas = [2]
    while alturas[-1] < max(len(c) for c in cols):
        alturas.append(alturas[-1] * 3 // 2)
    cols = [list(c) for c in cols]
    cel, n = [], 0
    for d in reversed(alturas[:-1]):
        novas = [[] for _ in range(PW)]
        for pos in range(PW):
            c = cols[pos] + novas[pos]
            novas[pos] = []
            while len(c) > d:
                excesso = len(c) - d
                s, co = ("t", n), ("t", n + 1)
                n += 2
                if excesso >= 2 and len(c) >= 3:
                    ent, c = c[:3], c[3:]
                    cel.append(("fa", ent, s, co))
                else:
                    ent, c = c[:2], c[2:]
                    cel.append(("ha", ent, s, co))
                c.append(s)
                if pos + 1 < PW:
                    novas[pos + 1].append(co)
            cols[pos] = c
        for pos in range(PW):
            cols[pos] += novas[pos]
    assert all(len(c) <= 2 for c in cols)
    return cel, cols


def avalia_dadda(cel, finais, xr):
    v = {}

    def g(b):
        return v[b] if b[0] == "t" else valor(b, xr)
    for tipo, ent, s, co in cel:
        a = [g(b) for b in ent]
        if tipo == "fa":
            v[s], v[co] = a[0] ^ a[1] ^ a[2], (a[0] & a[1]) | (a[0] & a[2]) | (a[1] & a[2])
        else:
            v[s], v[co] = a[0] ^ a[1], a[0] & a[1]
    soma = 0
    for pos, c in enumerate(finais):
        for b in c:
            soma += g(b) << pos
    return (soma & ((1 << PW) - 1)) >> Q


def confere(cols, cel, finais):
    casos = [(f, w) for f in (0, 1, 0x7FFF, 0x8000, 0xFFFF, 0x1234) for w in (0, 1, 0x7FFF, 0x8000, 0xFFFF, 0xABCD)]
    rng = random.Random(0)
    casos += [(rng.getrandbits(NB), rng.getrandbits(WB)) for _ in range(200000)]
    for f, w in casos:
        xr = xrows(f, w)
        s = sum(valor(b, xr) << pos for pos, c in enumerate(cols) for b in c)
        assert (s & ((1 << PW) - 1)) >> Q == ref(f, w), ("linhas", f, w)
        assert avalia_dadda(cel, finais, xr) == ref(f, w), ("dadda", f, w)
        xd = xrows(w, f)  # boothdse: dígitos do dado, multiplicando = peso
        s = sum(valor(b, xd) << pos for pos, c in enumerate(cols) for b in c)
        assert (s & ((1 << PW) - 1)) >> Q == ref(f, w), ("linhas, dado", f, w)
    return len(casos)


# ----------------------------------------------------------------------------------------------------------------
# SystemVerilog
# ----------------------------------------------------------------------------------------------------------------
CAB = """module {nome} #(
    parameter int QUANT = 8,
    parameter int NBITS = 20,
    parameter int WEIGHT_NBITS = NBITS,
    parameter bit ROUND = 1'b0
) (
    input logic [NBITS-1:0] feature,
    input logic [WEIGHT_NBITS-1:0] weight,
    output logic signed [NBITS-1:0] product
);
  timeunit 1ns;
  timeprecision 1ps;
  // Gerado por rtl/conv4x4/data/trn16g/gen_variantes.py para NBITS = {nb}, WEIGHT_NBITS = {wb}, QUANT = {q},
  // ROUND = {r} (as larguras abaixo são fixas; outros parâmetros não são suportados).
"""

LINHAS = """  // Booth radix-4 sobre o peso: x_i = M_i ^ {{17{{neg_i}}}}, M_i = 0, F ou 2F (17 bits).
  logic [2*{nd}:0] w_ext;
  logic signed [16:0] f17;
  logic [16:0] x [{nd}-1:0];
  logic [{nd}-1:0] neg;
  assign w_ext = (2*{nd} + 1)'($signed({{weight, 1'b0}}));
  assign f17 = 17'($signed(feature));
  for (genvar i = 0; i < {nd}; i++) begin: BOOTH_ROW
    logic [2:0] code;
    logic [16:0] m;
    assign code = w_ext[2*i+2 -: 3];
    assign neg[i] = code[2] & ~(code[1] & code[0]);
    always_comb begin
      unique case (code)
        3'b001, 3'b010, 3'b101, 3'b110: m = f17;
        3'b011, 3'b100:                 m = {{f17[15:0], 1'b0}};
        default:                        m = '0;
      endcase
    end
    assign x[i] = m ^ {{17{{neg[i]}}}};
  end
"""


def bit_sv(b):
    t = b[0]
    if t == "x":
        return f"x[{b[1]}][{b[2]}]"
    if t == "nx":
        return f"~x[{b[1]}][16]"
    if t == "neg":
        return f"neg[{b[1]}]"
    if t == "t":
        return f"t{b[1]}"
    return "1'b1"


def linhas_sv(codifica):
    t = LINHAS.format(nd=ND)
    if codifica == "dado":
        assert NB == WB
        t = (t.replace("{weight, 1'b0}", "{feature, 1'b0}").replace("$signed(feature)", "$signed(weight)")
              .replace("sobre o peso", "sobre o dado").replace("M_i = 0, F ou 2F", "M_i = 0, W ou 2W"))
    return t


def modulo_boothse(nome, cols, codifica="peso"):
    s = CAB.format(nome=nome, nb=NB, wb=WB, q=Q, r=ROUND) + linhas_sv(codifica)
    # cada linha como vetor de PW bits: bits do x_i, ~sinal, e numa linha à parte os neg e a constante
    vet = []
    for i in range(ND):
        bits = ["1'b0"] * PW
        for k in range(17):
            pos = 2 * i + k
            if pos < PW:
                bits[pos] = f"x[{i}][{k}]" if k < 16 else f"~x[{i}][16]"
        vet.append(bits)
    extra = ["1'b0"] * PW
    const = ["1'b0"] * PW
    for pos, c in enumerate(cols):
        for b in c:
            if b[0] == "neg":
                extra[pos] = bit_sv(b)
            elif b[0] == "c":
                const[pos] = "1'b1"
    for j, bits in enumerate(vet + [extra, const]):
        s += f"  logic [{PW - 1}:0] r{j};\n  assign r{j} = {{{', '.join(reversed(bits))}}};\n"
    s += f"  logic [{PW - 1}:0] soma;\n  assign soma = " + " + ".join(f"r{j}" for j in range(len(vet) + 2)) + ";\n"
    s += f"  assign product = NBITS'(soma[{PW - 1}:QUANT]);\nendmodule\n"
    return s


def modulo_dadda(nome, cel, finais):
    s = CAB.format(nome=nome, nb=NB, wb=WB, q=Q, r=ROUND) + LINHAS.format(nd=ND)
    n = max((c[3][1] for c in cel), default=-1) + 1
    s += f"  // Árvore Dadda: {sum(1 for c in cel if c[0] == 'fa')} somadores completos, " \
         f"{sum(1 for c in cel if c[0] == 'ha')} meios somadores.\n"
    for i in range(n):
        s += f"  logic t{i};\n"
    for tipo, ent, so, co in cel:
        a = [bit_sv(b) for b in ent]
        if tipo == "fa":
            s += f"  assign t{so[1]} = {a[0]} ^ {a[1]} ^ {a[2]};\n"
            s += f"  assign t{co[1]} = ({a[0]} & {a[1]}) | ({a[0]} & {a[2]}) | ({a[1]} & {a[2]});\n"
        else:
            s += f"  assign t{so[1]} = {a[0]} ^ {a[1]};\n  assign t{co[1]} = {a[0]} & {a[1]};\n"
    for j in range(2):
        bits = [bit_sv(c[j]) if len(c) > j else "1'b0" for c in finais]
        s += f"  logic [{PW - 1}:0] f{j};\n  assign f{j} = {{{', '.join(reversed(bits))}}};\n"
    s += f"  logic [{PW - 1}:0] soma;\n  assign soma = f0 + f1;\n"
    s += f"  assign product = NBITS'(soma[{PW - 1}:QUANT]);\nendmodule\n"
    return s


def modulo_boothd(nome):
    """Como MultipBooth4Weight de `booth`, mas codificando o dado (feature) e multiplicando o peso."""
    return f"""module {nome} #(
    parameter int QUANT = 8,
    parameter int NBITS = 20,
    parameter int WEIGHT_NBITS = NBITS,
    parameter bit ROUND = 1'b0
) (
    input logic [NBITS-1:0] feature,
    input logic [WEIGHT_NBITS-1:0] weight,
    output logic signed [NBITS-1:0] product
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam int ND = (NBITS + 1) / 2;               // dígitos Booth do dado
  localparam int PW = NBITS + QUANT;
  logic [2*ND:0] f_ext;
  logic signed [PW-1:0] pp [ND-1:0];
  logic signed [PW-1:0] acc;

  assign f_ext = (2*ND + 1)'($signed({{feature, 1'b0}}));

  for (genvar i = 0; i < ND; i++) begin: BOOTH_DIGIT
    logic [2:0] code;
    logic signed [PW-1:0] mag;
    assign code = f_ext[2*i+2 -: 3];
    always_comb begin
      unique case (code)
        3'b001, 3'b010: mag = PW'($signed(weight));
        3'b101, 3'b110: mag = -PW'($signed(weight));
        3'b011:         mag = PW'($signed(weight)) <<< 1;
        3'b100:         mag = -(PW'($signed(weight)) <<< 1);
        default:        mag = '0;
      endcase
    end
    assign pp[i] = mag <<< (2 * i);
  end

  always_comb begin
    acc = ROUND ? (PW'(1) << (QUANT - 1)) : '0;
    for (int i = 0; i < ND; i++)
      acc = acc + pp[i];
  end
  assign product = NBITS'(acc[PW-1:QUANT]);
endmodule
"""


def topo(sufixo, nome_mod, descricao, modulo):
    s = BASE.read_text()
    a = "   Algorithm: trn16 "
    assert s.count(a) == 1
    s = s.replace(a, f"   Algorithm: trn16 ({sufixo}: {descricao}) ")
    inst = "    MultipWideWeight #(.QUANT(PRODUCT_QUANT), .NBITS(NBITS),"
    assert s.count(inst) == 1
    s = s.replace(inst, f"    {nome_mod} #(.QUANT(PRODUCT_QUANT), .NBITS(NBITS),")
    s = s.rstrip("\n") + "\n\n// " + "-" * 77 + f"\n// {sufixo}: {descricao}\n// " + "-" * 77 + "\n" + modulo
    out = BASE.with_name(BASE.stem + f"-{sufixo}.sv")
    out.write_text(s)
    return out


def main():
    cols = colunas()
    cel, finais = dadda(cols)
    n = confere(cols, cel, finais)
    print(f"conferido em {n} pares: linhas estreitas e árvore Dadda ({len(cel)} células) iguais à referência")
    for f in (topo("boothd", "MultipBooth4Feature", "Booth radix-4 explícito codificando o dado",
                   modulo_boothd("MultipBooth4Feature")),
              topo("boothse", "MultipBooth4WeightSE", "Booth radix-4 sobre o peso com linhas estreitas",
                   modulo_boothse("MultipBooth4WeightSE", cols)),
              topo("boothdse", "MultipBooth4FeatureSE", "Booth radix-4 sobre o dado com linhas estreitas",
                   modulo_boothse("MultipBooth4FeatureSE", cols, "dado")),
              topo("dadda", "MultipBooth4WeightDadda", "Booth radix-4 sobre o peso, linhas estreitas e árvore Dadda",
                   modulo_dadda("MultipBooth4WeightDadda", cel, finais))):
        print(f.relative_to(RAIZ))


if __name__ == "__main__":
    main()
