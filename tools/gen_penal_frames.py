#!/usr/bin/env python3
"""Extract every criminal penalty frame (prison / fine) from all in-force fragments of the DRE DB
and emit Lean data into Law/Penal/Frames.lean (between the GENERATED markers).

Units: days, with 1 month = 30 days and 1 year = 360 days (so 1/3 and 1/5 of every statutory frame
expressed in years/months are whole days); fines in "dias de multa".

Usage: python3 tools/gen_penal_frames.py [--stats] [--sample N] [--write]
--write stops without writing if the database lacks the texts of the original publication (tools/corpus_base.py).
"""
import re, sqlite3, sys, random, collections, os
from corpus_base import require_dump

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB = os.path.join(ROOT, 'data', 'dre.sqlite3')
LEAN = os.path.join(ROOT, 'Law', 'Penal', 'Frames.lean')

UNITS = {'dia': 1, 'dias': 1, 'mês': 30, 'mes': 30, 'meses': 30, 'ano': 360, 'anos': 360}
WORDS = {
    'um': 1, 'uma': 1, 'dois': 2, 'duas': 2, 'três': 3, 'tres': 3, 'quatro': 4, 'cinco': 5, 'seis': 6,
    'sete': 7, 'oito': 8, 'nove': 9, 'dez': 10, 'onze': 11, 'doze': 12, 'treze': 13, 'catorze': 14,
    'quatorze': 14, 'quinze': 15, 'dezasseis': 16, 'dezesseis': 16, 'dezassete': 17, 'dezessete': 17,
    'dezoito': 18, 'dezanove': 19, 'dezenove': 19, 'vinte': 20, 'trinta': 30, 'quarenta': 40,
    'cinquenta': 50, 'sessenta': 60, 'setenta': 70, 'oitenta': 80, 'noventa': 90, 'cem': 100,
    'cento': 100, 'duzentos': 200, 'trezentos': 300, 'quatrocentos': 400, 'quinhentos': 500,
    'seiscentos': 600, 'setecentos': 700, 'oitocentos': 800, 'novecentos': 900, 'mil': 1000,
}
W = r'(?:um|uma|dois|duas|três|tres|quatro|cinco|seis|sete|oito|nove|dez|onze|doze|treze|catorze|quatorze|quinze|dezasseis|dezesseis|dezassete|dezessete|dezoito|dezanove|dezenove|vinte|trinta|quarenta|cinquenta|sessenta|setenta|oitenta|noventa|cem|cento|duzentos|trezentos|quatrocentos|quinhentos|seiscentos|setecentos|oitocentos|novecentos|mil)'
NUM = r'(?:\d[\d.\s]*\d|\d|' + W + r'(?:\s+e\s+' + W + r')*)'
UNIT = r'(?:dias?|m[êe]s|meses|anos?)'


def num(s):
    s = s.strip()
    if re.fullmatch(r'[\d.\s]+', s):
        return int(re.sub(r'[.\s]', '', s))
    total = 0
    for w in re.split(r'\s+e\s+', s):
        total += WORDS[w]
    return total


PRISON = re.compile(
    r'pris[ãa]o(?P<maior>\s+maior)?(?:\s+(?:efe[c]?tiva))?\s+'
    r'(?:de\s+(?P<a>' + NUM + r')(?:\s+(?P<ua>' + UNIT + r'))?(?:\s+e\s+(?P<a2>' + NUM + r')\s+(?P<ua2>' + UNIT + r'))?'
    r'\s+a\s+(?P<b>' + NUM + r')\s+(?P<ub>' + UNIT + r')(?:\s+e\s+(?P<b2>' + NUM + r')\s+(?P<ub2>' + UNIT + r')(?!\s+de\s+multa))?'
    r'|at[ée]\s+(?:a\s+)?(?P<c>' + NUM + r')\s+(?P<uc>' + UNIT + r')(?:\s+e\s+(?P<c2>' + NUM + r')\s+(?P<uc2>' + UNIT + r')(?!\s+de\s+multa))?)\b')
