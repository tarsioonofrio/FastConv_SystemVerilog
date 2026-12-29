#!/usr/bin/env python3
"""Rehearsal of scripts/fila.py without Cadence, in a clean clone of HEAD.

    python3 report/ensaio-dia4-20261229/ensaio.py <new empty work directory>

Stubs for genus, xrun, verilator and module are written to <work>/bin (never into the repository).  Their reports are
FICTITIOUS, stored in <work>/stub-out and only linked from the clone.  Exit status 1 if any check fails.
"""
import json
import os
import pathlib
import shutil
import subprocess
import sys

REPO = pathlib.Path(__file__).resolve().parents[2]
HERE = pathlib.Path(__file__).resolve().parent

STUB = r'''#!/usr/bin/env python3
# ENSAIO STUB: not a Cadence tool; every number it writes is made up.
import os, pathlib, re, sys, zlib
tool = pathlib.Path(sys.argv[0]).name
if tool == "module":
    sys.exit(0)
args = sys.argv[1:]
out_root = pathlib.Path(os.environ["ENSAIO_OUT"])
fail = dict(f.split("=", 1) for f in os.environ.get("STUB_FAIL", "").split(";") if f)

def call(stage, config):
    with open(out_root / "calls.log", "a") as f:
        f.write(f"{stage} {config}\n")

def link(path, target):
    if path.is_symlink():
        path.unlink()
    path.symlink_to(target)

if tool == "verilator":
    mdir = pathlib.Path(args[args.index("--Mdir") + 1])
    call("rtl", mdir.parent.name)
    missing = [a for a in args if a.endswith(".sv") and not a.startswith("-") and not os.path.isfile(a)]
    if missing:
        sys.exit(f"STUB verilator: missing {missing}")
    mdir.mkdir(parents=True, exist_ok=True)
    exe = mdir / ("V" + args[args.index("--top-module") + 1])
    exe.write_text("#!/bin/sh\necho 'STUB stream-column simulation passed: cycles=1'\n")
    exe.chmod(0o755)
    sys.exit(0)

cwd = pathlib.Path.cwd()
config = cwd.parent
out = out_root / config.name
out.mkdir(parents=True, exist_ok=True)
seed = zlib.crc32(config.name.encode())
top = (config / "top-module.txt").read_text().split()[0]

if tool == "xrun":
    call("gate", config.name)
    missing = [a for a in args if a.startswith("/") and not a.startswith("/pdk/") and not os.path.isfile(a)]
    if missing:
        sys.exit(f"STUB xrun: missing {missing}")
    if fail.get("xrun-mismatch") == config.name:  # assumed worst case: testbench $fatal but exit status 0
        log = "xmsim: *F,STUB: gate-level output golden mismatch count: 3\n"
    else:
        log = f"STUB stream-column simulation passed: cycles={30000 + seed % 1000}\n"
    (out / "xrun.log").write_text(log)
    link(cwd / "xrun.log", out / "xrun.log")
    (out / "dut.shm").mkdir(exist_ok=True)
    link(cwd / "dut.shm", out / "dut.shm")
    sys.exit(0)

if tool != "genus" or args[:1] != ["-f"]:
    sys.exit(f"STUB: unexpected call {tool} {args}")
if args[1] == "logical_synthesis.tcl":
    call("logical", config.name)
    if fail.get("genus-logical") == config.name:
        sys.exit("STUB genus: deliberate failure")
    repo = config.parents[3]
    missing = [s for s in (config / "list-file.txt").read_text().split() if not (repo / s).is_file()]
    if missing:
        sys.exit(f"STUB genus: missing {missing}")
    res = out / "logical-results"
    (res / "reports").mkdir(parents=True, exist_ok=True)
    (res / "gate_level").mkdir(exist_ok=True)
    area = 20000 + seed % 20000
    (res / "reports" / f"{top}_area.rpt").write_text(
        f"STUB - FICTITIOUS\n{top}   1000  {area * 0.7:.3f} {area * 0.3:.3f} {area:.3f}\n")
    for name in (f"{top}_logic_mapped.v", f"{top}_logic_mapped.db",
                 f"{top}_analysis_view_0p90v_25c_captyp_nominal.sdf"):
        (res / "gate_level" / name).write_text("STUB\n")
    link(cwd / "results", res)
elif args[1] == "power.tcl":
    call("power", config.name)
    for need in (config / "logical/results/gate_level" / f"{top}_logic_mapped.db", config / "sim/dut.shm"):
        if not need.exists():
            sys.exit(f"STUB genus: missing {need}")
    mw = 2 + seed % 800 / 100
    (out / "power_evaluation.txt").write_text(
        f"STUB - FICTITIOUS\n    Subtotal     0.0  0.0  0.0  {mw:.5e} 100.00%\n")
    link(cwd / "power_evaluation.txt", out / "power_evaluation.txt")
else:
    sys.exit(f"STUB genus: unexpected script {args[1]}")
'''

failures = []


