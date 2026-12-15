"""Eight independent blocks of open batches, one per contributor (see CONTRIBUTING.md).

    python3 tools/blocks.py status            # progress of every block
    python3 tools/blocks.py list <n>          # the batches of block n, with their state
    python3 tools/blocks.py next <n>          # the first batch of block n nobody has started
    python3 tools/blocks.py assign --force    # maintainer only: recompute results/blocks.json from the open batches

A batch belongs to exactly one block, and every act with open articles sits in one block only (except the small acts pooled
in `Varios_*` batches), so two blocks never write the same file. The assignment is a snapshot of results/batches.json:
while blocks are being worked on, nobody runs `tools/batches.py plan`, which renumbers the open batches.
"""
import collections, json, os, re, sqlite3, sys
sys.path.insert(0, os.path.dirname(__file__))
import coverage as C

PLAN, OUT = "results/batches.json", "results/blocks.json"
TITLES = {
    1: "Budget, tax and public finance",
    2: "Labour, public employment, pensions and professional orders",
    3: "Justice, security, defence, elections and State institutions",
    4: "Economy and finance: markets, banking, insurance, companies, EU and State funding",
    5: "Energy, environment, water, sea, agriculture and fisheries",
    6: "Territory, construction, technical safety, transport and communications",
    7: "Health, education, science, culture and social protection",
    8: "Autonomous Regions of the Azores and Madeira",
}
# First rule that matches the act key or the start of its preamble wins; then keyword scores decide.
FIRST = [
    (8, lambda k, t: re.search(r"^(DLR|DRR|DRg)\b|/[AM]$|Região Autónoma|Legislativa da Região", k)),
    (1, lambda k, t: re.search(r"orçamento do estado|alínea g\) do artigo 161|execução orçamental|enquadramento orçamental|grandes opções do plano|"
                               r"recuperação financeira municipal|fundo de apoio municipal", t[:2500])),
    (6, lambda k, t: re.search(r"meios de salvação|cadastro predial", t[:2500])),
    (5, lambda k, t: re.search(r"sanidade animal|doença de|epizoot|desenvolvimento rural", t[:2500])),
    (4, lambda k, t: "CMVM" in k or "Banco de Portugal" in k or re.search(
        r"cmvm|banco de portugal|portugal 20[23]0|fundos europeus estruturais|compete 20|\bfeder\b|feader|\bfse\b|fundo europeu", t[:2500])),
    (3, lambda k, t: k.startswith("Regimento") or re.search(
        r"lei eleitoral|eleição d|referendo|regimento da assembleia|estatuto do ministério público|magistrad|organização do sistema judiciário|"
        r"lei tutelar|código de justiça|polícia|guarda nacional republicana|forças armadas|defesa nacional|tribunal de contas|segurança privada", t[:2500])),
    (2, lambda k, t: re.search(r"\bordem dos\b|\bordem profissional|associações públicas profissionais|estatuto da ordem|\bmarítimos\b|cofre de previdência", t[:2500])),
]
WORDS = {
    1: r"imposto|tribut|fiscal|aduaneir|\biva\b|\birs\b|\birc\b|contribuição extraordinária|finanças locais|tesouro|dívida pública|emolumento|custas|"
       r"taxas? (?:municipa|devid)|derrama",
    2: r"trabalh|carreira|remunera|segurança social|pensão|pensões|aposentação|caixa geral de aposentações|subsídio de|prestaç(?:ão|ões) social|"
       r"função pública|funcionári|vencimento|abono|desemprego|estatuto do pessoal|emprego",
    3: r"tribuna|judici|penal|crime|prisional|polícia|segurança interna|magistrad|processo|notari|registo (?:civil|predial|comercial)|advogad|"
       r"solicitador|defesa nacional|militar|eleitor|eleição|assembleia da república|partidos|nacionalidade|prote(?:c)?ção civil|autarqu|freguesia|município",
    4: r"banc|crédito|seguro|valores mobiliários|mercado|sociedade|empresa|comercial|consumidor|concorrência|insolvência|fundos de|capital de risco|"
       r"pagamento|moeda|jogo|lotaria|turismo|comércio|incentivo|apoio financeiro|investimento|metrolog",
    5: r"ambient|resíduo|água|hídric|energ|ele(?:c)?tricidade|combust|gás natural|florest|agricul|agrícola|pesca|pecuári|animal|animais|caça|marinh|"
       r"aquícol|ruído|clima|emiss|minas|mineir|geológ|reserva ecológica|conservação da natureza|veterin|vinho|vinha|rural",
    6: r"transporte|veículo|rodoviári|ferroviári|aviação|aeron|aeroporto|navio|embarca|condução|condutor|trânsito|estrada|comunicações ele(?:c)?trónicas|"
       r"telecomunic|postal|radio|televis|portos?\b|urban|edifica|construção|ordenamento do território|instalações elé?c?tricas|elevador|obras|"
       r"concessão|segurança contra incêndio|arrendamento|habitação",
    7: r"saúde|hospital|médic|medicament|farmác|enferm|sanitári|alimentar|ensino|escola|educa|universid|ciência|investigação científica|cultur|"
       r"património cultural|desporto|juventude|deficiência|criança|jovens|social|idos|mutualist|solidariedade",
}


