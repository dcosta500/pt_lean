"""Turn DRE consolidated diplomas (data/dre_api/diplomas/*.json) into data/dre.sqlite3.

acts(id, url, tipo, ano, frag_id, key, title, eli, latest_vigor, n_articles)
frags(act_id, ord, kind, label, path, ctx, epigraph, text, subs, state, revoked, vigor, amended_by, notes)
  kind: DRE fragment type name (Artigo, Capítulo, Anexo, ...); label "43-D" for "Artigo 43.º-D"
  ctx: "decreto" for the diploma's own articles when annexes follow, "anexo" / "anexo2"... inside annexes
  revoked: DRE state 4 / 'Revogado pelo…' description, text says revogado/caducado, or all children revoked
  vigor: entry into force of this version; later than today = scheduled, not yet in force
key format matches tools/cites.act_key: "DL 215/1989".

The database is built in a temporary file and takes the place of the old one only when it is complete. The act ids are
new, so the table refs is not kept: run tools/dre_refs.py again if you need it.
"""
import argparse, glob, html, json, os, re, sqlite3, sys
sys.path.insert(0, "tools")
from textutil import subdivisions

DB = "data/dre.sqlite3"
SOURCES = "data/dre_api/diplomas/*.json"
LFS_POINTER = b"version https://git-lfs.github.com/spec/"
TIPO = {"lei": "Lei", "decreto-lei": "DL", "portaria": "Portaria", "decreto": "Decreto", "resolucao-conselho-ministros": "RCM",
        "resolucao-assembleia-republica": "RAR", "despacho-normativo": "DN", "decreto-regulamentar": "DR",
        "decreto-regulamentar-regional": "DRR", "decreto-legislativo-regional": "DLR", "lei-organica": "LO",
        "lei-constitucional": "LC", "decreto-regional": "DRg"}
REV = re.compile(r"^\s*\(?\s*(revogad[oa]s?|caducad[oa]s?|eliminad[oa]s?)\b", re.I)


def text_of(h):
    h = re.sub(r"<br\s*/?>|</p>|</div>|</li>|</tr>", "\n", h or "", flags=re.I)
    h = re.sub(r"</td>", " | ", h, flags=re.I)
    t = html.unescape(re.sub(r"<[^>]+>", "", h))
    return "\n".join(l.strip() for l in t.split("\n") if l.strip())


def label_of(ident, title):
    s = ident or title or ""
    m = re.search(r"(\d+)\s*\.?\s*[º°o]?(?:\s*-\s*([A-Z]{1,2}))?", s)
    if re.search(r"[úu]nico", s, re.I):
        return "único"
    if m:
        return str(int(m.group(1))) + ("-" + m.group(2) if m.group(2) else "")
    return s.strip()


def act_key(tipo, title, ano):
    k = TIPO.get(tipo)
    if not k:  # other types: use the act's own designation from the title, e.g. "Aviso", "Acórdão do Supremo Tribunal de Justiça"
        p = re.match(r"\s*(.+?)\s+n\.\s*º", title or "")
        k = re.sub(r"\s+", " ", p.group(1)) if p else None
    # the act's own number is the first "n.º" in the title (later ones are the Diário's issue number);
    # old acts are numbered without a year ("Decreto-Lei n.º 47344"), so fall back to the publication year
    m = re.search(r"n\.\s*º\s*(\d+(?:-[A-Z]{1,2})?)(?:\s*/\s*(\d{2,4})(?:\s*/\s*([AM]))?)?", title or "")
    if not k or not m:
        return None
    yr = int(m.group(2) or ano)
    if yr < 100:
        yr += 1900 if yr > 30 else 2000
    return f"{k} {m.group(1)}/{yr}" + (f"/{m.group(3)}" if m.group(3) else "")


