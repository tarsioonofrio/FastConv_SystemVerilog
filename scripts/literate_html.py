#!/usr/bin/env python3
"""Interactive literate-code page for a SystemVerilog file whose comments are Markdown.

    python3 scripts/literate_html.py rtl/conv2x2/conv-tcn4-...-subexpression-round-column.sv \
        -o rtl/conv2x2/doc/tcn4-subexpression-literate.html --widgets tcn4

The comment blocks (``//`` lines) are the prose, the code between them is the code. The page is one self-contained
HTML file (no network): math becomes MathML (KaTeX, rendered at build time), ```mermaid blocks become inline SVG
(mermaid-cli, light and dark), ```wavedrom blocks are drawn by a small renderer in the page. The generator never
changes the .sv. Requirements: python-markdown, node, mmdc (mermaid-cli) and the katex package that ships with it.
"""
import argparse, html, json, os, re, shutil, subprocess, sys, tempfile
from pathlib import Path

import markdown

HERE = Path(__file__).resolve().parent / "literate"
KW = set("""module endmodule input output inout parameter localparam logic bit int unsigned signed integer genvar generate
endgenerate for if else begin end case endcase unique priority inside assign always_ff always_comb always_latch
posedge negedge or and function endfunction automatic return typedef enum default timeunit timeprecision
interface endinterface package endpackage import struct union packed void task endtask wire reg byte shortint longint
while do break continue forever initial final""".split())
TY = set("logic bit int unsigned signed integer genvar wire reg byte shortint longint void".split())
TOK = re.compile(r"""(?P<com>//.*$)|(?P<str>"(?:\\.|[^"\\])*")|(?P<attr>\(\*.*?\*\))|
 (?P<num>\d*'[sS]?[bBdDhHoO][0-9a-fA-FxXzZ_]+|'[01xXzZ]|\b\d[\d_]*\b)|(?P<dir>`\w+)|(?P<sys>\$\w+)|(?P<id>[A-Za-z_]\w*)""",
                 re.X)
WRITE = re.compile(r"\s*(?:\[[^\]]*\]\s*)*(<=(?!=)|=(?![=>]))")


def split_blocks(lines):
    out, i, n = [], 0, len(lines)
    while i < n:
        if lines[i].lstrip().startswith("//"):
            j, text = i, []
            while j < n and lines[j].lstrip().startswith("//"):
                t = lines[j].lstrip()[2:]
                text.append(t[1:] if t.startswith(" ") else t)
                j += 1
            out.append(dict(kind="prose", start=i + 1, text="\n".join(text)))
            i = j
        else:
            j = i
            while j < n and not lines[j].lstrip().startswith("//"):
                j += 1
            seg = lines[i:j]
            a, b = 0, len(seg)
            while a < b and not seg[a].strip():
                a += 1
            while b > a and not seg[b - 1].strip():
                b -= 1
            if a < b:
                out.append(dict(kind="code", start=i + 1 + a, lines=seg[a:b]))
            i = j
    return out


def run(cmd, **kw):
    r = subprocess.run(cmd, capture_output=True, text=True, **kw)
    if r.returncode:
        sys.exit(f"falhou: {' '.join(cmd[:3])}\n{r.stderr[-800:]}")
    return r


def find_katex():
    root = run(["npm", "root", "-g"]).stdout.strip()
    for p in Path(root).rglob("katex/package.json"):
        return str(p.parent)
    sys.exit("katex nao encontrado (vem com @mermaid-js/mermaid-cli)")


def render_math(exprs, katex):
    if not exprs:
        return []
    js = "const k=require(process.argv[1]);const a=JSON.parse(require('fs').readFileSync(0,'utf8'));" \
         "console.log(JSON.stringify(a.map(e=>k.renderToString(e,{output:'mathml',throwOnError:false}))))"
    r = run(["node", "-e", js, katex], input=json.dumps(exprs))
    return json.loads(r.stdout)


def render_mermaid(srcs, tmp):
    cfg = tmp / "mm.json"
    cfg.write_text(json.dumps({"flowchart": {"htmlLabels": False, "curve": "stepAfter"}, "theme": "default"}))
    pup = tmp / "pup.json"
    chrome = os.environ.get("CHROME") or shutil.which("chromium") or shutil.which("google-chrome") or ""
    pup.write_text(json.dumps({"executablePath": chrome, "args": ["--no-sandbox"]} if chrome else {"args": ["--no-sandbox"]}))
    res = []
    for k, s in enumerate(srcs):
        pair = []
        for theme in ("default", "dark"):
            i, o = tmp / f"d{k}.mmd", tmp / f"d{k}-{theme}.svg"
            i.write_text(s)
            run(["mmdc", "-i", str(i), "-o", str(o), "-t", theme, "-b", "transparent", "-I", f"d{k}{theme[0]}",
                 "-c", str(cfg), "-p", str(pup), "-q"])
            svg = o.read_text()
            svg = re.sub(r"<\?xml.*?\?>", "", svg)
            svg = re.sub(r'(<svg[^>]*?)\s(?:width|height)="[^"]*"', r"\1", svg, count=2)
            pair.append(svg)
        res.append(pair)
    return res


