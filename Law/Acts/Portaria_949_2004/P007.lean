import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 949/2004 (Regulamento da medida AGRO n.º 2, transformação e comercialização de produtos agrícolas), part 7

## Articles formalized
[decreto] 5 (project types 1/2/3 and scope), 6 (beneficiary access: AF ≥ 0,2 and CI ≥ 1 pre/post, the n.º 3
regime for new activities and sole traders without organised accounts, no joint applications), 7 (project access:
start after application, € 50 000 type-1 minimum, strategic diagnosis ≤ 120 days old, ≤ 50 % from one producer,
Ie/(Ie+C) ≥ 0,6, TIR ≥ REFI + 2, valia global ≥ 30 %, the n.º 2/4/6 exemptions), 8 (aid rates, environmental
component, Lisboa e Vale do Tejo reduction, 70/30 split with € 1 750 000 / € 3 750 000 caps, type-3 cap, premium
conversion, 5/7-year repayment with 2-year grace counted from payment), 11 (who receives applications; 15-day
forwarding of type-3 files), 15 (30-day contract deadline, licensing precondition), 16 (6/10-year bar on leasing,
selling or encumbering; report 2 years after full receipt), 17 (6/24-month start/completion), 18 (25 % threshold for
the first instalment, last instalment ≥ 20 %, reimbursable part after the non-reimbursable one, pro-rata adjustment,
last-payment licences, 27-month / extension + 3-month balance claim), 19 (priority activities: ≥ 75 % of sales in the
listed products). Triaged: none.

## Modelling choices and readings
* Money in cents, rates in milli-percent (1 % = 1000). Ratios are compared by cross-multiplication (exact).
  Percentages of money are floored to the cent (the text does not say how to round).
* Art. 5: a project in the contractual regime of DL 203/2003 is type 3 first; otherwise ≤ € 250 000 eligible is type 1,
  and > € 250 000 eligible with total < € 25 M is type 2. Membership of the contractual regime is an input, bounded
  by the DL 203/2003 art. 1 n.º 2 notion of "grande projecto" (defined locally with its own Source line).
* Art. 6 n.º 3: the exempt beneficiaries must show own equity ≥ 20 % of the total investment cost and CI post ≥ 1;
  for them the pre-project balance plays no role. n.º 2 (more recent certified balance) only changes which balance is
  the "pre" input.
* Art. 7 c): "início após a data de apresentação" is strict (oldest invoice date > application date).
  n.º 3: the 120 days are calendar days counted back from the application date. 7 j): "spread de 2%" read as
  2 percentage points over REFI.
* Art. 8 n.º 1 b): "majorada em, no máximo, mais 20%" read as up to 20 percentage points (25 % → 45 %); the
  alternative (20 % of 25 %) is `majoracaoRelativa` and `majoracao_leituras_diferem` shows the gap.
* Art. 8 n.º 2: 45 % applies to the environmental eligible expenses up to € 250 000; any environmental excess is read
  as taking the project's ordinary rate. Type 3 has no environmental component (n.º 2 names types 1 and 2).
* Art. 8 n.º 4 b): reading B (primary): cap the total at € 3 750 000, then the non-reimbursable part is 70 % capped at
  € 1 750 000, the rest reimbursable. Reading A (strict 70/30 proportion) is `splitA`; `splitA_teto_total_morto`
  shows that under A the € 3 750 000 cap can never bind (total ≤ € 2 500 000), and `split_leituras_diferem` the gap.
  This is why B is taken; it is a note, not a finding.
* Art. 8 n.º 4 c): "o limite referido na alínea anterior" read as the € 3 750 000 total cap.
* Art. 8 n.º 5: "10 pontos percentuais do incentivo reembolsável" read as 10 points of the aid moving from the
  reimbursable to the non-reimbursable part (70/30 → 80/20), still capped at € 1 750 000.
* Art. 8 n.ºs 6, 7, 9: last repayment ≤ payment date + 60 (or, if the n.º 7 request is granted, 84) months; grace ≤ 24
  months. Month arithmetic uses `Law.Prazos.addMonths` (corresponding day, clamped to month end).
* Art. 11 n.º 3, 15 n.º 1: day periods are counted as calendar days from the day after the trigger (the article
  does not say otherwise; no other counting rule was read for this batch).
* Art. 16 c): equipment 6 years, installations 10 years, from acquisition / end of works.
* Art. 18 n.º 3: before the last instalment at most 80 % of the aid may be paid, and payments follow realisation
  pro rata. n.º 5: aid × final / approved eligible investment.
