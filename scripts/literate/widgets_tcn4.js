// ===== tcn4 widgets: parameters, one tile through the datapath, schedule, state machines =====
LIT.P = { N_CHANNEL_IN: 3, N_CHANNEL_OUT: 3, FEAT_INPUT_SIZE: 32, FEAT_INPUT_WIDTH: 32, NADDR: 16, NBITS: 16, QUANT: 8, NUM_MULT: 4, ROUND: 1, WEIGHT_FRAC_BITS: 0, EXTRA_FRAC_BITS: 0 };
LIT.listeners = [];
LIT.tcn = (function () {
  const CT = [[-1, 0, 1, 0], [0, 1, 1, 0], [0, -1, 1, 0], [0, -1, 0, 1]];     // rows of C^T (input transform)
  const B2 = [[2, 0, 0], [-1, -1, -1], [-1, 1, -1], [0, 0, -2]];                 // B stored doubled (weight transform)
  const AT = [[1, 1, 1, 0], [0, 1, -1, 1]];                                      // rows of A^T (inverse transform)
  const wrap = (v, n) => { const m = 2 ** n; v = ((v % m) + m) % m; return v >= m / 2 ? v - m : v; };
  const sh = (v, s) => Math.floor(v / 2 ** s);                                    // arithmetic shift right (floor)
  const mm = (X, Y) => X.map(r => Y[0].map((_, j) => r.reduce((a, x, k) => a + x * Y[k][j], 0)));
  const T = X => X[0].map((_, j) => X.map(r => r[j]));
  function derive(p) {
    const HS = 4, CO = 2, CK = 3, CI = 4, d = {};
    d.bad = (p.NUM_MULT < HS || p.NUM_MULT % HS || (HS * HS) % p.NUM_MULT) ? 'NUM_MULT must be a whole number of Hadamard rows: 4, 8 or 16' : '';
    d.ROWS_PER_CYCLE = p.NUM_MULT / HS; d.STREAM_CYCLES = HS * HS / p.NUM_MULT;
    d.WEIGHT_NBITS = p.NBITS + p.WEIGHT_FRAC_BITS; d.PRODUCT_QUANT = p.QUANT + p.WEIGHT_FRAC_BITS - p.EXTRA_FRAC_BITS;
    d.WINDOW_COUNT_PER_LINE = Math.floor((p.FEAT_INPUT_SIZE - 2 + CO - 1) / CO);
    d.windows = d.WINDOW_COUNT_PER_LINE ** 2; d.OUTPUT_PHYSICAL_SIZE = d.WINDOW_COUNT_PER_LINE * CO;
    d.RAW_WEIGHT_BASE = p.N_CHANNEL_IN * p.FEAT_INPUT_SIZE * p.FEAT_INPUT_WIDTH + p.N_CHANNEL_IN * p.N_CHANNEL_OUT * HS * HS;
    d.inWords = d.RAW_WEIGHT_BASE + p.N_CHANNEL_IN * p.N_CHANNEL_OUT * 9;
    d.outWords = p.N_CHANNEL_OUT * d.OUTPUT_PHYSICAL_SIZE ** 2;
    d.addrBits = Math.ceil(Math.log2(Math.max(d.inWords, d.outWords)));
    d.jobWindows = d.windows * p.N_CHANNEL_IN * p.N_CHANNEL_OUT;
    d.convCycles = d.STREAM_CYCLES + 2;                                           // TRANSFORM + STREAM_CYCLES x HADAMARD + INVERSE
    return d;
  }
  function tile(d, g, p) {
    const R = !!p.ROUND, NB = p.NBITS, PQ = p.QUANT, w = x => wrap(x, NB);
    const Cm = T(CT);
    const D = mm(CT, d).map(r => r.map(w)); const D2 = mm(D, Cm).map(r => r.map(w));
    const G = [];
    for (let r = 0; r < 4; r++) {
      const t = [0, 1, 2].map(j => [0, 1, 2].reduce((a, i) => a + B2[r][i] * g[i][j], 0));
      G.push([0, 1, 2, 3].map(k => sh([0, 1, 2].reduce((a, j) => a + B2[k][j] * t[j], 0) + (R ? 2 : 0), 2)));
    }
    const M = D2.map((r, i) => r.map((v, j) => w(sh(v * G[i][j] + (R ? 2 ** (PQ - 1) : 0), PQ))));
    const P = M.map(m => [w(m[0] + m[1] + m[2]), w(m[1] - m[2] + m[3])]);
    const Y = [[0, 0], [0, 0]];
    const sign = [[1, 0], [1, 1], [1, -1], [0, 1]];  // (output row 0, output row 1) coefficient of row i
    P.forEach((pp, i) => { for (let c = 0; c < 2; c++) { Y[0][c] = w(Y[0][c] + sign[i][0] * pp[c]); Y[1][c] = w(Y[1][c] + sign[i][1] * pp[c]); } });
    const direct = [0, 1].map(y => [0, 1].map(x => { let s = 0; for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) s += g[i][j] * d[y + i][x + j]; return s; }));
    return { D: D2, G, M, P, Y, direct, ideal: direct.map(r => r.map(v => v / 2 ** PQ)) };
  }
  return { CT, B2, AT, derive, tile, wrap };
})();
if (typeof module !== 'undefined') module.exports = LIT.tcn;

