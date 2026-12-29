#!/usr/bin/env python3
"""Queue of configurations on top of rtl/conv6x6/run_configs.sh, one job at a time, with a manifest.

    scripts/fila.py [--logs DIR] [--dry-run] [--tabela] [configs files...]

Each job is run_configs.sh on a one-line list (RTL simulation, synthesis, gate-level simulation, power), so the
flow recipe stays in one place; RTL=0 and FLOW are passed through from the environment (FLOW=0 is not supported).
Order: smoke job (first of the pairs), bsl16/tsl16 pairs, round 6x6/8x8, the rest, trunc last.  A failed job does
not stop the queue.  A job is OK only if the flow exited 0, the gate-level log says "simulation passed" without
mismatch and the power report exists (run_configs.sh alone records a mismatch with exit 0 as done).  Relaunching
skips the OK jobs; before retrying a failed or interrupted one, its power report is renamed so run_configs.sh does not skip it.
<logs>/manifest.{json,csv} is rewritten after every change and <logs>/tabela.{csv,md} at the end.
Run it inside tmux with a login shell.  Exit status 1 if any job is not OK.
"""
import argparse
import csv
import datetime
import json
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
RUNNER = "rtl/conv6x6/run_configs.sh"
LISTS = ["rtl/conv4x4/data/bsl16/configs.txt", "rtl/conv4x4/data/tsl16/configs.txt",
         "rtl/conv6x6/configs-round.txt", "rtl/conv6x6/configs.txt"]
GROUPS = ["fumaca", "par-bsl16-tsl16", "round-6x6-8x8", "resto", "trunc"]
PERIOD_NS = 2.0  # clock of scripts/constraints.sdc (500 MHz)
FIELDS = ["ordem", "grupo", "arch", "config", "status", "motivo", "tentativas", "inicio", "fim", "log"]
TABLE = ["config", "arch", "status", "area_um2", "potencia_mw", "ciclos", "energia_uj", "motivo"]


def read_lists(files):
    jobs = {}
    for name in files:
        for line in pathlib.Path(name).read_text().splitlines():
            if line.strip() and not line.startswith("#"):
                arch, config = line.split()[:2]
                jobs.setdefault((arch, config), None)
    return list(jobs)


def pair_key(arch, config):
    """(multiplier level, workload) of a round-column bsl16/tsl16 configuration with a 16x16 workload, else None."""
    m = re.match(r"conv-(bsl16|tsl16)-.*rowconst\d+-round-column-frac0-extra0-nbits16(-mult\d+)?-(cin16-cout16-.*)$",
                 config)
    if arch != "conv4x4" or not m:
        return None
    level = {None: 0, "-mult14": 1, "-mult16": 1, "-mult28": 2, "-mult32": 2}[m[2]]
    return level, m[3]


def ordered(jobs):
    """[(group, arch, config)] in execution order."""
    keys = {j: pair_key(*j) for j in jobs}
    sides = {}
    for (arch, config), key in keys.items():
        if key:
            sides.setdefault(key, {})[config.split("-")[1]] = (arch, config)
    pairs = [j for s in sides.values() if len(s) == 2 for j in (s["bsl16"], s["tsl16"])]
    out = [(1, *j) for j in pairs]
    for arch, config in jobs:
        if (arch, config) not in pairs:
            group = 4 if "-trunc-column" in config else 2 if arch != "conv4x4" and "-round-column" in config else 3
            out.append((group, arch, config))
    out.sort(key=lambda j: j[0])  # stable: keeps the file and pair order inside each group
    if out:
        out[0] = (0, *out[0][1:])
    return [(GROUPS[g], a, c) for g, a, c in out]


def now():
    return datetime.datetime.now().isoformat(timespec="seconds")


def write(path, text):
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(text)
    tmp.replace(path)


def write_csv(path, fields, rows):
    tmp = path.with_name(path.name + ".tmp")
    with open(tmp, "w", newline="") as f:
        w = csv.DictWriter(f, fields, extrasaction="ignore")
        w.writeheader()
        w.writerows(rows)
    tmp.replace(path)


def save(logs, rows):
    write(logs / "manifest.json", json.dumps(rows, indent=1) + "\n")
    write_csv(logs / "manifest.csv", FIELDS, rows)


def text(path):
    return path.read_text(errors="replace") if path.is_file() else ""


def verdict(config_dir, status):
    """(OK or FALHA, reason) from the lines run_configs.sh added to its status file."""
    flow = [l for l in status if l.startswith("flow ")]
    if not flow:
        return "FALHA", "run_configs.sh sem linha de fluxo"
    if "skip (RTL failed)" in flow[-1]:
        return "FALHA", "simulacao RTL falhou"
    code = re.search(r": exit (\d+)", flow[-1])
    if code and code[1] != "0":
        return "FALHA", f"fluxo saiu com {code[1]}"
    gate = text(config_dir / "sim/xrun.log")
    if "simulation passed" not in gate or re.search("mismatch count", gate, re.I):
        return "FALHA", "simulacao de portas sem 'simulation passed' ou com mismatch"
    if not text(config_dir / "power/power_evaluation.txt"):
        return "FALHA", "sem relatorio de potencia"
    return "OK", ""


