#!/usr/bin/env python3
"""Simulacao RTL (Verilator) dos nucleos -wide, ciclos contra os originais e controles negativos.

Reusa simulate() de report/verilator-cloud-20261229/run.py (testbench + memoria de saida igual ao s.txt). Quatro
grupos:
  wide      os 12 datasets das configs de configs.txt e os 2 vetores de V maximo: deve PASSAR
  original  o nucleo ORIGINAL (e o testbench original) nas 12 cargas: so os ciclos sao usados (a saida estoura)
  identidade  o nucleo -wide com as larguras ANTIGAS nos datasets versionados do original: saida igual ao s.txt
            versionado (que contem o wrap), ou seja, so as larguras mudaram
  antigas   golden exato com larguras antigas (todas, ou so V): deve FALHAR onde o dado nao cabe

Usa o `verilator` do PATH; grava results.csv e results.md ao lado deste arquivo.
Uso: run.py [--work DIR] [--jobs N]
"""
import argparse
import concurrent.futures as cf
import importlib.util
import re
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


vc = module("vc", ROOT / "report/verilator-cloud-20261229/run.py")
mk = module("mk", HERE / "make_configs.py")

IDENTITY = {  # nucleo: datasets versionados do nucleo original, na largura antiga
    "tcn16": ["sim-032-3-12-normal-trunc-frac6-round-nbits16", "sim-032-16-16-l10c1-trunc-frac6-extra0-round-nbits16"],
    "tcn36": ["sim-032-3-12-normal-trunc-nbits20"],
}


def write_config(dst, files):
    dst.mkdir(parents=True, exist_ok=True)
    for name, text in files.items():
        (dst / name).write_text(text)
    return dst


def old_widths(core):
    nb = mk.CORES[core]["nbits"]
    return {"V": nb, "M": nb, "ACC": nb}


def build_jobs(work):
    jobs = []  # (grupo, nucleo, carga, variante, diretorio de config)
    cfg = work / "configs"
    for core, k in mk.CORES.items():
        vmax = mk.dataset_of(core, "vmax")
        for load in [*mk.WORKLOADS, "vmax"]:
            data = mk.dataset_of(core, load)
            if load == "vmax":
                wide = write_config(cfg / f"{core}-vmax", mk.config_files(core, data))
            else:
                wide = ROOT / "rtl" / k["arch"] / "synthesis" / \
                    f"{k['stem']}-wide-nbits{k['nbits']}-{mk.WORKLOADS[load][0]}"
            jobs.append(("wide", core, load, "larguras novas", wide))
            jobs.append(("antigas", core, load, "V=M=ACC antigas",
                         write_config(cfg / f"{core}-{load}-old", mk.config_files(core, data, widths=old_widths(core)))))
            if load != "vmax":
                files = mk.config_files(core, data)
                files["list-file.txt"] = files["list-file.txt"].replace("-column-wide.sv", "-column.sv")
                files["testbench-file.txt"] = files["testbench-file.txt"].replace("_column_wide.sv", "_column.sv")
                jobs.append(("original", core, load, "nucleo original",
                             write_config(cfg / f"{core}-{load}-orig", files)))
        for load in ("vmax", "cin3-cout12"):
            widths = dict(V=k["nbits"], M=k["M"], ACC=k["ACC"])
            jobs.append(("antigas", core, load, "so V antiga", write_config(
                cfg / f"{core}-{load}-vold", mk.config_files(core, mk.dataset_of(core, load), widths=widths))))
        for ds in IDENTITY[core]:
            src = ROOT / "rtl" / k["arch"] / "data" / core / "sim" / ds
            tmp = work / "packs" / f"{core}-{ds}"
            tmp.mkdir(parents=True, exist_ok=True)
            w = old_widths(core)
            text = (src / "pack_data.sv").read_text().replace(
                "package pack_data;\n",
                "package pack_data;\n" + "".join(f"  localparam int {x}_NBITS = {y};\n" for x, y in w.items()), 1)
            (tmp / "pack_data.sv").write_text(text)
            (tmp / "s.txt").write_text((src / "s.txt").read_text())
            jobs.append(("identidade", core, ds, "-wide, larguras antigas",
                         write_config(cfg / f"{core}-{ds}-id", mk.config_files(core, tmp, widths=w))))
    return jobs


