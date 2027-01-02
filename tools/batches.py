"""Work queue for the formalization of the consolidated diplomas.

    python3 tools/batches.py plan            # (re)plan batches over the still-open articles -> results/batches.json
    python3 tools/batches.py show <id>       # full statute text + metadata for one batch
    python3 tools/batches.py check <id>      # compile the module and verify the batch is fully accounted for
"""
import collections, json, os, re, sqlite3, subprocess, sys
sys.path.insert(0, os.path.dirname(__file__))
import coverage as C

PLAN = "results/batches.json"
TAX = ["Lei 82-E/2014", "Lei 2/2014", "DL 102/2008", "DL 287/2003", "Lei 150/1999", "DL 398/1998", "DL 433/1999", "Lei 15/2001",
       "DL 215/1989", "DL 73/2010", "Lei 22-A/2007", "Lei 110/2009", "RCPITA"]
CORE = ["Lei 7/2009", "DL 47344/1966", "DL 48/1995", "DL 78/1987", "Lei 41/2013", "DL 262/1986", "DL 18/2008", "DL 4/2015",
        "Lei 15/2002", "Lei 35/2014", "DL 298/1992", "DL 486/1999", "Lei 72/2013", "DL 53/2004", "Lei 23/2007", "DL 433/1982"]
MAXN, MAXC = 24, 45000


def plan():
    arts = [a for a in C.status(C.load()) if a["kinds"] and a["status"] == "open"]
    db = sqlite3.connect(C.DB, uri=True)
    inbound = dict(db.execute("select tgt_key,count(*) from refs group by 1"))
    by = collections.defaultdict(list)
    for a in arts:
        by[a["act"]].append(a)
    rank = lambda k: (0, TAX.index(k)) if k in TAX else (1, CORE.index(k)) if k in CORE else (2, -inbound.get(k, 0))
    small = []
    used = collections.Counter()
    old = json.load(open(PLAN)) if os.path.exists(PLAN) else []
    # batches already worked on keep their ids and article lists; the rest are planned again under new numbers
    out = [b for b in old if os.path.exists(b["module"]) or os.path.exists(f"results/triage/{b['id']}.jsonl")]
    done = len(out)
    for b in old:
        used[b["slug"]] = max(used[b["slug"]], b["part"])
    def emit(slug, items):
        used[slug] += 1
        out.append(dict(id=f"{slug}_{used[slug]:03d}", slug=slug, part=used[slug], module=f"Law/Acts/{slug}/P{used[slug]:03d}.lean",
                        articles=[dict(act=a["act"], ctx=a["ctx"], label=a["label"], ord=a["ord"]) for a in items]))
    def chunks(items):
        cur, c = [], 0
        for a in items:
            if cur and (len(cur) >= MAXN or c + a["n"] > MAXC):
                yield cur
                cur, c = [], 0
            cur.append(a); c += a["n"]
        if cur:
            yield cur
    for k in sorted(by, key=rank):
        items = sorted(by[k], key=lambda a: a["ord"])
        if len(items) < 8:
            small.append(items)
            continue
        for ch in chunks(items):
            emit(re.sub(r"\W+", "_", k), ch)
    for ch in chunks([a for s in small for a in s]):
        emit("Varios", ch)
    json.dump(out, open(PLAN, "w"), ensure_ascii=False, indent=0)
    print(f"{len(out) - done} open batches, {sum(len(b['articles']) for b in out[done:])} articles ({done} batches already worked on kept)")


def get(i):
    return next(b for b in json.load(open(PLAN)) if b["id"] == i)


def show(i):
    b = get(i)
    db = sqlite3.connect(C.DB, uri=True)
    cites = C.cited({a["act"] for a in b["articles"]})
    mods = sorted({m for (k, _, _), v in cites.items() if k in {a["act"] for a in b["articles"]} for m in v})
    print(f"BATCH {i}\nmodule: {b['module']}\nnamespace: {b['module'][:-5].replace('/', '.')}\ntriage file: results/triage/{i}.jsonl")
    print("existing modules on the same acts (read before redefining):", ", ".join(mods) or "none")
    for a in b["articles"]:
        r = db.execute("""select x.title,f.path,f.epigraph,f.vigor,f.text from frags f join acts x on x.id=f.act_id
            where x.key=? and f.ctx=? and f.label=? and f.ord=? and x.source='dre'""", (a["act"], a["ctx"], a["label"], a["ord"])).fetchone()
        print(f"\n=== {a['act']} [{a['ctx']}] art. {a['label']} — {r[2]} (vigor {r[3]})\n    {r[0]} | {r[1]}\n{r[4]}")


def check(i):
    b, bad = get(i), []
    want = {(a["act"], a["ctx"], a["label"]) for a in b["articles"]}
    src = open(b["module"]).read() if os.path.exists(b["module"]) else ""
    if src:
        if re.search(r"\b(sorry|sorryAx|admit|axiom|native_decide|unsafe)\b|\bapply\?|set_option\s+maxHeartbeats\s+0", re.sub(r"/-.*?-/|--.*", "", src, flags=re.S)):
            bad.append("forbidden construct (sorry/sorryAx/admit/apply?/axiom/native_decide/unsafe/unbounded heartbeats)")
        try:
            r = subprocess.run(["lake", "env", "lean", b["module"]], capture_output=True, text=True, timeout=900)
            if r.returncode:
                bad.append("does not compile:\n" + (r.stdout + r.stderr)[:4000])
            elif "declaration uses 'sorry'" in (r.stdout + r.stderr):
                bad.append("declaration uses 'sorry'")
        except subprocess.TimeoutExpired:
            bad.append("compilation exceeds 15 minutes")
    cites = {k for k, v in C.cited({a["act"] for a in b["articles"]}).items() if b["module"] in v}
    done = {w for w in want if w in cites or (w[0], None, w[2]) in cites}
    tri, path = {}, f"results/triage/{i}.jsonl"
    if os.path.exists(path):
        for n, l in enumerate(open(path), 1):
            if l.strip():
                try:
                    r = json.loads(l)
                    tri[(r["act"], r["ctx"], str(r["label"]))] = r["code"] + r["why"]
                except (ValueError, KeyError) as e:
                    bad.append(f"triage line {n}: {e!r}")
    if set(tri) - want:
        bad.append(f"triaged articles outside the batch: {sorted(set(tri) - want)}")
    if want - done - set(tri):
        bad.append(f"unaccounted: {sorted(want - done - set(tri))}")
    print(f"{i}: {len(want)} articles, formalized {len(done)}, triaged {len(set(tri) & want - done)}")
    print("OK" if not bad else "FAIL\n" + "\n".join(bad))
    sys.exit(bool(bad))


if __name__ == "__main__":
    {"plan": plan, "show": lambda: show(sys.argv[2]), "check": lambda: check(sys.argv[2])}[sys.argv[1]]()
