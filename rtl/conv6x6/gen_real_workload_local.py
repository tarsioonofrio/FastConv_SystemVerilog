#!/usr/bin/env python3
"""Real-workload golden for any streaming algorithm folder, on any machine (2026-12-27).

Same recipe as the hub's ``frentes/precisao-quantizada/piloto/gen_real_workload.py`` (it is imported, so the workload
crop and scaling, ``workload()``, and the line wrapping, ``wrap_long_lines()``, are literally the same code), with three
differences that the hub script hard-codes:

- the algorithm folder is given as a path (``--data-dir``), so conv6x6/conv8x8 and new conv4x4 algorithms (bsl16) work
  without editing the hub's ``--alg`` list or its Paxos-only ``DATA`` path;
- ``--rounding floor`` produces the golden of the ``trunc-column`` RTLs (floor in the weight transform and product),
  named ``sim-<side>-<cin>-<cout>-<layer>-trunc-nbits<N>`` like the floor datasets ``sim-032-3-12-normal-trunc-nbits16``;
  ``--rounding nearest`` (default) is the hub's ``...-trunc-frac<F>-extra<G>-round-nbits<N>`` contract of the
  ``round-column`` RTLs;
- ``fast_convolution`` is the installed package of the running interpreter (fast-convolution-rtl b10428b = origin/master
  in /tmp/fcr-venv), not the Paxos checkout.

Run with the fast-convolution-rtl interpreter, from anywhere:

    /tmp/fcr-venv/bin/python rtl/conv6x6/gen_real_workload_local.py --data-dir rtl/conv4x4/data/bsl16 --nbits 16 --side 0 \
        --layer layer2.1.conv1
"""

from __future__ import annotations

import argparse
import importlib.util
import json
import pathlib

import numpy as np

HUB = pathlib.Path(__file__).resolve().parents[4]
PILOT = HUB / "frentes" / "precisao-quantizada" / "piloto"

spec = importlib.util.spec_from_file_location("gen_real_workload", PILOT / "gen_real_workload.py")
grw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(grw)

from fast_convolution.config import read_init  # noqa: E402
from fast_convolution.project import read_quant_if_exists  # noqa: E402
from fast_convolution.repo import Repo  # noqa: E402
from fast_convolution.simulation import SimulationPayload, run_simulation  # noqa: E402


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--data-dir", required=True, help="algorithm folder (config/, sim/), e.g. rtl/conv6x6/data/bsn36")
    ap.add_argument("--rounding", choices=["nearest", "floor"], default="nearest")
    ap.add_argument("--frac", type=int, default=0)
    ap.add_argument("--extra", type=int, default=0)
    ap.add_argument("--nbits", type=int, required=True)
    ap.add_argument("--layer", default="layer1.0.conv1")
    ap.add_argument("--img", type=int, default=0)
    ap.add_argument("--cin", type=int, default=16)
    ap.add_argument("--cout", type=int, default=16)
    ap.add_argument("--side", type=int, default=32, help="image side with padding; 0 = the whole layer")
    a = ap.parse_args()
    if a.rounding == "floor" and (a.frac or a.extra):
        ap.error("--rounding floor is the plain trunc-column contract (F = G = 0)")
    data_dir = pathlib.Path(a.data_dir).resolve()
    repo = Repo(data_dir)
    dim, c_len, b_len, a_len = read_init(repo)
    quant = read_quant_if_exists(repo)
    side = a.side or np.load(grw.ACTS)[f"x_{a.layer}"].shape[-1]
    feat, wght = grw.workload(a.layer, a.img, a.cin, a.cout, side)
    scale = 2 ** quant["bits"]
    tag = a.layer.replace("layer", "l").replace(".conv", "c").replace(".", "")
    if a.rounding == "nearest":
        suffix = f"{side:03d}-{a.cin}-{a.cout}-{tag}-trunc-frac{a.frac}-extra{a.extra}-round-nbits{a.nbits}"
    else:
        suffix = f"{side:03d}-{a.cin}-{a.cout}-{tag}-trunc-nbits{a.nbits}"
    payload = SimulationPayload(
        repo=repo, dim=dim, a_len=a_len, b_len=b_len, c_len=c_len,
        feature=feat, feature_quant=(feat * scale).astype(int), feature_info=None, image_side=side,
        quant_data=quant, suffix=suffix, weight_info=None, weight=wght, weight_quant=(wght * scale).astype(int),
        channel_in=a.cin, channel_out=a.cout, export_c_headers=False,  # keeps the versioned clib/ untouched
        truncated_weight_transform=True, weight_rounding=a.rounding, weight_frac_bits=a.frac,
        extra_frac_bits=a.extra, nbits=a.nbits)
    run_simulation(payload, False)
    out = repo.dir_sim / f"sim-{suffix}"
    grw.wrap_long_lines(out / "pack_data.sv")
    meta = json.loads((out / "generation.json").read_text())
    meta["generator"] = {"method": "gen_real_workload_local.py (payload real, hub gen_real_workload.workload) + "
                                   "fast_convolution.simulation.run_simulation",
                         "project": "fast-convolution-rtl b10428b + fast-conv/frentes/precisao-quantizada/piloto"}
    meta["workload"].update(layer=a.layer, image=a.img, scaling="max to the sim-032-3-12-normal range")
    (out / "generation.json").write_text(json.dumps(meta, indent=2) + "\n")
    print(out)


if __name__ == "__main__":
    main()
