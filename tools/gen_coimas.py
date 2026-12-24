#!/usr/bin/env python3
"""Corpus-wide extraction of administrative-fine frames ("coima de X a Y") from data/dre.sqlite3.

Writes the generated data section of Law/Coimas/Frames.lean (between the markers
`-- BEGIN GENERATED` / `-- END GENERATED`) and a TSV dump to the scratch dir given as argv[1]
(default: no TSV).

Scope of the scan: every fragment with `revoked = 0` of an act with no `revoked_by`, whose text
contains "coima".  Both consolidated DRE texts (`acts.source = 'dre'`) and original-publication
texts (`source = 'dump'`, never consolidated: their wording may since have been amended) are
scanned; the source is kept as a flag on every frame.  Without the second ones it stops and does not
write (tools/corpus_base.py).

Amounts recognised:
  euros    "(euro) 2 500,50", "€ 2500", "2500 €", "2500 euros", "EUR 2500"
  escudos  "100000$00", "100.000$00", "1500 contos"  (an escudo amount immediately followed by
           "ou (euro) X" / "(euro X)" is replaced by its euro equivalent)
Unidades de conta ("UC"), multiples of the RMMG, percentages of turnover etc. are *counted* but not
turned into frames (their value is a parameter).

A frame is two consecutive amounts joined by a short connective ("a", "até", "e", "e máximo de",
...), or a single amount introduced by "até" / "máximo de" (max-only).  Person kind
(pessoa singular / colectiva) and culpa (negligência / dolo) are taken from the text between this
frame and the next one, or -- for "..., respectivamente, pessoa singular ou colectiva" -- assigned
in order of mention.
"""
import re, sqlite3, sys, collections
from corpus_base import require_dump

DB = 'data/dre.sqlite3'
OUT = 'Law/Coimas/Frames.lean'

NUM = r'\d{1,3}(?:[ . ]\d{3})+(?:,\d+)?|\d+(?:,\d+)?'
EURW = r'(?:\(euro\)|€|EUR\b|euros?\b)'
TOK = re.compile(
    r'(?P<esc>(?:\d{1,3}(?:[.\s]\d{3})+|\d+)\s?\$\s?(?P<escc>\d{2}))'
    r'|(?P<contos>(?:' + NUM + r'))\s+(?:mil\s+)?contos\b'
    r'|' + EURW + r'\s*(?P<eurp>' + NUM + r')'
    r'|(?P<eurs>' + NUM + r')\s*' + EURW,
    re.I)
ALT_EUR = re.compile(r'\s*(?:ou\s*|\()\s*' + EURW + r'\s*(?P<v>' + NUM + r')\s*\)?', re.I)
CONNECT = re.compile(r'^[\s,]*(?:a|até|e|ao|e\s+(?:o\s+|um\s+|a\s+)?(?:valor\s+|montante\s+|coima\s+)?máxim[oa]\s+(?:é\s+)?de|e\s+máxim[oa]\s+(?:é\s+)?de|e\s+máxim[oa]|e\s+o\s+máximo\s+de|e\s+máximo\s+de|até\s+ao\s+máximo\s+de|e\s+(?:o\s+)?limite\s+máximo\s+de'
    # 'e no (montante) máximo de', 'e num máximo de', 'e um limite máximo de', 'até ao valor máximo de'
    r'|e\s+(?:n[ou]m?|o|um)\s+(?:(?:montante|valor|limite)\s+)?máxim[oa]\s+(?:é\s+)?de'
    r'|até\s+(?:a?o\s+)?(?:(?:valor|montante|limite)\s+)?máxim[oa]\s+de)[\s,]*$', re.I)
MAXONLY = re.compile(r'(?:até|até\s+ao\s+(?:montante|valor|limite)?\s*(?:máximo\s+)?de|máxim[oa]\s+de|não\s+(?:pode|podendo)\s+exceder)\s*(?:\S+\s*)?$', re.I)
OR = re.compile(r'^[\s,]*ou(?:\s+de)?[\s,]*$', re.I)
ALINEA = re.compile(r'^\s*(?:[a-z]{1,2}|[ivx]+)\)\s')
SING = re.compile(r'singular', re.I)
COLL = re.compile(r'colectiv|coletiv', re.I)
NEG = re.compile(r'neglig', re.I)
DOLO = re.compile(r'\bdolo|\bdolos', re.I)


def num(s):
    s = s.replace(' ', ' ').replace(' ', '')
    if ',' in s:
        ip, fp = s.split(',', 1)
    else:
        ip, fp = s, ''
    ip = ip.replace('.', '')
    fp = (fp + '00')[:2] if fp else '00'
    return int(ip) * 100 + int(fp)   # in hundredths


