"""Generate Law/Prazos/Corpus.lean: every numeric deadline in the in-force DRE corpus.

In force := frags.kind='Artigo', frags.revoked=0, the act has a key and no `revoked_by`.
A *deadline* is a phrase anchored on a deadline trigger (see `PATTERNS`); bare durations such as
"pena de prisão até 3 anos" or "maiores de 16 anos" are NOT deadlines and are not matched.
Each hit is packed in one natural number (see `pack`); the act table and the decoding live in Lean.
Run:  python3 tools/gen_prazos.py  (writes results/prazos_corpus.tsv and Law/Prazos/Corpus.lean from tools/prazos_corpus.lean.tmpl).
It stops without writing if the database lacks the texts of the original publication (tools/corpus_base.py).
"""
import re, sqlite3, sys, collections, unicodedata
from corpus_base import require_dump
sys.set_int_max_str_digits(0)
db = sqlite3.connect('data/dre.sqlite3')
require_dump(db, 'Law/Prazos/Corpus.lean')

W = {'um':1,'uma':1,'dois':2,'duas':2,'três':3,'tres':3,'quatro':4,'cinco':5,'seis':6,'sete':7,'oito':8,
     'nove':9,'dez':10,'onze':11,'doze':12,'treze':13,'catorze':14,'quatorze':14,'quinze':15,
     'dezasseis':16,'dezesseis':16,'dezassete':17,'dezoito':18,'dezanove':19,'vinte':20,'trinta':30,
     'quarenta':40,'cinquenta':50,'sessenta':60,'setenta':70,'oitenta':80,'noventa':90,'cem':100,
     'cento':100,'duzentos':200,'trezentos':300,'trezentos e sessenta e cinco':365}
WORD = r'(?:um|uma|dois|duas|três|quatro|cinco|seis|sete|oito|nove|dez|onze|doze|treze|catorze|quatorze|quinze|dezasseis|dezassete|dezoito|dezanove|vinte|trinta|quarenta|cinquenta|sessenta|setenta|oitenta|noventa|cento|cem|duzentos|trezentos)'
NUM = r'(?P<num>\d{1,4}|' + WORD + r'(?:\s+e\s+' + WORD + r')*)(?:\s*\(\s*(?:\d{1,4}|' + WORD + r'(?:\s+e\s+' + WORD + r')*)\s*\))?'
UNIT = r'\s+(?P<unit>dias?|semanas?|meses|mês|anos?|horas?)(?P<qual>\s+úteis|\s+seguidos|\s+consecutivos|\s+corridos|\s+de\s+calendário|\s+civis)?'
ANCHOR = r'(?=\s*(?:,\s*)?(?:após|apos|a\s+contar|contados?|contadas?|seguintes|subsequentes|imediatos|posteriores|anteriores|antes|depois|sobre|a\s+partir|desde|da\s+data|do\s+termo|do\s+fim|do\s+início|da\s+notificação|da\s+receção|da\s+recepção|da\s+publicação|da\s+entrada|úteis))'
PATTERNS = [
  # 1: "prazo [máximo|mínimo|...] de N unit"
  ('prazo', re.compile(r'\bprazos?\s+(?:(?:máximo|mínimo|global|suplementar|adicional|perentório|improrrogável|único|geral|limite|razoável|legal|inicial)\s+)?(?:não\s+(?:superior|inferior)\s+a\s+|de\s+|até\s+)(?:até\s+|pelo\s+menos\s+)?' + NUM + UNIT, re.I)),
  # 2: "até/nos/dentro de/decorridos N unit <anchor>"
  ('anchored', re.compile(r'\b(?:até\s+(?:aos?\s+)?|nos\s+|dentro\s+(?:dos|de)\s+|decorridos\s+|durante\s+os\s+|no\s+período\s+de\s+|antecedência\s+(?:mínima\s+|máxima\s+)?de\s+|com\s+(?:pelo\s+menos\s+)?)' + NUM + UNIT + ANCHOR, re.I)),
  # 3: "N dias úteis" anywhere
  ('uteis', re.compile(r'\b' + NUM + r'\s+(?P<unit>dias?)(?P<qual>\s+úteis)', re.I)),
]