* Art. 19: the share of sales of the listed products must be ≥ 75 % of the unit's sales.
* Judgement elements (market outlet, technical capacity, adequate staff, viability, "casos excepcionais e devidamente
  justificados", guarantees) are `Bool` inputs.

## Notes (not findings)
* `saldo_vs_conclusao_29fev`: the 27-month balance deadline of 18 n.º 7 is the 24-month completion deadline of 17 n.º 1
  plus 3 months for ordinary dates, but for a contract signed on 29 February the two counts differ by one day.
* Art. 8 n.º 1 b)/c) refer to annexes III and IV (valia global, uplift criteria): they enter as inputs.

## Findings
* `tipo_lacuna_25M`: depends on the reading. Art. 5 n.º 2 b) requires for type 2 «um investimento
  total inferior a 25 milhões de euros», and c) defines type 3 as the «projectos incluídos no regime
  contratual de investimento definido pelo Decreto-Lei n.º 203/2003, de 10 de Setembro». That decree
  is not in the DB, so the limits that `grandeProjeto` gives it could not be checked there.
  - If the regime only takes investments above € 25 M, or those of the large promoters of
    `grandeProjeto`, a project with eligible investment above € 250 000 and total investment of
    exactly € 25 000 000, by a smaller promoter, fits no type, and no aid rate of art. 8 applies to
    it.
  - If the regime also admits exactly € 25 M, or goes by another criterion, the project falls under
    type 3, which is not only for larger amounts (art. 8 n.º 4 c): «quando se trate de investimentos
    de valor inferior a (euro) 25000000»). No defect. No theorem encodes this reading.

## Left out
Annexes II–V (exclusions, valia global methodology, uplift criteria, premium objectives) — not in this batch; their
outputs are inputs here. Art. 3 exclusions enter only through C of 7 i).
-/

namespace Law.Acts.Portaria_949_2004.P007

open Law

/-- Euros to cents. -/
def eur (n : Int) : Cents := n * 100

/-- `r` milli-percent of `x` cents, floored to the cent. -/
def pct (x : Cents) (r : Rate) : Cents := x * r / 100000

/-! ## Art. 5 — project types -/

inductive Tipo | t1 | t2 | t3
  deriving DecidableEq, Repr

/-- Source: Portaria 949/2004 [decreto] art. 5 n.º 2 a) (vigor 1900-01-01). Type 1 ceiling: eligible ≤ € 250 000. -/
def tipo1MaxElegivel : Cents := eur 250000

/-- Source: Portaria 949/2004 [decreto] art. 5 n.º 2 b) (vigor 1900-01-01). Type 2: total investment < € 25 M. -/
def tipo2TotalLimite : Cents := eur 25000000

/-- Source: DL 203/2003 [decreto] art. 1 n.º 2 (vigor 2003-09-10). "Grande projecto de
investimento": value > € 25 M, or a firm with consolidated turnover > € 75 M, or a non-business
entity with budget > € 40 M. This act is not in the DB, so the limits are unchecked. -/
def grandeProjeto (valor faturacao orcamento : Cents) : Bool :=
  decide (valor > eur 25000000) || decide (faturacao > eur 75000000) || decide (orcamento > eur 40000000)

structure Projeto where
  invElegivel : Cents
  invTotal : Cents
  /-- included in the contractual regime of DL 203/2003 (art. 5 n.º 2 c)) -/
  regimeContratual : Bool

/-- Source: Portaria 949/2004 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Classification into types 1-3;
`none` when the project fits no type. -/
def classifica (p : Projeto) : Option Tipo :=
  if p.regimeContratual then some .t3
  else if p.invElegivel ≤ tipo1MaxElegivel then some .t1
  else if p.invTotal < tipo2TotalLimite then some .t2
  else none

/-- Source: Portaria 949/2004 [decreto] art. 5 n.ºs 1, 3 (vigor 1900-01-01). Scope: improvement of processing and
marketing pursuing the art. 1 objectives, and not a project eligible under the regional "Agricultura e
desenvolvimento rural" measure for quality-product or small local units. -/
def abrangido (p : Projeto) (visaObjetivosArt1 elegivelMedidaRegional : Bool) : Bool :=
  visaObjetivosArt1 && !elegivelMedidaRegional && (classifica p).isSome

