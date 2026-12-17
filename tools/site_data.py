"""Build the data files of the website in docs/ (GitHub Pages).

    python3 tools/site_data.py      # writes docs/data/claims.json, linter.json, stats.json

claims.json: every claim of the article-by-article round (as in results/FINDINGS_ACTS.md), with its review status,
its kind (results/claim_kinds.json, an automatic classification) and links to the articles in the Diário da República.
linter.json: the citation-graph findings of results/findings.jsonl, with links to the citing article.
docs/data/examples.json (the examples on the home page) is curated by hand; this script leaves it alone.

An article link is the act's consolidated URL plus the id of the article's fragment in the DRE record
(data/dre_api/diplomas/*.json), which is how diariodarepublica.pt addresses a single article.
"""
import collections, glob, hashlib, json, os, re, sqlite3, unicodedata, urllib.parse

NONE = re.compile(r"^(none|no findings?|nenhum)\b", re.I)


def header_findings(text):
    """Bullets of the `## Findings` section of a module header (same rule as tools/findings_acts.py)."""
    m = re.search(r"/-!(.*?)-/", text, re.S)
    s = m and re.search(r"^#+\s*Findings[^\n]*\n(.*?)(?=^#+\s|\Z)", m.group(1), re.S | re.M | re.I)
    if not s:
        return []
    items = [" ".join(i.split()) for i in re.split(r"\n(?=\s*[*-] )", s.group(1).strip())]
    return [re.sub(r"^[*-]\s+", "", i) for i in items if re.match(r"[*-] ", i) and not NONE.match(i[2:])]

OUT = "docs/data"
REPO = "https://github.com/luistodobom/pt_lean/blob/main/"
nfc = lambda s: unicodedata.normalize("NFC", s)

db = sqlite3.connect("data/dre.sqlite3")
ACTS = {k: (i, u, t) for i, u, k, t in db.execute("select id, url, key, title from acts where source='dre'")}
_frag_cache = {}


def fragments(url):
    if url not in _frag_cache:
        tipo, rest = url.rsplit("/", 2)[-2:]
        ano, fid = rest.split("-", 1)
        path = f"data/dre_api/diplomas/{re.sub(r'[^a-z0-9-]+', '-', f'{tipo}-{ano}-{fid}')}.json"
        try:
            _frag_cache[url] = json.load(open(path))["fragments"] or []
        except FileNotFoundError:
            _frag_cache[url] = []
    return _frag_cache[url]


CTX_ORDER = ["anexo", "corpo", "decreto"]


def article_url(act, label, ctx=None):
    """Deep link to article `label` of `act`; ctx None tries the usual contexts. Falls back to None."""
    if act not in ACTS:
        return None
    aid, url, _ = ACTS[act]
    rows = db.execute("select ord, ctx from frags where act_id=? and kind='Artigo' and label=?", (aid, label)).fetchall()
    if ctx:
        rows = [r for r in rows if r[1] == ctx] or []
    if not rows:
        return None
    rows.sort(key=lambda r: CTX_ORDER.index(r[1]) if r[1] in CTX_ORDER else 9)
    fr = fragments(url)
    o = rows[0][0]
    if o < len(fr):
        fid = (fr[o].get("ConsolidacaoFragmento") or {}).get("FragmentoVersaoId")
        if fid:
            return f"{url}-{fid}"
    return None


def act_link(act):
    return {"label": act, "url": ACTS[act][1]} if act in ACTS else None


def gh(path):
    return REPO + urllib.parse.quote(path)


ART = re.compile(r"\b(?:[Aa]rt(?:igo|s?\.|igos)?)\s*((?:\d+)(?:\.º)?(?:-[A-Z]{1,2})?)")


def labels_in(text):
    out = []
    for m in ART.finditer(text):
        lab = m.group(1).replace(".º", "")
        if lab not in out:
            out.append(lab)
    return out


def links_for(text, batch, primary=None):
    """Article links: `primary` (act, ctx, label) first, then articles of the batch named in the text."""
    links, seen = [], set()
    arts = batch["articles"] if batch else []
    by_label = collections.defaultdict(list)
    for a in arts:
        by_label[a["label"]].append(a)
    cands = []
    if primary:
        cands.append(primary)
    for lab in labels_in(text):
        for a in by_label.get(lab, []):
            cands.append((a["act"], a["ctx"], lab))
    for act, ctx, lab in cands:
        if (act, ctx, lab) in seen or len(links) >= 4:
            continue
        seen.add((act, ctx, lab))
        u = article_url(act, lab, ctx)
        if u:
            links.append({"label": f"{act}, art. {lab}", "url": u})
    if not links:
        for act in sorted({a["act"] for a in arts})[:3]:
            l = act_link(act)
            if l:
                links.append(l)
    return links