def tokens(text):
    """Yield (start, end, unit, value) with unit 'EUR' (cents) or 'PTE' (escudos)."""
    out = []
    pos = 0
    while True:
        m = TOK.search(text, pos)
        if not m:
            break
        st, en = m.start(), m.end()
        if m.group('esc'):
            raw = m.group('esc')
            ip = re.sub(r'[^\d]', '', raw[:raw.index('$')])
            unit, val = 'PTE', int(ip)
        elif m.group('contos'):
            unit, val = 'PTE', num(m.group('contos')) * 1000 // 100
            if 'mil' in m.group(0).lower():
                val *= 1000
        else:
            v = m.group('eurp') or m.group('eurs')
            unit, val = 'EUR', num(v)
        garb = en < len(text) and text[en].isdigit()
        if unit == 'PTE':
            a = ALT_EUR.match(text, en)
            if a:
                unit, val, en = 'EUR', num(a.group('v')), a.end()
        out.append((st, en, unit, val, garb))
        pos = en
    return out


def first_mentions(s, pats):
    found = []
    for name, p in pats:
        m = p.search(s)
        if m:
            found.append((m.start(), name))
    return [n for _, n in sorted(found)]


def frames_in_clause(clause):
    toks = tokens(clause)
    frames = []
    i = 0
    while i < len(toks):
        st, en, u, v, g = toks[i]
        # "mínimo de A ou (de) B e (o) máximo de C ou (de) D, consoante ... singular ou colectiva"
        if i + 3 < len(toks) and len({t[2] for t in toks[i:i + 4]}) == 1:
            b01 = clause[en:toks[i + 1][0]]
            b12 = clause[toks[i + 1][1]:toks[i + 2][0]]
            b23 = clause[toks[i + 2][1]:toks[i + 3][0]]
            pre = clause[max(0, st - 40):st]
            if (re.search(r'mínimo', pre, re.I) and OR.match(b01) and OR.match(b23)
                    and re.search(r'máximo', b12, re.I) and len(b12) < 40):
                frames.append([st, en, u, v, toks[i + 2][3], g or toks[i + 2][4]])
                frames.append([toks[i + 1][0], toks[i + 3][1], u, toks[i + 1][3], toks[i + 3][3], toks[i + 1][4] or toks[i + 3][4]])
                i += 4
                continue
        if i + 1 < len(toks):
            st2, en2, u2, v2, g2 = toks[i + 1]
            between = clause[en:st2]
            prev_end = toks[i - 1][1] if i else 0
            bare_e = re.match(r'^[\s,]*e[\s,]*$', between, re.I)
            ok_e = (not bare_e) or re.search(r'\bentre\b', clause[prev_end:st], re.I)
            if u2 == u and CONNECT.match(between) and len(between) < 40 and ok_e:
                frames.append([st, en2, u, v, v2, g or g2])
                i += 2
                continue
        before = clause[max(0, st - 40):st]
        if MAXONLY.search(before):
            frames.append([st, en, u, None, v, g])
        i += 1
    return frames


def label(frames, clause, prefix):
    n = len(frames)
    res = [{'person': 'any', 'culpa': 'any'} for _ in range(n)]
    for dim, pats in (('person', [('nat', SING), ('leg', COLL)]), ('culpa', [('neg', NEG), ('dolo', DOLO)])):
        locs = []
        for i in range(n):
            end = frames[i + 1][0] if i + 1 < n else len(clause)
            seg = clause[frames[i][1]:end]
            if i + 1 == n:
                seg = seg[:220]
            locs.append(first_mentions(seg, pats) if i + 1 < n else
                        sorted(set(first_mentions(seg, pats)), key=first_mentions(seg, pats).index))
        trailing = locs[-1] if n else []
        pres = [first_mentions(clause[(frames[i - 1][1] if i else 0):frames[i][0]], pats) for i in range(n)]
        if n >= 2 and all(pres) and len({p[-1] for p in pres}) == n:
            for i in range(n):
                res[i][dim] = pres[i][-1]
            continue
        if n >= 2 and all(not locs[i] for i in range(n - 1)) and len(trailing) == n:
            for i in range(n):
                res[i][dim] = trailing[i]
            continue
        for i in range(n - 1):
            if locs[i]:
                res[i][dim] = locs[i][0]
        if n and len(trailing) == 1:
            res[-1][dim] = trailing[0]
        head = first_mentions(clause[:frames[0][0]], pats) if n else []
        if len(set(head)) == 1:
            for i in range(n):
                if res[i][dim] == 'any':
                    res[i][dim] = head[0]
        if n == 1 and res[0][dim] == 'any':
            pm = first_mentions(prefix, pats)
            if len(pm) == 1:
                res[0][dim] = pm[0]
    return res


