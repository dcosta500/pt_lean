"""Coverage ledger of the substantive formalization (`Law/`) over the DRE consolidated diplomas.

    python3 tools/coverage.py            # summary + results/coverage.json
    python3 tools/coverage.py --act "DL 287/2003"   # open articles of one act

An article is DONE when a `Source:` docstring in Law/**/*.lean cites it (act key, ctx, label), or when
results/triage/*.jsonl records a reviewed decision that it has nothing computable ({"act","ctx","label","why"}).
"amending" articles only change another act (their content is counted there); "superseded-copy" articles belong to a
republication of a text whose current version is elsewhere in the corpus. An article is in the DENOMINATOR when it is in force, in a consolidated diploma, and its text has formal
content: an amount, a rate, a deadline, a penalty, a majority, an age or a numeric threshold.
"""
import collections, glob, json, os, re, sqlite3, sys

DB = "file:data/dre.sqlite3?mode=ro"
NUMW = (r"(?:\d[\d .]*(?:,\d+)?|um|uma|dois|duas|tr[êe]s|quatro|cinco|seis|sete|oito|nove|dez|quinze|vinte|trinta|"
        r"quarenta|sessenta|noventa|cento e vinte|cento e oitenta)")
FORMAL = {
    "money": re.compile(r"\d[\d .]*(?:,\d+)?\s*(?:€|euros?\b|EUR\b)|(?:€|EUR)\s*\d|\bUC\b|\bIAS\b|unidades? de conta", re.I),
    "rate": re.compile(r"\d+(?:,\d+)?\s*(?:%|‰|por cento|por mil)", re.I),
    "deadline": re.compile(NUMW + r"\s+(?:\([^)]*\)\s*)?(?:dias?|m[eê]s(?:es)?|anos?|horas?|semanas?)\b", re.I),
    "penalty": re.compile(r"\bpena de (?:pris[ãa]o|multa)|\bcoimas?\b.{0,80}\d|dias de multa", re.I | re.S),
    "majority": re.compile(r"\bmaioria\b|\bdois ter[çc]os\b|\btr[êe]s quartos\b|\bum (?:ter[çc]o|quarto|quinto|d[ée]cimo)\b|\bqu[óo]rum\b", re.I),
    "threshold": re.compile(r"\b(?:igual ou (?:superior|inferior)|superior(?:es)?|inferior(?:es)?|m[áa]ximo|m[íi]nimo|at[ée]|pelo menos|limite)\b[^.;]{0,30}\d", re.I),
}
TYPES = r"(?:Lei Constitucional|Lei Orgânica|LC|LO|Lei|DL|DLR|DRR|DRg|DR|Decreto|Portaria|RCM|RAR|DN|Despacho)"
ACT = re.compile(TYPES + r" \d+(?:-[A-Z]+)?/\d{4}(?:/[AM]\b)?")  # the /A or /M suffix is part of a regional act's key
CTX = re.compile(r"\[(corpo|decreto|anexo\d*)\]")
LAB = r"\d+(?:\.º)?(?:-[A-Z]{1,2})?"
ARTS = re.compile(r"\barts?\.?\s+((?:" + LAB + r")(?:\s*(?:,|e|/|–|-|a)\s*(?:" + LAB + r"))*)")

RAWLAB = re.compile(r"\barts?\.?\s+([^\d\s(\[][^(\[\n,;:]*?)\s*(?:\bn\.|[(\[,;:\n]|$)")  # "art. único", "art. Listas I e II"


