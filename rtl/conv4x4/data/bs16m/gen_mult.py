"""M2 (2026-12-10): multiplicadores boothd e boothdse sobre a variante cset das identidades bs*16.

Reusa os geradores de ../trn16g/gen_variantes.py (mesma função: NBITS = 16, QUANT = 8, ROUND = 1, a mesma config de
carga real) e confere de novo a netlist das linhas estreitas em 200.036 pares antes de escrever. Para cada identidade
copia o topo `...-cset.sv`, troca a instância de MultipWideWeight pelo multiplicador novo e acrescenta o módulo no fim;
a config de síntese é a da cset com o topo trocado (as transformadas continuam em mult-matrices/<alg>cse).

Uso (da raiz do repositório): python3 rtl/conv4x4/data/bs16m/gen_mult.py [mult alg ...]
(sem argumentos: boothd e boothdse nas 4 identidades bs; ex.: gen_mult.py boothdse bsp01 bsp02, 2026-12-12)
"""
import importlib.util
import shutil
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
C4 = AQUI.parents[1]
spec = importlib.util.spec_from_file_location("gen_variantes", AQUI.parent / "trn16g" / "gen_variantes.py")
gv = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gv)

ALGS = sys.argv[2:] or ["bso16", "bsn16", "bsc16", "bsh16"]
CARGA = "frac0-extra0-nbits16-cin16-cout16-l10c1"
INST = "    MultipWideWeight #(.QUANT(PRODUCT_QUANT), .NBITS(NBITS),"


def main():
    cols = gv.colunas()
    cel, finais = gv.dadda(cols)
    n = gv.confere(cols, cel, finais)
    print(f"conferido em {n} pares")
    mults = {"boothd": ("MultipBooth4Feature", "Booth radix-4 explícito codificando o dado",
                        gv.modulo_boothd("MultipBooth4Feature")),
             "boothdse": ("MultipBooth4FeatureSE", "Booth radix-4 sobre o dado com linhas estreitas",
                          gv.modulo_boothse("MultipBooth4FeatureSE", cols, "dado"))}
    if len(sys.argv) > 1:
        mults = {sys.argv[1]: mults[sys.argv[1]]}
    lista = []
    for alg in ALGS:
        base = next(C4.glob(f"conv-{alg}-*-subexpression-round-column-cset.sv"))
        topo = base.stem
        for suf, (nome, desc, mod) in mults.items():
            s = base.read_text()
            assert s.count(INST) == 1
            s = s.replace(INST, f"    {nome} #(.QUANT(PRODUCT_QUANT), .NBITS(NBITS),")
            s = s.rstrip("\n") + "\n\n// " + "-" * 77 + f"\n// {suf}: {desc} (rtl/conv4x4/data/bs16m/gen_mult.py)\n// " \
                + "-" * 77 + "\n" + mod
            novo_topo = f"{topo}-{suf}"
            (C4 / f"{novo_topo}.sv").write_text(s)
            orig, novo = C4 / "synthesis" / f"{topo}-{CARGA}", C4 / "synthesis" / f"{novo_topo}-{CARGA}"
            for f in ("list-define.txt", "testbench-file.txt", "top-module.txt", "top-parameters.txt", "logical/run.sh",
                      "logical/logical_synthesis.tcl", "power/power.tcl", "power/run.sh", "sim/args.txt", "sim/run.sh",
                      "sim/sdf_cmd.cmd"):
                (novo / f).parent.mkdir(parents=True, exist_ok=True)
                shutil.copy(orig / f, novo / f)
            (novo / "scripts").mkdir(exist_ok=True)
            for f in (orig / "scripts").iterdir():
                shutil.copy(f, novo / "scripts" / f.name)
            for f in ("list-file.txt", "rtl-top-file.txt"):
                t = (orig / f).read_text()
                assert f"rtl/conv4x4/{topo}.sv" in t or f == "rtl-top-file.txt"
                (novo / f).write_text(t.replace(f"rtl/conv4x4/{topo}.sv", f"rtl/conv4x4/{novo_topo}.sv"))
            assert f"{novo_topo}.sv" in (novo / "list-file.txt").read_text()
            (novo / "WORKLOAD.md").write_text((orig / "WORKLOAD.md").read_text().replace(
                f"Variante cset do {alg}", f"Variante cset + {suf} do {alg}"))
            lista.append(novo.name)
            print(novo.name)
    # com argumentos (identidades do pool), a lista vai para data/bsp
    (AQUI / "flow-mult.list" if len(sys.argv) == 1 else AQUI.parent / "bsp" / "flow.list").write_text("\n".join(lista) + "\n")


if __name__ == "__main__":
    main()
