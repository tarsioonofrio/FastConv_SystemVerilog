const LIT = { tabs: [], sel: null };
LIT.$ = (s, r = document) => r.querySelector(s);
LIT.$$ = (s, r = document) => [...r.querySelectorAll(s)];
LIT.el = (t, a = {}, ...k) => { const e = document.createElement(t); for (const [x, v] of Object.entries(a)) x === 'html' ? e.innerHTML = v : x.startsWith('on') ? e.addEventListener(x.slice(2), v) : e.setAttribute(x, v); k.flat().forEach(c => e.append(c)); return e; };
LIT.goto = function (id, flash) {
  const e = document.getElementById(id); if (!e) return;
  const d = e.closest('details'); if (d) d.open = true;
  e.scrollIntoView({ block: 'center' });
  if (flash) { e.classList.add('flash'); setTimeout(() => e.classList.remove('flash'), 1600); }
};
LIT.start = function () {
  const D = LIT.data = JSON.parse(LIT.$('#data').textContent);
  const doc = LIT.$('#doc');
  const pref = localStorage.getItem('lit-dk');
  if (pref === '1' || (pref === null && matchMedia('(prefers-color-scheme: dark)').matches)) document.documentElement.classList.add('dk');
  LIT.$('#b-theme').onclick = () => { const on = document.documentElement.classList.toggle('dk'); localStorage.setItem('lit-dk', on ? '1' : '0'); };
  LIT.$('#b-outline').onclick = () => document.body.classList.toggle('so');
  LIT.$('#b-side').onclick = () => document.body.classList.toggle('ss');
  LIT.$('#view').onchange = e => document.body.dataset.view = e.target.value;
  document.body.dataset.view = 'both';
  let folded = false;
  LIT.$('#b-fold').onclick = () => { folded = !folded; LIT.$$('details.cb').forEach(d => d.open = !folded); };
  LIT.$$('.cp').forEach(b => b.onclick = e => { e.preventDefault(); const t = b.closest('details').querySelector('code').innerText; navigator.clipboard && navigator.clipboard.writeText(t); b.textContent = 'ok'; setTimeout(() => b.textContent = 'copy', 900); });
  const nav = LIT.$('#outline');
  D.outline.forEach(([l, id, t]) => nav.append(LIT.el('a', { href: '#' + id, class: 'l' + l, title: t, 'data-id': id, onclick: e => { e.preventDefault(); LIT.goto(id); document.body.classList.remove('so'); } }, t)));
  const heads = D.outline.map(o => document.getElementById(o[1])).filter(Boolean);
  let tick = false;
  doc.addEventListener('scroll', () => { if (tick) return; tick = true; requestAnimationFrame(() => { tick = false; const y = doc.getBoundingClientRect().top + 30; let cur = heads[0]; for (const h of heads) { if (h.getBoundingClientRect().top <= y) cur = h; else break; } LIT.$$('a.on', nav).forEach(a => a.classList.remove('on')); if (cur) { const a = LIT.$(`a[data-id="${cur.id}"]`, nav); if (a) { a.classList.add('on'); a.scrollIntoView({ block: 'nearest' }); } } }); });
  doc.addEventListener('click', e => {
    const i = e.target.closest('.id'); if (i) { LIT.select(i.dataset.n, i.dataset.m); return; }
    const l = e.target.closest('.l');
    if (l && e.target === l && e.offsetX < 70) { history.replaceState(null, '', '#' + l.id); navigator.clipboard && navigator.clipboard.writeText(location.href); l.classList.add('flash'); setTimeout(() => l.classList.remove('flash'), 900); }
  });
  document.addEventListener('keydown', e => { if (e.key === 'Escape') LIT.select(null); });
  LIT.ids = new Set(LIT.$$('.l .id').map(x => x.dataset.n));
  LIT.$$('figure.dg .node').forEach(n => { const t = n.textContent.trim(); if (LIT.ids.has(t)) { n.classList.add('ck'); n.addEventListener('click', () => LIT.select(t, '*')); } });
  LIT.$$('figure.wd').forEach(f => LIT.wave(f, D.waves[+f.dataset.w]));
  const q = LIT.$('#q'), qc = LIT.$('#qc'); let hits = [], hi = -1;
  q.oninput = () => { LIT.$$('.hit').forEach(x => x.classList.remove('hit')); hits = []; hi = -1; const v = q.value.trim().toLowerCase(); if (v.length < 2) { qc.textContent = ''; return; } LIT.$$('.l, section.pr p, section.pr li, section.pr td, section.pr h1, section.pr h2, section.pr h3, section.pr h4').forEach(x => { if (x.textContent.toLowerCase().includes(v)) { x.classList.add('hit'); hits.push(x); } }); qc.textContent = hits.length + ' hits'; };
  q.onkeydown = e => { if (e.key === 'Enter' && hits.length) { hi = (hi + (e.shiftKey ? -1 : 1) + hits.length) % hits.length; const x = hits[hi]; const d = x.closest('details'); if (d) d.open = true; x.scrollIntoView({ block: 'center' }); qc.textContent = `${hi + 1}/${hits.length}`; } };
  document.addEventListener('keydown', e => { if (e.key === '/' && !/input|select|textarea/i.test(document.activeElement.tagName)) { e.preventDefault(); q.focus(); } });
  const tabs = LIT.$('#tabs'), panes = LIT.$('#panes');
  [...LIT.tabs, { id: 'signal', title: 'Signal', build: LIT.signalPane }].forEach(t => { const p = LIT.el('div', { class: 'pane', id: 'pane-' + t.id }); panes.append(p); t.build(p, D); tabs.append(LIT.el('button', { 'data-t': t.id, onclick: () => LIT.tab(t.id) }, t.title)); });
  LIT.tab(LIT.tabs.length ? LIT.tabs[0].id : 'signal');
  if (location.hash.length > 1) setTimeout(() => LIT.goto(location.hash.slice(1), true), 50);
  addEventListener('hashchange', () => LIT.goto(location.hash.slice(1), true));
};
LIT.tab = function (id) { LIT.$$('#tabs button').forEach(b => b.classList.toggle('on', b.dataset.t === id)); LIT.$$('.pane').forEach(p => p.classList.toggle('on', p.id === 'pane-' + id)); };
LIT.signalPane = function (p) { p.innerHTML = '<p class="note">Click an identifier in the code (or a <code>name</code> in the text, or a state in a diagram) to see where it is declared, written and read. Esc clears. Write/read is a text heuristic: <code>x &lt;= …</code> and <code>x = …</code> count as writes.</p>'; LIT.sigBox = LIT.el('div'); p.append(LIT.sigBox); };
LIT.select = function (name, mod) {
  LIT.$$('.hl').forEach(x => x.classList.remove('hl'));
  LIT.sel = name ? { name, mod } : null;
  const box = LIT.sigBox; box.innerHTML = '';
  if (!name) return;
  const occ = LIT.$$('.l .id').filter(o => o.dataset.n === name);
  const mods = [...new Set(occ.map(o => o.dataset.m))];
  const scope = mod && mod !== '*' ? [mod] : mods;
  occ.forEach(o => { if (scope.includes(o.dataset.m)) o.classList.add('hl'); });
  LIT.$$('code.id').filter(c => c.dataset.n === name).forEach(c => c.classList.add('hl'));
  box.append(LIT.el('div', { html: `<b style="font:14px ui-monospace,monospace">${name}</b> <span class="note">${occ.length} occurrences in ${mods.length} module(s)</span>` }));
  if (mods.length > 1) { const r = LIT.el('div', { class: 'row' }); mods.forEach(m => r.append(LIT.el('button', { onclick: () => LIT.select(name, m) }, m))); r.append(LIT.el('button', { onclick: () => LIT.select(name, '*') }, 'all')); box.append(r); }
  const line = o => o.closest('.l');
  scope.forEach(m => {
    const os = occ.filter(o => o.dataset.m === m); if (!os.length) return;
    const first = line(os[0]);
    box.append(LIT.el('h4', {}, `module ${m}`), LIT.el('div', { class: 'note' }, 'first use (declaration): '), LIT.el('a', { class: 'chip', onclick: () => LIT.goto(first.id, true) }, 'L' + first.dataset.n), LIT.el('pre', { style: 'margin:4px 0;white-space:pre-wrap;font:12px ui-monospace,monospace' }, first.textContent.trim()));
    for (const [k, lab] of [['w', 'written'], ['r', 'read']]) {
      const ls = [...new Map(os.filter(o => o.dataset.k === k).map(o => [line(o).dataset.n, o])).values()];
      if (!ls.length) continue;
      box.append(LIT.el('h4', {}, `${lab} (${ls.length} lines)`));
      const c = LIT.el('div'); ls.forEach(o => c.append(LIT.el('a', { class: 'chip ' + k, title: (o.closest('details.cb') || {dataset: {}}).dataset.sec || '', onclick: () => LIT.goto(line(o).id, true) }, 'L' + line(o).dataset.n))); box.append(c);
    }
  });
  LIT.tab('signal'); document.body.classList.add('ss');
};
// minimal wavedrom renderer: p n 0 1 l h = x z .  (hover shows the values of the cycle)
LIT.wave = function (fig, W) {
  const sig = W.signal.filter(s => s && s.name !== undefined), CW = 46, H = 26, L = 230, n = Math.max(...sig.map(s => s.wave.length));
  const NS = 'http://www.w3.org/2000/svg', S = (t, a) => { const e = document.createElementNS(NS, t); for (const k in a) e.setAttribute(k, a[k]); return e; };
  const wd = L + n * CW + 10, ht = sig.length * H + 24;
  const svg = S('svg', { viewBox: `0 0 ${wd} ${ht}`, width: wd });
  const col = S('rect', { class: 'col', y: 14, width: CW, height: sig.length * H + 6, opacity: 0 }); svg.append(col);
  for (let i = 0; i <= n; i++) svg.append(S('line', { class: 'g', x1: L + i * CW, x2: L + i * CW, y1: 14, y2: sig.length * H + 20, 'stroke-dasharray': '2 3' }));
  const vals = [];
  sig.forEach((s, r) => {
    const hi = 22 + r * H, lo = hi + H - 8, mid = (hi + lo) / 2;
    const t = S('text', { x: L - 8, y: mid + 4, 'text-anchor': 'end' }); t.textContent = s.name; svg.append(t);
    let di = 0, prev = null, run = null, path = [], pl = false; const vs = [];
    const flush = end => { if (!run) return; const x0 = L + run.i * CW + 3, x1 = L + end * CW - 3;
      if (run.c === '=') { svg.append(S('path', { class: 'dat', d: `M${x0},${mid} L${x0 + 5},${hi} L${x1 - 5},${hi} L${x1},${mid} L${x1 - 5},${lo} L${x0 + 5},${lo} Z` })); const tx = S('text', { x: (x0 + x1) / 2, y: mid + 4, 'text-anchor': 'middle' }); tx.textContent = run.d ?? ''; if (x1 - x0 < 70) tx.setAttribute('style', 'font-size:8.5px'); svg.append(tx); }
      else svg.append(S('path', { class: 'dat', d: `M${x0},${hi} H${x1} V${lo} H${x0} Z`, opacity: .3 }));
      run = null; };
    for (let i = 0; i < s.wave.length; i++) {
      const cont = s.wave[i] === '.', c = cont ? prev : s.wave[i], x = L + i * CW;
      if (c === '=' || c === 'x') {
        if (!run || !cont) { flush(i); run = { i, c, d: c === '=' ? (s.data || [])[di++] : null }; }
        vs[i] = c === '=' ? run.d : 'x'; pl = false;
      } else {
        flush(i);
        if (c === 'p' || c === 'n') { const a = c === 'p' ? hi : lo, b = c === 'p' ? lo : hi; path.push(`M${x},${b} L${x},${a} L${x + CW / 2},${a} L${x + CW / 2},${b} L${x + CW},${b}`); vs[i] = c === 'p' ? '↑' : '↓'; pl = false; }
        else if ('01lh'.includes(c)) { const lv = (c === '1' || c === 'h') ? 1 : 0, y = lv ? hi : lo; path.push((pl ? 'L' : 'M') + `${x},${y} L${x + CW},${y}`); vs[i] = lv; pl = true; }
        else if (c === 'z') { path.push(`M${x},${mid} L${x + CW},${mid}`); vs[i] = 'z'; pl = false; }
      }
      prev = c;
    }
    flush(s.wave.length);
    if (path.length) svg.append(S('path', { class: 'sig', d: path.join(' ') }));
    vals.push(vs);
  });
  const tip = document.createElement('div'); tip.className = 'tipd'; tip.textContent = 'hover the waveform to read all signals in a cycle';
  svg.addEventListener('mousemove', e => { const b = svg.getBoundingClientRect(), k = (e.clientX - b.left) * (wd / b.width) - L, i = Math.floor(k / CW); if (i < 0 || i >= n) { col.setAttribute('opacity', 0); tip.textContent = ''; return; } col.setAttribute('x', L + i * CW); col.setAttribute('opacity', .45); tip.textContent = `cycle ${i}:  ` + sig.map((s, r) => s.name === 'clk' ? '' : `${s.name}=${vals[r][i] ?? '-'}`).filter(Boolean).join('   '); });
  svg.addEventListener('mouseleave', () => { col.setAttribute('opacity', 0); tip.textContent = ''; });
  fig.append(svg, tip);
};