def cited(keys):
    """{(act, ctx or None, label)} -> set of modules."""
    out = collections.defaultdict(set)
    # keys ACT cannot read ("Regulamento 1128/2024", "Aviso do Banco de Portugal 4/2017") are matched literally
    odd = sorted((k for k in keys if not ACT.fullmatch(k)), key=len, reverse=True)
    act_re = re.compile("|".join([rf"(?<!\w){re.escape(k)}(?![\w/-])" for k in odd] + [ACT.pattern]))
    for path in sorted(glob.glob("Law/**/*.lean", recursive=True)):
        src = open(path).read()
        for m in re.finditer(r"Source:(.*?)(?:-/|\n\s*\n)", src, re.S):
            act = ctx = None
            toks = sorted([(x.start(), "act", x.group()) for x in act_re.finditer(m[1])] +
                          [(x.start(), "ctx", x.group(1)) for x in CTX.finditer(m[1])] +
                          [(x.start(), "arts", x.group(1)) for x in ARTS.finditer(m[1])] +
                          [(x.start(), "raw", x.group(1)) for x in RAWLAB.finditer(m[1])] +
                          [(x.start(), "raw", x.group()) for x in re.finditer(r"\bBase [IVXLC]+(?:-[A-Z])?\b", m[1])])
            for _, k, v in toks:
                if k == "act":
                    act, ctx = v, None
                elif k == "ctx":
                    ctx = v
                elif k == "raw":
                    out[(act, ctx, v.strip())].add(path)
                elif act in keys:
                    parts = re.split(r"\s*(,|/|–|\be\b|\ba\b)\s*", v.replace(".º", ""))
                    prev = None
                    for i in range(0, len(parts), 2):
                        lab = parts[i]
                        if i and parts[i - 1] in ("–", "a") and prev and prev.isdigit() and lab.isdigit():
                            for j in range(int(prev) + 1, min(int(lab), int(prev) + 60)):
                                out[(act, ctx, str(j))].add(path)
                        out[(act, ctx, lab)].add(path)
                        prev = lab
    return out


AMENDS = re.compile(r"passa(?:m)? a ter a seguinte reda|com a seguinte reda[cç]|com as seguintes reda[cç]|[ée] aditad[oa]|s[ãa]o aditad[oa]s|"
                    r"(?:[ée]|s[ãa]o) alterad[oa]s?|passa(?:m)? a ter a reda", re.I)


def amending(text):
    """The introductory words (before the first quoted provision) announce an amendment."""
    head = text.split("«")[0]
    return bool(AMENDS.search(head[:8000] if "«" in text else head[:400]))


def copies(arts):
    """Blocks (act, ctx) that republish another consolidated text: at least 10 articles, and 70% of their
    (label, epigraph) pairs also found in one other block. The copy with the latest amendment stays; the rest are
    superseded. Returns {block: canonical block}."""
    norm = lambda x: re.sub(r"\W+", "", x or "").lower()
    year = lambda k: int(m[1]) if (m := re.search(r"/(\d{4})", k)) else 0
    blocks = collections.defaultdict(dict)  # block -> {(label, epigraph): [vigor, ...]}
    for a in arts:
        if norm(a["epigraph"]):
            blocks[a["act"], a["ctx"], a["code"]].setdefault((a["label"], norm(a["epigraph"])), a["vigor"] or "")
    inv = collections.defaultdict(list)
    for b, s in blocks.items():
        for x in s:
            inv[x].append(b)
    out = {}
    for b, s in blocks.items():
        if len(s) < 10:
            continue
        hit = collections.Counter(o for x in s for o in inv[x] if o[:2] != b[:2])
        for o, n in hit.most_common(6):
            if n < 0.7 * len(s):
                break
            shared = [x for x in s if x in blocks[o]]
            # which copy is alive: the one with more of the shared articles amended later than in the other
            later = sum(blocks[o][x] > s[x] for x in shared) - sum(blocks[o][x] < s[x] for x in shared)
            if (later, year(o[0]), o) > (0, year(b[0]), b):
                out[b] = o
                break
    return out


STRUCT = re.compile(r"^(Parte|Livro|T[ií]tulo|Cap[ií]tulo|Sec[cç][aã]o|Subsec[cç][aã]o|Artigo|Base|Anexo|Diploma|Preâmbulo)\b", re.I)


def code_of(path):
    """Name of the code an article sits in, when an annex republishes several (e.g. RGIT + CPPT + LGT)."""
    parts = (path or "").split(" > ")
    return parts[1] if len(parts) > 2 and not STRUCT.match(parts[1]) else ""


