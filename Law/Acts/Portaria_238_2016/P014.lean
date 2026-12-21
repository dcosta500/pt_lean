import Law.Common

/-!
# Portaria 238/2016 (Regulamento Específico do Domínio da Sustentabilidade e Eficiência no Uso de Recursos), part 14

## Articles formalized
Anexo: 72 (specific eligibility of nature-conservation operations: ICNF / DGRM opinions with 10-day tacit approval;
maintenance and current-management expenses excluded), 82 (typologies of climate-adaptation and risk-management
operations, with the regional split Continente / RAM, the cap of two aircraft, the hazard-zone, land and
co-financing conditions on infrastructure, the 10 000 displaced-persons minimum and the vehicle purpose of n.os 3-4),
91 (eligibility of urban-waste beneficiaries: net-revenue method with 20 % flat rate, the one-year exception of
n.º 2), 92 (extra eligible expenses in the waste sector: tests limited to six months and not charged to users),
98 (eligibility of water/sanitation beneficiaries: 25 % flat rate, infrastructure-knowledge index of at least 40
points, alta-baixa connections, RAM carve-out of n.º 2, one-year exception of n.º 3), 99 (extra eligible expenses in
the water sector: six-month tests, 25 % cap on restoring access, house connections not charged to users),
114 (heritage / tourism typologies; n.os 2-4: public initiative, three-year cap with degressive intensity, tourism
strategy and EC mapping), 121 (urban regeneration typologies: building age 30 years or conservation level ≤ 2;
public space tied to rehabilitation ongoing or finished at most 5 years ago).
Triaged: none.

## Modelling choices and readings
* Rates are milli-percent (`Rate`, 1 % = 1000); money is `Cents`.
* Judgement calls (conformity with strategic documents, structural nature, tourism potential, …) are `Bool` inputs.
* 72 n.º 1 c): an opinion is requested on a date; the period is 10 calendar days ("dias seguidos"), the request day
  excluded. An opinion issued within the period counts for its content; with no opinion by the end of the period
  the conditions are "consideram cumpridos". An opinion issued after the period is read as not displacing the tacit
  approval (the text does not say; reading noted).
* 82: an operation is located in the Continente (n.º 2.1) or the RAM (n.º 2.2); the generic subalíneas are counted
  per domain (`itemCount`) and only those with an operative condition get their own constructor.
* Six-month periods (92 c), 99 a)) run from the start of tests; month addition clamps the day to the month's end.
* "Um ano a contar da data de aprovação" (91 n.º 2, 98 n.º 3): same day and month one year later, compared by key.
* 98 n.º 1 a) and 91 n.º 1 a) are not hard conditions: absence of the accounting system only switches the net
  revenue to the flat rate (20 % waste, 25 % water).

## Notes (not findings)
* 98 n.º 3 also waives a), which is not a hard condition anyway (`elegivel98_independente_de_a`); harmless.
* 98 n.º 1 d) ends with a comma instead of a semicolon; DB/drafting slip.
* 82 n.º 2.1 e) ii) DB text reads «Making Cities Resilienf»; typo, 2.2 e) ii) has «Resilient».
* 92 b) has no cap on restoring access; 99 b) caps it at 25 % of the works. Different sectors, so not a conflict.
* 82 n.º 3 relies on Portaria 174/2009 and n.º 4 on Resolução 280/2016 for the minimum device; that minimum is an
  input here (not read).

## Findings
* 82 n.º 2.1 a) iv) and 2.2 a) iii) (depends on the reading): operational buildings are eligible
  only «em zonas de muito alta e de média perigosidade a incêndios florestais».
  - If the two classes are the only ones covered, zones of 'alta' hazard (a class between the two,
    cf. DL 64/2017 art. 3 n.º 2 a)) are excluded while lower-hazard 'média' zones are covered
    (`tipologia82`, `edificio_alta_excluido_media_incluida`).
  - If the words mean the range from média to muito alta, 'alta' is inside it and the defect
    disappears. No definition encodes that second reading. For 2.1, art. 84 n.º 11 refers to an
    official list of parishes («lista de freguesias oficial correspondente a esta classificação»),
    which is not in the DB; if that list had no 'alta' class, there would be nothing left out
    either.