/-- Finding that depends on the reading: total investment of exactly € 25 M, eligible > € 250 000,
promoter below the thresholds of `grandeProjeto`. If the regime of DL 203/2003 only takes what
`grandeProjeto` admits, the project is neither type 2 nor type 3. If it also admits exactly € 25 M,
there is no defect. -/
theorem tipo_lacuna_25M (el fat orc : Cents) (hel : el > tipo1MaxElegivel)
    (hf : fat ≤ eur 75000000) (ho : orc ≤ eur 40000000) :
    classifica ⟨el, eur 25000000, grandeProjeto (eur 25000000) fat orc⟩ = none := by
  have hg : grandeProjeto (eur 25000000) fat orc = false := by
    unfold grandeProjeto
    simp only [eur, Cents] at *
    simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not]
    omega
  rw [hg]
  unfold classifica tipo1MaxElegivel tipo2TotalLimite at *
  simp only [eur, Cents] at *
  simp only [Bool.false_eq_true, if_false]
  rw [if_neg (by omega), if_neg (by omega)]

/-- Just below, the same project is type 2. -/
theorem tipo2_abaixo_25M (el fat orc : Cents) (hel : el > tipo1MaxElegivel)
    (hf : fat ≤ eur 75000000) (ho : orc ≤ eur 40000000) :
    classifica ⟨el, eur 25000000 - 1, grandeProjeto (eur 25000000 - 1) fat orc⟩ = some .t2 := by
  have hg : grandeProjeto (eur 25000000 - 1) fat orc = false := by
    unfold grandeProjeto
    simp only [eur, Cents] at *
    simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not]
    omega
  rw [hg]
  unfold classifica tipo1MaxElegivel tipo2TotalLimite at *
  simp only [eur, Cents] at *
  simp only [Bool.false_eq_true, if_false]
  rw [if_neg (by omega), if_pos (by omega)]

/-! ## Art. 6 — beneficiary access -/

structure Balanco where
  capProprios : Cents
  ativoLiquidoTotal : Cents
  capPermanentes : Cents
  imobilizado : Cents

/-- Source: Portaria 949/2004 [decreto] art. 6 n.º 1 a) (vigor 1900-01-01). AF = equity / assets ≥ 0,2. -/
def afOk (b : Balanco) : Bool := decide (5 * b.capProprios ≥ b.ativoLiquidoTotal)

/-- Source: Portaria 949/2004 [decreto] art. 6 n.º 1 a) (vigor 1900-01-01). CI = permanent capital / fixed assets ≥ 1. -/
def ciOk (b : Balanco) : Bool := decide (b.capPermanentes ≥ b.imobilizado)

structure Beneficiario where
  /-- no activity carried on up to the application date -/
  semAtividade : Bool
  /-- empresário em nome individual without organised accounts -/
  enisSemContabilidade : Bool
  balPre : Balanco
  balPost : Balanco
  capPropriosNoInvestimento : Cents
  custoTotalInvestimento : Cents
  integraSuprimentos : Bool        -- b)
  capacidadeTecnicaGestao : Bool   -- c)
  recursosHumanos : Bool           -- d) (or commits to training)
  contabilidadePOC : Bool          -- e) (or by contract signature)
  sistemasControlo : Bool          -- f)
  cadastro : Bool                  -- g) "consoante o caso"
  semExclusao5Anos : Bool          -- h)
  normasAmbienteHigiene : Bool     -- i)
  setorFrutasHorticolas : Bool
  inscritoDGFCQA : Bool            -- j)
  projetosAnterioresConcluidos : Bool -- k)
  candidaturaConjunta : Bool       -- n.º 4

/-- Source: Portaria 949/2004 [decreto] art. 6 n.ºs 1 a), 3 (vigor 1900-01-01). Balanced financial situation:
AF ≥ 0,2 and CI ≥ 1 pre and post; for beneficiaries without prior activity or sole traders without organised accounts,
own equity ≥ 20 % of the total investment cost and CI post ≥ 1. -/
def situacaoEquilibrada (b : Beneficiario) : Bool :=
  if b.semAtividade || b.enisSemContabilidade then
    decide (5 * b.capPropriosNoInvestimento ≥ b.custoTotalInvestimento) && ciOk b.balPost
  else afOk b.balPre && afOk b.balPost && ciOk b.balPre && ciOk b.balPost

