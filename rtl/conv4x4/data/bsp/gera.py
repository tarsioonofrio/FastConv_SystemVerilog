#!/usr/bin/env python3
"""Gera RTL subexpression, golden de carga real e config ASIC de identidades do pool F4-3-bs7 (winograd-identities,
results/searches/pool-20261108). A entrada i do pool vira o algoritmo bsp<ii>. Mesma receita de data/bsh16/gera.sh, com
from_result.py e derive_rtl.py de lá, só para a carga cin16-cout16-l10c1 e só a versão subexpression.

Validação do gerador: a entrada 0 é o bsh16; `--confere` gera bsp00 e compara o RTL e as matrizes com os do bsh16
versionados, depois apaga o que gerou.

2026-12-12: até aqui o from_result.py não trocava o Q do molde, e bsp06, 07, 12, 13, 14 e 15 saíram com a convolução
errada (R² do golden de -11 a 0,96). As versões certas chamam bsq<ii>; o bsr16 é o bso16 certo e o bst16 é o bsn16 só com
a ordem do bso16, sem os sinais. Agora o gerador para se o R² do golden contra a convolução direta for menor que 0,999, e
`--confere` também refaz o bsn16, que tem o Q em outra ordem (o bsh16 tem o mesmo Q do molde e não pegava o erro).

Uso, na raiz do FastConv_SystemVerilog: python3 rtl/conv4x4/data/bsp/gera.py <nome> [<nome> ...] | --confere
  <nome>: bsq<ii> (entrada ii do pool), bsr16, bst16, bsv<ii> (variantes.json, do hub blocos_custo.py busca)
"""
import ast
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from fractions import Fraction as Fr
from pathlib import Path

R = Path(__file__).resolve().parents[4]
HUB = R.parents[1]
L, DADOS, S = R / "rtl/conv4x4", R / "rtl/conv4x4/data", R / "rtl/conv4x4/synthesis"
FC = HUB / "submodules/fast-convolution-rtl/.venv/bin"
PILOTO = HUB / "frentes/precisao-quantizada/piloto"
PY = PILOTO / ".venv/bin/python"
POOL = HUB / "submodules/winograd-identities/results/searches/pool-20261108/F4-3-bs7.pool.json"
NOME = "conv-{}-i60-h16-t14-o16-m07-stream14-prefetch24-rowconst7"
CARGA = "round-column-frac0-extra0-nbits16-cin16-cout16-l10c1"
SIM = "sim/sim-032-16-16-l10c1-trunc-frac0-extra0-round-nbits16"
PRONTOS = ("logical/results", "logical/reports", "xrun.log", "power_evaluation", "execution_time", "access_counts",
           "genus.log", "genus.cmd")
ENV = dict(os.environ, OMP_NUM_THREADS="1", OPENBLAS_NUM_THREADS="1")


def roda(*cmd, cwd):
    r = subprocess.run([str(c) for c in cmd], cwd=cwd, env=ENV, capture_output=True, text=True)
    if r.returncode:
        sys.exit(f"falhou: {' '.join(map(str, cmd))}\n{r.stdout[-2000:]}\n{r.stderr[-3000:]}")
    return r.stdout


def do_rtl(alg):
    """Matrizes de um RTL existente, no formato do pool (A = Q·B dos pesos, B = saída, C = entrada)."""
    m = {n.targets[0].id: ast.literal_eval(n.value) for n in ast.parse((DADOS / alg / "make_custom_build.py").read_text()).body
         if isinstance(n, ast.Assign) and getattr(n.targets[0], "id", None) in ("C", "Q", "B", "A")}
    return {"A": [[str(Fr(*q) * x) for x in r] for q, r in zip(m["Q"], m["B"])],
            "B": [[str(x) for x in r] for r in m["A"]], "C": [[str(x) for x in r] for r in m["C"]]}


def fonte(alg):
    """Matrizes e descrição de cada nome."""
    if alg in ("bsp00", "bsnxx"):
        return ((json.loads(POOL.read_text())["solutions"][0]["matrices"], "conferência") if alg == "bsp00" else
                (do_rtl("bsn16"), "conferência"))
    if alg[:3] == "bsq":
        s = json.loads(POOL.read_text())["solutions"][int(alg[3:])]
        return s["matrices"], f"winograd-identities pool-20261108 F4-3-bs7, entry {int(alg[3:])}, hardware cost {s['custo']}"
    if alg[:3] == "bsv":
        v = json.loads((DADOS / "bsp/variantes.json").read_text())[alg]
        return v["matrices"], f"pool entry {v['pool']} with term order {v['ordem']} and signs a {v['a']}, c {v['c']}"
    d = json.loads((DADOS / "bso16/identidade.json").read_text())
    if alg == "bsr16":
        return d["matrices"], "bso16/identidade.json with the right Q: bsn16 with term signs and order of sinais_ordem.py"
    assert alg == "bst16", alg
    m, sv = do_rtl("bsn16"), d["perm"]
    return ({"A": [m["A"][p] for p in sv], "B": [m["B"][p] for p in sv], "C": [[r[p] for p in sv] for r in m["C"]]},
            "bsn16 with only the term order of bsr16, no sign changes")