# Common names of the acts that appear in the overview chart of docs/index.html.
NAMES = {
    "DL 86-A/2010": ("Componentes de motociclos", "Motorcycle components"),
    "DL 48/1995": ("Código Penal", "Penal Code"),
    "DL 262/1986": ("Código das Sociedades", "Companies Code"),
    "DL 298/1992": ("Instituições de crédito (RGICSF)", "Credit institutions (RGICSF)"),
    "Portaria 1532/2008": ("Segurança contra incêndio", "Fire safety in buildings"),
    "Portaria 232-A/2008": ("Apoios agroambientais", "Agri-environmental support"),
    "DL 18/2008": ("Código dos Contratos Públicos", "Public Procurement Code"),
    "Lei 7/2009": ("Código do Trabalho", "Labour Code"),
    "DL 486/1999": ("Código dos Valores Mobiliários", "Securities Code"),
    "Lei 2/2014": ("Código do IRC", "Corporate Income Tax Code"),
    "DL 73/2010": ("Código dos IEC (impostos especiais)", "Excise Duties Code"),
    "DL 47344/1966": ("Código Civil", "Civil Code"),
    "Lei 35/2014": ("Trabalho em Funções Públicas", "Public Sector Employment"),
    "DL 237-A/2006": ("Regulamento da Nacionalidade", "Nationality Regulation"),
    "Lei 15/2001": ("Infrações Tributárias (RGIT)", "Tax Offences (RGIT)"),
    "DL 287/2003": ("Códigos do IMT e do IMI", "Property Tax Codes (IMT, IMI)"),
}


