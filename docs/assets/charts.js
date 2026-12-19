// Small SVG charts for the home page. No library: each function returns an <svg> string for the current language.
// Colours: the mark the example is about is red; context marks are grey. Every mark is labelled directly.
const C = { hl: "#b3261e", ctx: "#9aa1a9", ink: "#16181c", ink2: "#5b6068", grid: "#ebe8e1", s1: "#257de0", s2: "#f47230" };
const W = 480;

const L = v => (v && typeof v === "object") ? (lang() === "pt" ? v.pt : v.en) : String(v ?? "");
// thin-space thousands; decimal comma in Portuguese, point in English
function num(n, d = 0) {
  const [i, f] = Math.abs(n).toFixed(d).split(".");
  return (n < 0 ? "−" : "") + i.replace(/\B(?=(\d{3})+(?!\d))/g, "\u202f") + (f ? (lang() === "pt" ? "," : ".") + f : "");
}
const eur = (n, d = 0) => (lang() === "pt" ? `${num(n, d)} €` : `€${num(n, d)}`);
const FMT = {
  keur: v => lang() === "pt" ? `${num(v / 1000)} mil €` : `€${num(v / 1000)}k`,
  eur2: v => eur(v, 2),
};
const t = (x, y, s, o = {}) => `<text x="${x}" y="${y}" font-size="${o.size || 12.5}" fill="${o.fill || C.ink2}"${o.anchor ? ` text-anchor="${o.anchor}"` : ""}${o.weight ? ` font-weight="${o.weight}"` : ""}>${esc(s)}</text>`;
const tip = s => ` data-tip="${esc(s)}"`;
const svg = (h, body, label) => `<svg viewBox="0 0 ${W} ${h}" role="img" aria-label="${esc(label || "")}" class="chart">${body}</svg>`;
// rounded data-end, square at the baseline (horizontal bar from x0 to x1)
function hbarPath(x0, x1, y, h, r = 4) {
  if (x1 - x0 < r) return `M${x0},${y}h${Math.max(x1 - x0, 1)}v${h}h${-Math.max(x1 - x0, 1)}z`;
  return `M${x0},${y}h${x1 - x0 - r}a${r},${r} 0 0 1 ${r},${r}v${h - 2 * r}a${r},${r} 0 0 1 ${-r},${r}h${-(x1 - x0 - r)}z`;
}
function vbarPath(x, w, y0, y1, r = 4) { // rounded at the data end, whichever side of the baseline it is
  const h = Math.abs(y0 - y1), d = y1 < y0 ? -1 : 1;
  if (h < r) return `M${x},${y0}v${d * Math.max(h, 1)}h${w}v${-d * Math.max(h, 1)}z`;
  return `M${x},${y0}v${d * (h - r)}a${r},${r} 0 0 ${d < 0 ? 1 : 0} ${r},${d * r}h${w - 2 * r}a${r},${r} 0 0 ${d < 0 ? 1 : 0} ${r},${-d * r}v${-d * (h - r)}z`;
}
function niceTicks(max, n = 4) {
  const raw = max / n, p = Math.pow(10, Math.floor(Math.log10(raw))), m = raw / p;
  const step = (m <= 1 ? 1 : m <= 2 ? 2 : m <= 2.5 ? 2.5 : m <= 5 ? 5 : 10) * p;
  const out = [0]; while (out[out.length - 1] < max - 1e-9) out.push(+(out[out.length - 1] + step).toFixed(10)); return out;
}