/-- Source: Portaria 949/2004 [decreto] art. 6 n.ºs 1, 4 (vigor 1900-01-01). All access conditions of the
beneficiary; j) only for fresh fruit and vegetables; joint applications are not admitted. -/
def beneficiarioElegivel (b : Beneficiario) : Bool :=
  situacaoEquilibrada b && b.integraSuprimentos && b.capacidadeTecnicaGestao && b.recursosHumanos &&
  b.contabilidadePOC && b.sistemasControlo && b.cadastro && b.semExclusao5Anos && b.normasAmbienteHigiene &&
  (!b.setorFrutasHorticolas || b.inscritoDGFCQA) && b.projetosAnterioresConcluidos && !b.candidaturaConjunta

/-- Under the n.º 3 regime the pre-project balance is irrelevant. -/
theorem isento_ignora_pre (b : Beneficiario) (p : Balanco)
    (h : (b.semAtividade || b.enisSemContabilidade) = true) :
    situacaoEquilibrada { b with balPre := p } = situacaoEquilibrada b := by
  simp [situacaoEquilibrada, h]

/-- The n.º 3 regime is not a pure relaxation: a sole trader without accounts whose balances meet AF/CI everywhere
still fails if own equity covers less than 20 % of the investment. -/
def exIsento : Beneficiario where
  semAtividade := false
  enisSemContabilidade := true
  balPre := ⟨100, 100, 100, 100⟩
  balPost := ⟨100, 100, 100, 100⟩
  capPropriosNoInvestimento := 19
  custoTotalInvestimento := 100
  integraSuprimentos := true
  capacidadeTecnicaGestao := true
  recursosHumanos := true
  contabilidadePOC := true
  sistemasControlo := true
  cadastro := true
  semExclusao5Anos := true
  normasAmbienteHigiene := true
  setorFrutasHorticolas := false
  inscritoDGFCQA := false
  projetosAnterioresConcluidos := true
  candidaturaConjunta := false

theorem isento_pode_falhar :
    situacaoEquilibrada exIsento = false ∧ afOk exIsento.balPre ∧ afOk exIsento.balPost ∧
    ciOk exIsento.balPre ∧ ciOk exIsento.balPost := by
  decide

/-! ## Art. 7 — project access -/

/-- Source: Portaria 949/2004 [decreto] art. 7 n.º 1 d) (vigor 1900-01-01). Type 1 minimum in eligible fixed assets. -/
def tipo1MinAtivosFixos : Cents := eur 50000

/-- Source: Portaria 949/2004 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Maximum age of the strategic diagnosis. -/
def diagnosticoIdadeMax : Nat := 120

/-- Source: Portaria 949/2004 [decreto] art. 7 n.º 1 i) (vigor 1900-01-01). Ie / (Ie + C) ≥ 0,6. -/
def racioOk (ie c : Cents) : Bool := decide (10 * ie ≥ 6 * (ie + c))

/-- Source: Portaria 949/2004 [decreto] art. 7 n.º 1 j) (vigor 1900-01-01). TIR ≥ REFI at application + 2 points. -/
def tirOk (tir refi : Rate) : Bool := decide (tir ≥ refi + 2000)

/-- Source: Portaria 949/2004 [decreto] art. 7 n.º 1 k) (vigor 1900-01-01). Valia global ≥ 30 % (types 2 and 3). -/
def valiaOk (valia : Rate) : Bool := decide (valia ≥ 30000)

structure ProjetoAcesso where
  tipo : Tipo
  escoamento : Bool                 -- a)
  melhoriaProducaoBase : Bool       -- b)
  dataCandidatura : Date
  dataFaturaMaisAntiga : Date       -- c) start date
  inicioComunicado : Bool           -- c) prior notice to IFADAP
  invAtivosFixosElegiveis : Cents   -- d)
  temDiagnostico : Bool             -- e)
  dataDiagnostico : Date            -- n.º 3
  soAmbHigieneNormalizacao : Bool   -- n.º 2: fixed assets exclusively environmental / hygiene / grading
  licenciamentoOk : Bool            -- f)
  comercialDL370 : Bool             -- g)
  parecerFavoravel : Bool           -- g)
  maiorProdutor : Cents             -- h) supply from the largest single producer
  totalMateriasPrimas : Cents       -- h)
  isencaoVitivinicultor : Bool      -- n.º 4
  ie : Cents                        -- i)
  c : Cents                         -- i)
  tir : Rate                        -- j)
  refi : Rate                       -- j)
  valia : Rate                      -- k), n.º 7 (anexo III)
  viavelTecnica : Bool              -- l)
  viavelEconFin : Bool              -- l)
  soAmbiental : Bool                -- n.º 6: only environmental investments