## Left out
The general criteria of art. 5 and art. 7 of the regulation and art. 13 / 19 of DL 159/2014 (inputs); the content of
the strategic documents, the ERSAR tariff requirements and the EC mapping (inputs); the art. 70 and 95 typologies
cited by 72 n.º 2 and 99 e) (not in this batch).
-/

namespace Law.Acts.Portaria_238_2016.P014

open Law

/-! ## Helpers -/

/-- `k` months later, day clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day and month one year later. -/
def addOneYear (t : Date) : Date := { t with y := t.y + 1 }

/-- `a ≤ b` on dates. -/
def dle (a b : Date) : Bool := a.key ≤ b.key

/-! ## Art. 72 — nature conservation -/

/-- An opinion requested from a body: the request date and, if issued, the issue date and whether favourable. -/
structure Parecer where
  pedido : Date
  emitido : Option (Date × Bool)

/-- Source: Portaria 238/2016 [anexo] art. 72 n.º 1 c) (vigor 1900-01-01). Opinions are issued within 10 calendar
days ("dias seguidos") of the request. -/
def prazoParecerDias : Nat := 10

/-- Source: Portaria 238/2016 [anexo] art. 72 n.º 1 c) (vigor 1900-01-01). Whether the opinion counts as favourable
on `hoje`: an in-time opinion counts for its content; silence past the 10-day period means the conditions «se
consideram cumpridos». `none` means still pending. -/
def parecerFavoravel (p : Parecer) (hoje : Date) : Option Bool :=
  let fim := p.pedido.addDays prazoParecerDias
  match p.emitido with
  | some (d, fav) =>
      if dle d fim then (if dle d hoje then some fav else if dle hoje fim then none else some true)
      else if dle hoje fim then none else some true
  | none => if dle hoje fim then none else some true

/-- Facts about a nature-conservation operation relevant to art. 72. -/
structure Op72 where
  geraisArt5 : Bool          -- general criteria of art. 5 of the regulation (input)
  conformeEstrategia : Bool  -- n.º 1 a)
  cumpreAmbiente : Bool      -- n.º 1 b)
  promovidaOuParceriaICNF : Bool
  exclusivamenteAguasMarinhas : Bool -- as defined in DL 108/2010 art. 2 n.º 2 (input)
  parecerICNF : Option Parecer
  parecerDGRM : Option Parecer
  -- n.º 2: typology a) of art. 70 or iii) of b) of art. 70, and their conditions
  tipologia70a : Bool
  naturezaEstruturalNaoRecorrente : Bool
  monitorizacaoEManutencaoIdentificadas : Bool -- "quando aplicável" folded in
  tipologia70biii : Bool
  naoRecorrente : Bool

/-- Source: Portaria 238/2016 [anexo] art. 72 n.º 1 c) (vigor 1900-01-01). An opinion that is required must exist
and count as favourable. -/
def parecerOk (exigido : Bool) (p : Option Parecer) (hoje : Date) : Bool :=
  !exigido || match p with
    | some q => parecerFavoravel q hoje == some true
    | none => false

/-- Source: Portaria 238/2016 [anexo] art. 72 n.º 1 (vigor 1900-01-01). Source: Portaria 238/2016 [anexo] art. 72
n.º 2 (vigor 1900-01-01). Specific eligibility: a), b), ICNF opinion unless ICNF promotes or partners, DGRM
opinion for operations exclusively in marine waters, and the n.º 2 conditions by typology. -/
def elegivel72 (o : Op72) (hoje : Date) : Bool :=
  o.geraisArt5 && o.conformeEstrategia && o.cumpreAmbiente &&
  parecerOk (!o.promovidaOuParceriaICNF) o.parecerICNF hoje &&
  parecerOk (!o.promovidaOuParceriaICNF && o.exclusivamenteAguasMarinhas) o.parecerDGRM hoje &&
  (!o.tipologia70a || (o.naturezaEstruturalNaoRecorrente && o.monitorizacaoEManutencaoIdentificadas)) &&
  (!o.tipologia70biii || (o.naoRecorrente && o.monitorizacaoEManutencaoIdentificadas))

/-- Source: Portaria 238/2016 [anexo] art. 72 n.º 2 a) (vigor 1900-01-01). Maintenance and current-management
expenses of art. 70 a) and b) iii) operations are not eligible under this regulation. -/
def despesaManutencaoElegivel72 : Bool := false

