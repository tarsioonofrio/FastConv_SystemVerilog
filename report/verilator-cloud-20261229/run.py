#!/usr/bin/env python3
"""Simulacao RTL (Verilator) dos nucleos de convolucao rapida e comparacao bit a bit com o s.txt versionado.

Uso (de qualquer diretorio):
    python3 report/verilator-cloud-20261229/run.py [--jobs N] [--only REGEX] [--work DIR] [--negative]

Cada configuracao usa list-file.txt, list-define.txt, testbench-file.txt e top-parameters.txt do diretorio de
sintese (mesma receita de scripts/sim-config.sh). Uma configuracao so passa se: (1) o testbench imprime
"simulation passed" (comparacao interna com const_feat_out do pack_data.sv) e (2) a memoria de saida gravada por
output_dump.sv e igual, palavra a palavra, ao s.txt do mesmo dataset, com pelo menos uma palavra comparada.

--negative roda os controles negativos (referencias alteradas devem falhar) em vez das configuracoes.
Usa o `verilator` do PATH e grava results-<versao>.csv / .md (ou negative-<versao>.csv / .md) ao lado deste
arquivo. Com --only, acrescenta o sufixo -partial para nao sobrescrever a tabela completa.
"""
from __future__ import annotations

import argparse
import concurrent.futures as cf
import csv
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
TCN4 = "rtl/conv2x2/conv-tcn4-i24-h13-t08-o4-m04-stream08-prefetch8-rowconst4-"


def read_lines(path):
    return [s for s in (l.strip() for l in path.read_text().splitlines()) if s and not s.startswith("#")]


def collect_configs():
    """(familia, nome, dir de sintese, {arquivo original: substituto})"""
    out = []
    for listing in ("rtl/conv4x4/data/bsl16/configs.txt", "rtl/conv6x6/configs.txt"):
        for line in read_lines(ROOT / listing):
            arch, cfg = line.split()
            fam = arch + ("-bsl16-" + ("subexpression" if "subexpression" in cfg else "rowconst")
                          if "bsl16" in cfg else "-" + cfg.split("-")[1])
            out.append((fam, cfg, ROOT / "rtl" / arch / "synthesis" / cfg, {}))
    syn = ROOT / "rtl/conv2x2/synthesis"
    for d in sorted(syn.glob("conv-tcn4-*-rowconst4-round-column-*")):
        out.append(("conv2x2-tcn4-rowconst", d.name, d, {}))
        # O nucleo subexpression nao tem config de sintese: a mesma config rowconst com o RTL trocado.
        swap = {TCN4 + "round-column.sv": TCN4 + "subexpression-round-column.sv"}
        out.append(("conv2x2-tcn4-subexpression",
                    d.name.replace("rowconst4-round", "rowconst4-subexpression-round") + " (derivada)", d, swap))
    return out


def load_config(cdir, swap):
    files = read_lines(cdir / "list-file.txt")
    for old, new in swap.items():
        assert files.count(old) == 1, f"{cdir.name}: {old} nao esta no list-file.txt"
        files[files.index(old)] = new
    tbs = read_lines(cdir / "testbench-file.txt")
    defs = [l.split(None, 1)[1] for l in read_lines(cdir / "list-define.txt")
            if l.startswith("-define ") and "CAPTURE_SHM" not in l]
    params = dict(l.split("=", 1) for l in read_lines(cdir / "top-parameters.txt"))
    packs = [f for f in files if f.endswith("/pack_data.sv")]
    assert len(packs) == 1, f"{cdir.name}: esperado um pack_data.sv"
    return files, tbs, defs, params, ROOT / packs[0]


def check_params(params, defs, pack_text):
    """Parametros que o testbench tira do pack_data/defines precisam bater com top-parameters.txt."""
    bad = []
    for k in ("NBITS", "N_CHANNEL_IN", "N_CHANNEL_OUT", "FEAT_INPUT_SIZE"):
        m = re.search(rf"localparam int {k} = (\d+);", pack_text)
        if k in params and (not m or m.group(1) != params[k]):
            bad.append(f"{k}: top-parameters={params[k]} pack_data={m.group(1) if m else '?'}")
    d = dict(x.split("=", 1) for x in defs if "=" in x)
    if "NUM_MULT" in params and d.get("ASIC_NUM_MULT") != params["NUM_MULT"]:
        bad.append("NUM_MULT difere de ASIC_NUM_MULT")
    return "; ".join(bad)


