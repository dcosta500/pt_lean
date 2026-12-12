"""Collect the per-batch results of finished workflows into results/acts_reviews.jsonl (one line per batch).

    python3 tools/collect_reviews.py <task output or journal .json> ...
"""
import collections, json, os, sys
OUT = "results/acts_reviews.jsonl"
rows = {}
if os.path.exists(OUT):
    rows = {r["id"]: r for r in map(json.loads, open(OUT))}
for p in sys.argv[1:]:
    d = json.load(open(p))
    d = d.get("result", d)
    if isinstance(d, str):
        d = json.loads(d)
    for r in d["results"]:
        rows[r["id"]] = r
    print(p.split("/")[-1], "batches", len(d["results"]), "missing", d["missing"])
with open(OUT, "w") as f:
    for k in sorted(rows):
        f.write(json.dumps(rows[k], ensure_ascii=False) + "\n")
v = collections.Counter(x["verdict"] for r in rows.values() for x in r["review"]["findings"])
print(len(rows), "batches reviewed;", sum(len(r["review"]["errors_fixed"]) for r in rows.values()), "corrections;",
      sum(r["review"]["triage_overturned"] for r in rows.values()), "triage overturned; findings", dict(v))
print("not ok:", [k for k, r in rows.items() if not r["review"]["check_ok"]])
print("unresolved:", [(k, r["review"]["unresolved"][:300]) for k, r in rows.items() if r["review"]["unresolved"]])