def num(s):
    s = s.lower().strip()
    if s.isdigit(): return int(s)
    tot = 0
    for w in re.split(r'\s+e\s+', s):
        if w not in W: return None
        tot += W[w]
    return tot

UNITS = {'dia': 0, 'dias': 0, 'semana': 3, 'semanas': 3, 'mês': 4, 'meses': 4, 'ano': 5, 'anos': 5, 'hora': 6, 'horas': 6}
def unit_code(u, q):
    u = UNITS[u.lower()]
    q = (q or '').strip().lower()
    if u == 0 and q == 'úteis': return 1
    if u == 0 and q: return 2
    return u

def tipo_code(key, tipo):
    t = (tipo or '').lower()
    if key in JUDICIAL: return 9
    if key in ('DL 4/2015',): return 8
    if t.startswith('decreto-lei') or t == 'decreto-lei': return 1
    if t in ('lei', 'lei orgânica', 'lei constitucional'): return 0
    if 'legislativo' in t: return 2
    if 'regulamentar' in t: return 3
    if t.startswith('portaria'): return 4
    if t.startswith('despacho'): return 5
    if t.startswith('resolu'): return 6
    return 7
JUDICIAL = {'Lei 41/2013', 'DL 78/1987', 'Lei 15/2002'}

CTX = {}
def ctx_code(c):
    if c not in CTX: CTX[c] = len(CTX)
    return CTX[c]

def label_code(lab):
    """article label -> number*1024 + suffix (A..Z = 1..26, AA..ZZ = 27*l1+l2); 'único' -> 0"""
    if (lab or '').lower() == 'único': return 0
    m = re.fullmatch(r'(\d{1,4})(?:\.º)?(?:-([A-Z]{1,2}))?', lab or '')
    if not m or int(m.group(1)) >= 4096: return None
    suf = m.group(2) or ''
    sc = 0 if not suf else (ord(suf) - 64 if len(suf) == 1 else 27 * (ord(suf[0]) - 64) + ord(suf[1]) - 64)
    return int(m.group(1)) * 1024 + sc

STOP = {'o','a','os','as','de','do','da','dos','das','e','em','no','na','que','para','pelo','pela','ao','à','se','um','uma'}
GENERIC = {'a contar da', 'a contar do', 'contar da data', 'o efeito', 'efeitos', 'o mesmo', 'deve ser', 'pode ser', 'devem ser', 'podem ser', 'sem prejuízo', 'disposto no', 'n.º', 'artigo'}
WRD = re.compile(r"[a-zçãõáéíóúâêôà-]+", re.I)
def subject(text, start, end):
    """normalised subject phrase: the 'para …' complement after the deadline if present, otherwise the
    content words of the clause before it (back to the previous ; : . or number marker)."""
    m = re.match(r'\s*(?:,\s*)?(?:a\s+contar[^,;.]*?,\s*)?para\s+([^,;.:]{5,80})', text[end:end+120], re.I)
    if m:
        words = [w for w in WRD.findall(m.group(1).lower())][:6]
    else:
        pre = re.split(r'[;:.]|\d+\s+-\s|\b[a-z]\)\s', text[max(0, start-160):start])[-1]
        words = [w for w in WRD.findall(pre.lower())][-7:]
    content = [w for w in words if w not in STOP and w not in ('prazo', 'prazos', 'no', 'máximo', 'mínimo', 'contar')]
    if len(content) < 3: return ''
    return 'para ' + ' '.join(content[:4]) if m else ' '.join(content[-4:])

rows = db.execute("""select a.id, a.key, a.tipo, f.ctx, f.label, f.text, f.vigor from frags f join acts a on a.id=f.act_id
   where f.kind='Artigo' and f.revoked=0 and a.key is not null and (a.revoked_by is null or a.revoked_by='')
   order by a.id, f.ord""")