/-- Silence: after the 10-day period an unanswered request counts as favourable. -/
theorem silencio_vale_favoravel (pedido hoje : Date)
    (h : dle hoje (pedido.addDays prazoParecerDias) = false) :
    parecerFavoravel ⟨pedido, none⟩ hoje = some true := by
  simp [parecerFavoravel, h]

/-- An unfavourable opinion issued within the period is decisive. -/
theorem desfavoravel_no_prazo (pedido d hoje : Date)
    (h1 : dle d (pedido.addDays prazoParecerDias) = true) (h2 : dle d hoje = true) :
    parecerFavoravel ⟨pedido, some (d, false)⟩ hoje = some false := by
  simp [parecerFavoravel, h1, h2]

/-! ## Art. 82 — climate adaptation and risk management typologies -/

/-- Location of a n.º 2 operation. -/
inductive Regiao where
  | continente | madeira
  deriving DecidableEq, Repr

/-- Priority intervention domains a)–e) of n.º 2.1 and 2.2. -/
inductive Dominio where
  | incendios | cheias | emergencia | planeamento | inovacao
  deriving DecidableEq, Repr

/-- Source: Portaria 238/2016 [anexo] art. 82 n.º 2 (vigor 1900-01-01). Number of subalíneas per region and domain
(2.1: 5, 4, 4, 5, 5; 2.2: 4, 4, 2, 5, 3). -/
def itemCount : Regiao → Dominio → Nat
  | .continente, .incendios => 5 | .continente, .cheias => 4 | .continente, .emergencia => 4
  | .continente, .planeamento => 5 | .continente, .inovacao => 5
  | .madeira, .incendios => 4 | .madeira, .cheias => 4 | .madeira, .emergencia => 2
  | .madeira, .planeamento => 5 | .madeira, .inovacao => 3

/-- Source: DL 64/2017 [corpo] art. 3 n.º 2 a) (vigor 2023-11-18). Hazard classes 'alta' and 'muito alta' are
distinct; 'média' is named in Portaria 238/2016 art. 82; all lower classes are `outra`. -/
inductive Perigosidade where
  | muitoAlta | alta | media | outra
  deriving DecidableEq, Repr

/-- Operations of art. 82 with an operative condition; the rest are `generica r d i` (subalínea `i`, 1-based). -/
inductive Op82 where
  /-- n.º 1 a)–j): adaptation typologies (index 1..10). -/
  | adaptacao (i : Nat)
  /-- 2.1 a) i): heavy amphibious aircraft, number acquired. -/
  | aeronaves (n : Nat)
  /-- 2.1 a) iv) / 2.2 a) iii): operational buildings. -/
  | edificio (r : Regiao) (zona : Perigosidade) (soBeneficiacao jaCofinanciada : Bool)
  /-- 2.1 a) v) / 2.2 a) iv): forest defence networks. -/
  | redeDFCI (r : Regiao) (terrenoPrivado : Bool)
  /-- 2.1 a) iii) / 2.2 a) ii) with n.os 3-4: vehicles. -/
  | veiculos (r : Regiao) (mantemDispositivoMinimo : Bool)
  /-- 2.1 c) i): national emergency reserve, capacity in displaced persons. -/
  | reservaEmergencia (desalojados : Nat)
  | generica (r : Regiao) (d : Dominio) (i : Nat)

/-- Source: Portaria 238/2016 [anexo] art. 82 n.º 2 2.1 c) i) (vigor 1900-01-01). Minimum universe of displaced
persons the emergency reserve must assist. -/
def minDesalojados : Nat := 10000

/-- Source: Portaria 238/2016 [anexo] art. 82 n.º 1 (vigor 1900-01-01). Source: Portaria 238/2016 [anexo] art. 82
n.º 2 (vigor 1900-01-01). Source: Portaria 238/2016 [anexo] art. 82 n.º 3 (vigor 1900-01-01). Source: Portaria
238/2016 [anexo] art. 82 n.º 4 (vigor 1900-01-01). Whether an operation falls in an admitted typology. -/
def tipologia82 : Op82 → Bool
  | .adaptacao i => 1 ≤ i && i ≤ 10
  | .aeronaves n => 1 ≤ n && n ≤ 2                        -- Continente only, «duas aeronaves»
  | .edificio _ z benef cof => (z == .muitoAlta || z == .media) && !benef && !cof
  | .redeDFCI _ priv => !priv
  | .veiculos _ mantem => mantem                          -- n.os 3-4 (replacement of damaged vehicles included)
  | .reservaEmergencia k => minDesalojados ≤ k
  | .generica r d i => 1 ≤ i && i ≤ itemCount r d