const CHARTS = {
  // horizontal ranges (prison frames): rows {group?, label, lo, hi, hl, lot?, hit?}
  ranges(c) {
    const left = 150, right = W - 20, x = v => left + (right - left) * v / c.max;
    let y = 8, body = "";
    const ticks = c.ticks || (c.max <= 12 ? [...Array(c.max + 1).keys()] : niceTicks(c.max, 4));
    const rowsH = c.rows.reduce((h, r) => h + (r.group ? 26 : 0) + 34, 0);
    ticks.forEach(v => body += `<line x1="${x(v)}" x2="${x(v)}" y1="4" y2="${rowsH + 8}" stroke="${C.grid}"/>` + t(x(v), rowsH + 24, num(v), { anchor: "middle", size: 12 }));
    c.rows.forEach(r => {
      if (r.group) { body += t(0, y + 16, L(r.group), { fill: C.ink, weight: 600, size: 13 }); y += 26; }
      const col = r.hl ? C.hl : C.ctx, cy = y + 12;
      body += t(8, cy + 4, L(r.label), { size: 13, fill: r.hl ? C.ink : C.ink2 });
      const lo = r.lot ? L(r.lot) : num(r.lo), hi = r.hit ? L(r.hit) : num(r.hi);
      body += `<g${tip(`${L(r.label)}: ${lo} – ${hi}`)}><rect x="${x(r.lo)}" y="${cy - 9}" width="${x(r.hi) - x(r.lo)}" height="18" rx="4" fill="${col}"/>`
        + `<rect x="${x(r.lo) - 4}" y="${cy - 14}" width="${x(r.hi) - x(r.lo) + 8}" height="28" fill="transparent"/></g>`;
      body += t(x(r.lo) - 5, cy + 4, lo, { anchor: "end", size: 12 }) + t(x(r.hi) + 5, cy + 4, hi, { size: 12 });
      y += 34;
    });
    body += t(right, rowsH + 42, L(c.unit), { anchor: "end", size: 12 });
    return svg(rowsH + 48, body, L(c.caption));
  },

  // vertical columns: rows {label, value, hl}
  columns(c) {   // rows {label (string or {pt,en}, "\n" for a 2nd line), value, hl}; optional ticks, h, bottom, suffix
    const top = 34, bottom = c.bottom || 40, h = c.h || 220, left = 36, right = W - 8;
    const vals = c.rows.map(r => r.value), max = Math.max(...vals);
    const ticks = c.ticks || niceTicks(max, 4), ymax = ticks[ticks.length - 1], min = Math.min(ticks[0], ...vals, 0);
    const y = v => top + (h - top - bottom) * (1 - (v - min) / (ymax - min));
    const band = (right - left) / c.rows.length, bw = Math.min(28, band * 0.55);
    let body = "";
    ticks.forEach(v => body += `<line x1="${left}" x2="${right}" y1="${y(v)}" y2="${y(v)}" stroke="${v === 0 && min < 0 ? C.ink2 : C.grid}"/>` + t(left - 6, y(v) + 4, num(v, c.dec && v % 1 ? c.dec : 0), { anchor: "end", size: 11.5 }));
    c.rows.forEach((r, i) => {
      const cx = left + band * i + band / 2, col = r.hl ? C.hl : C.ctx;
      const name = typeof r.label === "object" ? L(r.label) : String(r.label);
      const dp = c.dec ? (Number.isInteger(Math.round(r.value * 1e6) / 1e5) ? 1 : c.dec) : 0;   // 8,5 not 8,50
      const val = (r.value === 0 ? "0" : num(r.value, dp)) + (c.suffix || "");
      const lab = `${num(r.value, c.dec || 0)}${c.unit ? " " + c.unit : c.suffix || ""}`;
      body += `<g${tip(c.x ? `${L(c.x)} ${name}: ${lab}` : `${name.replace(/\n/g, " · ")}: ${lab}`)}><path d="${vbarPath(cx - bw / 2, bw, y(0), y(r.value))}" fill="${col}"/>`
        + `<rect x="${cx - band / 2}" y="${top}" width="${band}" height="${h - top - bottom}" fill="transparent"/></g>`;
      body += t(cx, r.value < 0 ? y(r.value) + 16 : y(r.value) - 6, val, { anchor: "middle", size: 12.5, fill: r.hl ? C.hl : C.ink2, weight: r.hl ? 700 : 400 });
      name.split("\n").forEach((ln, k) => body += t(cx, h - bottom + 18 + k * 15, ln, { anchor: "middle", size: 12, fill: k ? C.ink2 : C.ink }));
    });
    if (c.x) body += t((left + right) / 2, h - 4, L(c.x), { anchor: "middle", size: 12 });
    body += t(0, 12, L(c.y) + (c.unit && c.unit !== "pp" ? ` (${c.unit})` : ""), { size: 12 });
    return svg(h, body, L(c.caption));
  },

  // horizontal bars with the label above: rows {label, value, hl}
  hbars(c) {
    const left = 0, right = W - 60, x = v => left + (right - left) * v / c.max;
    let y = 0, body = "";
    c.rows.forEach(r => {
      body += t(0, y + 14, L(r.label), { size: 13, fill: r.hl ? C.ink : C.ink2 });
      body += `<g${tip(`${L(r.label)}: ${num(r.value)}`)}><path d="${hbarPath(x(0), x(r.value), y + 22, 20)}" fill="${r.hl ? C.hl : C.ctx}"/></g>`;
      body += t(x(r.value) + 8, y + 37, num(r.value), { size: 14, weight: 700, fill: r.hl ? C.hl : C.ink });
      y += 56;
    });
    return svg(y, body, L(c.caption));
  },

  // step lines: series {name, pts:[[x,y]], hl}; notes {x, y, text, s}
  lines(c) {
    const left = 70, right = W - 16, top = 14, h = 250, bottom = 46;
    const xs = c.series.flatMap(s => s.pts.map(p => p[0])), ys = c.series.flatMap(s => s.pts.map(p => p[1]));
    const x0 = Math.min(...xs), x1 = Math.max(...xs);
    let y0 = Math.min(...ys), y1 = Math.max(...ys);
    const pad = (y1 - y0) * 0.08; y0 = c.dots ? y0 - pad : 0; y1 += pad;
    const X = v => left + (right - left) * (v - x0) / (x1 - x0), Y = v => top + (h - top - bottom) * (1 - (v - y0) / (y1 - y0));
    const f = FMT[c.yfmt] || num, fx = FMT[c.xfmt] || num;
    let body = "";
    const yt = c.dots ? [y0 + pad, (y0 + y1) / 2, y1 - pad] : niceTicks(y1, 4).filter(v => v <= y1);
    yt.forEach(v => body += `<line x1="${left}" x2="${right}" y1="${Y(v)}" y2="${Y(v)}" stroke="${C.grid}"/>` + t(left - 6, Y(v) + 4, f(v), { anchor: "end", size: 11.5 }));
    const xt = c.dots ? [xs[0], xs[Math.floor(xs.length / 2)], xs[xs.length - 1]] : niceTicks(x1, 4).filter(v => v >= x0 && v <= x1);
    xt.forEach(v => body += t(X(v), h - bottom + 18, fx(v), { anchor: "middle", size: 11.5 }));
    body += t((left + right) / 2, h - 6, L(c.x), { anchor: "middle", size: 12 });
    body += t(0, 10, L(c.y), { size: 12 });
    c.series.forEach(s => {
      const col = s.hl ? C.hl : C.ctx;
      const d = s.pts.map((p, i) => `${i ? "L" : "M"}${X(p[0]).toFixed(1)},${Y(p[1]).toFixed(1)}`).join("");
      if (c.dots) {
        body += s.pts.map(p => `<circle cx="${X(p[0])}" cy="${Y(p[1])}" r="4.5" fill="${col}" stroke="#faf9f6" stroke-width="2"${tip(`${fx(p[0])} → ${f(p[1])}`)}/>`).join("");
      } else {
        body += `<path d="${d}" fill="none" stroke="${col}" stroke-width="2" stroke-linejoin="round"/>`;
        s.pts.forEach(p => body += `<circle cx="${X(p[0])}" cy="${Y(p[1])}" r="9" fill="transparent"${tip(`${L(s.name)} · ${fx(p[0])} → ${eur(p[1])}`)}/>`);
      }

    });
    if (c.series.length > 1) c.series.forEach((s, i) => {   // legend, top left inside the plot
      const lx = left + 12, ly = top + 8 + i * 18, col = s.hl ? C.hl : C.ctx;
      body += `<line x1="${lx}" x2="${lx + 18}" y1="${ly}" y2="${ly}" stroke="${col}" stroke-width="2"/>` + t(lx + 24, ly + 4, L(s.name), { size: 12, fill: C.ink });
    });
    (c.notes || []).forEach(n => {
      const nx = X(n.x), ny = Y(n.y), dx = n.s ? 10 : -10;
      body += t(nx + dx, ny + 4, L(n.text), { anchor: n.s ? "start" : "end", size: 12.5, fill: C.hl, weight: 700 });
    });
    return svg(h, body, L(c.caption));
  },

  // timeline: events {date, label, side, hl}
  timeline(c) {
    const d = s => new Date(s + "T00:00:00Z").getTime(), a = d(c.from), b = d(c.to), left = 10, right = W - 10;
    const X = s => left + (right - left) * (d(s) - a) / (b - a), mid = 70;
    let body = `<line x1="${left}" x2="${right}" y1="${mid}" y2="${mid}" stroke="${C.ctx}" stroke-width="2"/>`;
    for (let y = +c.from.slice(0, 4); y <= +c.to.slice(0, 4); y++) {
      const x = X(`${y}-01-01`);
      body += `<line x1="${x}" x2="${x}" y1="${mid - 4}" y2="${mid + 4}" stroke="${C.ctx}"/>` + t(x, mid + 18, String(y), { anchor: "middle", size: 11, fill: C.ctx });
    }
    c.events.forEach((e, i) => {
      const x = X(e.date), up = e.side === "up", col = e.hl ? C.hl : C.ink2;
      const anchor = x < 120 ? "start" : x > W - 120 ? "end" : "middle";
      const ly = up ? mid - 22 : mid + 46, date = dateOf(e.date);
      body += `<line x1="${x}" x2="${x}" y1="${mid}" y2="${up ? mid - 14 : mid + 30}" stroke="${col}"/>`;
      body += `<circle cx="${x}" cy="${mid}" r="5" fill="${col}" stroke="#faf9f6" stroke-width="2"${tip(`${date}: ${L(e.label)}`)}/>`;
      body += t(x, ly, L(e.label), { anchor, size: 12.5, fill: col, weight: e.hl ? 700 : 400 });
      body += t(x, up ? ly - 15 : ly + 15, date, { anchor, size: 11, fill: C.ink2 });
    });
    return svg(156, `<g transform="translate(0,4)">${body}</g>`, L(c.caption));
  },

  // 24-hour strip: bands {from, to (may pass 24), label, hl}
  day(c) {
    const left = 10, right = W - 10, X = h => left + (right - left) * h / 24;
    let body = "", y = 30;
    for (let h = 0; h <= 24; h += 3) body += `<line x1="${X(h)}" x2="${X(h)}" y1="18" y2="${y + 66}" stroke="${C.grid}"/>` + t(X(h), 12, `${h}h`, { anchor: "middle", size: 11.5 });
    c.bands.forEach(b => {
      const col = b.hl ? C.hl : C.ctx, parts = b.to > 24 ? [[b.from, 24], [0, b.to - 24]] : [[b.from, b.to]];
      parts.forEach(([f, to]) => body += `<rect x="${X(f)}" y="${y}" width="${X(to) - X(f)}" height="22" rx="4" fill="${col}"${tip(L(b.label))}/>`);
      body += t(b.to > 24 ? X(0) : X(b.from), y + 38, L(b.label), { size: 12.5, fill: b.hl ? C.hl : C.ink2, weight: 600 });
      y += 50;
    });
    return svg(y + 4, body, L(c.caption));
  },
};