acts = {}; acttab = []; hits = []; subjects = {}; arts = set(); skipped = collections.Counter()
for aid, key, tipo, ctx, label, text, vigor in rows:
    if not text: continue
    lc = label_code(label)
    if lc is None: skipped['label'] += 1; continue
    spans = []
    for kind, rx in PATTERNS:
        for m in rx.finditer(text):
            s, e = m.span('num')
            if any(a <= s < b for a, b in spans): continue
            n = num(m.group('num'))
            if n is None or n == 0 or n >= 4096: skipped['num'] += 1; continue
            spans.append((s, m.end()))
            u = unit_code(m.group('unit'), m.group('qual'))
            if aid not in acts:
                acts[aid] = len(acttab); acttab.append((key, tipo_code(key, tipo)))
            sj = subject(text, m.start(), m.end())
            sid = 0
            if sj:
                if sj not in subjects: subjects[sj] = len(subjects) + 1
                sid = subjects[sj]
            hits.append((acts[aid], ctx_code(ctx), lc, n, u, sid, kind, label, ctx))
            arts.add((aid, ctx, label))
print(len(hits), 'hits;', len(acttab), 'acts;', len(arts), 'articles;', len(subjects), 'subjects; skipped', dict(skipped), file=sys.stderr)

def pack(h):
    act, ctx, lc, n, u, sid = h[:6]
    t = acttab[act][1]
    return (((((act * 16 + t) * 2**17 + sid) * 8 + u) * 4096 + n) * 64 + ctx) * 2**22 + lc
assert len(CTX) <= 64 and len(subjects) < 2**17 and len(acttab) < 2**15
packed = sorted(set(pack(h) for h in hits))
key = lambda x: x >> 40
nof = lambda x: (x >> 28) % 4096
conf = [(a, b) for a, b in zip(packed, packed[1:]) if key(a) == key(b) and (a >> 43) % 2**17 != 0 and nof(a) != nof(b)]
print(len(packed), 'distinct packed;', len(conf), 'adjacent conflict pairs', file=sys.stderr)
SUBJ = {v: k for k, v in subjects.items()}
LAB = {}
for h in hits: LAB[(h[0], h[1], h[2])] = (h[7], h[8])
if '--conf' in sys.argv:
    for a, b in conf[:80]:
        act = a >> 64
        print(acttab[act][0], SUBJ[(a >> 43) % 2**17], nof(a), nof(b), LAB[(act, (a>>22)%64, a % 2**22)], LAB[(act, (b>>22)%64, b % 2**22)], file=sys.stderr)

# ---------------------------------------------------------------- Lean output
# ---------------------------------------------------------------- outputs
# 1. results/prazos_corpus.tsv: the full extraction (one row per distinct packed deadline).
# 2. Law/Prazos/Corpus.lean: the *exact* subset the theorems reason about (every entry of every
#    conflict key, and every entry of every counting hotspot class), re-indexed. A 79k-entry Lean
#    literal does not compile in reasonable time/memory, so the full list is not in Lean.
CTXN = [c for c, _ in sorted(CTX.items(), key=lambda kv: kv[1])]
SUBJN = [''] + [k for k, v in sorted(subjects.items(), key=lambda kv: kv[1])]
UN = ['dias', 'dias úteis', 'dias (contínuos expressos)', 'semanas', 'meses', 'anos', 'horas']
RN = ['CC 279', 'CPA 87', 'CPC 138', 'úteis expressos', 'contínuos expressos']
def dec(x): return dict(act=x >> 64, tipo=(x >> 60) % 16, subj=(x >> 43) % 2**17, unit=(x >> 40) % 8,
                        n=(x >> 28) % 4096, ctx=(x >> 22) % 64, label=x % 2**22)
def regime(t, u):
    if u == 1: return 3
    if u == 2: return 4
    if t == 9: return 2
    if t in (3, 4, 5, 8): return 1
    return 0
D = [dec(x) for x in packed]
def artlab(d): return LAB[(d['act'], d['ctx'], d['label'])][0]