def started(b):
    return os.path.exists(b["module"]) or os.path.exists(f"results/triage/{b['id']}.jsonl")


def assign():
    if os.path.exists(OUT) and "--force" not in sys.argv:
        sys.exit(f"{OUT} exists; contributors are working from it. Pass --force to recompute (renames nothing, but moves batches).")
    batches = [b for b in json.load(open(PLAN)) if not started(b)]
    db = sqlite3.connect(C.DB, uri=True)
    acts = sorted({a["act"] for b in batches for a in b["articles"]})
    dom = {}
    for k in acts:
        r = db.execute("select id from acts where key=? and source='dre'", (k,)).fetchone()
        rows = db.execute("select kind,epigraph,substr(text,1,1500) from frags where act_id=? order by ord limit 40", (r[0],)).fetchall() if r else []
        t = " ".join((e or "") + " " + (x if kd in ("Diploma", "Preâmbulo") or i < 3 else "") for i, (kd, e, x) in enumerate(rows)).lower()
        dom[k] = next((d for d, f in FIRST if f(k, t)), None)
        if dom[k] is None:
            sc = {d: len(re.findall(p, t)) for d, p in WORDS.items()}
            dom[k] = max(sc, key=sc.get) if max(sc.values()) else 3
    # whole acts go to their block; batches of small acts pooled in Varios_* go to the block of most of their articles,
    # or, when that block is already over the average, to the emptiest block among those of their other acts
    size = collections.Counter()
    out = {}
    for b in batches:
        if b["slug"] != "Varios":
            out[b["id"]] = dom[b["articles"][0]["act"]]
            size[out[b["id"]]] += len(b["articles"])
    target = sum(len(b["articles"]) for b in batches) / len(TITLES)
    for b in (b for b in batches if b["slug"] == "Varios"):
        c = collections.Counter(dom[a["act"]] for a in b["articles"])
        first = c.most_common(1)[0][0]
        d = first if size[first] + len(b["articles"]) <= target else min(c, key=lambda d: size[d] / target)
        out[b["id"]] = d
        size[d] += len(b["articles"])
    blocks = [dict(block=n, title=t, articles=sum(len(b["articles"]) for b in batches if out[b["id"]] == n),
                   batches=[b["id"] for b in batches if out[b["id"]] == n]) for n, t in TITLES.items()]
    json.dump(dict(snapshot="results/batches.json as of commit ad37a0d (2026-12-13)", blocks=blocks), open(OUT, "w"), ensure_ascii=False, indent=1)
    status()


def load():
    plan = {b["id"]: b for b in json.load(open(PLAN))}
    return [dict(x, batches=[plan[i] for i in x["batches"]]) for x in json.load(open(OUT))["blocks"]]


def status():
    print(f"{'block':<6}{'batches':>8}{'started':>9}{'articles':>10}  title")
    for x in load():
        s = sum(started(b) for b in x["batches"])
        print(f"{x['block']:<6}{len(x['batches']):>8}{s:>9}{x['articles']:>10}  {x['title']}")


def blk(n):
    return next(x for x in load() if x["block"] == int(n))


def list_(n):
    x = blk(n)
    print(f"Block {x['block']}: {x['title']} ({len(x['batches'])} batches, {x['articles']} articles)")
    for b in x["batches"]:
        acts = collections.Counter(a["act"] for a in b["articles"])
        print(f"{'started' if started(b) else 'open':<8} {b['id']:<44} {len(b['articles']):>3} art.  {', '.join(acts)[:90]}")


def next_(n):
    b = next((b for b in blk(n)["batches"] if not started(b)), None)
    print(b["id"] if b else f"block {n} has no unstarted batch")


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "status"
    {"assign": assign, "status": status, "list": lambda: list_(sys.argv[2]), "next": lambda: next_(sys.argv[2])}[cmd]()