const MONTHS = { pt: ["jan.", "fev.", "mar.", "abr.", "maio", "jun.", "jul.", "ago.", "set.", "out.", "nov.", "dez."],
  en: ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"] };
const dateOf = (s, l = lang()) => { const [y, m, d] = s.split("-").map(Number); return `${d} ${MONTHS[l][m - 1]} ${y}`; };

// Overview charts --------------------------------------------------------------------------------
// one chart: per act, two bars stacked one above the other on a shared scale, with a legend
// which measure orders the rows; the legend doubles as the sort toggle
let PAIR_SORT = 0;
function pairedBars(rows, cols) {
  const max = Math.max(...cols.flatMap(c => rows.map(c.value)));
  rows = [...rows].sort((x, y) => cols[PAIR_SORT].value(y) - cols[PAIR_SORT].value(x));
  const legend = `<div class="legend sort" role="group" aria-label="${lang() === "pt" ? "Ordenar por" : "Sort by"}"><span class="lab">${lang() === "pt" ? "Ordenar por:" : "Sort by:"}</span>${cols.map((c, i) =>
    `<button type="button" data-pair-sort="${i}" aria-pressed="${i === PAIR_SORT}"><i style="background:${c.color}"></i>${esc(L(c.title))}</button>`).join("")}</div>`;
  return `<div class="chart rank pair">${legend}${rows.map(r => `<div class="r"><span class="n">${esc(L({ pt: r.name[0], en: r.name[1] }))}</span><span class="bars">${cols.map(c =>
    `<span class="b"${tip(c.tip(r))}><i style="width:${(100 * c.value(r) / max).toFixed(1)}%;background:${c.color}"></i><em>${c.fmt(c.value(r))}</em></span>`).join("")}</span></div>`).join("")}</div>`;
}

const OVERVIEW = {
  byAct(o) {
    const pt = lang() === "pt";
    return pairedBars(o.top_acts, [
      { title: { pt: "Problemas encontrados", en: "Problems found" }, color: C.s1, value: r => r.claims, fmt: v => num(v),
        tip: r => `${r.act}: ${num(r.claims)} ${pt ? "problemas" : "problems"}` },
      { title: { pt: "Por 100 artigos em vigor", en: "Per 100 articles in force" }, color: C.s2, value: r => 100 * r.claims / r.articles, fmt: v => num(v, 1),
        tip: r => `${r.act}: ${num(r.claims)} / ${num(r.articles)} ${pt ? "artigos em vigor" : "articles in force"}` },
    ]);
  },
  byDecade(o) {
    const rows = o.decades.map(d => ({ ...d, a: 1000 * d.DeadRef / d.articles, b: 1000 * d.Obsolete / d.articles }));
    const top = 48, h = 270, bottom = 44, left = 34, right = W - 6, max = Math.max(...rows.flatMap(r => [r.a, r.b]));
    const ticks = niceTicks(max, 4), ymax = ticks[ticks.length - 1], Y = v => top + (h - top - bottom) * (1 - v / ymax);
    const band = (right - left) / rows.length, bw = Math.min(20, band * 0.32);
    let body = "";
    ticks.forEach(v => body += `<line x1="${left}" x2="${right}" y1="${Y(v)}" y2="${Y(v)}" stroke="${C.grid}"/>` + t(left - 6, Y(v) + 4, num(v), { anchor: "end", size: 11.5 }));
    const names = { a: [L({ pt: "Remete para artigo revogado", en: "Cites a revoked article" }), C.s1], b: [L({ pt: "Escudos, impostos ou entidades extintos", en: "Escudos, abolished taxes or bodies" }), C.s2] };
    rows.forEach((r, i) => {
      const cx = left + band * i + band / 2, dec = r.decade === 1960 ? (lang() === "pt" ? "até 1969" : "to 1969") : `${r.decade}s`.replace(/s$/, lang() === "pt" ? "" : "s");
      [["a", -1], ["b", 1]].forEach(([k, side]) => {
        const x = cx + (side < 0 ? -bw - 1 : 1);
        body += `<g${tip(`${dec} · ${names[k][0]}: ${num(r[k], 1)} ${lang() === "pt" ? "por 1 000 artigos" : "per 1,000 articles"} (${num(k === "a" ? r.DeadRef : r.Obsolete)})`)}>`
          + `<path d="${vbarPath(x, bw, Y(0), Y(r[k]))}" fill="${names[k][1]}"/><rect x="${x - 2}" y="${top}" width="${bw + 4}" height="${h - top - bottom}" fill="transparent"/></g>`;
      });
      body += t(cx, h - bottom + 18, dec, { anchor: "middle", size: 11.5 });
    });
    body += `<rect x="${left}" y="2" width="10" height="10" rx="2" fill="${C.s1}"/>` + t(left + 15, 11, names.a[0], { size: 12, fill: C.ink })
      + `<rect x="${left}" y="20" width="10" height="10" rx="2" fill="${C.s2}"/>` + t(left + 15, 29, names.b[0], { size: 12, fill: C.ink });
    body += t((left + right) / 2, h - 6, L({ pt: "Década de publicação do diploma", en: "Decade the act was published" }), { anchor: "middle", size: 12 });
    return svg(h, body);
  },
};

// one tooltip for every chart
(function () {
  const box = document.createElement("div");
  box.className = "ctip"; box.hidden = true; document.body.appendChild(box);
  document.addEventListener("mousemove", e => {
    const el = e.target.closest && e.target.closest("[data-tip]");
    if (!el || !el.closest(".chart")) { box.hidden = true; return; }
    box.textContent = el.getAttribute("data-tip"); box.hidden = false;
    const r = box.getBoundingClientRect();
    box.style.left = Math.min(e.clientX + 14, innerWidth - r.width - 8) + "px";
    box.style.top = (e.clientY - r.height - 12 < 0 ? e.clientY + 16 : e.clientY - r.height - 12) + "px";
  });
})();

document.addEventListener("click", e => {
  const b = e.target.closest("[data-pair-sort]");
  if (!b) return;
  PAIR_SORT = +b.dataset.pairSort;
  const host = b.closest("[data-overview]");
  if (host && window.OV) host.innerHTML = OVERVIEW[host.dataset.overview](window.OV);
});