/-- Source: Portaria 949/2004 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Diagnosis concluded no more than 120 days
before the application. -/
def diagnosticoRecente (dDiag dCand : Date) : Bool :=
  decide (dDiag ≤ dCand) && decide (dCand.toDays - dDiag.toDays ≤ diagnosticoIdadeMax)

/-- Source: Portaria 949/2004 [decreto] art. 7 n.ºs 1-6 (vigor 1900-01-01). All project access conditions, with the
exemptions of n.º 2 (diagnosis), n.º 4 (single-producer limit) and n.º 6 (environmental-only projects: d, j, k and
economic/financial viability); n.º 5: failing i) excludes the whole project. -/
def projetoElegivel (p : ProjetoAcesso) : Bool :=
  p.escoamento && p.melhoriaProducaoBase &&
  decide (p.dataCandidatura < p.dataFaturaMaisAntiga) && p.inicioComunicado &&
  (p.soAmbiental || p.tipo != .t1 || decide (p.invAtivosFixosElegiveis ≥ tipo1MinAtivosFixos)) &&
  (p.tipo == .t1 || p.soAmbHigieneNormalizacao ||
    (p.temDiagnostico && diagnosticoRecente p.dataDiagnostico p.dataCandidatura)) &&
  p.licenciamentoOk && (!p.comercialDL370 || p.parecerFavoravel) &&
  (p.isencaoVitivinicultor || decide (2 * p.maiorProdutor ≤ p.totalMateriasPrimas)) &&
  racioOk p.ie p.c &&
  (p.soAmbiental || tirOk p.tir p.refi) &&
  (p.soAmbiental || p.tipo == .t1 || valiaOk p.valia) &&
  p.viavelTecnica && (p.soAmbiental || p.viavelEconFin)

/-- 7 i) in plain terms: excluded (non-eligible) spending may be at most two thirds of the eligible investment. -/
theorem racio_dois_tercos (ie c : Int) : racioOk ie c = decide (3 * c ≤ 2 * ie) := by
  unfold racioOk
  simp only [Cents] at *
  by_cases h : 3 * c ≤ 2 * ie
  · have : 10 * ie ≥ 6 * (ie + c) := by omega
    simp [h, this]
  · have : ¬ 10 * ie ≥ 6 * (ie + c) := by omega
    simp [h, this]

/-- n.º 5: failing the ratio excludes the project whatever else it satisfies. -/
theorem racio_exclui (p : ProjetoAcesso) (h : racioOk p.ie p.c = false) : projetoElegivel p = false := by
  simp [projetoElegivel, h]

/-! ## Art. 8 — aid values and form -/

/-- Source: Portaria 949/2004 [decreto] art. 8 n.ºs 1, 3 (vigor 2013-03-20). Ordinary aid rate: type 1 30 % (one-off
actions) / 45 % (new units); type 2 25 % + uplift of up to 20 points (anexo IV, input); type 3 the negotiated rate,
at most 25 %; all minus 5 points in Lisboa e Vale do Tejo. -/
def taxaBase (t : Tipo) (novaUnidade : Bool) (majoracao taxaNegociada : Rate) (lvt : Bool) : Rate :=
  let r : Rate := match t with
    | .t1 => if novaUnidade then 45000 else 30000
    | .t2 => 25000 + min (max majoracao 0) 20000
    | .t3 => min (max taxaNegociada 0) 25000
  r - (if lvt then 5000 else 0)

/-- Alternative reading of 8 n.º 1 b): the uplift is at most 20 % *of* the 25 % rate (i.e. 5 points). -/
def taxaTipo2Relativa (majoracao : Rate) : Rate := 25000 + min (max majoracao 0) 5000

theorem majoracao_leituras_diferem : taxaBase .t2 false 20000 0 false = 45000 ∧ taxaTipo2Relativa 20000 = 30000 := by
  decide

/-- Source: Portaria 949/2004 [decreto] art. 8 n.ºs 2, 3 (vigor 2013-03-20). Environmental component of types 1 and
2: 45 % (40 % in Lisboa e Vale do Tejo) on at most € 250 000 of eligible expenses. -/
def taxaAmbiental (lvt : Bool) : Rate := 45000 - (if lvt then 5000 else 0)
def ambientalTeto : Cents := eur 250000