FINE_SPEC = (r'(?:\s+(?:de\s+(?P<fa>' + NUM + r')\s+a\s+(?P<fb>' + NUM + r')\s+dias'
             r'|até\s+(?:a\s+)?(?P<fc>' + NUM + r')\s+dias'
             r'|de\s+(?P<fd>' + NUM + r')\s+dias'
             r'|não\s+inferior\s+a\s+(?P<fe>' + NUM + r')\s+dias'
             r'|(?P<money>(?:de|até|não\s+inferior|correspondente)\s+(?:a\s+)?(?:\(euro\)|€|[\d.\s]+(?:\$|\s*€|\s*\(euro\)|\s*euros?|\s*contos))))'
             r')?')
TAIL = re.compile(r'\s*,?\s*(?P<conj>ou|e|com\s+ou\s+sem)\s+(?:com\s+|de\s+)?(?:a\s+)?(?:pena\s+de\s+)?multa\b' + FINE_SPEC)
FINE = re.compile(r'(?P<lead>pena\s+de\s+multa|punid[oa]s?\s+com\s+multa|com\s+multa)' + FINE_SPEC.replace('(?:\\s+', '(?:\\s+', 1))
LISTHEAD = re.compile(r'pena\s+de\s+pris[ãa]o:\s*\n')
ITEM = re.compile(r'[a-z]\)\s+(?:[Dd]e\s+(?P<a>' + NUM + r')(?:\s+(?P<ua>' + UNIT + r'))?\s+a\s+(?P<b>' + NUM + r')\s+(?P<ub>' + UNIT + r')'
                  r'|[Aa]té\s+(?P<c>' + NUM + r')\s+(?P<uc>' + UNIT + r'))[^\n]*\n?')
PUNISH = re.compile(r'(?:é|são|será|serão|fica|ficam|seja|sejam)\s+(?:também\s+|ainda\s+|igualmente\s+)?punid[oa]s?|pune-se|é\s+punível|são\s+puníveis|incorre[m]?\s+na\s+pena|punid[oa]s?\s+com|sofre(?:rá|m)?\s+(?:a\s+)?pena', re.I)
CLASSREF = re.compile(r'(?:por|de|em|dos?|aos?|nos?|para)\s+crimes?\s+(?:dolosos?\s+)?(?:puníve(?:l|is)|a\s+que|cuja|com\s+pena)|crimes\s+puníveis|crimes?\s+a\s+que\s+(?:corresponda|seja)|pena\s+(?:máxima|abstrat)|limite\s+máximo|aplicad[oa]s?\s+em\s+medida|aplicada\s+pena|penas?\s+(?:de\s+prisão\s+)?(?:não\s+)?(?:superior|inferior)|inferior\s+à\s+de|condenad[oa]s?\s+(?:em|a|numa)\s+pena\s+de\s+prisão\s+(?:até|de)|definir\s+crimes|(?:tenha|tiver)\s+sido\s+(?:aplicada|condenado)|conden\w*\s+(?:\S+\s+){0,3}em\s+pena', re.I)


NONLEG = {'Acórdão', 'Assento', 'Jurisprudência', 'Parecer', 'Declaração', 'Retificação', 'Rectificação', 'Aviso', 'Despacho', 'Recomendação'}


def locate(text, pos):
    """n.º and alínea of position pos in an article text. The alínea is reported only when the
    frame sits on the alínea's own line (a frame after an alínea list applies to the whole n.º)."""
    n = ''
    for m in re.finditer(r'(?m)(?:^|(?<=[.;:])\s)(\d+(?:\.º)?(?:-[A-Z])?)\s[-–]\s', text[:pos]):
        n = m.group(1).replace('.º', '')
    ls = text.rfind('\n', 0, pos) + 1
    am = re.match(r'([a-z]{1,2}|[ivx]+)\)\s', text[ls:pos + 1])
    al = am.group(1) if am else ''
    return n, al