def count_wrong(cdir, out, job_cycles):
    """O $fatal do testbench impede o despejo da memoria. Roda de novo o mesmo binario com +STOP_CYCLES (opcao do
    proprio testbench), um ciclo depois da borda de p_end (ciclo 51 + job) e antes da conferencia, e compara."""
    (out / "output_bank.txt").unlink(missing_ok=True)
    binary = next((out / "obj").glob("Vtb_stream_column"))
    subprocess.run([str(binary), f"+STOP_CYCLES={job_cycles + 52}"], cwd=out, capture_output=True, check=True)
    _, _, _, params, pack = vc.load_config(cdir, {})
    n, ndiff, first = vc.compare(out / "output_bank.txt", pack.parent / "s.txt", int(params["N_CHANNEL_OUT"]))
    assert n and ndiff >= 0, first
    return f"{ndiff}/{n}"


def run_job(job, work):
    group, core, load, variant, cdir = job
    out = work / "build" / f"{group}-{core}-{load}-{variant}".replace(" ", "_").replace(",", "").replace("=", "")
    r = vc.simulate(cdir, {}, out)
    log = (out / "run.log").read_text() if (out / "run.log").exists() else ""
    job_cycles = re.search(r"Job execution time: .*?, (\d+) cycles", log)
    row = {"grupo": group, "nucleo": core, "carga": load, "variante": variant, "status": r["status"],
           "ciclos_job": job_cycles.group(1) if job_cycles else "", "cycles_to_end": r.get("cycles", ""),
           "comparadas": r.get("compared", ""), "diferencas": r.get("diffs", ""), "detalhe": r.get("detail", "")}
    row["palavras_erradas"] = ""
    if row["status"] == "FALHOU" and job_cycles:
        row["palavras_erradas"] = count_wrong(cdir, out, int(job_cycles.group(1)))
    print(group, core, load, variant, row["status"], row["palavras_erradas"], row["ciclos_job"], row["diferencas"], row["detalhe"][:120],
          flush=True)
    return row


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--work", type=Path, default=Path(tempfile.gettempdir()) / "fastconv-larguras")
    ap.add_argument("--jobs", type=int, default=4)
    args = ap.parse_args()
    work = args.work.resolve()
    version = subprocess.check_output(["verilator", "--version"], text=True).strip()
    print(version)
    jobs = build_jobs(work)
    with cf.ThreadPoolExecutor(args.jobs) as ex:
        rows = list(ex.map(lambda j: run_job(j, work), jobs))
    vc.write_tables("results", rows, ["# Resultados (gerado por run.py)", "", version], HERE)

    by = lambda g: [r for r in rows if r["grupo"] == g]
    bad = []
    bad += [r for r in by("wide") + by("identidade") if r["status"] != "PASSOU"]
    wide = {(r["nucleo"], r["carga"]): r["ciclos_job"] for r in by("wide")}
    cyc = [r for r in by("original") if not r["ciclos_job"] or r["ciclos_job"] != wide[r["nucleo"], r["carga"]]]
    neg = [r for r in by("antigas") if r["carga"] in ("vmax", "cin3-cout12")
           and (r["status"] != "FALHOU" or r["palavras_erradas"].startswith("0/"))]
    print(f"wide+identidade com problema: {len(bad)}; ciclos diferentes: {len(cyc)}; "
          f"controles vmax/cin3 nao detectados: {len(neg)}")
    return 1 if bad or cyc or neg else 0


if __name__ == "__main__":
    sys.exit(main())