def check(name, ok):
    print(("PASS " if ok else "FAIL ") + name, flush=True)
    if not ok:
        failures.append(name)


def main(work):
    work = pathlib.Path(work).resolve()
    work.mkdir(parents=True, exist_ok=True)
    if any(work.iterdir()):
        sys.exit(f"{work} is not empty")
    clone, bin_, home, out, logs = (work / n for n in ("clone", "bin", "home", "stub-out", "logs"))
    subprocess.run(["git", "clone", "-q", "--no-local", str(REPO), str(clone)], check=True)
    head = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=clone, text=True).strip()
    print("clone of", head)
    for d in (bin_, home, out):
        d.mkdir()
    for tool in ("genus", "xrun", "verilator", "module"):
        (bin_ / tool).write_text(STUB)
        (bin_ / tool).chmod(0o755)
    (home / ".bash_profile").write_text(f'export PATH="{bin_}:$PATH"\n')  # run_configs.sh uses bash -l
    env = dict(os.environ, HOME=str(home), PATH=f"{bin_}:{os.environ['PATH']}", ENSAIO_OUT=str(out))
    fila = [sys.executable, str(clone / "scripts/fila.py"), "--logs", str(logs)]

    lists = ["rtl/conv4x4/data/bsl16/configs.txt", "rtl/conv4x4/data/tsl16/configs.txt",
             "rtl/conv6x6/configs-round.txt", "rtl/conv6x6/configs.txt"]
    pre = subprocess.run([sys.executable, "scripts/preflight_configs.py", *lists], cwd=clone, capture_output=True,
                         text=True)
    print(pre.stdout.strip())
    check("preflight: 58 configurations, 0 with problems", pre.stdout.strip() == "58 configurations, 0 with problems")

    order = subprocess.check_output([*fila, "--dry-run"], cwd=clone, text=True).splitlines()
    broken, silent = order[4].split()[3], order[9].split()[3]
    print("injected: genus exit 1 in", broken, "\ninjected: gate mismatch with exit 0 in", silent)

    def launch(label, inject):
        (out / "calls.log").write_text("")
        e = dict(env, STUB_FAIL=f"genus-logical={broken};xrun-mismatch={silent}" if inject else "")
        p = subprocess.run(fila, cwd=clone, env=e, capture_output=True, text=True)
        (work / f"{label}.out").write_text(p.stdout + p.stderr)
        rows = json.loads((logs / "manifest.json").read_text())
        calls = [l.split() for l in (out / "calls.log").read_text().splitlines()]
        bad = sorted(r["config"] for r in rows if r["status"] != "OK")
        ran = sorted({c for _, c in calls})
        print(f"{label}: exit {p.returncode}, {len(rows)} rows, {len(bad)} not OK, {len(ran)} jobs called tools, "
              f"{len(calls)} tool calls")
        shutil.copy(logs / "tabela.csv", work / f"tabela-{label}.csv")
        return p.returncode, rows, bad, ran

    code, rows, bad, ran = launch("run1", True)
    check("run1: all 58 jobs attempted", len(ran) == 58 and all(r["tentativas"] == 1 for r in rows))
    check("run1: only the 2 injected jobs FALHA, exit 1", code == 1 and bad == sorted([broken, silent]))
    table = (logs / "tabela.csv").read_text().splitlines()
    check("run1: table has 58 rows, the 2 failed included",
          len(table) == 59 and sum(",FALHA," in l for l in table) == 2)
    for r in rows:
        if r["status"] != "OK":
            print("  ", r["ordem"], r["motivo"], "|", r["config"])

    code, rows, bad, ran = launch("run2", True)
    check("run2 (failure kept): only the 2 failed jobs rerun", ran == sorted([broken, silent]) and len(bad) == 2)
    code, rows, bad, ran = launch("run3", False)
    check("run3 (failure removed): only the 2 failed jobs rerun, all OK, exit 0",
          ran == sorted([broken, silent]) and not bad and code == 0)
    code, rows, bad, ran = launch("run4", False)
    check("run4: nothing rerun", not ran and code == 0)

    names = ("logical/results", "power/power_evaluation.txt", "sim/xrun.log")
    inside = [clone / "rtl" / r["arch"] / "synthesis" / r["config"] / n for r in rows for n in names]
    check("fictitious reports only linked from the 58 configurations", all(p.is_symlink() for p in inside))
    check("no tracked file of the clone changed",
          subprocess.run(["git", "diff", "--quiet", "HEAD"], cwd=clone).returncode == 0)
    for src, dst in (("tabela-run1.csv", "tabela-FICTICIA-run1.csv"), ("tabela-run3.csv", "tabela-FICTICIA-run3.csv"),
                     ("logs/manifest.csv", "manifest.csv")):
        (HERE / dst).write_text((work / src).read_text().replace(str(work), "<work>"))
    print("failed checks:", len(failures))
    return 1 if failures else 0


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    sys.exit(main(sys.argv[1]))