def extract(db):
    out = []
    stats = collections.Counter()
    q = ("select a.key, f.ctx, f.label, f.vigor, f.text, f.kind, f.path from frags f join acts a on a.id=f.act_id "
         "where f.revoked=0 and f.text is not null and (f.text like '%prisão%' or f.text like '%multa%') ")
    for key, ctx, label, vigor, text, kind, path in db.execute(q):
        text = text.replace('\r\n', '\n').replace('\r', '\n')
        consumed = []
        for m in PRISON.finditer(text):
            stats['prison_match'] += 1
            def dur(g):
                v = num(m.group(g)) * UNITS[m.group('u' + g) or m.group('ub')]
                if m.group(g + '2'):
                    v += num(m.group(g + '2')) * UNITS[m.group('u' + g + '2')]
                return v
            if m.group('a'):
                b = dur('b')
                a = dur('a')
                has_min = True
            else:
                a = 0
                b = dur('c')
                has_min = False
            end = m.end()
            fine = None
            t = TAIL.match(text, end)
            conj = ''
            if t:
                conj = 'or' if t.group('conj') == 'ou' else ('and' if t.group('conj') == 'e' else 'andor')
                end = t.end()
                if t.group('fa'):
                    fine = (num(t.group('fa')), num(t.group('fb')), True)
                elif t.group('fc'):
                    fine = (0, num(t.group('fc')), False)
                elif t.group('fd'):
                    fine = (num(t.group('fd')), num(t.group('fd')), True)
                elif t.group('fe'):
                    fine = ('min', num(t.group('fe')))
                elif t.group('money'):
                    fine = 'escudo' if re.search(r'\$|contos', t.group('money')) else 'money'
                else:
                    fine = 'general'
            consumed.append((m.start(), end))
            out.append(mk(key, ctx, label, vigor, text, m.start(), end, kind, path,
                          prison=(a, b, has_min, bool(m.group('maior'))), conj=conj, fine=fine))
        for lm in LISTHEAD.finditer(text):
            pos = lm.end()
            for im in ITEM.finditer(text, pos):
                if im.start() != pos:
                    break
                pos = im.end()
                stats['list_item_match'] += 1
                if im.group('a'):
                    b = num(im.group('b')) * UNITS[im.group('ub')]
                    a = num(im.group('a')) * UNITS[im.group('ua') or im.group('ub')]
                    pr = (a, b, True, False)
                else:
                    pr = (0, num(im.group('c')) * UNITS[im.group('uc')], False, False)
                consumed.append((im.start(), im.end()))
                out.append(mk(key, ctx, label, vigor, text, lm.start(), lm.end(), kind, path,
                              prison=pr, conj="", fine=None, at=im.start() + 3))
        for m in FINE.finditer(text):
            if any(s <= m.start() < e for s, e in consumed):
                continue
            if m.group('fa'):
                fine = (num(m.group('fa')), num(m.group('fb')), True)
            elif m.group('fc'):
                fine = (0, num(m.group('fc')), False)
            elif m.group('fd'):
                fine = (num(m.group('fd')), num(m.group('fd')), True)
            else:
                continue  # money fines / bare mentions: not a day-frame
            stats['fine_match'] += 1
            out.append(mk(key, ctx, label, vigor, text, m.start(), m.end(), kind, path,
                          prison=None, conj='', fine=fine))
    return out, stats


