#!/usr/bin/env python3
"""Simula as configs tcn16 da varredura e as 15 bsn16 pareadas, com controle negativo em cada ponto tcn16.

Reusa simulate()/compare()/negative_controls() de report/verilator-cloud-20261229/run.py (testbench + s.txt).
Usa o `verilator` do PATH e grava results.csv e negative.csv ao lado deste arquivo.
"""
import concurrent.futures as cf
import importlib.util
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
spec = importlib.util.spec_from_file_location("vc", ROOT / "report/verilator-cloud-20261229/run.py")
vc = importlib.util.module_from_spec(spec)
spec.loader.exec_module(vc)

SYN = ROOT / "rtl/conv4x4/synthesis"
TCN = "conv-tcn16-i60-h15-t12-o16-m06-stream12-prefetch24-rowconst6-trunc-frac6-round-column"
BSN = "conv-bsn16-i60-h16-t14-o16-m07-stream14-prefetch24-rowconst7-round-column-frac0-extra0-nbits16"
POINTS = ["l10c1", "l10c1-s42", "l21c1-s22", "l31c1-s12", "l41c1-s7"]

configs = [("tcn16-nbits20", f"{TCN}-nbits20-cin16-cout16-{p}") for p in POINTS]
configs += [("tcn16-nbits16 (ressalva)", f"{TCN}-nbits16-cin16-cout16-l10c1")]
configs += [(f"bsn16-m{m}", f"{BSN}{'' if m == 7 else f'-mult{m}'}-cin16-cout16-{p}") for m in (7, 14, 28)
            for p in POINTS]
items = [(fam, name, SYN / name, {}) for fam, name in configs]

work = Path(tempfile.gettempdir()) / "tc-varreduras"
version = subprocess.check_output(["verilator", "--version"], text=True).strip()
print(version)
with cf.ThreadPoolExecutor(4) as ex:
    rows = list(ex.map(lambda i: vc.run_one(i, work), items))
for r in rows:
    print(r["status"], r["family"], r["config"].split("cout16-")[1], r.get("cycles"), r.get("compared"),
          r.get("diffs"), r.get("detail", ""))
vc.write_tables("results", rows, ["# Resultados (gerado por run.py)", "", version], HERE)

# um "familia" por ponto, para que negative_controls rode em todos os pontos tcn16 NBITS=20
neg = [(name.split("cout16-")[1], name, d, s) for fam, name, d, s in items if fam == "tcn16-nbits20"]
rows_neg = vc.negative_controls(neg, work)
vc.write_tables("negative", rows_neg, ["# Controles negativos tcn16 (gerado por run.py)", "", version], HERE)
ok = all(r["status"] == "PASSOU" for r in rows) and all(
    r["baseline"] == "PASSOU" and r["s_txt_alterado"].startswith("detectado")
    and r["pack_data_alterado"].startswith("detectado") for r in rows_neg)
sys.exit(0 if ok else 1)