/-- Finding (depends on the reading): if only the two named classes are covered, 'alta' zones are
excluded while 'média' ones are admitted, in both regions. If the words mean the range from média to
muito alta, the defect disappears. -/
theorem edificio_alta_excluido_media_incluida (r : Regiao) :
    tipologia82 (.edificio r .alta false false) = false ∧
    tipologia82 (.edificio r .media false false) = true ∧
    tipologia82 (.edificio r .muitoAlta false false) = true := by
  cases r <;> decide

/-- The RAM list has fewer items in every domain except floods and planning; never more. -/
theorem madeira_nunca_mais (d : Dominio) : itemCount .madeira d ≤ itemCount .continente d := by
  cases d <;> decide

/-! ## Art. 91 / 98 — eligibility of waste and water beneficiaries -/

/-- How net revenue is determined. -/
inductive ReceitaLiquida where
  | estudo
  | forfetaria (r : Rate)
  deriving DecidableEq, Repr

/-- Source: Portaria 238/2016 [anexo] art. 91 n.º 1 a) (vigor 1900-01-01). With a separate accounting system the
net revenue follows the study; otherwise the 20 % flat rate (waste sector). -/
def receitaLiquida91 (temContabilidade : Bool) : ReceitaLiquida :=
  if temContabilidade then .estudo else .forfetaria 20000

/-- Source: Portaria 238/2016 [anexo] art. 98 n.º 1 a) (vigor 1900-01-01). Same, 25 % flat rate (water sector). -/
def receitaLiquida98 (temContabilidade : Bool) : ReceitaLiquida :=
  if temContabilidade then .estudo else .forfetaria 25000

/-- Exceptional case of 91 n.º 2 / 98 n.º 3: resolving EU non-compliance, with a commitment, and the date by which
compliance is evidenced (if at all). -/
structure Excecao where
  incumprimentoComunitario : Bool
  compromisso : Bool
  aprovacao : Date
  evidenciado : Option Date

/-- Source: Portaria 238/2016 [anexo] art. 91 n.º 2 (vigor 1900-01-01). Source: Portaria 238/2016 [anexo] art. 98
n.º 3 (vigor 1900-01-01). The exception applies, and on `hoje` is still honoured: evidence within one year of
approval, or the year not yet over. -/
def excecaoOk (e : Excecao) (hoje : Date) : Bool :=
  e.incumprimentoComunitario && e.compromisso &&
  match e.evidenciado with
  | some d => dle d (addOneYear e.aprovacao)
  | none => dle hoje (addOneYear e.aprovacao)

/-- Source: Portaria 238/2016 [anexo] art. 91 n.º 1 (vigor 1900-01-01). Source: Portaria 238/2016 [anexo] art. 91
n.º 2 (vigor 1900-01-01). Waste beneficiary: general criteria; b) tariff/cost recovery and c) no final-judgment
debts (or payment plan), both waivable under n.º 2. a) only selects the net-revenue method. -/
def elegivel91 (gerais b cSemDividas cPlano : Bool) (exc : Option Excecao) (hoje : Date) : Bool :=
  gerais && ((b && (cSemDividas || cPlano)) ||
    match exc with | some e => excecaoOk e hoje | none => false)

/-- Source: Portaria 238/2016 [anexo] art. 98 n.º 1 b) (vigor 1900-01-01). Minimum ERSAR infrastructure-knowledge
index. -/
def indiceMinimo : Nat := 40

/-- Facts on a water/sanitation beneficiary. -/
structure Benef98 where
  gerais : Bool
  madeira : Bool
  temContabilidade : Bool
  indice : Nat
  operacaoAumentaIndice : Bool
  dadosDisponibilizados : Bool   -- c)
  tarifario : Bool               -- d)
  semDividas : Bool              -- e)
  planoPagamentos : Bool         -- e)
  geridaSoAltaOuBaixa : Bool     -- f) applies
  ligacoesOperacionais : Bool
  candidaturaResolveLigacoes : Bool
  ausenciaNaoImputavel : Bool