def run_job(logs, row):
    config_dir = ROOT / "rtl" / row["arch"] / "synthesis" / row["config"]
    job = logs / "jobs" / row["config"]
    job.mkdir(parents=True, exist_ok=True)
    report = config_dir / "power/power_evaluation.txt"
    if (job / "list").exists() and report.exists():  # left by a failed or interrupted attempt
        report.rename(report.with_name(f"power_evaluation.falha-{datetime.datetime.now():%Y%m%d-%H%M%S}.txt"))
    (job / "list").write_text(f"{row['arch']} {row['config']}\n")
    before = len(text(job / "status").splitlines())
    with open(job / "runner.log", "a") as out:
        subprocess.run(["bash", RUNNER, str(job / "list"), str(job)], cwd=ROOT, stdout=out,
                       stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL)
    flow_log = job / f"flow-{row['config']}.log"
    row["log"] = str(flow_log if flow_log.exists() else job / "runner.log")
    return verdict(config_dir, text(job / "status").splitlines()[before:])


def results(row):
    """Area, power, cycles and energy of an OK job, from the Genus reports and the gate-level log."""
    out = dict(row)
    if row["status"] != "OK":
        return out
    d = ROOT / "rtl" / row["arch"] / "synthesis" / row["config"]
    for report in sorted((d / "logical/results/reports").glob("*_area.rpt")):
        for line in text(report).splitlines():
            t = line.split()
            if len(t) >= 5 and t[0].lower() in ("conv", "system"):
                out["area_um2"] = float(t[-1])
                break
    power = re.search(r"^\s*Subtotal\s+\S+\s+\S+\s+\S+\s+(\S+)", text(d / "power/power_evaluation.txt"), re.M)
    cycles = re.search(r"\bcycles=(\d+)", text(d / "sim/xrun.log"))
    if power:
        out["potencia_mw"] = float(power[1])
    if cycles:
        out["ciclos"] = int(cycles[1])
    if power and cycles:
        out["energia_uj"] = round(float(power[1]) * int(cycles[1]) * PERIOD_NS * 1e-6, 4)
    return out


def table(logs, rows):
    data = [results(r) for r in rows]
    write_csv(logs / "tabela.csv", TABLE, data)
    md = ["| " + " | ".join(TABLE) + " |", "|---" * len(TABLE) + "|"]
    md += ["| " + " | ".join(str(r.get(k, "")) for k in TABLE) + " |" for r in data]
    write(logs / "tabela.md", "\n".join(md) + "\n")


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--logs", default="work/fila", type=pathlib.Path)
    ap.add_argument("--dry-run", action="store_true", help="only print the order")
    ap.add_argument("--tabela", action="store_true", help="only rebuild the table from the manifest")
    ap.add_argument("lists", nargs="*")
    a = ap.parse_args()
    logs = a.logs.resolve()
    manifest = logs / "manifest.json"
    old = {(r["arch"], r["config"]): r for r in json.loads(manifest.read_text())} if manifest.exists() else {}
    if a.tabela:
        table(logs, list(old.values()))
        return 0
    jobs = ordered(read_lists(a.lists or [ROOT / f for f in LISTS]))
    if a.dry_run:
        for i, job in enumerate(jobs, 1):
            print(i, *job)
        return 0
    logs.mkdir(parents=True, exist_ok=True)
    rows = []
    for i, (group, arch, config) in enumerate(jobs, 1):
        row = {"status": "PENDENTE", "motivo": "", "tentativas": 0, "inicio": "", "fim": "", "log": ""}
        row.update(old.get((arch, config), {}))
        row.update(ordem=i, grupo=group, arch=arch, config=config)
        rows.append(row)
    # jobs of an earlier launch that are not in this list stay in the manifest
    listed = {(r["arch"], r["config"]) for r in rows}
    rows += [r for k, r in old.items() if k not in listed]
    save(logs, rows)
    for row in rows[:len(jobs)]:
        if row["status"] == "OK":
            continue
        row.update(status="EXECUTANDO", motivo="", inicio=now(), fim="")
        save(logs, rows)
        try:
            status, reason = run_job(logs, row)
        except OSError as e:
            status, reason = "FALHA", str(e)
        row.update(status=status, motivo=reason, fim=now(), tentativas=row["tentativas"] + 1)
        save(logs, rows)
        print(f"{row['ordem']}/{len(jobs)} {status} {row['config']} {reason}", flush=True)
    table(logs, rows)
    bad = sum(r["status"] != "OK" for r in rows)
    print(f"{len(rows)} jobs, {bad} not OK; table in {logs / 'tabela.md'}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