def mk(key, ctx, label, vigor, text, s, e, kind, path, prison, conj, fine, at=None):
    sent_start = max(text.rfind('.', 0, s), text.rfind('\n', 0, s), text.rfind(';', 0, s)) + 1
    pre = text[sent_start:s]
    pre_near = text[max(sent_start, s - 50):s]
    punitive = not CLASSREF.search(pre_near) and not (key or '').split(' ')[0] in NONLEG
    n, al = locate(text, s if at is None else at)
    amend = bool(re.search(r'seguinte\s+reda[cç]|Governo\s+(?:fica\s+)?autorizado|autorização\s+legislativa', text))
    return dict(amend=amend, key=key, ctx=ctx, label=label, vigor=vigor or '', kind=kind, path=path or '', n=n, al=al,
                prison=prison, conj=conj, fine=fine, punitive=punitive,
                snippet=re.sub(r'\s+', ' ', text[max(0, s - 70):e + 10]))


NONENACT = {'Resolução', 'RCM', 'RAR'}
CP_KEY = 'DL 48/1995'
CP_COPIES = {('Lei 59/2007', 'anexo'), ('DL 400/1982', 'corpo')}


def authorization_acts(db):
    q = ("select distinct a.key from frags f join acts a on a.id=f.act_id where f.kind='Artigo' and f.label in ('1','2') "
         "and (f.text like '%autorização legislativa%' or f.text like '%Governo autorizado%' or f.text like '%fica o Governo autorizado%')")
    return {r[0] for r in db.execute(q)}


def act_year(key):
    m = re.search(r'/(\d{4})', key or '')
    return int(m.group(1)) if m else 0


def classify(r, auth):
    if r['key'] == CP_KEY and 'CÓDIGO PENAL' in r['path']:
        return 'cp'
    if (r['key'], r['ctx']) in CP_COPIES:
        return 'cpCopy'
    if r['key'] in auth or r['amend']:
        return 'amend'
    # Resolutions cannot enact crimes: a regional-assembly "Resolução" carrying a draft law (proposta
    # de lei, e.g. the Madeira electoral-law proposals 25/2007/M, 26/2024/M) or an RCM narrating a
    # penalty only *quote* penal wording, so they join the `amend` (quoted wording) class.
    if (r['key'] or '').split(' ')[0] in NONENACT:
        return 'amend'
    if act_year(r['key']) <= 1982 or (r['prison'] and r['prison'][3]) or r['fine'] == 'escudo':
        return 'legacy'
    return 'other'


def frames(db):
    rows, stats = extract(db)
    stats['raw'] = len(rows)
    rows = [r for r in rows if r['key']]
    stats['keyed'] = len(rows)
    rows = [r for r in rows if (r['key'] or '').split(' ')[0] not in NONLEG]
    stats['legislative'] = len(rows)
    refs = [r for r in rows if not r['punitive']]
    rows = [r for r in rows if r['punitive']]
    stats['class_references_excluded'] = len(refs)
    auth = authorization_acts(db)
    out, seen = [], set()
    for r in rows:
        r['src'] = classify(r, auth)
        k = (r['key'], r['ctx'], r['label'], r['n'], r['al'], r['prison'], r['conj'], str(r['fine']))
        if k in seen:
            stats['exact_duplicates_dropped'] += 1
            continue
        seen.add(k)
        out.append(r)
    stats['frames'] = len(out)
    return out, stats, refs


# ---------- Python replicas of the Lean checks (must agree with Law/Penal/Frames.lean) ----------
def fields(r):
    p = r['prison']
    pmin, pmax, maior = (p[0], p[1], p[3]) if p else (0, 0, False)
    f = r['fine']
    if isinstance(f, tuple) and f[0] == 'min':
        fk, fmin, fmax = 'general', f[1], 0
    elif isinstance(f, tuple):
        fk, fmin, fmax = 'days', f[0], f[1]
    elif f in ('money', 'escudo'):
        fk, fmin, fmax = 'money', 0, 0
    elif f == 'general':
        fk, fmin, fmax = 'general', 0, 0
    elif isinstance(f, tuple) is False and isinstance(f, list):
        fk, fmin, fmax = 'general', f[1], 0
    else:
        fk, fmin, fmax = 'none', 0, 0
    conj = {'': 'none', 'or': 'alt', 'and': 'cum', 'andor': 'cumOpt'}[r['conj']]
    return pmin, pmax, maior, conj, fk, fmin, fmax


