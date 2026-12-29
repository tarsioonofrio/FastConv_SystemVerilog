#!/usr/bin/env python3
"""Cria as 12 configs de sintese dos nucleos -wide (6 cargas x 2 nucleos) e grava configs.txt.

So entradas (nenhuma saida de EDA). Os scripts de fluxo sao copias de uma config existente: tcn16 da config tcn16
l10c1 e tcn36 da config bsn36 trunc-column l10c1 (nao ha config tcn36 versionada). Rodar depois de gen_wide.py.
"""
import re
import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
TCN16 = "conv-tcn16-i60-h15-t12-o16-m06-stream12-prefetch24-rowconst6-trunc-frac6-round-column"
TCN36 = "conv-tcn36-i112-h17-t16-o36-m08-stream16-prefetch48-rowconst8-trunc-column"
BSN36 = "conv-bsn36-i112-h20-t22-o36-m11-stream22-prefetch48-rowconst11-trunc-column"
CORES = {
    "tcn16": dict(arch="conv4x4", stem=TCN16, mult=6, nbits=16, V=18, M=20, ACC=37,
                  template=f"rtl/conv4x4/synthesis/{TCN16}-nbits20-cin16-cout16-l10c1",
                  param="rtl/conv4x4/pack-param/tcn16/pack_param.sv",
                  matrices=["rtl/conv4x4/mux-mult/tcn16/mux_mult_06.sv",
                            "rtl/conv4x4/mult-matrices/tcn16/mult_matrices.sv"]),
    "tcn36": dict(arch="conv6x6", stem=TCN36, mult=8, nbits=20, V=22, M=20, ACC=42,
                  template=f"rtl/conv6x6/synthesis/{BSN36}-nbits16-cin16-cout16-l10c1-s42",
                  param="rtl/conv6x6/data/tcn36/sv/pack_param.sv",
                  matrices=["rtl/conv6x6/data/tcn36/sv/mult_matrices.sv"]),
}
# carga: (sufixo da config, descricao)
WORKLOADS = {
    "l10c1-s32": ("cin16-cout16-l10c1", "ResNet-18 layer1.0.conv1, map 32x32"),
    "l10c1-s42": ("cin16-cout16-l10c1-s42", "ResNet-18 layer1.0.conv1, map 42x42"),
    "l21c1-s22": ("cin16-cout16-l21c1-s22", "ResNet-18 layer2.1.conv1"),
    "l31c1-s12": ("cin16-cout16-l31c1-s12", "ResNet-18 layer3.1.conv1"),
    "l41c1-s7": ("cin16-cout16-l41c1-s7", "ResNet-18 layer4.1.conv1"),
    "cin3-cout12": ("cin3-cout12-normal", "synthetic normal workload"),
}
KEEP = re.compile(r"logical/(run\.sh|logical_synthesis\.tcl)|power/(power\.tcl|run\.sh)|"
                  r"sim/(args\.txt|run\.sh|sdf_cmd\.cmd)|scripts/[^/]+")


def config_files(core, dataset, nbits=None, widths=None):
    """Os descritores de uma config -wide para um dataset (usado tambem por run.py)."""
    k = CORES[core]
    pack = (dataset / "pack_data.sv").read_text()
    const = lambda n: int(pack.split(f"localparam int {n} = ")[1].split(";")[0])
    nbits = nbits or k["nbits"]
    w = widths or {x: k[x] for x in ("V", "M", "ACC")}
    top = f"rtl/{k['arch']}/{k['stem']}-wide.sv"
    files = ["rtl/csa/csa_lib.sv", "rtl/multip/multip.sv", "contrib/rtl/pack-def/pack_def.sv",
             str(dataset.relative_to(ROOT) if dataset.is_relative_to(ROOT) else dataset) + "/pack_data.sv",
             k["param"], *k["matrices"], top]
    params = {"NUM_MULT": k["mult"], "NBITS": nbits, "V_NBITS": w["V"], "M_NBITS": w["M"], "ACC_NBITS": w["ACC"],
              "N_CHANNEL_IN": const("N_CHANNEL_IN"), "N_CHANNEL_OUT": const("N_CHANNEL_OUT"),
              "FEAT_INPUT_SIZE": const("FEAT_INPUT_SIZE"), "FEAT_INPUT_WIDTH": const("FEAT_INPUT_SIZE")}
    defines = ["NADDR=16", "LATENCY=1", "QUANT=8", f"NBITS={nbits}", f"ASIC_NUM_MULT={k['mult']}",
               "ASIC_CAPTURE_SHM"]
    return {
        "list-file.txt": "".join(f"{f}\n" for f in files),
        "testbench-file.txt": "rtl/mem/mem.sv\nrtl/stream-column/testbench_stream_column_wide.sv\n",
        "list-define.txt": "".join(f"-define {d}\n" for d in defines),
        "rtl-top-file.txt": f"{top}\n",
        "top-module.txt": "Conv\n",
        "top-parameters.txt": "".join(f"{a}={b}\n" for a, b in params.items()),
    }


def dataset_of(core, workload):
    k = CORES[core]
    found = list((ROOT / "rtl" / k["arch"] / "data" / core / "sim-wide").glob(f"sim-*-{workload}-wide-nbits*"))
    assert len(found) == 1, (core, workload, found)
    return found[0]


def main():
    listing = []
    for core, k in CORES.items():
        tracked = subprocess.check_output(["git", "ls-files", k["template"]], cwd=ROOT, text=True).split()
        for workload, (suffix, desc) in WORKLOADS.items():
            name = f"{k['stem']}-wide-nbits{k['nbits']}-{suffix}"
            dst = ROOT / "rtl" / k["arch"] / "synthesis" / name
            for f in tracked:
                rel = f.removeprefix(k["template"] + "/")
                if KEEP.fullmatch(rel):
                    (dst / rel).parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(ROOT / f, dst / rel)
            data = dataset_of(core, workload)
            for fname, text in config_files(core, data).items():
                (dst / fname).write_text(text)
            (dst / "WORKLOAD.md").write_text(
                f"# ASIC workload ({core} wide): {desc}, NBITS={k['nbits']} inputs, "
                f"V/M/ACC = {k['V']}/{k['M']}/{k['ACC']} bits\n\n"
                f"Source RTL: `rtl/{k['arch']}/{k['stem']}-wide.sv`. Output memory words are {k['ACC']} bits.\n\n"
                f"Workload package: `{data.relative_to(ROOT)}/pack_data.sv` (report/larguras-20261229/gen_wide.py, "
                f"not fast-conv).\n\nFlow scripts copied from `{k['template']}`. Synthesis and gate-level simulation "
                f"were not run for this configuration.\n")
            listing.append(f"{k['arch']} {name}\n")
            print(name)
    (HERE / "configs.txt").write_text("".join(listing))


if __name__ == "__main__":
    main()