with open('results/prazos_corpus.tsv', 'w') as f:
    f.write('act\tctx\tartigo\tN\tunidade\tregime\tassunto\n')
    for d in D:
        f.write(f"{acttab[d['act']][0]}\t{CTXN[d['ctx']]}\t{artlab(d)}\t{d['n']}\t{UN[d['unit']]}\t"
                f"{RN[regime(d['tipo'], d['unit'])]}\t{SUBJN[d['subj']]}\n")

unitHist = [sum(1 for d in D if d['unit'] == u) for u in range(7)]
regHist = [sum(1 for d in D if regime(d['tipo'], d['unit']) == r) for r in range(5)]
cnt = lambda f: sum(1 for d in D if f(d))
confl = [(a, b) for a, b in zip(packed, packed[1:]) if (a >> 40) == (b >> 40) and (a >> 43) % 2**17 != 0 and ((a >> 28) % 4096) != ((b >> 28) % 4096)]
confKeySet = set(a >> 40 for a, b in confl)

def hot(d):
    r0 = regime(d['tipo'], 0); r4 = regime(d['tipo'], 4)
    return ((d['unit'] == 0 and d['n'] == 180 and r0 == 1) or
            (d['unit'] == 0 and 181 <= d['n'] <= 184) or
            (d['unit'] == 0 and d['n'] >= 185 and r0 == 1) or
            (d['unit'] == 4 and d['n'] == 6 and r4 in (1, 2)) or
            (d['unit'] == 1 and d['tipo'] == 9))
sub = [x for x, d in zip(packed, D) if (x >> 40) in confKeySet or hot(d)]
# re-index acts and subjects order-preservingly, so the sub-list stays strictly sorted
used_acts = sorted(set(x >> 64 for x in sub)); AR = {a: i for i, a in enumerate(used_acts)}
used_subj = sorted(set((x >> 43) % 2**17 for x in sub) - {0}); SR = {s: i + 1 for i, s in enumerate(used_subj)}; SR[0] = 0
def repack(x):
    d = dec(x)
    return (((((AR[d['act']] * 16 + d['tipo']) * 2**17 + SR[d['subj']]) * 8 + d['unit']) * 4096 + d['n']) * 64 + d['ctx']) * 2**22 + d['label']
LAB2 = {}
for x in sub:
    d = dec(x); LAB2[(AR[d['act']], d['ctx'], d['label'])] = artlab(d)
S = [repack(x) for x in sub]
assert S == sorted(S) and len(set(S)) == len(S)
SD = [dec(x) for x in S]
scnt = lambda f: sum(1 for d in SD if f(d))
sconfl = [(a, b) for a, b in zip(S, S[1:]) if (a >> 40) == (b >> 40) and (a >> 43) % 2**17 != 0 and ((a >> 28) % 4096) != ((b >> 28) % 4096)]
assert len(sconfl) == len(confl) and len(set(a >> 40 for a, b in sconfl)) == len(confKeySet)
stats = dict(
  n=len(packed), nacts=len(acttab), narts=len(arts), nsub=len(S), nsacts=len(used_acts), nctx=len(CTXN),
  nsubj=len(used_subj),
  cc15=cnt(lambda d: d['unit'] == 0 and d['n'] in (8, 15) and regime(d['tipo'], 0) == 0),
  d180=cnt(lambda d: d['unit'] == 0 and d['n'] == 180),
  m6=cnt(lambda d: d['unit'] == 4 and d['n'] == 6),
  h2448=cnt(lambda d: d['unit'] == 6 and d['n'] in (24, 48)),
  d180cpa=scnt(lambda d: d['unit'] == 0 and d['n'] == 180 and regime(d['tipo'], 0) == 1),
  amb=scnt(lambda d: d['unit'] == 0 and 181 <= d['n'] <= 184),
  amb_cpa=scnt(lambda d: d['unit'] == 0 and 181 <= d['n'] <= 184 and regime(d['tipo'], 0) == 1),
  big_cpa=scnt(lambda d: d['unit'] == 0 and d['n'] >= 185 and regime(d['tipo'], 0) == 1),
  m6cpa=scnt(lambda d: d['unit'] == 4 and d['n'] == 6 and regime(d['tipo'], 4) == 1),
  m6cpc=scnt(lambda d: d['unit'] == 4 and d['n'] == 6 and regime(d['tipo'], 4) == 2),
  uteis_jud=scnt(lambda d: d['unit'] == 1 and d['tipo'] == 9),
  nconf=len(confl), nconfkeys=len(confKeySet),
  maxd=max(d['n'] for d in D if d['unit'] == 0), maxu=max(d['n'] for d in D if d['unit'] == 1),
  maxm=max(d['n'] for d in D if d['unit'] == 4), maxy=max(d['n'] for d in D if d['unit'] == 5),
)
# full-corpus classes must be fully contained in the sub-list
assert stats['d180cpa'] == cnt(lambda d: d['unit'] == 0 and d['n'] == 180 and regime(d['tipo'], 0) == 1)
assert stats['m6cpa'] == cnt(lambda d: d['unit'] == 4 and d['n'] == 6 and regime(d['tipo'], 4) == 1)
top = collections.Counter((d['unit'], d['n']) for d in D).most_common(8)

