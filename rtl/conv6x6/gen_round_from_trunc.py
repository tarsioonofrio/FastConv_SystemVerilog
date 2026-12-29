#!/usr/bin/env python3
"""Nearest-rounding golden (round-column contract, F = G = 0) from a versioned trunc-column dataset.

The inputs are read back from d.txt and g.txt of the floor dataset, so both roundings see exactly the same workload and
``acts.npz`` is not needed.  Writes ``sim-...-trunc-frac0-extra0-round-nbits<N>`` next to it and checks that the new
d.txt and g.txt are byte-identical to the old ones.  Run with the fast-convolution-rtl interpreter:

    /tmp/fcr-venv/bin/python rtl/conv6x6/gen_round_from_trunc.py rtl/conv6x6/data/bsn36 sim-042-16-16-l10c1-trunc-nbits16
"""
from __future__ import annotations

import importlib.util
import json
import pathlib
import re
import sys

import numpy as np

from fast_convolution.config import read_init
from fast_convolution.project import read_quant_if_exists
from fast_convolution.repo import Repo
from fast_convolution.simulation import SimulationPayload, run_simulation

PILOT = pathlib.Path(__file__).resolve().parents[4] / "frentes" / "precisao-quantizada" / "piloto"
spec = importlib.util.spec_from_file_location("gen_real_workload", PILOT / "gen_real_workload.py")
grw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(grw)


def main(data_dir, dataset):
    """``dataset``: a name under <data_dir>/sim, or the path of a dataset of another algorithm (same inputs)."""
    repo = Repo(pathlib.Path(data_dir).resolve())
    src = pathlib.Path(dataset).resolve() if "/" in dataset else repo.dir_sim / dataset
    dataset = src.name
    pack = (src / "pack_data.sv").read_text()
    const = lambda k: int(re.search(rf"localparam int {k} = (\d+);", pack).group(1))
    nbits, cin, cout, side = (const(k) for k in ("NBITS", "N_CHANNEL_IN", "N_CHANNEL_OUT", "FEAT_INPUT_SIZE"))
    d = np.loadtxt(src / "d.txt", dtype=np.int64).reshape(1, cin, side, side)
    g = np.loadtxt(src / "g.txt", dtype=np.int64)[-cout * cin * 9:].reshape(cout, cin, 3, 3)
    dim, c_len, b_len, a_len = read_init(repo)
    quant = read_quant_if_exists(repo)
    scale = 2 ** quant["bits"]
    suffix = dataset.removeprefix("sim-").replace(f"-trunc-nbits{nbits}", f"-trunc-frac0-extra0-round-nbits{nbits}")
    assert suffix.endswith(f"-trunc-frac0-extra0-round-nbits{nbits}"), dataset
    payload = SimulationPayload(
        repo=repo, dim=dim, a_len=a_len, b_len=b_len, c_len=c_len,
        feature=d / scale, feature_quant=d, feature_info=None, image_side=side,
        quant_data=quant, suffix=suffix, weight_info=None, weight=g / scale, weight_quant=g,
        channel_in=cin, channel_out=cout, export_c_headers=False,
        truncated_weight_transform=True, weight_rounding="nearest", weight_frac_bits=0, extra_frac_bits=0, nbits=nbits)
    run_simulation(payload, False)
    out = repo.dir_sim / f"sim-{suffix}"
    grw.wrap_long_lines(out / "pack_data.sv")
    for name in ("d.txt", "g.txt"):
        assert (out / name).read_bytes() == (src / name).read_bytes(), f"{name} differs from the floor dataset"
    meta = json.loads((out / "generation.json").read_text())
    meta["generator"] = {"method": f"gen_round_from_trunc.py (d.txt/g.txt of {dataset}) + "
                                   "fast_convolution.simulation.run_simulation",
                         "project": "fast-convolution-rtl b10428b"}
    meta["workload"].update(json.loads((src / "generation.json").read_text())["workload"],
                            rounding="nearest", truncated_weight_transform=True)
    (out / "generation.json").write_text(json.dumps(meta, indent=2) + "\n")
    print(out)


if __name__ == "__main__":
    main(*sys.argv[1:3])
