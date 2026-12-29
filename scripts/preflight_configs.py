#!/usr/bin/env python3
"""Static preflight of ASIC configurations, before a simulation/synthesis campaign.

    scripts/preflight_configs.py rtl/conv4x4/data/bsl16/configs.txt rtl/conv6x6/configs.txt

Each line of a configs file is "<arch> <configuration>". For every configuration it checks that the descriptor
files exist, that every source they list is tracked by git (a clone on another machine gets it), that
rtl-top-file is in list-file and that the flow scripts are present. It runs no tool and simulates nothing.
Exit status 1 if anything is missing.
"""
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
DESCRIPTORS = ["list-file.txt", "list-define.txt", "testbench-file.txt", "rtl-top-file.txt", "top-module.txt",
               "top-parameters.txt"]
FLOW = ["logical/run.sh", "logical/logical_synthesis.tcl", "power/run.sh", "sim/run.sh", "sim/args.txt",
        "scripts/constraints.sdc"]


def problems(arch, config, tracked):
    base = f"rtl/{arch}/synthesis/{config}"
    out = [f"missing or untracked: {base}/{f}" for f in DESCRIPTORS + FLOW if f"{base}/{f}" not in tracked]
    if out:
        return out
    text = {f: (ROOT / base / f).read_text().split() for f in DESCRIPTORS}
    sources = text["list-file.txt"] + text["testbench-file.txt"]
    out += [f"missing or untracked source: {s}" for s in sources if s not in tracked]
    out += [f"rtl-top-file not in list-file: {s}" for s in text["rtl-top-file.txt"] if s not in text["list-file.txt"]]
    return out


def main(files):
    tracked = set(subprocess.run(["git", "ls-files"], cwd=ROOT, check=True, capture_output=True,
                                 text=True).stdout.splitlines())
    total = bad = 0
    for name in files:
        for line in pathlib.Path(name).read_text().splitlines():
            if not line.strip() or line.startswith("#"):
                continue
            arch, config = line.split()[:2]
            total += 1
            found = problems(arch, config, tracked)
            bad += bool(found)
            for p in found:
                print(f"{config}: {p}")
    print(f"{total} configurations, {bad} with problems")
    return 1 if bad or not total else 0


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    sys.exit(main(sys.argv[1:]))
