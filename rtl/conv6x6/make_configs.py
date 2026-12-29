#!/usr/bin/env python3
"""ASIC configurations of the conv6x6/conv8x8 streaming trunc-column cores on the ResNet-18 l10c1 layer (2026-12-27).

One configuration per core, ``rtl/<size>/synthesis/<rtl stem>-nbits16-cin16-cout16-l10c1-s42``: NUM_MULT = one Hadamard row
per cycle (the base m), NBITS = 16, Cin = Cout = 16, 42x42 input with padding (output 40x40), floor rounding (the only
contract of the trunc-column RTL).  The flow scripts (logical/, sim/, power/, scripts/) are the generic ones of the 4x4
layer-sweep configuration ``REF`` below, copied byte for byte (they read everything else from the config files); the
config files are written here, following that configuration and the trunc-column one of the bsn16
(``...-trunc-column-nbits16-cin3-cout12``: plain testbench_stream_column.sv, no ROUND/WEIGHT_FRAC_BITS/EXTRA_FRAC_BITS).

Address width: the testbench package holds the feature maps, a reserved section of 16*16*H^2 transformed weights and the
16*16*9 raw weights; when that passes 2^16 (bsn64, H = 14) the config gets NADDR = 17 (top parameter, ASIC_NADDR define)
and ../conv8x8/testbench_stream_column_naddr.sv, whose only change is honouring ASIC_NADDR in the gate-level run.

    python3 rtl/conv6x6/make_configs.py          (from the FastConv_SystemVerilog root; prints the configuration names)
"""
from __future__ import annotations

import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REF = ROOT / "rtl/conv4x4/synthesis/conv-bsn16-i60-h16-t14-o16-m07-stream14-prefetch24-rowconst7-round-column-frac0-extra0-nbits16-cin16-cout16-l10c1-s42"
GENERIC = ["logical/run.sh", "logical/logical_synthesis.tcl", "power/run.sh", "power/power.tcl", "sim/run.sh",
           "sim/args.txt", "sim/sdf_cmd.cmd", "scripts/constraints.sdc", "scripts/logical_synthesis_body.tcl",
           "scripts/mmmc_tsmc_28_bv.tcl", "scripts/power.tcl"]
CORES = [("conv6x6", "bsn36", 11), ("conv6x6", "trn36", 11), ("conv6x6", "sfc36", 10), ("conv8x8", "bsn64", 14)]
SIDE, CIN, COUT, LAYER, NBITS = 42, 16, 16, "l10c1", 16
ROUND = "--round" in sys.argv  # round-column cores and their nearest-rounding datasets
KIND = "round-column" if ROUND else "trunc-column"
ROUNDING = "nearest rounding" if ROUND else "floor rounding"
DATASET = (f"sim-{SIDE:03d}-{CIN}-{COUT}-{LAYER}-trunc-"
           + ("frac0-extra0-round-" if ROUND else "") + f"nbits{NBITS}")


def main():
    for size, alg, m in CORES:
        (rtl,) = (ROOT / "rtl" / size).glob(f"conv-{alg}-*-m{m:02d}-*-{KIND}.sv")
        h = int(re.search(r"HADAMARD_SIZE\s*=\s*(\d+)", rtl.read_text()).group(1))
        assert h == m, (alg, h, m)
        data = f"rtl/{size}/data/{alg}/sim/{DATASET}/pack_data.sv"
        pack = (ROOT / data).read_text()
        const = lambda k: int(re.search(rf"localparam int {k} = (\d+);", pack).group(1))
        assert (const("NBITS"), const("N_CHANNEL_IN"), const("N_CHANNEL_OUT"), const("FEAT_INPUT_SIZE")) == \
            (NBITS, CIN, COUT, SIDE), alg
        words = CIN * SIDE * SIDE + CIN * COUT * h * h + CIN * COUT * 9
        naddr = max(16, (words - 1).bit_length())
        name = f"{rtl.stem}-nbits{NBITS}-cin{CIN}-cout{COUT}-{LAYER}-s{SIDE}"
        dst = ROOT / "rtl" / size / "synthesis" / name
        if dst.exists():
            shutil.rmtree(dst)
        for f in GENERIC:
            (dst / f).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(REF / f, dst / f)
        sv = f"rtl/{size}/data/{alg}/sv"
        (dst / "list-file.txt").write_text("\n".join([
            "rtl/csa/csa_lib.sv", "rtl/multip/multip.sv", "contrib/rtl/pack-def/pack_def.sv", data,
            f"{sv}/pack_param.sv", f"{sv}/mult_matrices.sv", f"rtl/{size}/{rtl.name}", "rtl/mem/mem.sv"]) + "\n")
        defines = [f"NADDR={naddr}", "LATENCY=1", "QUANT=8", f"NBITS={NBITS}", f"ASIC_NUM_MULT={m}", "ASIC_CAPTURE_SHM"]
        if naddr > 16:
            defines.append(f"ASIC_NADDR={naddr}")
        (dst / "list-define.txt").write_text("".join(f"-define {d}\n" for d in defines))
        (dst / "rtl-top-file.txt").write_text(f"rtl/{size}/{rtl.name}\n")
        (dst / "top-module.txt").write_text("Conv\n")
        tb = "rtl/conv8x8/testbench_stream_column_naddr.sv" if naddr > 16 else "rtl/stream-column/testbench_stream_column.sv"
        (dst / "testbench-file.txt").write_text(tb + "\n")
        pars = [f"NUM_MULT={m}", f"NBITS={NBITS}", f"N_CHANNEL_IN={CIN}", f"N_CHANNEL_OUT={COUT}",
                f"FEAT_INPUT_SIZE={SIDE}", f"FEAT_INPUT_WIDTH={SIDE}"] + ([f"NADDR={naddr}"] if naddr > 16 else [])
        (dst / "top-parameters.txt").write_text("\n".join(pars) + "\n")
        (dst / "WORKLOAD.md").write_text(
            f"# ASIC workload: ResNet-18 {LAYER} at full size ({SIDE}×{SIDE} with padding, output {SIDE - 2}×{SIDE - 2}), "
            f"Cin={CIN}, Cout={COUT}, NBITS={NBITS}, {ROUNDING} ({KIND})\n\n"
            f"Source RTL: `rtl/{size}/{rtl.name}`.\n\n"
            f"Workload package: `{data}` (`rtl/conv6x6/gen_real_workload_local.py --data-dir rtl/{size}/data/{alg} "
            f"--rounding floor --nbits {NBITS} --side 0`: the hub's gen_real_workload.workload, channel crop {CIN} × {COUT} of "
            f"layer1.0.conv1, scaled by the maximum to the ISCAS 2027 dataset range, Q8).\n\n"
            f"Top overrides: " + ", ".join(f"`{p}`" for p in pars) + ".\n\n"
            f"Package words: {words} (feature maps, reserved {CIN}·{COUT}·{h}² transformed weights, raw weights): "
            f"NADDR = {naddr}.\n\n"
            f"Written by `rtl/conv6x6/make_configs.py`; flow scripts copied from `{REF.name}` (conv4x4). "
            f"Synthesis was not run for this configuration.\n")
        print(size, name)


if __name__ == "__main__":
    main()