def overview(claims, lint):
    """Figures for the overview charts: problems by act and by decade of the act."""
    per_act = collections.Counter()
    for c in claims:
        acts = c["acts"]
        if len(acts) > 1:  # a batch of several acts: count the acts the claim links to
            acts = sorted({re.sub(r", art\..*", "", l["label"]) for l in c["links"]} & set(ACTS)) or acts
        for a in acts:
            per_act[a] += 1 / len(acts)
    def in_force(act):
        return db.execute("select count(*) from frags where act_id=? and kind='Artigo' and revoked=0", (ACTS[act][0],)).fetchone()[0]
    top = [{"act": a, "name": NAMES.get(a, (a, a)), "claims": round(n), "articles": in_force(a)}
           for a, n in per_act.most_common(15)]
    year = dict(db.execute("select key, ano from acts where source='dre'").fetchall())
    dec = lambda y: min(max(y // 10 * 10, 1960), 2020)
    arts = collections.Counter()
    for y, n in db.execute("select a.ano, count(*) from frags f join acts a on a.id=f.act_id "
                           "where a.source='dre' and f.kind='Artigo' and f.revoked=0 group by a.ano"):
        arts[dec(y)] += n
    kinds = {k: collections.Counter(dec(year[x["act"]]) for x in lint if x["kind"] == k and x["act"] in year)
             for k in ("DeadRef", "Obsolete")}
    decades = [{"decade": d, "articles": arts[d], "DeadRef": kinds["DeadRef"][d], "Obsolete": kinds["Obsolete"][d]}
               for d in sorted(arts)]
    return {"top_acts": top, "decades": decades}


def main():
    os.makedirs(OUT, exist_ok=True)
    batches = json.load(open("results/batches.json"))
    by_module = {nfc(b["module"]): b for b in batches}
    reviews = {r["id"]: r for r in map(json.loads, open("results/acts_reviews.jsonl"))}
    kinds = json.load(open("results/claim_kinds.json"))
    claims = []
    REV = re.compile(r"^(.+?) \[(\w+)\] (?:art\. )?([0-9]+(?:-[A-Z]{1,2})?)\b")
    for path in sorted(nfc(p) for p in glob.glob("Law/Acts/**/*.lean", recursive=True)):
        b = by_module.get(path)
        bid = b["id"] if b else None
        acts = sorted({a["act"] for a in b["articles"]}) if b else [path.split("/")[2].replace("_", " ")]
        text = open(path, encoding="utf-8").read()
        bullets = header_findings(text) or []
        kmap = kinds.get(path, {})
        bk = [(t, kmap.get(hashlib.sha1(t.encode()).hexdigest()[:12])) for t in bullets]
        base = {"acts": acts, "module": path, "src": gh(path)}
        if bid in reviews:
            for f in reviews[bid]["review"]["findings"]:
                if f["verdict"] == "rejected":
                    continue
                m = REV.match(f["article"])
                prim = (m.group(1), m.group(2), m.group(3)) if m else None
                claim = " ".join(f["claim"].split())
                ths = [t.strip(" `") for t in re.split(r"[,;]", f["theorem"]) if t.strip()]
                kind = next((k for t, k in bk if k and any(th and th in t for th in ths)), None)
                if not kind and prim:  # same article named in a header bullet
                    pat = re.compile(rf"\b[Aa]rts?\.\s*{re.escape(prim[2])}\b")
                    kind = next((k for t, k in bk if k and pat.search(t)), None)
                claims.append({**base, "status": "confirmed" if f["verdict"] == "confirmed" else "reading",
                               "article": f["article"], "theorems": ths, "text": claim, "kind": kind or "OTHER",
                               "links": links_for(f["article"] + " " + claim, b, prim)})
            continue
        for t, k in bk:
            ths = re.findall(r"`([A-Za-z_][\w.'₀-₉]*)`", t)
            claims.append({**base, "status": "unreviewed", "article": "", "theorems": ths[:6], "text": t,
                           "kind": k or "OTHER", "links": links_for(t, b)})
    order = {"confirmed": 0, "reading": 1, "unreviewed": 2}  # better-checked claims first
    claims.sort(key=lambda c: order[c["status"]])
    for i, c in enumerate(claims):
        c["id"] = f"C{i + 1:04d}"
    # Portuguese translations (results/claims_pt.json, keyed by sha1[:12] of the English text). A claim whose
    # English text changed since it was translated has no match and shows in English until translated again.
    pt = json.load(open("results/claims_pt.json")) if os.path.exists("results/claims_pt.json") else {}
    for c in claims:
        tpt = pt.get(hashlib.sha1(c["text"].encode()).hexdigest()[:12])
        if tpt:
            c["text_pt"] = tpt

    lint = []
    for r in map(json.loads, open("results/findings.jsonl")):
        x = {"id": r["id"], "kind": r["kind"], "act": r["src_key"], "ctx": r["ctx"], "label": r["label"],
             "snippet": " ".join(r.get("snippet", "").split())[:260], "tax": r.get("tax", False)}
        x["url"] = article_url(r["src_key"], r["label"], r["ctx"]) or (ACTS.get(r["src_key"], (0, None))[1])
        if "ref" in r:
            tact, tart = r["ref"][0], r["ref"][1]
            x["ref"] = f"{tact}, art. {tart}" if tart else tact
            x["ref_url"] = (article_url(tact, tart) if tart else None) or (ACTS.get(tact, (0, None))[1])
        for k in ("revoked_by", "breaks_on", "word", "term", "sub", "epigraph", "vigor"):
            if r.get(k):
                x[k] = re.sub(r"\[/?L\]", "", r[k]) if k == "revoked_by" else r[k]
        if r.get("date"):
            d = r["date"]
            x["date"] = f"{d[2]:04d}-{d[1]:02d}-{d[0]:02d}"
        lint.append(x)

    st = collections.Counter(c["status"] for c in claims)
    stats = {
        "snapshot": "2026-12-09",
        "claims": len(claims), "confirmed": st["confirmed"], "reading": st["reading"], "unreviewed": st["unreviewed"],
        "rejected": sum(f["verdict"] == "rejected" for r in reviews.values() for f in r["review"]["findings"]),
        "reviewed_batches": len(reviews), "batches": len(batches),
        "modules_acts": len(glob.glob("Law/Acts/**/*.lean", recursive=True)),
        "claim_kinds": collections.Counter(c["kind"] for c in claims).most_common(),
        "linter": len(lint), "linter_kinds": collections.Counter(x["kind"] for x in lint).most_common(),
        "claims_with_article_link": sum(any(re.search(r"-\d+-\d+$", l["url"]) for l in c["links"]) for c in claims),
    }
    stats["overview"] = overview(claims, lint)
    try:
        stats["coverage"] = json.load(open("results/coverage.json")).get("totals")
    except Exception:
        pass
    dump = lambda name, obj: json.dump(obj, open(f"{OUT}/{name}", "w"), ensure_ascii=False, separators=(",", ":"))
    dump("claims.json", claims)
    dump("linter.json", lint)
    json.dump(stats, open(f"{OUT}/stats.json", "w"), ensure_ascii=False, indent=1)
    print(json.dumps({k: v for k, v in stats.items() if not isinstance(v, list)}, ensure_ascii=False))


if __name__ == "__main__":
    main()