/-- Source: Portaria 949/2004 [decreto] art. 8 n.ºs 1-3 (vigor 2013-03-20). Aid amount: ordinary rate on the
non-environmental eligible expenses and on any environmental excess over € 250 000, 45 % (LVT 40 %) on the rest of
the environmental part; type 3 has no environmental component. -/
def ajuda (t : Tipo) (novaUnidade : Bool) (majoracao taxaNegociada : Rate) (lvt : Bool)
    (elegivel ambiental : Cents) : Cents :=
  let r := taxaBase t novaUnidade majoracao taxaNegociada lvt
  match t with
  | .t3 => pct elegivel r
  | _ =>
    let amb := min ambiental ambientalTeto
    pct (elegivel - amb) r + pct amb (taxaAmbiental lvt)

/-- The environmental rate is never below the ordinary rate of types 1 and 2 (equal for new type-1 units and for a
type-2 project with the full uplift), so the € 250 000 cap never makes the environmental part worse off. -/
theorem taxaAmbiental_ge_base (t : Tipo) (ht : t ≠ .t3) (nova lvt : Bool) (m n : Int) :
    taxaBase t nova m n lvt ≤ taxaAmbiental lvt := by
  have hm := Int.min_le_right (max m 0) 20000
  cases t
  · cases nova <;> cases lvt <;> simp [taxaBase, taxaAmbiental]
  · have h2 : (25000 : Int) + min (max m 0) 20000 ≤ 45000 := by omega
    cases lvt <;> simp only [taxaBase, taxaAmbiental, Bool.false_eq_true, if_true, if_false] <;>
      exact Int.sub_le_sub_right h2 _
  · exact absurd rfl ht

/-- Source: Portaria 949/2004 [decreto] art. 8 n.º 4 b), 5 (vigor 2013-03-20). Type 2 caps. -/
def nrTeto : Cents := eur 1750000
def totalTeto : Cents := eur 3750000

/-- Source: Portaria 949/2004 [decreto] art. 8 n.º 4 b), 5 (vigor 2013-03-20). Type 2 split, reading B: total capped
at € 3 750 000; non-reimbursable 70 % (80 % with the n.º 5 premium) capped at € 1 750 000; the rest reimbursable at
0 % interest. Returns (non-reimbursable, reimbursable). -/
def splitTipo2 (aid : Cents) (premio : Bool) : Cents × Cents :=
  let tot := min aid totalTeto
  let nr := min (pct tot (if premio then 80000 else 70000)) nrTeto
  (nr, tot - nr)

/-- Reading A of 8 n.º 4 b): strict 70/30 proportion, both caps respected. -/
def splitA (aid : Cents) : Cents × Cents :=
  let tot := min (min aid totalTeto) (nrTeto * 10 / 7)
  (pct tot 70000, tot - pct tot 70000)

theorem splitTipo2_tetos (aid : Int) (premio : Bool) :
    (splitTipo2 aid premio).1 ≤ nrTeto ∧ (splitTipo2 aid premio).1 + (splitTipo2 aid premio).2 ≤ totalTeto := by
  unfold splitTipo2
  simp only [Cents] at *
  constructor
  · exact Int.min_le_right _ _
  · have := Int.min_le_right aid totalTeto
    omega

/-- Under reading A the total never exceeds € 2 500 000, so the € 3 750 000 cap is dead. -/
theorem splitA_teto_total_morto (aid : Int) :
    (splitA aid).1 + (splitA aid).2 ≤ eur 2500000 := by
  unfold splitA nrTeto eur
  simp only [Cents] at *
  have := Int.min_le_right (min aid totalTeto) (1750000 * 100 * 10 / 7)
  omega

theorem split_leituras_diferem :
    splitTipo2 (eur 4000000) false = (eur 1750000, eur 2000000) ∧
    splitA (eur 4000000) = (eur 1750000, eur 750000) := by
  decide

/-- Source: Portaria 949/2004 [decreto] art. 8 n.º 4 c) (vigor 2013-03-20). Type 3: for investments below € 25 M the
aid may not exceed the € 3 750 000 limit of b). -/
def tipo3Admissivel (investimento aid : Cents) : Bool :=
  decide (investimento ≥ eur 25000000) || decide (aid ≤ totalTeto)

/-- Source: Portaria 949/2004 [decreto] art. 8 n.ºs 4 a) (vigor 2013-03-20). Type 1 aid is wholly non-reimbursable. -/
def splitTipo1 (aid : Cents) : Cents × Cents := (aid, 0)

