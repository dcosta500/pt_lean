// Searchable list used by claims.html and citations.html: a text search and two dropdowns (kind, act).
function explorer(cfg) {
  const PAGE = 40;
  const $ = id => document.getElementById(id);
  const norm = s => String(s).normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
  let all = [], hay = [], shown = PAGE;

  function options() {
    const kc = {};
    all.forEach(x => kc[x.kind] = (kc[x.kind] || 0) + 1);
    const kinds = Object.keys(kc).sort((a, b) => kc[b] - kc[a]);
    const kv = $("kind").value;
    $("kind").innerHTML = `<option value="">${lang() === "pt" ? "Todos os tipos" : "All kinds"}</option>` +
      kinds.map(k => `<option value="${k}">${esc(cfg.kindText(k))} (${fmt(kc[k])})</option>`).join("");
    $("kind").value = kv;
    const acts = [...new Set(all.flatMap(cfg.acts))].sort((a, b) => a.localeCompare(b, "pt", { numeric: true }));
    const av = $("act").value;
    $("act").innerHTML = `<option value="">${lang() === "pt" ? "Todos os diplomas" : "All acts"}</option>` +
      acts.map(a => `<option>${esc(a)}</option>`).join("");
    $("act").value = av;
  }

  function filtered() {
    const q = norm($("q").value.trim()).split(/\s+/).filter(Boolean);
    const k = $("kind").value, a = $("act").value;
    return all.filter((x, i) => (!k || x.kind === k) && (!a || cfg.acts(x).includes(a)) && q.every(w => hay[i].includes(w)));
  }

  function draw() {
    const xs = filtered();
    $("count").innerHTML = T(`${fmt(xs.length)} resultados`, `${fmt(xs.length)} results`);
    $("list").innerHTML = xs.slice(0, shown).map(cfg.render).join("");
    $("more").hidden = xs.length <= shown;
  }

  function save() {
    const p = new URLSearchParams(location.search);
    [["q", $("q").value], ["kind", $("kind").value], ["act", $("act").value]].forEach(([k, v]) => v ? p.set(k, v) : p.delete(k));
    const s = p.toString();
    history.replaceState(null, "", (s ? "?" + s : location.pathname) + location.hash);
  }

  const update = () => { shown = PAGE; draw(); save(); };

  (async () => {
    all = await fetch(cfg.data).then(r => r.json());
    hay = all.map(x => norm(cfg.text(x)));
    const p = new URLSearchParams(location.search);
    options();
    $("q").value = p.get("q") || "";
    $("kind").value = p.get("kind") || "";
    $("act").value = p.get("act") || "";
    const id = location.hash.slice(1);
    if (id && all.some(x => x.id === id)) $("q").value = id;
    draw();
    if (id) { const t = document.getElementById(id); if (t) t.scrollIntoView(); }
    let tm;
    $("q").oninput = () => { clearTimeout(tm); tm = setTimeout(update, 150); };
    $("kind").onchange = update;
    $("act").onchange = update;
    $("more").onclick = () => { shown += PAGE * 2; draw(); };
    document.addEventListener("langchange", () => { options(); draw(); });
  })();
}