SENT_END = re.compile(r'(?<=[a-z\)])\.\s+(?=[A-Z0-9])|;\s|\n')


def main():
    tsv = sys.argv[1] if len(sys.argv) > 1 else None
    db = sqlite3.connect(DB)
    rows = db.execute("""select a.id, a.key, a.tipo, a.source, f.ctx, f.label, f.vigor, f.text, f.ord, a.title
        from frags f join acts a on a.id = f.act_id
        where f.revoked = 0 and (a.revoked_by is null or a.revoked_by = '')
          and f.text like '%coima%' and f.text is not null
        order by a.key, f.ctx, f.ord""").fetchall()
    stats = collections.Counter()
    frames = []
    seen = set()
    grp = [0]
    for aid, key, tipo, src, ctx, lab, vigor, text, ordn, title in rows:
        key = key or f"act#{aid} ({(title or '').split(' - ')[0].strip()})"
        stats['frags_with_coima'] += 1
        if re.search(r'unidades?\s+de\s+conta|\bUC\b', text):
            stats['frags_mentioning_UC'] += 1
        got = False
        lead = None
        for line in text.split('\n'):
            clauses = []
            for m in re.finditer(r'coimas?\b', line, re.I):
                start = m.start()
                nxt = re.search(r'coimas?\b', line[m.end():], re.I)
                stop = m.end() + nxt.start() if nxt else len(line)
                clause = line[start:stop]
                se = re.search(r'(?<=[a-z\)])\.\s+(?=[A-Z])', clause)
                if se:
                    clause = clause[:se.start()]
                clauses.append((clause, line[max(0, start - 200):start], False))
            if not clauses and lead is not None and ALINEA.match(line):
                # "... coimas: / a) Se praticadas por pessoas singulares, de X a Y ..."
                clauses.append((line, lead, True))
            elif clauses:
                lead = line[-200:] if line.rstrip().endswith(':') else None
            elif not ALINEA.match(line):
                lead = None
            for clause, prefix, via in clauses:
                fr = frames_in_clause(clause)
                if not fr:
                    continue
                grp[0] += 1
                labs = label(fr, clause, prefix if not via else prefix + ' ' + clause[:0])
                if via:
                    stats['frames_from_alinea_lists'] += len(fr)
                for (st, en, u, lo, hi, gb), lb in zip(fr, labs):
                    k = (key, ctx, lab, u, lo, hi, lb['person'], lb['culpa'])
                    if k in seen:
                        stats['duplicates_dropped'] += 1
                        continue
                    seen.add(k)
                    got = True
                    frames.append(dict(key=key, tipo=tipo or '', src=src, ctx=ctx or '', label=lab or '',
                                       vigor=vigor or '', unit=u, lo=lo, hi=hi, snippet=clause[st:en][:90],
                                       grp=grp[0], garbled=gb, **lb))
        if got:
            stats['frags_with_frames'] += 1
    stats['frames'] = len(frames)
    for f in frames:
        stats['unit_' + f['unit']] += 1
        stats['src_' + f['src']] += 1
        stats['person_' + f['person']] += 1
        stats['culpa_' + f['culpa']] += 1
        if f['lo'] is None:
            stats['max_only'] += 1
    stats['acts_with_frames'] = len({f['key'] for f in frames})
    if tsv:
        with open(tsv, 'w') as fh:
            for i, f in enumerate(frames):
                fh.write('\t'.join(str(x) for x in (i, f['key'], f['tipo'], f['src'], f['ctx'], f['label'], f['vigor'],
                                                    f['unit'], f['lo'], f['hi'], f['person'], f['culpa'], f['snippet'], f['garbled'], kind(f['tipo']))) + '\n')
    for k, v in sorted(stats.items()):
        print(f'{k}\t{v}', file=sys.stderr)
    emit(frames, stats)


def kind(tipo):
    t = re.sub(r'[\s_-]+', ' ', (tipo or '').lower()).strip()
    t = t.replace('orgânica', 'organica')
    if t in ('lei', 'lei organica'):
        return 'lei'
    if t == 'decreto lei':
        return 'dl'
    if t in ('decreto legislativo regional', 'decreto regional'):
        return 'dlr'
    return 'reg'


def pairs(frames, dim, a, b, same):
    """Pair, inside one clause, the k-th `a` frame with the k-th `b` frame (equal counts, same unit
    and same value of the other dimension)."""
    by = collections.defaultdict(list)
    for i, f in enumerate(frames):
        by[f['grp']].append(i)
    out = []
    for g, ids in by.items():
        xs = [i for i in ids if frames[i][dim] == a]
        ys = [i for i in ids if frames[i][dim] == b]
        if not xs or len(xs) != len(ys):
            continue
        for x, y in zip(xs, ys):
            if frames[x]['unit'] == frames[y]['unit'] and frames[x][same] == frames[y][same]:
                out.append((x, y))
    return out


