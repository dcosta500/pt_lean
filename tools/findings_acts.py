"""Regenerate results/FINDINGS_ACTS.md: every claim from the article-by-article round (`Law/Acts/`).

    python3 tools/findings_acts.py            # writes results/FINDINGS_ACTS.md, prints the counts

A reviewed claim (results/acts_reviews.jsonl) has the reviewer's verdict and wording. A confirmed one whose reason starts
with `Confirmed in part` has that mark in its line. The others come from the
`## Findings` section of the header of each module, also in a batch where only some were reviewed. Each item of the list,
with a bullet or a number, is one claim with the text of its sub-items; a section with no list is one claim. An item, or
a whole section, that starts by saying that there is none is skipped: what follows are observations, not claims. So is
what comes after a paragraph like `Noted, not claimed:`.
A header with a section of findings under another title (`Findings:`, `## Finding`) would stay out: the script lists
those lines, writes nothing and exits with 1.
"""
import collections, datetime, glob, json, re, sys, unicodedata

from cicheck.style import stray_findings

OUT = "results/FINDINGS_ACTS.md"
nfc = lambda s: unicodedata.normalize("NFC", s)

batches = json.load(open("results/batches.json"))
by_module = {nfc(b["module"]): b for b in batches}
reviews = {r["id"]: r for r in map(json.loads, open("results/acts_reviews.jsonl"))}

NONE = re.compile(r"^(none|no findings?|nenhum)\b", re.I)
MARK = r"(?:[*-]|\d+[.)]) "             # of an item of the list, at the start of the line; a sub-item is indented
NOTES = re.compile(rf"\n[ \t]*\n(?!{MARK})(?=\S[^\n]*\bnot (?:claimed|a finding|findings|defects)\b)", re.I)


def header_findings(text):
    m = re.search(r"/-!(.*?)-/", text, re.S)
    if not m:
        return None
    s = re.search(r"^#+\s*Findings[^\n]*\n(.*?)(?=^#+\s|\Z)", m.group(1), re.S | re.M | re.I)
    if not s:
        return None
    body = NOTES.split(s.group(1).strip())[0]
    if not body or NONE.match(body):
        return []
    parts = [" ".join(i.split()) for i in re.split(rf"\n(?={MARK})", body)]
    items = [re.sub(f"^{MARK}", "", i) for i in parts if re.match(MARK, i)] or parts
    return [i for i in items if not NONE.match(i)]


def names(text):
    """The last component of each name in the text: P002.a and a are the same theorem."""
    return {n.split(".")[-1] for n in re.findall(r"[^\s,;`()]+", nfc(text))}


def in_part(finding):
    """Whether the review confirmed only a part of what the finding said."""
    return finding["verdict"] == "confirmed" and (finding["reason"] or "").startswith("Confirmed in part")


def without_verdict(items, reviewed):
    """The findings of the header that no reviewed finding covers. One covers the item with its very text; if there is
    none, the items that cite one of its theorems between backticks."""
    cited = {nfc(i): names(" ".join(re.findall(r"`([^`]+)`", i))) for i in items}
    covered = set()
    for f in reviewed:
        claim = nfc(" ".join(f["claim"].split()))
        covered |= {claim} if claim in cited else {i for i, theorems in cited.items() if theorems & names(f["theorem"])}
    return [i for i in map(nfc, items) if i not in covered]


def stray_titles(path):
    """'path:line: title' of the lines of the header that look like the title of the findings and are not read."""
    text = open(path, encoding="utf-8").read()
    m = re.search(r"/-!(.*?)-/", text, re.S)
    first = text.count("\n", 0, m.start()) + 1 if m else 0
    return [f"{path}:{first + row}: {title}" for row, title in stray_findings(m and m.group(1))]


def acts_of(b, path):
    acts = sorted({a["act"] for a in b["articles"]}) if b else []
    return ", ".join(acts) if acts else path.split("/")[2].replace("_", " ")


confirmed, reading, rejected, unreviewed = [], [], [], []
part = 0                                 # how many of the confirmed are so only in part
modules = sorted(nfc(p) for p in glob.glob("Law/Acts/**/*.lean", recursive=True))
stray = [line for path in modules for line in stray_titles(path)]
if stray:
    sys.exit("\n".join(stray) + f"\n{len(stray)} titles of findings that are not '## Findings': {OUT} not written")
mods_with = set()
for path in modules:
    b = by_module.get(path)
    bid = b["id"] if b else None
    reviewed = reviews[bid]["review"]["findings"] if bid in reviews else []
    for f in reviewed:
        mark = "*Confirmed in part.* " if in_part(f) else ""
        part += in_part(f)
        line = (f"- **{f['article']}** ({acts_of(b, path)}, batch `{bid}`, `{f['theorem']}`): "
                f"{mark}{' '.join(f['claim'].split())}")
        {"confirmed": confirmed, "depends-on-reading": reading, "rejected": rejected}[f["verdict"]].append(line)
        mods_with.add(path)
    items = without_verdict(header_findings(open(path, encoding="utf-8").read()) or [], reviewed)
    for i in items:
        unreviewed.append(f"- **{acts_of(b, path)}** ([`{path}`](../{path})): {i}")
    if items:
        mods_with.add(path)

today = datetime.date.today().isoformat()
total = len(confirmed) + len(reading) + len(unreviewed)
with open(OUT, "w") as f:
    f.write(f"""# Every claim from the article-by-article round

Generated by `tools/findings_acts.py` on {today}, from the headers of the {len(modules)} modules in `Law/Acts/` and the
reviews in [`acts_reviews.jsonl`](acts_reviews.jsonl). Companion to [`REPORT_ACTS.md`](REPORT_ACTS.md).

{total} claims from {len(mods_with)} modules: {len(confirmed)} confirmed by review, {len(reading)} that depend on the reading
and {len(unreviewed)} not reviewed. The review also rejected {len(rejected)}, which are not listed.

**The claims under "Not reviewed" have no verdict in [`acts_reviews.jsonl`](acts_reviews.jsonl).** Expect some to be wrong:
of the {len(confirmed) + len(reading) + len(rejected)} claims with a verdict, {len(confirmed) - part} were confirmed in full and
{part} only in part. Do not quote one without reading the article.

## Confirmed by review ({len(confirmed)})

The review confirmed {len(confirmed) - part} in full. The other {part} have the mark *Confirmed in part*: some of what the finding said did
not hold, and the text below keeps only the rest.

""")
    f.write("\n".join(confirmed) + "\n\n")
    f.write(f"## Reviewed: depends on the reading ({len(reading)})\n\n" + "\n".join(reading) + "\n\n")
    f.write(f"## Not reviewed ({len(unreviewed)})\n\n" + "\n".join(unreviewed) + "\n")

print(json.dumps({"modules": len(modules), "modules_with_findings": len(mods_with),
                  "confirmed": len(confirmed), "confirmed_in_part": part, "reading": len(reading),
                  "rejected": len(rejected), "unreviewed": len(unreviewed), "total_listed": total, "reviewed_batches": len(reviews)}))
