#!/usr/bin/env python3
"""Vetores dirigidos para os nucleos round-column: empates de arredondamento, extremos e estouro.

    python3 report/verilator-cloud-20261229/rodada2/vectors.py [--work DIR] [--jobs N]

Para cada nucleo e conjunto de vetores: gera d/g, calcula a saida pelo modelo bit a bit (gen_golden.py), escreve um
pack_data.sv novo, simula o RTL com o testbench original e compara (mesma regra de ../run.py). Os contadores sao
tirados do modelo, sobre os mesmos dados entregues ao RTL. Para mostrar que os vetores distinguem cada caso, o
script tambem calcula modelos mutantes (piso, empate para baixo, saturacao por estagio) e conta em quantas palavras
cada um difere da saida do RTL. Grava vectors-<versao>.md / .csv / -counters.csv / -mutants.csv e os controles
negativos.
"""
from __future__ import annotations

import argparse
import collections
import concurrent.futures as cf
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent)]
import gen_golden as gg  # noqa: E402
import run  # noqa: E402

CIN = COUT = 16
QUANT, LO, HI = 8, -32768, 32767
TILES = 4
VECTORS = ("empates", "extremos", "uniforme", "construido")
MUTANTS = ("w_floor", "w_empate_pos_abaixo", "w_empate_neg_abaixo", "p_floor", "p_empate_pos_abaixo",
           "p_empate_neg_abaixo", "sat_peso", "sat_entrada", "sat_produto", "sat_inversa", "sat_acumulador")


def cores():
    """(rotulo, algoritmo, diretorio de sintese). Um por (RTL, NUM_MULT)."""
    out = []
    add = lambda label, alg, arch, cfg: out.append((label, alg, run.ROOT / "rtl" / arch / "synthesis" / cfg))
    for line in run.read_lines(run.ROOT / "rtl/conv6x6/configs-round.txt"):
        arch, cfg = line.split()
        add(cfg.split("-")[1], cfg.split("-")[1], arch, cfg)
    base = "conv-bsl16-i60-h16-t14-o16-m07-stream14-prefetch24-rowconst7-"
    load = "-cin16-cout16-l10c1"
    for var in ("round-column", "subexpression-round-column"):
        for mult, tag in ((7, ""), (14, "-mult14"), (28, "-mult28")):
            add(f"bsl16 {var.split('-round')[0] if 'sub' in var else 'rowconst'} m{mult}", "bsl16", "conv4x4",
                f"{base}{var}-frac0-extra0-nbits16{tag}{load}-s42")
    for var in ("cset", "cset-boothd", "cset-boothdse"):
        add(f"bsl16 {var} m7", "bsl16", "conv4x4", f"{base}subexpression-round-column-{var}-frac0-extra0-nbits16{load}")
    tsl = "conv-tsl16-i60-h17-t16-o16-m08-stream16-prefetch24-rowconst8-round-column-frac0-extra0-nbits16"
    for mult, tag in ((8, ""), (16, "-mult16"), (32, "-mult32")):
        add(f"tsl16 m{mult}", "tsl16", "conv4x4", f"{tsl}{tag}{load}-s42")
    missing = [str(c[2]) for c in out if not (c[2] / "list-file.txt").is_file()]
    assert not missing, f"configs inexistentes: {missing}"
    return out