def lstr(s):
    return '"' + (s or '').replace('\\', '\\\\').replace('"', '\\"') + '"'


def emit(out, stats, refs):
    L = []
    L.append('/-! ### Generated data (tools/gen_penal_frames.py) — do not edit by hand.')
    L.append('')
    L.append('Extraction statistics: ' + ', '.join(f'{k} = {v}' for k, v in sorted(stats.items())) + ' -/')
    L.append('')
    CH = 400
    chunks = [out[i:i + CH] for i in range(0, len(out), CH)]
    for ci, ch in enumerate(chunks):
        L.append(f'def frames{ci} : List Frame := [')
        items = []
        for j, r in enumerate(ch):
            idx = ci * CH + j
            r['id'] = idx
            pmin, pmax, maior, conj, fk, fmin, fmax = fields(r)
            items.append(f'  ⟨{idx}, {lstr(r["key"])}, {lstr(r["ctx"])}, {lstr(r["label"])}, {lstr(r["n"])}, {lstr(r["al"])}, '
                         f'{lstr(r["vigor"])}, .{r["src"]}, {pmin}, {pmax}, {str(maior).lower()}, .{conj}, .{fk}, {fmin}, {fmax}⟩')
        L.append(',\n'.join(items))
        L.append(']')
        L.append('')
    L.append('/-- Every extracted penalty frame (all in-force fragments of the DB). -/')
    L.append('def frames : List Frame := ' + ' ++ '.join(f'frames{i}' for i in range(len(chunks))))
    L.append('')
    return L


def effLo(lo): return 30 if lo == 0 else lo
def attLo15(lo): return 3 * effLo(lo) if 1080 <= effLo(lo) else 450
def presc118(hi): return 15 if hi > 3600 else 10 if hi >= 1800 else 5 if hi >= 360 else 2


class F:
    def __init__(self, r):
        self.r = r
        self.id = r['id']
        self.src = r['src']
        (self.pmin, self.pmax, self.maior, self.conj, self.fk, self.fmin, self.fmax) = fields(r)
        self.current = self.src in ('cp', 'other')
        self.ordered = (self.pmax == 0 or self.pmin <= self.pmax) and (self.fk != 'days' or self.fmin <= self.fmax)
        self.within41regra = self.pmax == 0 or (30 <= effLo(self.pmin) and self.pmax <= 7200)
        self.within41abs = self.pmax <= 9000
        self.within47 = self.fk != 'days' or ((self.fmin == 0 or self.fmin >= 10) and self.fmax <= 360)
        self.attCoherent = self.pmax == 0 or (attLo15(self.pmin) <= 10 * self.pmax and 450 <= 10 * self.pmax)
        self.reinCoherent = self.pmax == 0 or 4 * effLo(self.pmin) <= 3 * self.pmax
        self.presc = 2 if self.pmax == 0 else presc118(self.pmax)
        self.d73Diverge = 1080 < self.pmax <= 1620
        self.minOver5y = self.pmax != 0 and 1800 < effLo(self.pmin)
        self.altUpto = self.conj == 'alt' and self.fk == 'days' and self.pmin == 0 and self.fmin == 0
        self.ratio120 = self.altUpto and 3 * self.fmax == self.pmax


def prov(f):
    r = f.r
    loc = f"art. {r['label']}" + (f" n.º {r['n']}" if r['n'] else '') + (f" {r['al']})" if r['al'] else '')
    pr = f"prisão {f.pmin}–{f.pmax} d" if f.pmax else 'sem prisão'
    fi = f", multa {f.fmin}–{f.fmax} d" if f.fk == 'days' else (f", multa ({f.fk})" if f.fk != 'none' else '')
    return f"  * #{f.id} {r['key']} [{r['ctx']}] {loc} (vigor {r['vigor']}): {pr}{fi}"