def load():
    db = sqlite3.connect(DB, uri=True)
    rows = db.execute("""select a.key,a.title,f.ctx,f.label,f.epigraph,f.text,f.ord,f.vigor,f.path from frags f join acts a on a.id=f.act_id
        where a.source='dre' and f.kind in ('Artigo','Base') and coalesce(f.revoked,0)=0 and (a.revoked_by is null or a.revoked_by='')
        order by a.id,f.ord""").fetchall()
    arts = []
    block, top, seg = None, 0, 0
    for key, title, ctx, label, epi, text, o, vigor, path in rows:
        if (key, ctx) != block:
            block, top, seg = (key, ctx), 0, 0
        num = int(m[0]) if (m := re.match(r"\d+", label or "")) else 0
        if 0 < num <= 3 and top >= 10:  # numbering restarts: another text republished in the same annex
            top, seg = 0, seg + 1
        top = max(top, num)
        kinds = [k for k, r in FORMAL.items() if r.search(text or "")]
        arts.append(dict(act=key, title=title, ctx=ctx, label=label, epigraph=epi, kinds=kinds, n=len(text or ""), ord=o, vigor=vigor, code=f"{code_of(path)}#{seg}",
                         amends=amending(text or "")))
    return arts


def batch_of(path):
    """Batch id behind a module or triage file."""
    m = re.match(r"Law/Acts/([^/]+)/P(\d+)\.lean$", path)
    return f"{m[1]}_{m[2]}" if m else os.path.basename(path).rsplit(".", 1)[0]


def planned():
    """batch id -> ords it was asked to cover."""
    if not os.path.exists("results/batches.json"):
        return {}
    return {b["id"]: {(x["act"], x["ord"]) for x in b["articles"]} for b in json.load(open("results/batches.json"))}


def status(arts):
    c = cited({a["act"] for a in arts})
    tri = collections.defaultdict(set)
    for path in glob.glob("results/triage/*.jsonl"):
        for l in open(path):
            if l.strip():
                r = json.loads(l)
                tri[(r["act"], r["ctx"], str(r["label"]))].add(path)
    cop, plan = copies(arts), planned()
    same = collections.defaultdict(list)  # articles that a citation (act, ctx, label) cannot tell apart
    for a in arts:
        a["copy"] = (a["act"], a["ctx"], a["code"]) in cop
        same[a["act"], a["ctx"], a["label"]].append(a)

    def owners(key, path):
        """Which of the homonymous articles one module or triage file accounts for: exactly one unless its batch
        was planned over several. Live texts are preferred to superseded republications."""
        arts_ = same[key]
        if len(arts_) == 1 or batch_of(path) == "_manual":  # hand-written decisions cover every homonym
            return arts_
        ords = plan.get(batch_of(path), set())
        asked = [a for a in arts_ if (a["act"], a["ord"]) in ords]
        if asked:
            return asked
        return ([a for a in arts_ if not a["copy"]] or arts_)[:1]

    for a in arts:
        a["modules"], a["triage"] = [], False
    for key in same:
        for path in sorted(c.get(key, set()) | c.get((key[0], None, key[2]), set())):
            for a in owners(key, path):
                a["modules"].append(path)
        for path in tri.get(key, ()):
            for a in owners(key, path):
                a["triage"] = True
    for a in arts:
        a["status"] = "formalized" if a["modules"] else "triaged" if a["triage"] else \
            "superseded-copy" if a["copy"] else "amending" if a["amends"] else "open"
    return arts


if __name__ == "__main__":
    arts = status(load())
    if "--act" in sys.argv:
        k = sys.argv[sys.argv.index("--act") + 1]
        for a in arts:
            if a["act"] == k and a["kinds"] and a["status"] == "open":
                print(f"{a['ctx']}:{a['label']}\t{','.join(a['kinds'])}\t{a['epigraph']}")
        sys.exit()
    form = [a for a in arts if a["kinds"]]
    n = collections.Counter(a["status"] for a in form)
    acts = collections.defaultdict(collections.Counter)
    for a in form:
        acts[a["act"]][a["status"]] += 1
    print(f"consolidated articles in force: {len(arts)}   with formal content: {len(form)} in {len(acts)} acts")
    print("  " + "  ".join(f"{k}: {v} ({100*v/len(form):.1f}%)" for k, v in n.items()))
    print("  acts complete:", sum(1 for c in acts.values() if not c["open"]), " acts touched:", sum(1 for c in acts.values() if c["formalized"]))
    json.dump([{k: a[k] for k in ("act", "ctx", "label", "epigraph", "kinds", "n", "ord", "status", "modules")} for a in form],
              open("results/coverage.json", "w"), ensure_ascii=False)
