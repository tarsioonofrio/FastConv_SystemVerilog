#!/usr/bin/env python3
"""Cria as 4 configs tcn16 (NUM_MULT=6, NBITS=20) das camadas a partir da config tcn16 l10c1, so com as entradas
(nenhuma saida de EDA), e grava configs.txt com os 5 pontos da varredura."""
import re
import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SYN = "rtl/conv4x4/synthesis"
STEM = "conv-tcn16-i60-h15-t12-o16-m06-stream12-prefetch24-rowconst6-trunc-frac6-round-column"
BASE = f"{STEM}-nbits20-cin16-cout16-l10c1"
OLD_DATA = "sim-032-16-16-l10c1-trunc-frac6-extra0-round-nbits20"
KEEP = re.compile(r"WORKLOAD\.md|(list-define|list-file|rtl-top-file|top-module|top-parameters|testbench-file)\.txt|"
                  r"logical/(run\.sh|logical_synthesis\.tcl)|power/(power\.tcl|run\.sh)|"
                  r"sim/(args\.txt|run\.sh|sdf_cmd\.cmd)|scripts/[^/]+")
# (sufixo da config, lado do mapa, camada)
POINTS = [("l10c1-s42", 42, "layer1.0.conv1 (mapa 42x42)"), ("l21c1-s22", 22, "layer2.1.conv1"),
          ("l31c1-s12", 12, "layer3.1.conv1"), ("l41c1-s7", 7, "layer4.1.conv1")]

tracked = subprocess.check_output(["git", "ls-files", f"{SYN}/{BASE}"], cwd=ROOT, text=True).split()
names = [BASE]
for suffix, side, layer in POINTS:
    tag = suffix.split("-")[0]
    name = f"{STEM}-nbits20-cin16-cout16-{suffix}"
    data = f"sim-{side:03d}-16-16-{tag}-trunc-frac6-extra0-round-nbits20"
    dst = ROOT / SYN / name
    for f in tracked:
        rel = f.removeprefix(f"{SYN}/{BASE}/")
        if KEEP.fullmatch(rel):
            (dst / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(ROOT / f, dst / rel)
    lf = dst / "list-file.txt"
    text = lf.read_text()
    assert text.count(OLD_DATA) == 1
    lf.write_text(text.replace(OLD_DATA, data))
    with open(dst / "top-parameters.txt", "a") as fh:
        fh.write(f"FEAT_INPUT_SIZE={side}\nFEAT_INPUT_WIDTH={side}\n")
    (dst / "WORKLOAD.md").write_text(
        f"# ASIC workload: ResNet-18 {layer} ({side}x{side} with padding, output {side - 2}x{side - 2}), "
        f"Cin=16, Cout=16, NBITS=20, F=6, nearest rounding\n\n"
        f"Source RTL: `rtl/conv4x4/{STEM}.sv`.\n\n"
        f"Workload package: `rtl/conv4x4/data/tcn16/sim/{data}/pack_data.sv`, built from the d.txt/g.txt of the "
        f"bsn16 dataset of the same layer by `report/tc-varreduras-20261229/gen_pack.py` (not by fast-conv).\n\n"
        f"Copied from `{BASE}` (layer sweep); only the workload and the image size differ. Synthesis was not run "
        f"for this configuration.\n")
    names.append(name)
    print(name)
(ROOT / "report/tc-varreduras-20261229/configs.txt").write_text("".join(f"conv4x4 {n}\n" for n in names))