/-- Source: Portaria 949/2004 [decreto] art. 8 n.ºs 6, 7, 9 (vigor 2013-03-20). Repayment plan of the reimbursable
aid: last instalment within 5 years (7 if the reasoned request to IFAP is granted) of the payment of the incentive,
grace period ≤ 2 years. -/
def planoReembolsoOk (pagamento ultimaAmortizacao : Date) (carenciaMeses : Nat) (prorrogacao7Anos : Bool) : Bool :=
  decide (ultimaAmortizacao ≤ Prazos.addMonths pagamento (if prorrogacao7Anos then 84 else 60)) &&
  decide (carenciaMeses ≤ 24)

/-! ## Art. 11 — applications -/

inductive Receptor | ifadap | entidadeCompetente
  deriving DecidableEq, Repr

/-- Source: Portaria 949/2004 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Applications go to IFADAP in triplicate,
except type 3, received by the competent entities. -/
def receptor : Tipo → Receptor
  | .t3 => .entidadeCompetente
  | _ => .ifadap

/-- Source: Portaria 949/2004 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Type-3 files: three copies sent to IFADAP
within 15 days of reception. -/
def remessaTipo3Ok (rececao envio : Date) (exemplares : Nat) : Bool :=
  decide (envio ≤ rececao.addDays 15) && decide (exemplares ≥ 3)

/-! ## Art. 15 — contract -/

/-- Source: Portaria 949/2004 [decreto] art. 15 n.ºs 1, 2 (vigor 1900-01-01). The contract is signed within 30 days
of notification of approval, and only if the licensing process (when applicable) was approved beforehand. -/
def contratoOk (notificacao assinatura : Date) (licenciamentoAplicavel licenciamentoAprovado : Bool) : Bool :=
  decide (assinatura ≤ notificacao.addDays 30) && (!licenciamentoAplicavel || licenciamentoAprovado)

/-! ## Art. 16 — obligations -/

inductive Bem | equipamento | instalacao
  deriving DecidableEq, Repr

/-- Source: Portaria 949/2004 [decreto] art. 16 c) (vigor 1900-01-01). Lock-in: 6 years for equipment (from
acquisition), 10 years for installations (from the end of works). -/
def lockInMeses : Bem → Nat
  | .equipamento => 72
  | .instalacao => 120

/-- Source: Portaria 949/2004 [decreto] art. 16 c) (vigor 1900-01-01). Leasing, selling or encumbering a co-financed
asset is a breach if done before the lock-in ends without prior IFADAP authorisation. -/
def onusIncumprimento (b : Bem) (inicio ato : Date) (autorizado : Bool) : Bool :=
  !autorizado && decide (ato < Prazos.addMonths inicio (lockInMeses b))

/-- Source: Portaria 949/2004 [decreto] art. 16 g) (vigor 1900-01-01). Report on economic and financial results due
two years after full receipt of the aid. -/
def relatorioData (recebimentoIntegral : Date) : Date := Prazos.addMonths recebimentoIntegral 24

/-! ## Art. 17 — execution periods -/

/-- Source: Portaria 949/2004 [decreto] art. 17 n.ºs 1, 3 (vigor 2004-10-06). Start within 6 months and completion
within 24 months of contract signature; type 3: set in negotiation (`none`). Returns (start, completion) limits. -/
def prazosExecucao (t : Tipo) (assinatura : Date) : Option (Date × Date) :=
  match t with
  | .t3 => none
  | _ => some (Prazos.addMonths assinatura 6, Prazos.addMonths assinatura 24)

/-- Source: Portaria 949/2004 [decreto] art. 17 n.ºs 1-2 (vigor 2004-10-06). Execution compliance, with the
completion limit replaced by an extension IFADAP authorised in exceptional, justified cases. -/
def execucaoOk (t : Tipo) (assinatura inicio conclusao : Date) (prorrogacao : Option Date) : Bool :=
  match prazosExecucao t assinatura with
  | none => true
  | some (pi, pc) =>
    let fim := match prorrogacao with | some d => d | none => pc
    decide (inicio ≤ pi) && decide (conclusao ≤ fim)

/-! ## Art. 18 — payments -/

/-- Source: Portaria 949/2004 [decreto] art. 18 n.º 2 (vigor 2004-10-06). First instalment only after 25 % of the
eligible investment is realised. -/
def primeiraPrestacaoPermitida (realizado elegivel : Cents) : Bool := decide (4 * realizado ≥ elegivel)

/-- Source: Portaria 949/2004 [decreto] art. 18 n.ºs 2, 3 (vigor 2004-10-06). Maximum cumulative payment before the
last instalment: pro rata to realisation, nothing below 25 %, and at most 80 % of the aid (last ≥ 20 %). -/
def maxAntesUltima (aid realizado elegivel : Cents) : Cents :=
  if primeiraPrestacaoPermitida realizado elegivel && decide (elegivel > 0) then
    min (aid * realizado / elegivel) (aid - aid / 5)
  else 0