def fsm_of(src, idents):
    edges, nodes, start = [], set(), None
    for line in src.splitlines():
        m = re.match(r'\s*(\w+)(?:\(\(.*?\)\))?\s*-->\s*(?:\|"([^"]*)"\|)?\s*(\w+)', line)
        if not m:
            continue
        a, lab, b = m.groups()
        if a == "start":
            start = b
            continue
        edges.append(dict(src=a, dst=b, label=lab or ""))
        nodes |= {a, b}
    if nodes and all(re.fullmatch(r"[A-Z][A-Z0-9_]+", x) and x in idents for x in nodes):
        return dict(nodes=sorted(nodes), edges=edges, start=start)
    return None


def wave_json(src):
    s = re.sub(r"([{,]\s*)(\w+)\s*:", r'\1"\2":', src)
    s = re.sub(r",\s*([\]}])", r"\1", s)
    return json.loads(s)


def highlight(lines, start, module_of):
    """Return (html, idents set, occurrences) for a code block."""
    out, idents = [], set()
    for off, line in enumerate(lines):
        n = start + off
        mod = module_of(n, line)
        pos, parts = 0, []
        for m in TOK.finditer(line):
            parts.append(html.escape(line[pos:m.start()]))
            pos, t, g = m.end(), m.group(0), m.lastgroup
            e = html.escape(t)
            if g == "com":
                parts.append(f'<span class="c">{e}</span>')
            elif g == "str":
                parts.append(f'<span class="s">{e}</span>')
            elif g == "attr":
                parts.append(f'<span class="a">{e}</span>')
            elif g == "num":
                parts.append(f'<span class="n">{e}</span>')
            elif g in ("dir", "sys"):
                parts.append(f'<span class="d">{e}</span>')
            else:
                if t in KW:
                    parts.append(f'<span class="{"ty" if t in TY else "kw"}">{e}</span>')
                else:
                    rest = line[m.end():]
                    kind = "w" if WRITE.match(rest) or re.match(r"\s*assign\s*$", line[:m.start()]) else "r"
                    idents.add(t)
                    parts.append(f'<span class="id" data-n="{t}" data-m="{mod}" data-k="{kind}">{e}</span>')
        parts.append(html.escape(line[pos:]))
        out.append(f'<span class="l" id="L{n}" data-n="{n}">{"".join(parts)}\n</span>')
    return "".join(out), idents


