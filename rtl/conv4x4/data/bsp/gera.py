#!/usr/bin/env python3
"""Gera RTL subexpression, golden de carga real e config ASIC de identidades do pool F4-3-bs7 (winograd-identities,
results/searches/pool-20261108). A entrada i do pool vira o algoritmo bsp<ii>. Mesma receita de data/bsh16/gera.sh, com
from_result.py e derive_rtl.py de lá, só para a carga cin16-cout16-l10c1 e só a versão subexpression.

Validação do gerador: a entrada 0 é o bsh16; `--confere` gera bsp00 e compara o RTL e as matrizes com os do bsh16
versionados, depois apaga o que gerou.

Uso, na raiz do FastConv_SystemVerilog: python3 rtl/conv4x4/data/bsp/gera.py <i> [<i> ...] | --confere
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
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
PRONTOS = ("logical/results", "logical/reports", "xrun.log", "power_evaluation", "execution_time", "access_counts",
           "genus.log", "genus.cmd")
ENV = dict(os.environ, OMP_NUM_THREADS="1", OPENBLAS_NUM_THREADS="1")


def roda(*cmd, cwd):
    r = subprocess.run([str(c) for c in cmd], cwd=cwd, env=ENV, capture_output=True, text=True)
    if r.returncode:
        sys.exit(f"falhou: {' '.join(map(str, cmd))}\n{r.stdout[-2000:]}\n{r.stderr[-3000:]}")
    return r.stdout


def gera(i):
    alg = f"bsp{i:02d}"
    sol = json.loads(POOL.read_text())["solutions"][i]
    D = DADOS / alg
    D.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        (Path(tmp) / "r.json").write_text(json.dumps(sol))
        roda(sys.executable, DADOS / "bsh16/from_result.py", Path(tmp) / "r.json", D / "make_custom_build.py",
             f"manual_bitshift_pool_{i:02d}",
             f"Materialise the {alg} F(4,3) build (bit-shift-ternary, 7 products, winograd-identities pool-20261108\n"
             f"F4-3-bs7, entry {i}, hardware cost {sol['custo']}) from explicit matrices.", cwd=R)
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
    shutil.rmtree(D / "clib", ignore_errors=True)  # cabeçalhos C, não usados no RTL
    print(alg, "ok", flush=True)
    return alg


def confere():
    a = gera(0)
    x, y = NOME.format(a), NOME.format("bsh16")
    pares = [(L / f"{x}-subexpression-round-column.sv", L / f"{y}-subexpression-round-column.sv"),
             (L / f"mult-matrices/{a}/mult_matrices.sv", L / "mult-matrices/bsh16/mult_matrices.sv"),
             (L / f"pack-param/{a}/pack_param.sv", L / "pack-param/bsh16/pack_param.sv"),
             (S / f"{x}-subexpression-{CARGA}/list-file.txt", S / f"{y}-subexpression-{CARGA}/list-file.txt")]
    sim = "sim/sim-032-16-16-l10c1-trunc-frac0-extra0-round-nbits16/pack_data.sv"
    pares.append((DADOS / a / sim, DADOS / "bsh16" / sim))
    ok = True
    for p, q in pares:
        igual = p.read_text().replace(a, "bsh16") == q.read_text()
        ok &= igual
        print("igual" if igual else "DIFERENTE", p.relative_to(R))
    for d in [DADOS / a, *(L / m / a for m in ("mult-matrices", "mux-mult", "pack-param")), S / f"{x}-subexpression-{CARGA}"]:
        shutil.rmtree(d)
    pares[0][0].unlink()
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    if sys.argv[1:] == ["--confere"]:
        confere()
    for k in sys.argv[1:]:
        gera(int(k))