def checks(out):
    fs = [F(r) for r in out]
    T = []  # (name, doc, statement)

    def ids(pred):
        return [f.id for f in fs if pred(f)]

    def cnt(pred):
        return sum(1 for f in fs if pred(f))

    def listing(sel, maxn=60):
        lines = [prov(f) for f in fs if sel(f)]
        if len(lines) > maxn:
            lines = lines[:maxn] + [f'  * … ({len(lines) - maxn} more)']
        return '\n'.join(lines)

    T.append(('frames_length', 'Number of extracted frames.', f'frames.length = {len(fs)}'))
    for s in ('cp', 'cpCopy', 'amend', 'legacy', 'other'):
        T.append((f'count_{s}', f'Frames of source class `{s}`.',
                  f'(frames.filter (·.src == .{s})).length = {cnt(lambda f: f.src == s)}'))
    T.append(('current_ordered', 'Every current frame has min ≤ max (prison and fine).',
              'frames.all (fun f => !f.current || f.ordered) = true'))
    assert all(f.ordered for f in fs if f.current)
    bad = ids(lambda f: not f.ordered)
    T.append(('unordered_all', 'All frames (any class) with min > max:\n' + listing(lambda f: not f.ordered),
              f'(frames.filter (fun f => !f.ordered)).map (·.id) = {bad}'))
    cp20 = ids(lambda f: f.src == 'cp' and not f.within41regra)
    T.append(('cp_over20y', 'Código Penal frames outside the art. 41 n.º 1 "regra" (all rely on n.º 2):\n'
              + listing(lambda f: f.src == 'cp' and not f.within41regra),
              f'(frames.filter (fun f => f.src == .cp && !f.within41regra)).map (·.id) = {cp20}'))
    n20 = cnt(lambda f: f.current and not f.within41regra)
    T.append(('current_over20y_count', 'Current frames outside the art. 41 n.º 1 regra:\n'
              + listing(lambda f: f.current and not f.within41regra),
              f'(frames.filter (fun f => f.current && !f.within41regra)).length = {n20}'))
    assert all(f.pmax == 9000 for f in fs if f.current and not f.within41regra)
    T.append(('current_over20y_exactly25', 'Each of them has maximum exactly 25 years (and min ≥ 1 month).',
              'frames.all (fun f => !f.current || f.within41regra || (f.pmax == prisonMaxAbs && prisonMin ≤ effLo f.pmin)) = true'))
    T.append(('current_within41abs', 'No current frame exceeds the absolute 25-year limit of art. 41 n.º 3.',
              'frames.all (fun f => !f.current || f.within41abs) = true'))
    assert all(f.within41abs for f in fs if f.current)
    o25 = ids(lambda f: not f.within41abs)
    T.append(('legacy_over25y', 'Frames (any class) above 25 years — all legacy / copies:\n' + listing(lambda f: not f.within41abs),
              f'(frames.filter (fun f => !f.within41abs)).map (·.id) = {o25}'))
    sub = ids(lambda f: f.pmin != 0 and f.pmin < 30 and f.pmax != 0)
    T.append(('sub_month_minimum', 'Frames whose stated prison minimum is below one month (art. 41 n.º 1 "em regra"):\n'
              + listing(lambda f: f.pmin != 0 and f.pmin < 30 and f.pmax != 0),
              f'(frames.filter (fun f => f.pmin != 0 && f.pmin < prisonMin && f.pmax != 0)).map (·.id) = {sub}'))
    f360 = ids(lambda f: f.src == 'cp' and not f.within47)
    T.append(('cp_fine_over360', 'Código Penal frames whose fine leaves the art. 47 n.º 1 regra:\n'
              + listing(lambda f: f.src == 'cp' and not f.within47),
              f'(frames.filter (fun f => f.src == .cp && !f.within47)).map (·.id) = {f360}'))
    T.append(('current_fine_over360_count', 'Current frames whose day-fine leaves the art. 47 n.º 1 regra.',
              f'(frames.filter (fun f => f.current && !f.within47)).length = {cnt(lambda f: f.current and not f.within47)}'))
    big = ids(lambda f: f.current and f.fk == 'days' and f.fmax > 900)
    T.append(('current_fine_le_1440', 'No current day-fine maximum exceeds 1 440 days; those above the art. 77 concurso cap of 900 days:\n'
              + listing(lambda f: f.current and f.fk == 'days' and f.fmax > 900),
              f'frames.all (fun f => !f.current || f.fk != .days || f.fmax ≤ 1440) = true ∧ '
              f'(frames.filter (fun f => f.current && f.fk == .days && concFineCap < f.fmax)).map (·.id) = {big}'))
    assert all(f.fk != 'days' or f.fmax <= 1440 for f in fs if f.current)
    T.append(('current_fine_over900_breaks_77', 'For each of these frames the maximal concrete fine alone makes the art. 77 n.º 2 '
              'concurso frame empty (`conc_empty_of_over_cap`): pairing it with any other fine gives min > max.',
              'frames.all (fun f => !(f.current && f.fk == .days && concFineCap < f.fmax) || '
              'concHi concFineCap [f.fmax, fineMin] < concLo [f.fmax, fineMin]) = true'))
    T.append(('current_att_coherent', 'Art. 73: every current frame keeps a non-empty attenuated frame.',
              'frames.all (fun f => !f.current || f.attCoherent) = true'))
    assert all(f.attCoherent for f in fs if f.current)
    ai = ids(lambda f: not f.attCoherent)
    T.append(('att_incoherent_all', 'Frames (any class) whose art. 73 attenuated maximum falls below 1 month:\n'
              + listing(lambda f: not f.attCoherent),
              f'(frames.filter (fun f => !f.attCoherent)).map (·.id) = {ai}'))
    T.append(('current_rein_coherent', 'Art. 76: the recidivism minimum (4/3) never exceeds the maximum in current frames.',
              'frames.all (fun f => !f.current || f.reinCoherent) = true'))
    assert all(f.reinCoherent for f in fs if f.current)
    ri = ids(lambda f: not f.reinCoherent)
    T.append(('rein_incoherent_all', 'Frames (any class) with 4·min > 3·max, i.e. where the art. 76 minimum raised by a full '
              'third would exceed the maximum *if the art. 76 n.º 1 cap does not bite* (heaviest previous penalty ≥ min/3). '
              'None of them is unconditionally incoherent, see `rein_incoherent_conditional`:\n'
              + listing(lambda f: not f.reinCoherent),
              f'(frames.filter (fun f => !f.reinCoherent)).map (·.id) = {ri}'))
    assert all(f.reinCoherent or f.pmax <= 180 or effLo(f.pmin) > 540 for f in fs)
    T.append(('rein_incoherent_conditional', 'Every frame failing `reinCoherent` either has maximum ≤ 6 months, so art. 75 n.º 1 '
              '(present crime to be punished with prison "superior a 6 meses") excludes recidivism altogether, or has minimum '
              '> 18 months, where the art. 76 cap can bite and the frame stays non-empty for a light enough previous penalty '
              '(`rein_capped_nonempty`). Second conjunct: the two counts.',
              'frames.all (fun f => f.reinCoherent || f.pmax ≤ 6 * month || 18 * month < effLo f.pmin) = true ∧ '
              '((frames.filter (fun f => !f.reinCoherent && f.pmax ≤ 6 * month)).length, '
              '(frames.filter (fun f => !f.reinCoherent && 18 * month < effLo f.pmin)).length) = '
              f'({cnt(lambda f: not f.reinCoherent and f.pmax <= 180)}, {cnt(lambda f: not f.reinCoherent and effLo(f.pmin) > 540)})'))
    h = [cnt(lambda f, y=y: f.src == 'cp' and f.presc == y) for y in (2, 5, 10, 15)]
    T.append(('cp_presc_hist', 'Art. 118 n.º 1 brackets of the CP frames (2 / 5 / 10 / 15 years; catalogue of a) ii) not applied).',
              f'((frames.filter (fun f => f.src == .cp && f.presc == 2)).length, (frames.filter (fun f => f.src == .cp && f.presc == 5)).length, '
              f'(frames.filter (fun f => f.src == .cp && f.presc == 10)).length, (frames.filter (fun f => f.src == .cp && f.presc == 15)).length) = ({h[0]}, {h[1]}, {h[2]}, {h[3]})'))
    T.append(('d73_divergent_count', 'Current frames for which the two readings of art. 73 n.º 1 d) disagree (max in (3 y, 4 y 6 m]); CP ones listed:\n'
              + listing(lambda f: f.src == 'cp' and f.d73Diverge),
              f'((frames.filter (fun f => f.current && f.d73Diverge)).length, (frames.filter (fun f => f.src == .cp && f.d73Diverge)).length) = '
              f'({cnt(lambda f: f.current and f.d73Diverge)}, {cnt(lambda f: f.src == "cp" and f.d73Diverge)})'))
    T.append(('cp_minOver5y', 'CP frames whose minimum exceeds 5 years (no art. 50 suspension without attenuation):\n'
              + listing(lambda f: f.src == 'cp' and f.minOver5y),
              f'(frames.filter (fun f => f.src == .cp && f.minOver5y)).map (·.id) = {ids(lambda f: f.src == "cp" and f.minOver5y)}'))
    T.append(('cp_attempt_count', 'CP frames for which attempt is punishable by the art. 23 n.º 1 default (max > 3 y), out of CP frames with prison.',
              f'((frames.filter (fun f => f.src == .cp && 3 * year < f.pmax)).length, (frames.filter (fun f => f.src == .cp && f.hasPrison)).length) = '
              f'({cnt(lambda f: f.src == "cp" and f.pmax > 1080)}, {cnt(lambda f: f.src == "cp" and f.pmax != 0)})'))
    T.append(('ratio120_counts', 'Current "prisão até X ou multa até Y" frames: total, and those with Y = X/3 days (1 year ↔ 120 days).',
              f'((frames.filter (fun f => f.current && f.altUpto)).length, (frames.filter (fun f => f.current && f.ratio120)).length) = '
              f'({cnt(lambda f: f.current and f.altUpto)}, {cnt(lambda f: f.current and f.ratio120)})'))
    dev = ids(lambda f: f.src == 'cp' and f.altUpto and not f.ratio120)
    T.append(('ratio120_cp_deviations', 'CP alternative frames that deviate from the 1 year ↔ 120 days correspondence:\n'
              + listing(lambda f: f.src == 'cp' and f.altUpto and not f.ratio120),
              f'(frames.filter (fun f => f.src == .cp && f.altUpto && !f.ratio120)).map (·.id) = {dev}'))
    return T


def write_lean(out, stats, refs):
    L = emit(out, stats, refs)
    for name, doc, stmt in checks(out):
        L.append('/-- ' + doc.replace('-/', '- /') + ' -/')
        L.append(f'theorem {name} : {stmt} := by decide +kernel')
        L.append('')
    src = open(LEAN).read()
    a = src.index('-- BEGIN GENERATED') + len('-- BEGIN GENERATED\n')
    b = src.index('-- END GENERATED')
    open(LEAN, 'w').write(src[:a] + '\n'.join(L) + '\n' + src[b:])


if __name__ == '__main__':
    db = sqlite3.connect(DB)
    if '--write' in sys.argv:
        require_dump(db, 'Law/Penal/Frames.lean')
    out, stats, refs = frames(db)
    print(dict(stats))
    print(collections.Counter(r['src'] for r in out))
    if '--write' in sys.argv:
        write_lean(out, stats, refs)
