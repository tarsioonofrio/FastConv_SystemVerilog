#!/usr/bin/env python3
"""Cria as 6 configs de sintese do tcn36 -frac e grava configs.txt. So entradas, nenhuma saida de EDA.

Os scripts de fluxo sao copias das configs tcn36 -wide. Rodar depois de gen_frac.py.
"""
import importlib.util
import shutil
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


wide = module("wide_cfg", ROOT / "report/larguras-20261229/make_configs.py")
K = wide.CORES["tcn36"]
STEM = K["stem"].replace("-trunc-column", "-round-column-frac")
TOP = f"rtl/conv6x6/{STEM}.sv"
NBITS = 20


def const(pack, name):
    return int(pack.split(f"localparam int {name} = ")[1].split(";")[0])


def dataset_of(workload):
    found = list((ROOT / "rtl/conv6x6/data/tcn36/sim-frac").glob(f"sim-*-{workload}-frac*-nbits{NBITS}"))
    assert len(found) == 1, (workload, found)
    return found[0]


def config_files(dataset, widths=None):
    """Descritores de uma config -frac; widths sobrescreve parametros (controles negativos)."""
    pack = (dataset / "pack_data.sv").read_text()
    names = ["V_NBITS", "M_NBITS", "ACC_NBITS", "WEIGHT_NBITS", "INV_NBITS", "WEIGHT_FRAC_BITS",
             "PRODUCT_FRAC_BITS"]
    params = {"NUM_MULT": K["mult"], "NBITS": NBITS, **{n: const(pack, n) for n in names}, **(widths or {}),
              **{n: const(pack, n) for n in ("N_CHANNEL_IN", "N_CHANNEL_OUT", "FEAT_INPUT_SIZE")},
              "FEAT_INPUT_WIDTH": const(pack, "FEAT_INPUT_SIZE")}
    files = ["rtl/csa/csa_lib.sv", "rtl/multip/multip.sv", "contrib/rtl/pack-def/pack_def.sv",
             str(dataset.relative_to(ROOT)) + "/pack_data.sv", K["param"], *K["matrices"], TOP]
    defines = ["NADDR=16", "LATENCY=1", "QUANT=8", f"NBITS={NBITS}", f"ASIC_NUM_MULT={K['mult']}",
               "ASIC_CAPTURE_SHM"]
    return {
        "list-file.txt": "".join(f"{f}\n" for f in files),
        "testbench-file.txt": "rtl/mem/mem.sv\nrtl/stream-column/testbench_stream_column_wide_frac.sv\n",
        "list-define.txt": "".join(f"-define {d}\n" for d in defines),
        "rtl-top-file.txt": f"{TOP}\n",
        "top-module.txt": "Conv\n",
        "top-parameters.txt": "".join(f"{a}={b}\n" for a, b in params.items()),
    }


def main():
    listing = []
    for workload, (suffix, desc) in wide.WORKLOADS.items():
        name = f"{STEM}-nbits{NBITS}-{suffix}"
        dst = ROOT / "rtl/conv6x6/synthesis" / name
        template = f"rtl/conv6x6/synthesis/{K['stem']}-wide-nbits{NBITS}-{suffix}"
        for f in subprocess.check_output(["git", "ls-files", template], cwd=ROOT, text=True).split():
            rel = f.removeprefix(template + "/")
            if wide.KEEP.fullmatch(rel):
                (dst / rel).parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(ROOT / f, dst / rel)
        data = dataset_of(workload)
        for fname, text in config_files(data).items():
            (dst / fname).write_text(text)
        (dst / "WORKLOAD.md").write_text(
            f"# ASIC workload (tcn36 frac): {desc}, NBITS={NBITS} inputs, F=12, P=6, "
            f"V/W/M/INV/ACC = 22/19/26/39/42 bits\n\n"
            f"Source RTL: `{TOP}`. Output memory words are 42 bits.\n\n"
            f"Workload package: `{data.relative_to(ROOT)}/pack_data.sv` "
            f"(report/tcn36-aritmetica-20261229/gen_frac.py, not fast-conv).\n\nFlow scripts copied from "
            f"`{template}`. Synthesis and gate-level simulation were not run for this configuration.\n")
        listing.append(f"conv6x6 {name}\n")
        print(name)
    (HERE / "configs.txt").write_text("".join(listing))


if __name__ == "__main__":
    main()