def slug(t):
    return re.sub(r"[^a-z0-9]+", "-", re.sub(r"<[^>]+>|`", "", t).lower()).strip("-")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("sv")
    ap.add_argument("-o", required=True)
    ap.add_argument("--widgets", default="")
    ap.add_argument("--title", default="")
    a = ap.parse_args()
    sv = Path(a.sv)
    lines = sv.read_text().split("\n")
    if lines and lines[-1] == "":
        lines.pop()
    blocks = split_blocks(lines)
    katex = find_katex()
    tmp = Path(tempfile.mkdtemp(prefix="literate-"))

    # module per line (for scoping identifiers)
    mods, cur = {}, "-"
    for i, l in enumerate(lines, 1):
        m = re.match(r"\s*module\s+(\w+)", l)
        if m:
            cur = m.group(1)
        mods[i] = cur
        if re.match(r"\s*endmodule", l):
            cur = "-"

    # 1. highlight code, collect identifiers
    all_ids, code_html = set(), {}
    for b in blocks:
        if b["kind"] == "code":
            h, ids = highlight(b["lines"], b["start"], lambda n, l: mods[n])
            b["html"] = h
            all_ids |= ids

    # 2. prose -> markdown with math, diagrams
    math, diagrams, waves, fsms = [], [], [], []
    for b in blocks:
        if b["kind"] != "prose":
            continue
        t = b["text"]

        def fence(m):
            lang, body = m.group(1), m.group(2)
            if lang == "mermaid":
                diagrams.append(body)
                f = fsm_of(body, all_ids)
                fsms.append(f)
                return f"\n\nZZDIAG{len(diagrams)-1}ZZ\n\n"
            if lang == "wavedrom":
                waves.append(wave_json(body))
                return f"\n\nZZWAVE{len(waves)-1}ZZ\n\n"
            return m.group(0)
        t = re.sub(r"```(\w+)\n(.*?)```", fence, t, flags=re.S)
        codes = []
        t = re.sub(r"`+[^`\n]+`+", lambda m: (codes.append(m.group(0)) or f"ZZCODE{len(codes)-1}ZZ"), t)
        loc = []
        t = re.sub(r"\$([^$\n]+?)\$", lambda m: (loc.append(m.group(1)) or f"ZZMATH{len(math)+len(loc)-1}ZZ"), t)
        base = len(math)
        # fix numbering: tokens were numbered with the global offset at time of creation (len(math) constant in sub)
        t = t.replace("ZZMATH", "ZZMATH")  # no-op, kept for clarity
        b["codes"], b["loc"], b["mbase"], b["md"] = codes, loc, base, t
        math.extend(loc)
    # the token index above used len(math)(= base) + position, which is the global index
    rendered = render_math(math, katex)
    mm = render_mermaid(diagrams, tmp) if diagrams else []

    md = markdown.Markdown(extensions=["tables", "fenced_code", "sane_lists"])
    outline, body = [], []
    section = ""
    for b in blocks:
        if b["kind"] == "code":
            n = len(b["lines"])
            body.append(f'<details class="cb" open data-sec="{html.escape(section)}"><summary>'
                        f'<span>L{b["start"]}–L{b["start"]+n-1}</span><span class="cnt">{n} lines</span>'
                        f'<button class="cp" title="copy code">copy</button></summary>'
                        f'<pre class="code"><code>{b["html"]}</code></pre></details>')
            continue
        md.reset()
        h = md.convert(b["md"])
        h = re.sub(r"ZZMATH(\d+)ZZ", lambda m: f'<span class="m">{rendered[int(m.group(1))]}</span>', h)

        def code_back(m):
            raw = b["codes"][int(m.group(1))]
            inner = re.sub(r"^`+|`+$", "", raw).strip()
            e = html.escape(inner)
            if inner in all_ids:
                return f'<code class="id" data-n="{inner}" data-m="*">{e}</code>'
            return f"<code>{e}</code>"
        h = re.sub(r"ZZCODE(\d+)ZZ", code_back, h)

        def diag(m):
            k = int(m.group(1))
            return (f'<figure class="dg" data-fsm="{1 if fsms[k] else 0}"><div class="light">{mm[k][0]}</div>'
                    f'<div class="dark">{mm[k][1]}</div></figure>')
        h = re.sub(r"<p>ZZDIAG(\d+)ZZ</p>", diag, h)
        h = re.sub(r"<p>ZZWAVE(\d+)ZZ</p>", lambda m: f'<figure class="wd" data-w="{m.group(1)}"></figure>', h)

        def head(m):
            lvl, txt = int(m.group(1)), m.group(2)
            i = slug(txt)
            outline.append((lvl, i, re.sub(r"<[^>]+>", "", txt)))
            return f'<h{lvl} id="{i}">{txt}</h{lvl}>'
        for lvl in (1, 2, 3, 4):
            pass
        h = re.sub(r"<h([1-4])>(.*?)</h\1>", head, h)
        for lv, i, tx in outline[-6:]:
            pass
        hs = re.findall(r"<h[1-4] id=\"([^\"]+)\"", h)
        if hs:
            section = [t for (_, i, t) in outline if i == hs[-1]][0]
        body.append(f'<section class="pr" data-l="{b["start"]}">{h}</section>')

    fs = [f for f in fsms if f]
    data = dict(waves=waves, fsms=fs, nlines=len(lines), file=sv.name, outline=outline)
    css = (HERE / "style.css").read_text()
    js = (HERE / "app.js").read_text()
    wjs = "".join((HERE / f"widgets_{w}.js").read_text() for w in a.widgets.split(",") if w)
    title = a.title or sv.name
    page = f"""<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(title)}</title><style>{css}</style></head><body>
<header id="top"><button id="b-outline" title="outline">☰</button><strong>{html.escape(title)}</strong>
<span class="sp"></span>
<input id="q" type="search" placeholder="search code and text (Enter: next)"><span id="qc"></span>
<select id="view" title="what to show"><option value="both">text + code</option><option value="prose">text only</option><option value="code">code only</option></select>
<button id="b-fold" title="collapse / expand all code">fold code</button>
<button id="b-theme" title="light / dark">◐</button><button id="b-side" title="tools">⚙</button></header>
<nav id="outline"></nav>
<main id="doc">{"".join(body)}</main>
<aside id="side"><div id="tabs"></div><div id="panes"></div></aside>
<script id="data" type="application/json">{json.dumps(data).replace("</", "<\\/")}</script>
<script>{js}\n{wjs}\nLIT.start();</script></body></html>"""
    Path(a.o).write_text(page)
    shutil.rmtree(tmp, ignore_errors=True)
    print(f"{a.o}: {len(page)//1024} KiB, {len(blocks)} blocks, {len(diagrams)} diagrams ({len(fs)} FSM), "
          f"{len(math)} math, {len(waves)} waves, {len(all_ids)} identifiers")


if __name__ == "__main__":
    main()