/-- Source: Portaria 949/2004 [decreto] art. 18 n.º 4 (vigor 2004-10-06). The reimbursable part is released only
after the non-reimbursable incentive is paid. -/
def reembolsavelLiberavel (nrPago nrTotal : Cents) : Bool := decide (nrPago ≥ nrTotal)

/-- Source: Portaria 949/2004 [decreto] art. 18 n.º 5 (vigor 2004-10-06). If the final eligible investment is below
the approved one, the aid is reduced to keep the approved overall rate. -/
def ajudaAjustada (aid aprovado final : Cents) : Cents :=
  if final < aprovado then aid * final / aprovado else aid

/-- Source: Portaria 949/2004 [decreto] art. 18 n.º 6 (vigor 2004-10-06). Last payment requires the updated
industrial licence (industrial activity), the use licence and sanitary licence (DL 370/99 shops), or the use licence
(other cases), each "quando for caso disso". -/
inductive Atividade | industrial | comercialDL370 | outra
  deriving DecidableEq, Repr

def ultimoPagamentoPermitido (a : Atividade) (licencaExploracao alvaraUtilizacao licencaSanitaria : Bool) : Bool :=
  match a with
  | .industrial => licencaExploracao
  | .comercialDL370 => alvaraUtilizacao && licencaSanitaria
  | .outra => alvaraUtilizacao

/-- Source: Portaria 949/2004 [decreto] art. 18 n.º 7 (vigor 2004-10-06). Balance claim deadline: 27 months after the
contract, or 3 months after the end of an extension authorised under art. 17 n.º 2. -/
def prazoSaldo (assinatura : Date) (fimProrrogacao : Option Date) : Date :=
  match fimProrrogacao with
  | some d => Prazos.addMonths d 3
  | none => Prazos.addMonths assinatura 27

theorem ajudaAjustada_le (aid aprovado final : Int) (ha : 0 ≤ aid) (hf : 0 ≤ final) :
    ajudaAjustada aid aprovado final ≤ aid := by
  unfold ajudaAjustada
  simp only [Cents] at *
  split
  · rename_i h
    have hp : 0 < aprovado := by omega
    have : aid * final ≤ aid * aprovado := Int.mul_le_mul_of_nonneg_left (by omega) ha
    have := Int.ediv_le_ediv hp this
    rwa [Int.mul_ediv_cancel _ (by omega)] at this
  · exact Int.le_refl _

/-- Ordinary case: the balance deadline is the art. 17 completion limit plus 3 months; for a contract on 29 February
the two counts differ by a day (note). -/
theorem saldo_vs_conclusao_29fev :
    prazoSaldo ⟨2024, 3, 15⟩ none = Prazos.addMonths (Prazos.addMonths ⟨2024, 3, 15⟩ 24) 3 ∧
    prazoSaldo ⟨2024, 2, 29⟩ none = ⟨2026, 5, 29⟩ ∧
    Prazos.addMonths (Prazos.addMonths ⟨2024, 2, 29⟩ 24) 3 = ⟨2026, 5, 28⟩ := by
  decide

/-! ## Art. 19 — priority activities -/

inductive Produto
  | azeite | azeitonaMesa | frutas | horticolas | vinho | flores | leite | lacteos
  | outroBiologico | carneDopIgp | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 949/2004 [decreto] art. 19 (vigor 1900-01-01). Listed priority products (`outroBiologico`: other
organic-mode products; `carneDopIgp`: meat-based products with PDO/PGI). -/
def produtoPrioritario : Produto → Bool
  | .outro => false
  | _ => true

/-- Source: Portaria 949/2004 [decreto] art. 19 (vigor 1900-01-01). The unit's activity is priority when sales of the
listed products are at least 75 % of its sales. -/
def atividadePrioritaria (vendas : List (Produto × Cents)) : Bool :=
  let prio : Int := (vendas.filter (fun v => produtoPrioritario v.1)).foldl (fun s v => s + v.2) 0
  let tot : Int := vendas.foldl (fun s v => s + v.2) 0
  decide (4 * prio ≥ 3 * tot)

example : atividadePrioritaria [(.vinho, 75), (.outro, 25)] = true := by decide
example : atividadePrioritaria [(.vinho, 74), (.outro, 26)] = false := by decide

end Law.Acts.Portaria_949_2004.P007