def gera(alg):
    mat, desc = fonte(alg)
    D = DADOS / alg
    D.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        (Path(tmp) / "r.json").write_text(json.dumps({"matrices": mat}))
        roda(sys.executable, DADOS / "bsh16/from_result.py", Path(tmp) / "r.json", D / "make_custom_build.py",
             f"manual_bitshift_{alg}",
             f"Materialise the {alg} F(4,3) build (bit-shift-ternary, 7 products,\n{desc})\nfrom explicit matrices.", cwd=R)
    roda(FC / "fast-conv", "init", "2d", "-o", "4", "-w", "3", cwd=D)
    roda(FC / "fast-conv", "quant", "shift", "-b", "8", cwd=D)
    roda(FC / "python", "make_custom_build.py", cwd=D)
    gen = (D / "config/gen.json").read_text()
    (D / "config/gen.json").write_text('{"generator": "tolimlin_4x3"}\n')  # o CLI só aceita geradores conhecidos
    roda(FC / "fast-conv", "-p", ".", "build", "2d", "bind", "nest", cwd=D)
    (D / "config/gen.json").write_text(gen)
    for p, fs in (("mult-matrices", ["mult_matrices.sv", "mult_matrices_csa.sv"]),
                  ("mux-mult", [f.name for f in (D / "sv").glob("mux_mult_*.sv")]), ("pack-param", ["pack_param.sv"])):
        (L / p / alg).mkdir(exist_ok=True)
        for f in fs:
            shutil.copy(D / "sv" / f, L / p / alg / f)
    base = L / (NOME.format(alg) + "-round-column.sv")
    roda(PY, DADOS / "bsh16/derive_rtl.py", NOME.format("bsn16") + "-round-column.sv", D / "make_custom_build.py", base, cwd=L)
    base.write_text(base.read_text().replace("bsh16", alg))
    roda(PY, "../stream-column/gen_subexpression.py", base.name, cwd=L)
    base.unlink()  # só a versão subexpression é usada
    so, sn = (S / f"{NOME.format(a)}-subexpression-{CARGA}" for a in ("bsn16", alg))
    for f in roda("git", "ls-files", so.relative_to(R), cwd=R).split():
        r = (R / f).relative_to(so)
        if any(p in r.as_posix() for p in PRONTOS):
            continue
        (sn / r).parent.mkdir(parents=True, exist_ok=True)
        (sn / r).write_text((R / f).read_text().replace("bsn16", alg))
    roda(FC / "python", "gen_real_workload.py", "--alg", alg, "--nbits", "16", "--cin", "16", "--cout", "16", cwd=PILOTO)
    r2 = float(re.search(r"^R2: (\S+)", (D / SIM / "sim.txt").read_text(), re.M).group(1))
    if r2 < 0.999:
        sys.exit(f"{alg}: R2 do golden contra a convolução direta = {r2}")
    shutil.rmtree(D / "clib", ignore_errors=True)  # cabeçalhos C, não usados no RTL
    print(alg, "ok", f"R2 {r2:.6f}", flush=True)
    return alg


def confere(a, ref):
    gera(a)
    x, y = NOME.format(a), NOME.format(ref)
    pares = [(L / f"{x}-subexpression-round-column.sv", L / f"{y}-subexpression-round-column.sv"),
             (L / f"mult-matrices/{a}/mult_matrices.sv", L / f"mult-matrices/{ref}/mult_matrices.sv"),
             (L / f"pack-param/{a}/pack_param.sv", L / f"pack-param/{ref}/pack_param.sv"),
             (S / f"{x}-subexpression-{CARGA}/list-file.txt", S / f"{y}-subexpression-{CARGA}/list-file.txt"),
             (DADOS / a / SIM / "pack_data.sv", DADOS / ref / SIM / "pack_data.sv")]
    ok = True
    for p, q in pares:
        igual = p.read_text().replace(a, ref) == q.read_text()
        ok &= igual
        print("igual" if igual else "DIFERENTE", p.relative_to(R), flush=True)
    for d in [DADOS / a, *(L / m / a for m in ("mult-matrices", "mux-mult", "pack-param")), S / f"{x}-subexpression-{CARGA}"]:
        shutil.rmtree(d)
    pares[0][0].unlink()
    return ok


if __name__ == "__main__":
    if sys.argv[1:] == ["--confere"]:
        sys.exit(0 if all([confere("bsp00", "bsh16"), confere("bsnxx", "bsn16")]) else 1)
    for k in sys.argv[1:]:
        gera(k)