def sprov(x):
    d = dec(x)
    return f"{acttab[used_acts[d['act']]][0]} [{CTXN[d['ctx']]}] art. {LAB2[(d['act'], d['ctx'], d['label'])]}"
EXACTS = ('DL 4/2015', 'Lei 41/2013', 'DL 78/1987', 'Lei 15/2002', 'DL 433/1999', 'Lei 7/2009', 'DL 18/2008',
          'DL 47344/1966', 'DL 398/1998', 'DL 151-B/2013', 'DL 138/2019', 'DL 169/2012')
ex = [(a, b) for a, b in sconfl if acttab[used_acts[a >> 64]][0] in EXACTS][:12]
SUBJ2 = {SR[s]: SUBJN[s] for s in used_subj}
exdoc = "\n".join(f"  * {sprov(a)} vs {sprov(b)}: \"{SUBJ2[(a >> 43) % 2**17]}\" — {(a>>28)%4096} vs {(b>>28)%4096} {UN[(a>>40)%8]}" for a, b in ex)
exthm = "\n".join(f"  ⟨{a}, {b}⟩," for a, b in ex).rstrip(',')

def lstr(s): return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'
CH = 250
B = 2**80
out = []
chunks = [S[i:i+CH] for i in range(0, len(S), CH)]
for i, c in enumerate(chunks):
    v = 0
    for x in reversed(c): v = v * B + x
    out.append(f"/-- Chunk {i}: {len(c)} entries, base 2⁸⁰ little-endian. -/\ndef d{i} : List Nat := unpack {len(c)} {v}")
out.append("/-- The formal subset (see §1), strictly sorted by packed value (act, subject, unit, N, …). -/")
out.append("def sample : List Nat := " + " ++ ".join(f"d{i}" for i in range(len(chunks))))
out.append("/-- Act keys (`acts.key`) of the subset; act index `i` is entry `i`. -/")
out.append("def acts : Array String := #[" + ", ".join(lstr(acttab[a][0]) for a in used_acts) + "]")
out.append("/-- `ctxs[i]` is the DB `frags.ctx` of context code `i`. -/")
out.append("def ctxs : Array String := #[" + ", ".join(lstr(c) for c in CTXN) + "]")
DATA = "\n".join(out)

TEMPLATE = open('tools/prazos_corpus.lean.tmpl').read()
tmpl = TEMPLATE
for k, v in stats.items(): tmpl = tmpl.replace('{{' + k + '}}', str(v))
tmpl = tmpl.replace('{{unitHist}}', str(unitHist)).replace('{{regHist}}', str(regHist))
tmpl = tmpl.replace('{{exdoc}}', exdoc).replace('{{exthm}}', exthm).replace('{{DATA}}', DATA)
tmpl = tmpl.replace('{{top}}', ", ".join(f"{n} {UN[u]} ({c})" for (u, n), c in top))
assert '{{' not in tmpl, tmpl[tmpl.index('{{'):tmpl.index('{{') + 40]
open('Law/Prazos/Corpus.lean', 'w').write(tmpl)
print(stats, top, file=sys.stderr)
