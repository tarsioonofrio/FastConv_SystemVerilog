#!/usr/bin/env python3
"""Rodada 2: mesma regra de ../run.py, para listas de configuracoes "<arch> <config>", com controle negativo em
CADA configuracao (nao apenas por familia).

    python3 report/verilator-cloud-20261229/rodada2/run2.py --name round rtl/conv6x6/configs-round.txt
    python3 report/verilator-cloud-20261229/rodada2/run2.py --name tsl16 rtl/conv4x4/data/tsl16/configs.txt

Grava rodada2/<name>-results-<versao>.{csv,md} e <name>-negative-<versao>.{csv,md}.
"""
from __future__ import annotations

import argparse
import concurrent.futures as cf
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import run  # noqa: E402


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("lists", nargs="+", type=Path)
    ap.add_argument("--name", required=True)
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--work", type=Path, default=Path(tempfile.gettempdir()) / "fastconv-verilator2")
    a = ap.parse_args()
    a.work = a.work.resolve() / a.name
    configs = []
    for listing in a.lists:
        for line in run.read_lines(listing.resolve()):
            arch, cfg = line.split()
            configs.append((f"c{len(configs):02d}", cfg, run.ROOT / "rtl" / arch / "synthesis" / cfg, {}))
    version = subprocess.check_output(["verilator", "--version"], text=True).strip()
    git = lambda *x: subprocess.check_output(["git", "-C", str(run.ROOT), *x], text=True).strip()
    paths = ("rtl", "contrib", "scripts")
    dirty = " (com mudancas locais)" if git("status", "--porcelain", "--", *paths) else ""
    header = [f"Verilator: {version}", f"Ultimo commit em rtl/, contrib/, scripts/: "
              f"{git('log', '-1', '--format=%H', '--', *paths)}{dirty}"]
    ver = version.split()[1]
    with cf.ThreadPoolExecutor(a.jobs) as ex:
        rows = list(ex.map(lambda c: run.run_one(c, a.work), configs))
        negs = list(ex.map(lambda c: run.negative_controls([c], a.work)[0], configs))
    for r in rows:
        r.pop("family")
    for r in negs:
        r.pop("family")
    count = {}
    for r in rows:
        count[r["status"]] = count.get(r["status"], 0) + 1
    detected = sum(r["s_txt_alterado"].startswith("detectado") and r["pack_data_alterado"].startswith("detectado")
                   for r in negs)
    run.write_tables(f"{a.name}-results-{ver}", rows, ["# Resultados (gerado por run2.py)", ""] + header +
                     [f"Total: {len(rows)} ({', '.join(f'{k}: {v}' for k, v in sorted(count.items()))})"], HERE)
    run.write_tables(f"{a.name}-negative-{ver}", negs, ["# Controles negativos (gerado por run2.py)", ""] + header +
                     [f"Os dois controles detectados em {detected} de {len(negs)} configuracoes"], HERE)
    print(count, f"negativos: {detected}/{len(negs)}")
    sys.exit(0 if rows and set(count) == {"PASSOU"} and detected == len(rows) else 1)


if __name__ == "__main__":
    main()