/-- Source: Portaria 238/2016 [anexo] art. 98 n.º 1 (vigor 1900-01-01). Source: Portaria 238/2016 [anexo] art. 98
n.º 2 (vigor 1900-01-01). Conditions b)–e) (b)–d) waived in the RAM) and f). -/
def criterios98 (x : Benef98) : Bool × Bool :=
  let b := decide (indiceMinimo ≤ x.indice) || x.operacaoAumentaIndice
  let bd := x.madeira || (b && x.dadosDisponibilizados && x.tarifario)
  let e := x.semDividas || x.planoPagamentos
  let f := !x.geridaSoAltaOuBaixa || x.ligacoesOperacionais || x.candidaturaResolveLigacoes ||
    x.ausenciaNaoImputavel
  (bd && e, f)

/-- Source: Portaria 238/2016 [anexo] art. 98 n.º 3 (vigor 1900-01-01). Eligibility: f) always; a)–e) or the
exceptional one-year commitment. -/
def elegivel98 (x : Benef98) (exc : Option Excecao) (hoje : Date) : Bool :=
  let (ae, f) := criterios98 x
  x.gerais && f && (ae || match exc with | some e => excecaoOk e hoje | none => false)

/-- An index of 39 fails b) unless the operation raises the index or the beneficiary is in the RAM. -/
theorem indice_39_falha (x : Benef98) (h : x.indice = 39) (hm : x.madeira = false)
    (ha : x.operacaoAumentaIndice = false) : (criterios98 x).1 = false := by
  simp [criterios98, h, hm, ha, indiceMinimo]

/-- 98 n.º 1 a) is not a hard condition: eligibility does not depend on the accounting system. -/
theorem elegivel98_independente_de_a (x : Benef98) (exc : Option Excecao) (hoje : Date) :
    elegivel98 { x with temContabilidade := true } exc hoje =
    elegivel98 { x with temContabilidade := false } exc hoje := rfl

/-- The water flat rate exceeds the waste one by 5 points. -/
theorem forfetaria_agua_vs_residuos :
    receitaLiquida98 false = .forfetaria 25000 ∧ receitaLiquida91 false = .forfetaria 20000 := ⟨rfl, rfl⟩

/-! ## Art. 92 / 99 — extra eligible expenses -/

/-- Source: Portaria 238/2016 [anexo] art. 92 c) (vigor 1900-01-01). Source: Portaria 238/2016 [anexo] art. 99 a)
(vigor 1900-01-01). Maximum test period in months. -/
def mesesTestes : Nat := 6

/-- Source: Portaria 238/2016 [anexo] art. 92 c) (vigor 1900-01-01). Waste sector: test expenses are eligible only
within six months of the start of tests and if not charged to users. -/
def testeElegivel92 (inicio despesa : Date) (cobradoUtentes : Bool) : Bool :=
  !cobradoUtentes && dle inicio despesa && dle despesa (addMonths inicio mesesTestes)

/-- Source: Portaria 238/2016 [anexo] art. 99 a) (vigor 1900-01-01). Water sector: start-up and tests are eligible
if the service is not charged, until environmental licensing is met, but never beyond six months. -/
def testeElegivel99 (inicio despesa : Date) (licenciamento : Option Date) (cobrado : Bool) : Bool :=
  !cobrado && dle inicio despesa && dle despesa (addMonths inicio mesesTestes) &&
  match licenciamento with | some l => dle despesa l | none => true

/-- The water rule is never more generous than the waste rule. -/
theorem teste99_implica_92 (i d : Date) (l : Option Date) (c : Bool)
    (h : testeElegivel99 i d l c = true) : testeElegivel92 i d c = true := by
  simp only [testeElegivel99, testeElegivel92, Bool.and_eq_true] at h ⊢
  exact h.1

/-- Source: Portaria 238/2016 [anexo] art. 99 b) (vigor 1900-01-01). Restoring access and services: eligible up to
25 % of the total eligible value of the water and sanitation works. -/
def restabelecimentoElegivel99 (custo totalEmpreitadas : Cents) : Cents :=
  min custo (totalEmpreitadas * 25000 / 100000)

/-- Source: Portaria 238/2016 [anexo] art. 99 d) (vigor 1900-01-01). House connections are eligible only if not a
charge on users. -/
def ramaisElegiveis (encargoUtentes : Bool) : Bool := !encargoUtentes