def emit(frames, stats):
    def lean_str(s):
        return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'
    def prov(f):
        return f"{f['key']} [{f['ctx']}] art. {f['label']} (vigor {f['vigor']})"
    def opt(v):
        return 'none' if v is None else f'some {v}'
    nl = pairs(frames, 'person', 'nat', 'leg', 'culpa')
    nd = pairs(frames, 'culpa', 'neg', 'dolo', 'person')
    stats['pairs_nat_leg'] = len(nl)
    stats['pairs_neg_dolo'] = len(nd)
    lines = ['-- BEGIN GENERATED (tools/gen_coimas.py; do not edit by hand)', '']
    lines.append('/-- Extraction statistics (see `tools/gen_coimas.py`). -/')
    lines.append('def extractionStats : List (String × Nat) := [')
    lines.append(',\n'.join(f'  ({lean_str(k)}, {v})' for k, v in sorted(stats.items())))
    lines.append(']')
    lines.append('')
    CH = 300
    chunks = [frames[i:i + CH] for i in range(0, len(frames), CH)]
    for ci, ch in enumerate(chunks):
        lines.append(f'/-- Extracted frames {ci*CH}–{ci*CH+len(ch)-1}; the comment on each row is its `Source:`. -/')
        lines.append(f'def frames{ci} : List Frame := [')
        rows = []
        for j, f in enumerate(ch):
            i = ci * CH + j
            u = '.eur' if f['unit'] == 'EUR' else '.pte'
            rows.append((f"  ⟨{i}, {u}, {opt(f['lo'])}, {f['hi']}, .{f['person']}, .{f['culpa']}, .{kind(f['tipo'])}, "
                         f"{'true' if f['src']=='dre' else 'false'}, {'true' if f['garbled'] else 'false'}⟩", prov(f)))
        lines.extend(body + (',' if k + 1 < len(rows) else '') + ' -- ' + c for k, (body, c) in enumerate(rows))
        lines.append(']')
        lines.append('')
    lines.append('/-- All extracted frames, in DB order (act key, ctx, fragment order). -/')
    lines.append('def allFrames : List Frame := ' + ' ++ '.join(f'frames{i}' for i in range(len(chunks))))
    lines.append('')
    for name, ps, doc in (('natLegPairs', nl, 'natural-person frame, legal-person frame (same clause, same culpa)'),
                          ('negDoloPairs', nd, 'negligence frame, dolo frame (same clause, same person kind)')):
        pch = [ps[i:i + CH] for i in range(0, len(ps), CH)] or [[]]
        for ci, ch in enumerate(pch):
            lines.append(f'/-- Pairs ({doc}): ids, unit, then (min?, max) of each; part {ci}. -/')
            lines.append(f'def {name}{ci} : List FramePair := [')
            rows = []
            for x, y in ch:
                fx, fy = frames[x], frames[y]
                u = '.eur' if fx['unit'] == 'EUR' else '.pte'
                rows.append((f"  ⟨{x}, {y}, {u}, {opt(fx['lo'])}, {fx['hi']}, {opt(fy['lo'])}, {fy['hi']}⟩", prov(fx)))
            lines.extend(body + (',' if k + 1 < len(rows) else '') + ' -- ' + c for k, (body, c) in enumerate(rows))
            lines.append(']')
            lines.append('')
        lines.append(f'def {name} : List FramePair := ' + ' ++ '.join(f'{name}{i}' for i in range(len(pch))))
        lines.append('')
    lines.append('-- END GENERATED')
    gen = '\n'.join(lines)
    src = open(OUT).read()
    a = src.index('-- BEGIN GENERATED')
    b = src.index('-- END GENERATED') + len('-- END GENERATED')
    open(OUT, 'w').write(src[:a] + gen + src[b:])
    if TSV:
        with open(TSV + '.pairs', 'w') as fh:
            for name, ps in (('NL', nl), ('ND', nd)):
                for x, y in ps:
                    fh.write(f"{name}\t{x}\t{y}\t{frames[x]['lo']}\t{frames[x]['hi']}\t{frames[y]['lo']}\t{frames[y]['hi']}\t{prov(frames[x])}\n")


TSV = None

if __name__ == '__main__':
    TSV = sys.argv[1] if len(sys.argv) > 1 else None
    require_dump(sqlite3.connect(DB), OUT)
    main()