def weight_range(num, scale):
    """Extremos exatos, sobre todo G int16, do peso transformado ANTES da volta a 16 bits. O numerador e linear em
    G, entao o maximo poe 32767 nos coeficientes positivos e -32768 nos negativos (e o contrario no minimo)."""
    coef = np.einsum("rk,sl->rskl", num, num)
    pos, neg = np.where(coef > 0, coef, 0).sum((2, 3)), -np.where(coef < 0, coef, 0).sum((2, 3))
    half = scale // 2
    return int(((-(pos * -LO + neg * HI) + half) // scale).min()), int(((pos * HI + neg * -LO + half) // scale).max())


def make_vectors(kind, c, num, m, seed):
    rng = np.random.default_rng(seed)
    n, R = c.shape
    side = m * TILES + 2
    dshape, gshape = (CIN, side, side), (COUT, CIN, 3, 3)
    if kind == "empates":
        return rng.integers(-300, 301, dshape), rng.integers(-300, 301, gshape)
    if kind == "extremos":
        pool = np.array([LO, LO + 1, -1, 0, 1, HI - 1, HI])
        return rng.choice(pool, dshape), rng.choice(pool, gshape)
    if kind == "uniforme":
        return rng.integers(LO, HI + 1, dshape), rng.integers(LO, HI + 1, gshape)
    # construido: cada kernel maximiza o modulo de um coeficiente (r, s) do numerador dos pesos, com os dois sinais;
    # cada tile alinhado de indice par maximiza um coeficiente (a, b) da transformada de entrada.
    g = np.zeros(gshape, dtype=np.int64)
    for k in range(COUT * CIN):
        r, s = divmod((k // 2) % (R * R), R)
        sign = np.sign(np.outer(num[r], num[s])) * (1 if k % 2 == 0 else -1)
        g.reshape(-1, 3, 3)[k] = np.where(sign > 0, HI, np.where(sign < 0, LO, 0))
    d = rng.integers(LO, HI + 1, dshape)
    k = 0
    for i in range(CIN):
        for tr in range(0, TILES, 2):
            for tc in range(0, TILES, 2):
                a, b = divmod((k // 2) % (R * R), R)
                sign = np.sign(np.outer(c[:, a], c[:, b])) * (1 if k % 2 == 0 else -1)
                d[i, tr * m:tr * m + n, tc * m:tc * m + n] = np.where(sign > 0, HI, np.where(sign < 0, LO, 0))
                k += 1
    return d, g


def counted_model(d, g, c, num, scale, a, mutant=None, count=None):
    """Modelo bit a bit com contadores; `mutant` troca uma regra. Devolve a saida (COUT, OS, OS)."""
    side, n, m = d.shape[-1], c.shape[0], a.shape[1]
    out_side = side - 2
    tiles = (out_side + m - 1) // m
    pad = np.zeros((CIN, tiles * m + n, tiles * m + n), dtype=np.int64)
    pad[:, :side, :side] = d
    count = collections.Counter() if count is None else count

    def reduce(x, stage):
        count[f"estouro_{stage}"] += int(((x < LO) | (x > HI)).sum())
        return np.clip(x, LO, HI) if mutant == f"sat_{stage}" else gg.wrap(x)

    for name, v in (("d", d), ("g", g)):
        count[f"{name}=-32768"] += int((v == LO).sum())
        count[f"{name}=32767"] += int((v == HI).sum())

    exact = np.einsum("rk,oikl,sl->oirs", num, g, num)
    half = scale // 2 if scale % 2 == 0 else None
    q = (exact + scale // 2) // scale
    if half:
        tie = np.mod(exact, scale) == half
        count["empate_peso_pos"] += int((tie & (exact > 0)).sum())
        count["empate_peso_neg"] += int((tie & (exact < 0)).sum())
        if mutant == "w_empate_pos_abaixo":
            q = q - (tie & (exact > 0))
        if mutant == "w_empate_neg_abaixo":
            q = q - (tie & (exact < 0))
    if mutant == "w_floor":
        q = exact // scale
    wt = reduce(q, "peso")

    out = np.zeros((COUT, tiles * m, tiles * m), dtype=np.int64)
    for tr in range(tiles):
        for tc in range(tiles):
            x = pad[:, tr * m:tr * m + n, tc * m:tc * m + n]
            v = reduce(reduce(c.T @ x, "entrada") @ c, "entrada")
            full = v[None] * wt
            tie = np.mod(full, 1 << QUANT) == 1 << (QUANT - 1)
            count["empate_produto_pos"] += int((tie & (full > 0)).sum())
            count["empate_produto_neg"] += int((tie & (full < 0)).sum())
            p = (full + (1 << (QUANT - 1))) >> QUANT
            if mutant == "p_floor":
                p = full >> QUANT
            if mutant == "p_empate_pos_abaixo":
                p = p - (tie & (full > 0))
            if mutant == "p_empate_neg_abaixo":
                p = p - (tie & (full < 0))
            prod = reduce(p, "produto")
            y = reduce(reduce(a.T @ prod, "inversa") @ a, "inversa")
            acc = np.zeros(y.shape[:1] + y.shape[2:], dtype=np.int64)
            for i in range(CIN):
                acc = reduce(acc + y[:, i], "acumulador")
            out[:, tr * m:(tr + 1) * m, tc * m:(tc + 1) * m] = acc
    return out[:, :out_side, :out_side]


def prepare(label, alg, cdir, kind, work):
    """Escreve pack_data.sv, s.txt e uma copia do diretorio de config apontando para eles."""
    build_dir = next(run.ROOT.glob(f"rtl/conv*/data/{alg}/config")).parent
    c, num, scale, a = gg.load_build(build_dir)
    d, g = make_vectors(kind, c, num, a.shape[1], seed=20261229 + VECTORS.index(kind))
    d, g = d.astype(np.int64), g.astype(np.int64)
    count = collections.Counter()
    out = counted_model(d, g, c, num, scale, a, count=count)
    ref, wt, tiles = gg.model(d, g, c, num, scale, a)
    assert np.array_equal(out, ref), "modelo com contadores difere do modelo validado"
    dest = work / f"{label.replace(' ', '_')}-{kind}"
    if dest.exists():
        shutil.rmtree(dest)
    cfg = dest / "config"
    cfg.mkdir(parents=True)
    (dest / "pack_data.sv").write_text(gg.pack_text(d, g, out, wt, tiles, c.shape[0], a.shape[1], scale))
    (dest / "s.txt").write_text("".join(f"{v}\n" for v in out.reshape(-1)))
    for name in ("list-define.txt", "testbench-file.txt", "top-parameters.txt", "list-file.txt"):
        lines = run.read_lines(cdir / name)
        if name == "list-file.txt":
            lines = [str(dest / "pack_data.sv") if l.endswith("/pack_data.sv") else l for l in lines]
        if name == "top-parameters.txt":
            lines = [l for l in lines if not l.startswith("FEAT_INPUT_")]
        (cfg / name).write_text("\n".join(lines) + "\n")
    diff = {}
    for mutant in MUTANTS:
        unreachable = mutant.startswith("w_") and scale == 1
        diff[mutant] = "inalcancavel" if unreachable else int((counted_model(d, g, c, num, scale, a, mutant) != out).sum())
    return cfg, count, diff, out.size


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--work", type=Path, default=Path(tempfile.gettempdir()) / "fastconv-vectors")
    a = ap.parse_args()
    a.work = a.work.resolve()
    version = subprocess.check_output(["verilator", "--version"], text=True).strip()
    ver = version.split()[1]

    def one(job):
        (label, alg, cdir), kind = job
        cfg, count, diff, words = prepare(label, alg, cdir, kind, a.work)
        res = run.simulate(cfg, {}, cfg.parent / "sim")
        res.pop("reference")
        print(res["status"], label, kind, res["detail"], flush=True)
        return ({"nucleo": label, "vetores": kind, **res}, {"nucleo": label, "vetores": kind, **count},
                {"nucleo": label, "vetores": kind, **diff}, cfg)

    jobs = [(core, kind) for core in cores() for kind in VECTORS]
    with cf.ThreadPoolExecutor(a.jobs) as ex:
        done = list(ex.map(one, jobs))
    rows, counters, mutants = ([x[k] for x in done] for k in range(3))

    negs = []
    first = {(job[0][0]): x[3] for job, x in zip(jobs, done) if job[1] == "empates"}
    with cf.ThreadPoolExecutor(a.jobs) as ex:
        for r in ex.map(lambda kv: run.negative_controls([(kv[0].replace(" ", "_"), "vetores empates", kv[1], {})],
                                                         a.work)[0], first.items()):
            negs.append(r)

    keys = sorted({k for r in counters for k in r} - {"nucleo", "vetores"})
    counters = [{"nucleo": r["nucleo"], "vetores": r["vetores"], **{k: r.get(k, 0) for k in keys}} for r in counters]
    total = collections.defaultdict(collections.Counter)
    for r in counters:
        total[r["nucleo"]].update({k: r[k] for k in keys})
    detect = collections.defaultdict(dict)
    for r in mutants:
        for m in MUTANTS:
            v = r[m]
            old = detect[r["nucleo"]].get(m, 0)
            detect[r["nucleo"]][m] = v if v == "inalcancavel" else old + v
    ok_rtl = all(r["status"] == "PASSOU" for r in rows)
    bounds = {}
    for label, alg, _ in cores():
        _, num, scale, _ = gg.load_build(next(run.ROOT.glob(f"rtl/conv*/data/{alg}/config")).parent)
        lo, hi = weight_range(num, scale)
        reachable = lo < LO or hi > HI
        hit = total[label]["estouro_peso"] > 0
        assert reachable == hit, f"{label}: limite diz alcancavel={reachable}, contador diz {hit}"
        bounds[alg] = {"algoritmo": alg, "escala": scale, "minimo": lo, "maximo": hi,
                       "estouro_peso": "alcancavel (ocorreu)" if reachable else "inalcancavel"}
        if not reachable:
            detect[label]["sat_peso"] = "inalcancavel"
    missing = [f"{n}/{m}" for n, d in detect.items() for m, v in d.items() if v == 0]
    ok_neg = sum(r["s_txt_alterado"].startswith("detectado") and r["pack_data_alterado"].startswith("detectado")
                 for r in negs)
    head = ["# Vetores dirigidos (gerado por vectors.py)", "", f"Verilator: {version}",
            f"Simulacoes: {len(rows)}, PASSOU: {sum(r['status'] == 'PASSOU' for r in rows)}",
            f"Controles negativos detectados: {ok_neg} de {len(negs)} nucleos",
            f"Mutantes nao distinguidos por nenhum vetor: {', '.join(missing) or 'nenhum'}"]

    def table(title, data):
        ks = list(data[0])
        return ["", f"## {title}", "", "| " + " | ".join(ks) + " |", "|" + " --- |" * len(ks)] + [
            "| " + " | ".join(str(r[k]) for k in ks) + " |" for r in data]

    body = table("Contadores por nucleo (soma dos 4 conjuntos)",
                 [{"nucleo": n, **{k: v[k] for k in keys}} for n, v in total.items()])
    body += table("Palavras da saida em que cada modelo mutante difere do RTL (soma dos 4 conjuntos)",
                  [{"nucleo": n, **v} for n, v in detect.items()])
    body += table("Limite exato do peso transformado antes da volta (intervalo int16: -32768 a 32767)",
                  list(bounds.values()))
    run.write_tables(f"vectors-{ver}", rows, head + body + ["", "## Simulacoes"], HERE)
    for stem, data in (("counters", counters), ("mutants", mutants), ("negative", negs)):
        run.write_tables(f"vectors-{ver}-{stem}", data, [f"# vectors.py: {stem}", "", f"Verilator: {version}"], HERE)
    print(head[3], head[4], head[5], sep="\n")
    sys.exit(0 if ok_rtl and ok_neg == len(negs) and not missing else 1)


if __name__ == "__main__":
    main()
