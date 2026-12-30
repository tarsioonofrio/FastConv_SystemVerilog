#!/usr/bin/env python3
"""Simulacao RTL (Verilator) do tcn36 -frac, ciclos contra o tcn36 original e controles negativos.

Reusa simulate() de report/verilator-cloud-20261229/run.py e run_job() de report/larguras-20261229/run.py (a saida
e comparada palavra a palavra com o s.txt). Grupos:
  frac      as 6 configs de configs.txt e o vetor de V maximo: deve PASSAR
  original  o nucleo tcn36 ORIGINAL (e o testbench original) nas mesmas 7 cargas: so os ciclos sao usados
  wide      o -frac com as larguras do -wide (W/M/INV/ACC = 20/20/42/42): deve FALHAR
  1-bit     em cin3-cout12 e no vetor de V maximo, um no de cada vez com 1 bit a menos que o medido por
            check_frac.py (check.csv): deve FALHAR
  parcial   em cin3-cout12 e no vetor de V maximo, INV_NBITS um bit abaixo do medido no valor PARCIAL (inv_eixo1),
            ainda suficiente para o final: a inversa e modular (so somas e produtos por constante), deve PASSAR

Usa o `verilator` do PATH; grava results.csv e results.md. Uso: run.py [--work DIR] [--jobs N]
"""
import argparse
import concurrent.futures as cf
import csv
import subprocess
import sys
import tempfile
from pathlib import Path

import make_configs as mk

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
lr = mk.module("lr", ROOT / "report/larguras-20261229/run.py")
NODES = {"V_NBITS": ("V",), "WEIGHT_NBITS": ("W",), "M_NBITS": ("produto",), "INV_NBITS": ("inv",),
         "ACC_NBITS": ("soma",)}
WIDE = dict(WEIGHT_NBITS=20, M_NBITS=20, INV_NBITS=42, ACC_NBITS=42)


def check_row(dataset):
    """Linha de check.csv da carga do dataset sim-frac."""
    import check_frac
    import json
    meta = json.loads((dataset / "generation.json").read_text())
    src = dataset if meta["inputs"].startswith("d.txt") else ROOT / meta["inputs"]
    h = check_frac.digest(src)[:8]
    return next(r for r in csv.DictReader((HERE / "check.csv").open()) if r["carga"] == h)


def measured(dataset):
    """Bits medidos no valor que precisa caber, por parametro."""
    row = check_row(dataset)
    return {p: max(int(row[f"bits_{n}"].split("/")[0]) for n in ns) for p, ns in NODES.items()}


def measured_partial(dataset):
    return int(check_row(dataset)["bits_inv_eixo1"].split("/")[0])


def build_jobs(work):
    jobs, cfg = [], work / "configs"
    listed = [line.split()[1] for line in (HERE / "configs.txt").read_text().splitlines()]
    for load in [*mk.wide.WORKLOADS, "vmax"]:
        data = mk.dataset_of(load)
        if load == "vmax":
            cdir = lr.write_config(cfg / "vmax", mk.config_files(data))
        else:
            (name,) = [n for n in listed if n.endswith("-nbits20-" + mk.wide.WORKLOADS[load][0])]
            cdir = ROOT / "rtl/conv6x6/synthesis" / name
        jobs.append(("frac", "tcn36", load, "larguras novas", cdir))
        files = mk.config_files(data)
        files["list-file.txt"] = files["list-file.txt"].replace("-round-column-frac.sv", "-trunc-column.sv")
        files["testbench-file.txt"] = files["testbench-file.txt"].replace("_column_wide_frac.sv", "_column.sv")
        jobs.append(("original", "tcn36", load, "nucleo original",
                     lr.write_config(cfg / f"{load}-orig", files)))
        jobs.append(("wide", "tcn36", load, "larguras do -wide",
                     lr.write_config(cfg / f"{load}-wide", mk.config_files(data, WIDE))))
        if load in ("vmax", "cin3-cout12"):
            for param, bits in measured(data).items():
                jobs.append(("1-bit", "tcn36", load, f"{param}={bits - 1}",
                             lr.write_config(cfg / f"{load}-{param}", mk.config_files(data, {param: bits - 1}))))
            partial = measured_partial(data) - 1
            jobs.append(("parcial", "tcn36", load, f"INV_NBITS={partial}",
                         lr.write_config(cfg / f"{load}-partial", mk.config_files(data, {"INV_NBITS": partial}))))
    return jobs


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--work", type=Path, default=Path(tempfile.gettempdir()) / "fastconv-tcn36-frac")
    ap.add_argument("--jobs", type=int, default=4)
    args = ap.parse_args()
    work = args.work.resolve()
    version = subprocess.check_output(["verilator", "--version"], text=True).strip()
    print(version)
    jobs = build_jobs(work)
    with cf.ThreadPoolExecutor(args.jobs) as ex:
        rows = list(ex.map(lambda j: lr.run_job(j, work), jobs))
    lr.vc.write_tables("results", rows, ["# Resultados (gerado por run.py)", "", version], HERE)

    by = lambda g: [r for r in rows if r["grupo"] == g]
    bad = [r for r in by("frac") + by("parcial") if r["status"] != "PASSOU"]
    frac = {r["carga"]: r["ciclos_job"] for r in by("frac")}
    cyc = [r for r in by("original") if not r["ciclos_job"] or r["ciclos_job"] != frac[r["carga"]]]
    neg = [r for r in by("wide") + by("1-bit")
           if r["status"] != "FALHOU" or r["palavras_erradas"].startswith("0/") or not r["palavras_erradas"]]
    print(f"frac+parcial com problema: {len(bad)}; ciclos diferentes: {len(cyc)}; controles nao detectados: {len(neg)} "
          f"de {len(by('wide')) + len(by('1-bit'))}")
    return 1 if bad or cyc or neg else 0


if __name__ == "__main__":
    sys.exit(main())