def compare(bank_path, ref_path, n_out):
    """Compara o canto FEAT_OUTPUT_SIZE de cada canal da memoria fisica com s.txt.

    A memoria do testbench e (canal, linha, coluna); o s.txt versionado e (canal, coluna, linha), isto e, a
    transposta por canal do const_feat_out do pack_data.sv (conferido nos datasets usados)."""
    bank = [int(x) for x in bank_path.read_text().split()]
    ref = [int(x) for x in ref_path.read_text().split()]
    side = math.isqrt(len(ref) // n_out)
    phys = math.isqrt(len(bank) // n_out)
    if not ref or side * side * n_out != len(ref) or phys * phys * n_out != len(bank) or phys < side:
        return 0, -1, f"tamanhos incompativeis: s.txt={len(ref)} memoria={len(bank)}"
    n = ndiff = 0
    first = ""
    for o in range(n_out):
        for r in range(side):
            for c in range(side):
                got, exp = bank[o * phys * phys + r * phys + c], ref[o * side * side + c * side + r]
                n += 1
                if got != exp:
                    ndiff += 1
                    first = first or f"ch={o} row={r} col={c} got={got} expected={exp}"
    return n, ndiff, first


def simulate(cdir, swap, out, pack_override=None):
    """Compila e roda uma configuracao. Devolve um dict com status e evidencias."""
    files, tbs, defs, params, pack = load_config(cdir, swap)
    res = {"status": "ERRO", "compared": 0, "diffs": "", "cycles": "", "warnings": "", "detail": "",
           "reference": os.path.relpath(pack.parent / "s.txt", ROOT)}
    bad = check_params(params, defs, pack.read_text())
    if bad:
        res["detail"] = "config inconsistente: " + bad
        return res
    if pack_override:
        files = [str(pack_override) if ROOT / f == pack else f for f in files]
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)
    tb_text = "".join((ROOT / t).read_text() for t in tbs)
    top = re.search(r"^module +(tb[a-z0-9_]*)", tb_text, re.M).group(1)
    gpar = [f"-G{k}={v}" for k, v in params.items()
            if k != "NBITS" and re.search(rf"parameter[^;=\n]*\b{k}\b", tb_text)]
    nbits = [f"+define+NBITS={params['NBITS']}"] if "NBITS" in params else []
    cmd = ["verilator", "-j", "1", "-DSIMULATION", "--top-module", top, *gpar, *nbits,
           *[f"+define+{d}" for d in defs], "-Wno-fatal", "--Mdir", str(out / "obj"), "--binary",
           *files, *tbs, str(HERE / "output_dump.sv")]
    (out / "command.txt").write_text(" ".join(cmd) + "\n")
    build = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
    log = build.stdout + build.stderr
    (out / "build.log").write_text(log)
    res["warnings"] = len(re.findall(r"^%Warning", log, re.M))
    if build.returncode:
        errs = [l for l in log.splitlines() if l.startswith("%Error")] or log.strip().splitlines()[-3:]
        unsup = [l for l in errs if re.search("unsupported", l, re.I)]
        res["status"] = "NAO_SUPORTADO" if unsup else "ERRO_BUILD"
        res["detail"] = (unsup or errs)[0]
        return res
    try:
        run = subprocess.run([str(out / "obj" / f"V{top}")], cwd=out, capture_output=True, text=True, timeout=3600)
    except subprocess.TimeoutExpired:
        res["status"], res["detail"] = "FALHOU", "tempo limite de 3600 s"
        return res
    log = run.stdout + run.stderr
    (out / "run.log").write_text(log)
    passed = re.search(r"simulation passed.*?cycles_to_end=(\d+)", log)
    if run.returncode or not passed:
        lines = log.splitlines()
        key = [l for l in lines if l.startswith("ERROR")] or [l for l in lines if re.search("fatal|%Error", l, re.I)]
        res["status"], res["detail"] = "FALHOU", (key or lines[-1:] or ["sem saida"])[0]
        return res
    res["cycles"] = passed.group(1)
    n, ndiff, first = compare(out / "output_bank.txt", pack.parent / "s.txt", int(params["N_CHANNEL_OUT"]))
    res.update(compared=n, diffs=ndiff, detail=first)
    res["status"] = "PASSOU" if n > 0 and ndiff == 0 else "FALHOU"
    return res


def run_one(item, work):
    fam, name, cdir, swap = item
    t = time.time()
    try:
        res = simulate(cdir, swap, work / name.replace(" (derivada)", "-derivada"))
    except Exception as e:  # registra em vez de derrubar a campanha
        res = {"status": "ERRO", "detail": repr(e)}
    return {"family": fam, "config": name, **res, "seconds": round(time.time() - t, 1)}


def negative_controls(configs, work):
    """Para uma configuracao por familia: (a) s.txt alterado deve ser acusado pela comparacao do script;
    (b) pack_data.sv alterado (const_feat_out) deve fazer o testbench falhar."""
    first_of = {}
    for item in configs:
        first_of.setdefault(item[0], item)
    rows = []
    for fam, (_, name, cdir, swap) in first_of.items():
        out = work / "negative" / fam
        base = simulate(cdir, swap, out)
        row = {"family": fam, "config": name, "baseline": base["status"]}
        if base["status"] != "PASSOU":  # sem simulacao valida nao ha o que alterar
            row["s_txt_alterado"] = row["pack_data_alterado"] = "nao executado: " + base["detail"]
            print(row, flush=True)
            rows.append(row)
            continue
        _, _, _, params, pack = load_config(cdir, swap)

        ref = (pack.parent / "s.txt").read_text().split()
        ref[-1] = str(int(ref[-1]) + 1)  # ultima palavra: garante que a varredura vai ate o fim
        (out / "s_alterado.txt").write_text("\n".join(ref) + "\n")
        n, ndiff, first = compare(out / "output_bank.txt", out / "s_alterado.txt", int(params["N_CHANNEL_OUT"]))
        row["s_txt_alterado"] = f"detectado ({ndiff} de {n}: {first})" if ndiff == 1 else f"NAO DETECTADO ({ndiff})"

        text, count = re.subn(r"(const_feat_out\[\d+\]\s*=\s*'\{\s*)(-?\d+)",
                              lambda m: m.group(1) + str(int(m.group(2)) + 1), pack.read_text())
        assert count == 1
        mutated = out.with_name(fam + "-pack") / "pack_data.sv"
        mutated.parent.mkdir(parents=True, exist_ok=True)
        mutated.write_text(text)
        bad = simulate(cdir, swap, out.with_name(fam + "-packbuild"), pack_override=mutated)
        ok = bad["status"] == "FALHOU" and "ERROR COLUMN WRITE GOLDEN" in bad["detail"]
        row["pack_data_alterado"] = ("detectado: " if ok else "NAO DETECTADO: ") + bad["detail"]
        print(row, flush=True)
        rows.append(row)
    return rows


def write_tables(stem, rows, header_lines, outdir=HERE):
    keys = list(dict.fromkeys(k for r in rows for k in r))
    with open(outdir / f"{stem}.csv", "w", newline="") as f:
        w = csv.DictWriter(f, keys, lineterminator="\n")
        w.writeheader()
        w.writerows(rows)
    cell = lambda v: str(v).replace("|", "\\|").replace("\n", " ")
    md = header_lines + ["", "| " + " | ".join(keys) + " |", "|" + " --- |" * len(keys)]
    md += ["| " + " | ".join(cell(r.get(k, "")) for k in keys) + " |" for r in rows]
    (outdir / f"{stem}.md").write_text("\n".join(md) + "\n")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--only", help="expressao regular sobre o nome da configuracao ou familia")
    ap.add_argument("--work", type=Path, default=Path(tempfile.gettempdir()) / "fastconv-verilator")
    ap.add_argument("--negative", action="store_true")
    args = ap.parse_args()
    args.work = args.work.resolve()
    configs = collect_configs()
    if args.only:
        configs = [c for c in configs if re.search(args.only, c[0] + " " + c[1])]
    version = subprocess.check_output(["verilator", "--version"], text=True).strip()
    git = lambda *a: subprocess.check_output(["git", "-C", str(ROOT), *a], text=True).strip()
    commit = git("log", "-1", "--format=%H", "--", "rtl", "contrib", "scripts")
    dirty = " (com mudancas locais)" if git("status", "--porcelain", "--", "rtl", "contrib", "scripts") else ""
    header = [f"Verilator: {version}", f"Ultimo commit em rtl/, contrib/, scripts/: {commit}{dirty}"]
    suffix = "-" + version.split()[1] + ("-partial" if args.only else "")
    if args.negative:
        rows = negative_controls(configs, args.work)
        write_tables("negative" + suffix, rows, ["# Controles negativos (gerado por run.py)", ""] + header)
        ok = all(r["s_txt_alterado"].startswith("detectado") and r["pack_data_alterado"].startswith("detectado")
                 for r in rows if r["baseline"] == "PASSOU")
        ok = ok and any(r["baseline"] == "PASSOU" for r in rows)
        sys.exit(0 if ok and rows else 1)
    rows = [None] * len(configs)
    with cf.ThreadPoolExecutor(args.jobs) as ex:
        futs = {ex.submit(run_one, c, args.work): i for i, c in enumerate(configs)}
        for k, f in enumerate(cf.as_completed(futs), 1):
            r = rows[futs[f]] = f.result()
            print(f"[{k}/{len(configs)}] {r['status']} {r['config']} ({r['seconds']} s) {r.get('detail', '')}",
                  flush=True)
    count = {}
    for r in rows:
        count[r["status"]] = count.get(r["status"], 0) + 1
    summary = ", ".join(f"{k}: {v}" for k, v in sorted(count.items()))
    write_tables("results" + suffix, rows,
                 ["# Resultados (gerado por run.py)", ""] + header + [f"Total: {len(rows)} ({summary})"])
    print(summary)
    sys.exit(0 if rows and set(count) == {"PASSOU"} else 1)


if __name__ == "__main__":
    main()