def frag_rows(r):
    """The rows of frags of one diploma, without act_id."""
    rows, anexos = [], []
    for o, it in enumerate(r.get("fragments") or []):
        fv, cf = it.get("FragmentoVersao") or {}, it.get("ConsolidacaoFragmento") or {}
        title = fv.get("Tituo") or cf.get("Name") or ""
        kind = title.split(" ")[0] if title else ""
        path = cf.get("FullName") or ""
        parts = [p.strip() for p in path.split(">")]
        an = [p for p in parts if p.lower().startswith("anexo")]
        if an:
            if an[0] not in anexos:
                anexos.append(an[0])
            i = anexos.index(an[0])
            ctx = "anexo" if i == 0 else f"anexo{i + 1}"
        else:
            ctx = "decreto"
        text = text_of(fv.get("Texto"))
        desc = text_of(cf.get("AssociacaoDescription") or "")
        # DRE: VersaoEstadoId 4 = revoked (text kept is the last version before revocation)
        rev = (fv.get("VersaoEstadoId") == 4 or bool(re.match(r"(Revogad|Caducad|Eliminad)", desc))
               or bool(REV.match(text)) or bool(it.get("TodosFilhosRevogados") and it.get("HasFilhos")))
        amended = desc or (cf.get("AssociacaoOrigemTitle") or "")
        notes = " | ".join(text_of(n) for n in ((it.get("Nota") or {}).get("List") or []))
        rows.append([o, kind, label_of(fv.get("Identificacao"), title) if kind == "Artigo" else title, path, ctx,
                     fv.get("Epigrafe") or cf.get("Epigrafe") or "", text, json.dumps(subdivisions(text)) if kind == "Artigo" else "[]",
                     fv.get("VersaoEstadoId"), int(rev), (fv.get("DataEntradaVigor") or "")[:10], amended, notes[:2000]])
    if not anexos:
        for x in rows:
            x[4] = "corpo"
    return rows


def build(db, files):
    db.executescript("""create table acts(id integer primary key, url text unique, tipo text, ano int, frag_id text, key text, title text, eli text, latest_vigor text, n_articles int,
                       source text default 'dre', revoked_by text);  -- tools/coverage.py reads both
      create table frags(act_id int, ord int, kind text, label text, path text, ctx text, epigraph text, text text, subs text,
                         state int, revoked int, vigor text, amended_by text, notes text);""")
    for f in files:
        r = json.load(open(f, encoding="utf-8"))
        rows = frag_rows(r)
        key = act_key(r.get("tipo"), r.get("title"), r.get("ano"))
        n = sum(1 for x in rows if x[1] == "Artigo")
        cur = db.execute("insert into acts(url,tipo,ano,frag_id,key,title,eli,latest_vigor,n_articles) values (?,?,?,?,?,?,?,?,?)",
                         (r["url"], r.get("tipo"), r.get("ano"), r.get("frag_id"), key, r.get("title"), r.get("eli"), r.get("latest_vigor"), n))
        db.executemany("insert into frags values (?,?,?,?,?,?,?,?,?,?,?,?,?,?)", [(cur.lastrowid, *x) for x in rows])
    db.executescript("create index acts_key on acts(key); create index frags_act on frags(act_id, ctx, label);")
    db.commit()
    print(db.execute("select count(*), sum(n_articles), sum(key is null) from acts").fetchone())
    print(db.execute("select kind, count(*), sum(revoked) from frags group by kind order by 2 desc limit 12").fetchall())


def source_files():
    """The diplomas to read. Stops if there are none, or if git-lfs has not fetched them."""
    files = sorted(glob.glob(SOURCES))
    if not files:
        sys.exit(f"no source files in {SOURCES}: run from the root of the repository. {DB} was not changed.")
    pointers = 0
    for f in files:
        with open(f, "rb") as s:
            pointers += s.read(len(LFS_POINTER)) == LFS_POINTER
    if pointers:
        sys.exit(f"{pointers} of {len(files)} source files are git-lfs pointers: run `git lfs pull` and then this script, both in "
                 f"the main checkout. {DB} was not changed.")
    return files


def swap(tmp):
    """Put `tmp` in the place of the database.

    A program that died while it wrote to the old one leaves a journal, which SQLite would apply to the new one. Opening
    the old database makes SQLite use it up. If it is still there, another program is writing, or the file is damaged."""
    logs = [DB + "-journal", DB + "-wal"]
    error = None
    if any(map(os.path.exists, logs)):
        old = sqlite3.connect(DB)
        try:
            old.execute("select count(*) from sqlite_master").fetchone()
        except sqlite3.Error as e:
            error = e
        finally:
            old.close()
    left = [f for f in logs if os.path.exists(f)]
    if error or left:
        sys.exit(f"{DB} has an unfinished write ({error or left[0]}): close the programs that use it and run this again; "
                 f"if it goes on, move the database and its journal away. The new database was not put in place.")
    os.replace(tmp, DB)  # in a worktree this replaces the link, not the shared database


def main():
    argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter).parse_args()
    files = source_files()
    tmp = f"{DB}.{os.getpid()}.tmp"
    try:
        db = sqlite3.connect(tmp)
        try:
            build(db, files)
        finally:
            db.close()
        swap(tmp)
    finally:
        for f in (tmp, tmp + "-journal"):
            if os.path.exists(f):
                os.remove(f)


if __name__ == "__main__":
    main()