(function () {
  const H = LIT.el, C = LIT.tcn;
  const ident = n => H('span', { class: 'id', 'data-n': n, 'data-m': '*', onclick: () => LIT.select(n, 'Conv') }, n);
  const jump = (t, id) => H('a', { class: 'chip', onclick: () => LIT.goto(id, true) }, t);
  const secId = txt => { const a = LIT.$$('section.pr h1,section.pr h2,section.pr h3').find(h => h.textContent.trim().toLowerCase().startsWith(txt)); return a ? a.id : null; };
  const notify = () => LIT.listeners.forEach(f => f());

  // ---------- parameters ----------
  LIT.tabs.push({ id: 'params', title: 'Parameters', build(p) {
    p.append(H('p', { class: 'note' }, 'Change a parameter and the derived sizes of the file are recomputed with the same formulas as the ', ident('localparam'), ' lines. Click a name to see it in the code.'));
    const kv = H('div', { class: 'kv' }); p.append(kv);
    const out = {}, inp = {};
    Object.keys(LIT.P).forEach(k => {
      const i = H('input', { type: 'number', value: LIT.P[k], min: 0, step: 1 }); inp[k] = i;
      i.oninput = () => { LIT.P[k] = +i.value; upd(); notify(); };
      kv.append(H('label', {}, ident(k)), i);
    });
    p.append(H('h4', {}, 'Derived'));
    const dv = H('div', { class: 'kv' }); p.append(dv);
    const rows = [['ROWS_PER_CYCLE', 'rows of the 4x4 Hadamard product per cycle'], ['STREAM_CYCLES', 'HADAMARD cycles per window'], ['WEIGHT_NBITS', ''], ['PRODUCT_QUANT', 'shift of each product'],
      ['WINDOW_COUNT_PER_LINE', 'windows per line (and per column)'], ['windows', 'windows per channel pair'], ['OUTPUT_PHYSICAL_SIZE', 'output RAM row length'], ['RAW_WEIGHT_BASE', 'address of the raw kernels'],
      ['inWords', 'input RAM words used'], ['outWords', 'output RAM words used'], ['addrBits', 'address bits needed (NADDR must be at least this)'], ['jobWindows', 'window visits in one job'], ['convCycles', 'convolution cycles per window (TRANSFORM + HADAMARD + INVERSE)']];
    rows.forEach(([k, t]) => { const o = H('output', { title: t }); out[k] = o; dv.append(/^[A-Z_]+$/.test(k) ? H('label', {}, ident(k)) : H('label', { title: t }, k), o); });
    const err = H('div', { class: 'note', style: 'color:var(--w);margin-top:6px' }); p.append(err);
    p.append(H('p', { class: 'note' }, 'Direct convolution needs 36 multiplications per 2x2 tile; this core needs 16 (a factor of 2.25). With NUM_MULT multipliers a tile takes STREAM_CYCLES = 16 / NUM_MULT multiply cycles.'));
    function upd() {
      const d = C.derive(LIT.P); err.textContent = d.bad || '';
      for (const k in out) { out[k].textContent = d[k]; out[k].className = ''; }
      if (d.addrBits > LIT.P.NADDR) { out.addrBits.className = 'bad'; err.textContent = (err.textContent ? err.textContent + ' ' : '') + `NADDR=${LIT.P.NADDR} is too small for this workload (needs ${d.addrBits}).`; }
    }
    upd();
  } });

  // ---------- one tile ----------
  LIT.tabs.push({ id: 'tile', title: 'Tile', build(p) {
    const st = { d: [[3, 1, 4, 1], [5, 9, 2, 6], [5, 3, 5, 8], [9, 7, 9, 3]].map(r => r.map(v => v * 16)), g: [[1, 0, -1], [2, 0, -2], [1, 0, -1]].map(r => r.map(v => v * 64)), step: 4 };
    p.append(H('p', { class: 'note' }, 'One 4\u00d74 tile and one 3\u00d73 kernel, as integer codes (the RTL works on Q', H('span', { id: 'qq' }, '8'), ' fixed point). The four steps are the ones in the text; each uses the arithmetic of the module, including rounding and wrap-around at NBITS.'));
    const ctl = H('div', { class: 'row' }); p.append(ctl);
    const host = H('div'); p.append(host);
    const randomize = () => { const r = () => Math.round((Math.random() * 2 - 1) * 2 ** (LIT.P.QUANT - 1)); st.d = Array.from({ length: 4 }, () => Array.from({ length: 4 }, r)); st.g = Array.from({ length: 3 }, () => Array.from({ length: 3 }, r)); draw(); };
    ctl.append(H('button', { onclick: randomize }, 'random'),
      H('button', { onclick: () => { st.g = [[0, 0, 0], [0, 1 << LIT.P.QUANT, 0], [0, 0, 0]]; draw(); } }, 'identity kernel'),
      H('button', { onclick: () => { st.g = [[1, 0, -1], [2, 0, -2], [1, 0, -1]].map(r => r.map(v => v * 64)); draw(); } }, 'edge kernel'),
      H('button', { onclick: () => { st.d = st.d.map(r => r.map(() => (1 << (LIT.P.NBITS - 3)))); draw(); } }, 'large input (wrap)'));
    const steps = H('div', { class: 'row' }); p.append(steps);
    [['1 D', 1], ['2 G', 2], ['3 M', 3], ['4 Y', 4]].forEach(([t, k]) => steps.append(H('button', { onclick: () => { st.step = k; draw(); } }, t)));
    function mat(m, name, edit, hov) {
      const tb = H('table', { class: 'mx' });
      m.forEach((r, i) => { const tr = H('tr'); r.forEach((v, j) => { const td = H('td', { class: (edit ? 'ed ' : '') + (v < 0 ? 'neg' : '') }); if (edit) { const inp = H('input', { type: 'number', value: v }); inp.oninput = () => { edit(i, j, +inp.value); draw(true); }; td.append(inp); } else td.textContent = v; if (hov) { td.onmouseenter = () => hov(i, j, td); td.onmouseleave = () => { info.textContent = ''; td.classList.remove('hov'); }; } tr.append(td); }); tb.append(tr); });
      return H('div', {}, H('b', {}, name), tb);
    }
    const info = H('div', { class: 'note', style: 'min-height:2.4em' });
    function draw(keep) {
      const P = LIT.P, d = C.derive(P), R = C.tile(st.d, st.g, P); LIT.$('#qq').textContent = P.QUANT;
      if (keep !== true) host.innerHTML = '';
      else host.innerHTML = '';
      host.append(H('div', { class: 'row' }, mat(st.d, 'd (input tile)', (i, j, v) => st.d[i][j] = v), mat(st.g, 'g (kernel)', (i, j, v) => st.g[i][j] = v)));
      if (st.step >= 1) host.append(H('h4', {}, '1. D = C\u1d40 d C'), mat(R.D, 'D', null), H('div', { class: 'note' }, 'adders only (', ident('trf'), '); wrap at NBITS after each axis. ', jump('see the code', secId('1. input') || '')));
      if (st.step >= 2) host.append(H('h4', {}, '2. G = \u00bc B g B\u1d40  (B doubled)'), mat(R.G, 'G', null), H('div', { class: 'note' }, 'computed one row per cycle by ', ident('WeightTransformSubexpression'), ', then ', H('code', {}, '>>> 2'), ' with bias 2 when ROUND. ', jump('see the code', secId('2. weight') || '')));
      if (st.step >= 3) host.append(H('h4', {}, '3. M = G \u2299 D'), mat(R.M, 'M', null, (i, j, td) => { const idx = i * 4 + j; td.classList.add('hov'); info.textContent = `M[${i}][${j}] is product ${idx}: multiplier lane ${idx % P.NUM_MULT}, HADAMARD cycle ${Math.floor(idx / P.NUM_MULT)} (row ${i} of the Hadamard product).`; }), info, H('div', { class: 'note' }, 'the only multiplications: (v*w + 2^(Q-1)) >> Q, wrapped. ', jump('see the code', secId('3. multipliers') || '')));
      if (st.step >= 4) {
        host.append(H('h4', {}, '4. Y = A\u1d40 M A'), mat(R.P, 'p per row of M (InverseRow)', null), mat(R.Y, 'Y (RTL, accumulated)', null), mat(R.direct.map(r => r.map(v => Math.floor((v + (P.ROUND ? 2 ** (P.QUANT - 1) : 0)) / 2 ** P.QUANT))), 'direct 3x3, same rounding', null));
        const diff = R.Y.map((r, i) => r.map((v, j) => v - Math.floor((R.direct[i][j] + (P.ROUND ? 2 ** (P.QUANT - 1) : 0)) / 2 ** P.QUANT)));
        const mx = Math.max(...diff.flat().map(Math.abs)), wrapped = R.Y.some((r, i) => r.some((v, j) => Math.abs(R.ideal[i][j]) >= 2 ** (P.NBITS - 1)));
        host.append(H('div', { class: 'note' }, `largest difference to the direct convolution: ${mx} code(s)` + (mx === 0 ? ' (bit-exact)' : ' (rounding of G and of each product; or wrap-around at NBITS' + (wrapped ? ' - the exact result does not fit in NBITS' : '') + ')'), ' ', jump('see the code', secId('4. inverse') || '')));
      }
      if (P.WEIGHT_FRAC_BITS || P.EXTRA_FRAC_BITS) host.append(H('div', { class: 'note' }, 'WEIGHT_FRAC_BITS / EXTRA_FRAC_BITS are not modelled here (use 0).'));
    }
    LIT.listeners.push(() => draw()); draw();
  } });

  // ---------- schedule ----------
  LIT.tabs.push({ id: 'sched', title: 'Schedule', build(p) {
    p.append(H('p', { class: 'note' }, 'What happens in each cycle of one window (kernel already loaded) for the current ', ident('NUM_MULT'), '. A row is multiplied in one cycle and added in the next, hence the ', ident('INVERSE'), ' state.'));
    const host = H('div'); p.append(host);
    function draw() {
      host.innerHTML = ''; const d = C.derive(LIT.P); if (d.bad) { host.append(H('div', { class: 'note', style: 'color:var(--w)' }, d.bad)); return; }
      const R = d.ROWS_PER_CYCLE, S = d.STREAM_CYCLES, rows = k => Array.from({ length: R }, (_, i) => k * R + i);
      const tb = H('table', { class: 'sch' }); tb.append(H('tr', {}, ...['cycle', 'state', 'row enable', 'multiplied', 'accumulated'].map(x => H('th', {}, x))));
      const en = rows0 => [0, 1, 2, 3].map(i => rows0.includes(i) ? 1 : 0).reverse().join('');
      const L = [];
      L.push(['TRANSFORM', en(rows(0)), '-', '-']);
      for (let k = 0; k < S; k++) L.push(['HADAMARD', k < S - 1 ? en(rows(k + 1)) : '0000', rows(k).join(','), k ? rows(k - 1).join(',') : '-']);
      L.push(['INVERSE', '0000', '-', rows(S - 1).join(',')]);
      L.forEach((r, i) => { const tr = H('tr', {}, H('td', {}, i), H('td', {}, r[0]), H('td', {}, r[1]), H('td', {}, r[2]), H('td', {}, r[3])); tb.append(tr); });
      host.append(tb, H('p', { class: 'note' }, `${L.length} cycles per window; ${d.ROWS_PER_CYCLE} Hadamard row(s) = ${LIT.P.NUM_MULT} multiplications per cycle.`));
      const f = H('div', { class: 'row' }, jump('convolution FSM', secId('convolution') || ''), jump('pipeline', secId('the pipeline') || '')); host.append(f);
    }
    LIT.listeners.push(draw); draw();
  } });

  // ---------- state machines ----------
  LIT.tabs.push({ id: 'fsm', title: 'FSMs', build(p, D) {
    p.append(H('p', { class: 'note' }, 'Walk through the three state machines: pick a transition to follow it. Names open the signal panel.'));
    const sel = H('select'); D.fsms.forEach((f, i) => sel.append(H('option', { value: i }, f.nodes.includes('WAIT_INPUT') ? 'input FSM' : f.nodes.includes('WAIT_CONV') ? 'convolution FSM' : f.nodes.includes('WAIT_OUTPUT') ? 'output FSM' : 'FSM ' + i)));
    p.append(sel); const host = H('div'); p.append(host);
    let cur = null, log = [];
    function draw() {
      const f = D.fsms[+sel.value]; if (!f) return; if (!cur || !f.nodes.includes(cur)) { cur = f.start || f.nodes[0]; log = []; }
      host.innerHTML = '';
      host.append(H('h4', {}, 'states'), H('div', {}, ...f.nodes.map(n => H('span', { class: 'st' + (n === cur ? ' cur' : ''), onclick: () => { cur = n; log.push(n); draw(); } }, n))));
      host.append(H('h4', {}, `from ${cur}`));
      const out = f.edges.filter(e => e.src === cur);
      if (!out.length) host.append(H('div', { class: 'note' }, 'no outgoing transition'));
      out.forEach(e => host.append(H('div', {}, H('button', { onclick: () => { cur = e.dst; log.push(e.dst); draw(); } }, '\u2192 ' + e.dst), ' ', H('span', { class: 'note' }, e.label || '(unconditional)'))));
      host.append(H('div', { class: 'row' }, H('button', { onclick: () => LIT.select(cur, 'Conv') }, 'find ' + cur + ' in the code'), H('button', { onclick: () => { cur = f.start || f.nodes[0]; log = []; draw(); } }, 'reset')));
      host.append(H('div', { class: 'note' }, 'path: ' + [f.start || f.nodes[0], ...log].join(' \u2192 ')));
    }
    sel.onchange = () => { cur = null; draw(); }; draw();
  } });
})();