theorem restabelecimento_teto (c t : Cents) (ht : 0 ≤ t) :
    restabelecimentoElegivel99 c t ≤ t := by
  unfold restabelecimentoElegivel99
  unfold Cents at *
  have : t * 25000 / 100000 ≤ t := by omega
  omega

/-! ## Art. 114 — heritage, nature and tourism -/

/-- Source: Portaria 238/2016 [anexo] art. 114 n.º 3 (vigor 1900-01-01). Maximum years of support for continued
cultural programming or events. -/
def anosMaxContinuado : Nat := 3

/-- Source: Portaria 238/2016 [anexo] art. 114 n.º 2 (vigor 1900-01-01). Cultural programming and events: public
initiative or protocol with a public entity, tourism-flow potential and fit in a tourism promotion strategy. -/
def eventoApoiavel (entidadePublica protocolada potencial estrategia : Bool) : Bool :=
  (entidadePublica || protocolada) && potencial && estrategia

/-- Source: Portaria 238/2016 [anexo] art. 114 n.º 3 (vigor 1900-01-01). Support by edition year (1-based) and
funding intensity per year: the launch is always supportable; continued editions up to year 3 and with strictly
decreasing intensity. -/
def apoioContinuadoOk (intensidades : List Rate) : Bool :=
  intensidades.length ≤ anosMaxContinuado &&
  (intensidades.zip intensidades.tail).all (fun (a, b) => decide (b < a))

/-- Source: Portaria 238/2016 [anexo] art. 114 n.º 4 (vigor 1900-01-01). Cultural heritage operations need a
tourism-strategy fit; new or expanded cultural infrastructure also needs the EC-approved mapping. -/
def patrimonioCulturalOk (estrategia infraestrutura mapeamento : Bool) : Bool :=
  estrategia && (!infraestrutura || mapeamento)

theorem quarto_ano_nao (a b c d : Rate) : apoioContinuadoOk [a, b, c, d] = false := by
  simp [apoioContinuadoOk, anosMaxContinuado]

/-! ## Art. 121 — urban regeneration -/

/-- Source: Portaria 238/2016 [anexo] art. 121 n.º 1 a) (vigor 1900-01-01). Integral building rehabilitation:
age at least 30 years, or a conservation level of at most 2 (DL 266-B/2012 method, input). -/
def edificioElegivel121 (idade : Nat) (nivelConservacao : Nat) : Bool :=
  30 ≤ idade || nivelConservacao ≤ 2

/-- Source: Portaria 238/2016 [anexo] art. 121 n.º 1 b) (vigor 1900-01-01). Public space: tied to rehabilitation
of the surrounding buildings ongoing, or completed 5 years ago or less. `anosDesdeConclusao = none` means ongoing. -/
def espacoPublicoElegivel121 (associada : Bool) (anosDesdeConclusao : Option Nat) : Bool :=
  associada && match anosDesdeConclusao with | none => true | some k => k ≤ 5

/-- Urban regeneration typologies of art. 121 n.º 1 a)–d) and n.º 2. -/
inductive Op121 where
  | edificio (idade nivel : Nat)
  | espacoPublico (associada : Bool) (anos : Option Nat)
  | industrialAbandonado (usoDeAouB : Bool)
  | animacao (relacionadaComAC : Bool)
  | arRuido

/-- Source: Portaria 238/2016 [anexo] art. 121 n.º 1 (vigor 1900-01-01). Source: Portaria 238/2016 [anexo] art. 121
n.º 2 (vigor 1900-01-01). All typologies must fit an urban regeneration action plan; c) reconversion only to the
uses of a)/b); d) only if directly related to a)–c); n.º 2 air-quality and noise studies are also eligible. -/
def elegivel121 (planoRegeneracao : Bool) : Op121 → Bool
  | .edificio i n => planoRegeneracao && edificioElegivel121 i n
  | .espacoPublico a k => planoRegeneracao && espacoPublicoElegivel121 a k
  | .industrialAbandonado u => planoRegeneracao && u
  | .animacao r => planoRegeneracao && r
  | .arRuido => true

/-- A building in good condition (level 3+) becomes eligible on its 30th birthday: a cliff. -/
theorem edificio_cliff_30 : edificioElegivel121 29 3 = false ∧ edificioElegivel121 30 3 = true := by decide

end Law.Acts.Portaria_238_2016.P014
