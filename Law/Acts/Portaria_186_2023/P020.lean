import Law.Common

/-!
# Portaria 186/2023 (Regulamento Específico do Mar 2030), part 20

## Articles formalized (all in the anexo)
* Secção III (aquaculture): 43 (eligible expenses: conditional items, 20 % cap on vehicles, 6 % cap on consultancy,
  hiring of qualified staff), 44 (unit costs: hourly rate = annual cost / 1720, 40 % flat rate), 45 (support rates).
* Secção IV (processing): 51 (operation eligibility: 10 000 € / 20 M€ / 4 M€ Algarve, viability study above 50 000 €,
  20 % own funds), 53 (beneficiary eligibility: PME status, licences, financial autonomy ≥ 15 %, 20 % own funds for
  firms without history), 54 (eligible expenses, 20 % / 6 % caps, hiring), 55 (unit costs), 56 (support rates).
* Secção V: 65 (100 %), 67 (two advances a year, 50 % justification before the second, return after 31 January).
* Secção VI (young fishers): 70 (first acquisition or ≥ 33 % control), 71 (vessel: ≤ 24 m, 3/5 to 30 years on the
  fleet register, no transaction in the 12 months before application), 72 and 73 (age ≤ 40, cédula, 5 years or
  qualification, never owner; companies wholly held by such persons), 74 (20 % cap on company-creation expenses,
  pro-rata ceiling for partial control), 76 (40 %), 78 (180-day and 18-month deadlines, hull insurance).
* Secção VII (ports): 82 (plano plurianual, 10 000 €, no new ports / lotas), 85 (20 % cap on logistics, 10 % on
  studies), 88 (rates). Secção VIII: 98 (rates). Secção IX: 108 (rates).
Triaged: 112 (list of operation types for data collection and control; no decidable condition).

## Modelling choices and readings
* Rates are milli-percent (`Rate`, 1 % = 1000), money is cents. "Até X %" is a ceiling: `taxaMax*` returns the highest
  rate the article allows; n.º 3 of 45/56/88/98/108 ("aplica-se a taxa máxima mais elevada") is the order of the
  `if` cascade.
* "N % das restantes despesas elegíveis" (43 n.os 3–4, 54 n.os 3–4, 85 n.º 3) is checked exactly as
  `100·x ≤ N·(total − x)`. The caps refer to each other's bases (vehicles are in the consultancy base and vice versa);
  that is consistent, both can hold at once. 85 n.º 2 uses the narrower base a) to r) only.
* 44 / 55: the hourly rate is not rounded by the text; `custoPessoal44` rounds the product down to the cent. The AP
  pay-table limit applies to base pay plus holiday and Christmas allowances (parameter `tetoAP`), not to meal
  allowance and contributions. Which pay-table value applies is outside the DB text.
* 51 b): when the aviso sets its own investment limit, its verdict is the input `limiteAviso : Option Bool`; only when
  it is silent do the supplementary 10 000 € / 20 M€ / 4 M€ limits apply. "Investimento superior a 50 000 euros"
  (c)) and "20 % de capitais próprios" (d)) are read against total investment.
* 53 n.º 3: autonomy = CP/AT × 100 ≥ 15 is checked as `100·CP ≥ 15·AT` (AT = 0 is not excluded by the text).
* 67 n.º 4: an advance granted in year y must be used by 31 January of y + 1; after that day the unused part is due
  unless IFAP authorises the carry-over.
* 71 d): years on the fleet register are a count of whole calendar years before the year of application.
  71 n.º 2: "nos 12 meses anteriores" = a transaction dated after the application date minus 12 months.
* 78: 180 days and 18 months both count from the planned start date in the approval decision; months are added with
  day clamping (31 Jan + 1 month = 28/29 Feb). An extension granted under n.º 2 (judgement "fundamento atendível")
  is an optional new date.
* Judgement calls (strategic analysis, viability, market prospects, "qualificação adequada", "condições objetivas
  devidamente fundamentadas") are `Bool` inputs.

## Findings
* `copromotor_52n2_inelegivel`, `taxa56_organismo_publico_inalcancavel` (depends on the reading): 53
  n.º 1 a) asks the beneficiaries of Secção IV for PME status ("apenas são elegíveis os
  beneficiários que: a) Sejam detentores do estatuto de PME"), but 52 n.º 2 says that
  higher-education institutions, State laboratories and other public or private non-profit
  institutions «podem ainda beneficiar» as co-promoters, and 55 n.º 2 b), 51 n.º 3 and 56 n.º 2 b)
  give them specific rules (unit costs, budget-based financing, 100 % rate for public bodies). If
  the condition binds every beneficiary (`elegivel53`), the co-promoters that cannot hold PME status
  are never eligible and those rules are dead for them. If it binds only the companies of 52 n.º 1,
  those co-promoters are eligible and the defect disappears; no definition encodes this second
  reading. Art. 42 (Secção III, same co-promoter list in 41 n.º 2) has no PME requirement, which
  supports the second reading.

## Left out
The open lists of eligible items in 43 n.º 1, 54 n.º 1 and 85 n.º 1 (any item of the list is eligible; only the
conditional items are encoded); the advance ceiling of DL 20-A/2023 art. 28 n.º 4 (parameter); the avisos' limits;
the capacity-balance report of Reg. (UE) 1380/2013 (input `segmentoEquilibrado`); the eligibility period of
Reg. (UE) 2021/1060 art. 63 n.º 2 referred to by 78 n.º 1 b).
-/

namespace Law.Acts.Portaria_186_2023.P020

open Law

/-! ## Helpers -/

/-- `x` is at most `p` % of `base` (exact). -/
def withinPct (x base : Cents) (p : Int) : Bool := decide (100 * x ≤ p * base)

/-- `k` months after `t`, clamping the day to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `k` months before `t` (day clamped). -/
def subMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) - k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Effective deadline: the original one, or a later date granted by extension. -/
def prazoEfetivo (orig : Date) (prorrogacao : Option Date) : Date :=
  match prorrogacao with
  | none => orig
  | some d => if orig ≤ d then d else orig

/-! ## Hiring of qualified staff (43 n.º 1 x) and n.º 2; 54 n.º 1 u) and n.º 2) -/

/-- One hire charged to the operation. -/
structure Contratacao where
  ordem : Nat                      -- 1st, 2nd, ... hire charged by the firm
  nivelQualificacao : Nat          -- level of the Portaria 782/2009 scale
  salarioBaseMensal : Cents
  encargosSociaisMensais : Cents   -- mandatory social charges
  meses : Nat                      -- months charged
  duranteExecucao : Bool           -- costs incurred during execution of the project
  contratoTrabalho : Bool
  dataContratacao : Date
  vinculoAnterior : Option Date    -- end of the last employment link with the firm or a partner / associated firm
  criacaoLiquidaEmprego : Bool
  gerenteAdministradorSocio : Bool

/-- Source: Portaria 186/2023 [anexo] art. 43 n.º 1 x) (vigor 1900-01-01). Hiring is eligible only for micro and small
firms, at most two new staff, qualification level ≥ 6.
Source: Portaria 186/2023 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Conditions a) to f): during execution, employment
contract, hired after the application date, no link in the 12 months before the application, net job creation, not
a manager, director or partner. -/
def contratacaoElegivel43 (microOuPequena : Bool) (candidatura : Date) (c : Contratacao) : Bool :=
  microOuPequena && 1 ≤ c.ordem && c.ordem ≤ 2 && 6 ≤ c.nivelQualificacao &&
  c.duranteExecucao && c.contratoTrabalho && decide (candidatura < c.dataContratacao) &&
  (match c.vinculoAnterior with
   | none => true
   | some fim => decide (fim < subMonths candidatura 12)) &&
  c.criacaoLiquidaEmprego && !c.gerenteAdministradorSocio

/-- Source: Portaria 186/2023 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Eligible hiring cost: base salary up to the
aviso ceiling plus social charges, for at most 12 months. -/
def custoContratacao43 (microOuPequena : Bool) (candidatura : Date) (tetoAviso : Cents) (c : Contratacao) : Cents :=
  if contratacaoElegivel43 microOuPequena candidatura c then
    (min c.salarioBaseMensal tetoAviso + c.encargosSociaisMensais) * (min c.meses 12 : Nat)
  else 0

/-- Source: Portaria 186/2023 [anexo] art. 54 n.º 1 u) (vigor 1900-01-01). Same hiring rule in Secção IV: micro or small
firm, at most two staff, level ≥ 6.
Source: Portaria 186/2023 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Conditions a) to f), identical to 43 n.º 2. -/
def contratacaoElegivel54 (microOuPequena : Bool) (candidatura : Date) (c : Contratacao) : Bool :=
  contratacaoElegivel43 microOuPequena candidatura c

/-- Source: Portaria 186/2023 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Eligible hiring cost in Secção IV. -/
def custoContratacao54 (microOuPequena : Bool) (candidatura : Date) (tetoAviso : Cents) (c : Contratacao) : Cents :=
  custoContratacao43 microOuPequena candidatura tetoAviso c

/-- Per hire, the eligible cost never exceeds 12 months of (aviso ceiling + social charges). -/
theorem custoContratacao43_le (mp : Bool) (cand : Date) (teto : Int) (c : Contratacao)
    (henc : (0 : Int) ≤ c.encargosSociaisMensais) (hteto : 0 ≤ teto) :
    custoContratacao43 mp cand teto c ≤ (teto + c.encargosSociaisMensais) * 12 := by
  unfold custoContratacao43
  split
  · have h1 : min c.salarioBaseMensal teto ≤ teto := Int.min_le_right _ _
    have h2 : ((min c.meses 12 : Nat) : Int) ≤ 12 := by
      have := Nat.min_le_right c.meses 12; omega
    have h3 : (0 : Int) ≤ ((min c.meses 12 : Nat) : Int) := Int.natCast_nonneg _
    calc (min c.salarioBaseMensal teto + c.encargosSociaisMensais) * ((min c.meses 12 : Nat) : Int)
        ≤ (teto + c.encargosSociaisMensais) * ((min c.meses 12 : Nat) : Int) :=
          Int.mul_le_mul_of_nonneg_right (by omega) h3
      _ ≤ (teto + c.encargosSociaisMensais) * 12 :=
          Int.mul_le_mul_of_nonneg_left h2 (by omega)
  · show (0 : Int) ≤ _; omega

/-- A third hire is never eligible. -/
theorem terceira_contratacao_inelegivel (mp : Bool) (cand : Date) (c : Contratacao) (h : c.ordem = 3) :
    contratacaoElegivel43 mp cand c = false := by
  simp [contratacaoElegivel43, h]

/-! ## Art. 43 — eligible expenses, Secção III -/

/-- Context of an aquaculture operation relevant to the conditional items of 43 n.º 1. -/
structure Ctx43 where
  novoEstabelecimento : Bool                 -- m)
  pme : Bool                                 -- v)
  projetoInvestimentoProdutivo : Bool        -- v)
  contabilidadeSimplificadaParaOrganizada : Bool  -- u)
  tipologia39b : Bool                        -- w) start-ups / spin-offs of art. 39 b)
  previstoEmAviso : Bool                     -- w)

/-- Conditional items of 43 n.º 1. -/
inductive Cond43 where
  | instalacoesSociais                  -- m)
  | capacitacaoGestao                   -- u)
  | seguroAquicola (anoContratacao : Nat) -- v), 1 = first year of the policy
  | ovosJuvenisFundoManeio              -- w)
  deriving DecidableEq, Repr

/-- Source: Portaria 186/2023 [anexo] art. 43 n.º 1 m), u), v), w) (vigor 1900-01-01). Conditional items: social
facilities only for new establishments; management training only for firms moving from simplified to organised
accounting; aquaculture insurance only for the first year, within a productive project of a PME; eggs, larvae,
juveniles, broodstock and working capital only in typology 39 b) and if the aviso provides for them. -/
def cond43OK (c : Ctx43) : Cond43 → Bool
  | .instalacoesSociais => c.novoEstabelecimento
  | .capacitacaoGestao => c.contabilidadeSimplificadaParaOrganizada
  | .seguroAquicola ano => ano == 1 && c.pme && c.projetoInvestimentoProdutivo
  | .ovosJuvenisFundoManeio => c.tipologia39b && c.previstoEmAviso

/-- Source: Portaria 186/2023 [anexo] art. 43 n.º 1 u) (vigor 1900-01-01). Certified-accountant cost: only for firms
moving to organised accounting, for at most 12 months. -/
def custoContabilista43 (c : Ctx43) (mensal : Cents) (meses : Nat) : Cents :=
  if c.contabilidadeSimplificadaParaOrganizada then mensal * (min meses 12 : Nat) else 0

/-- Source: Portaria 186/2023 [anexo] art. 43 n.º 1 b) (vigor 1900-01-01). Purchase of buildings: the land value is
excluded. -/
def aquisicaoEdificioElegivel43 (preco valorTerreno : Cents) : Cents := max 0 (preco - valorTerreno)

/-- Source: Portaria 186/2023 [anexo] art. 43 n.º 1 r) (vigor 1900-01-01). Works supervision counts only if done by an
entity external to the beneficiary and the builder; deeds, fees and emoluments are excluded. -/
def consultoriaElegivel43 (fiscalizacaoObra entidadeExterna escrituraTaxaEmolumento : Bool) : Bool :=
  !escrituraTaxaEmolumento && (!fiscalizacaoObra || entidadeExterna)

/-- Source: Portaria 186/2023 [anexo] art. 43 n.º 3 (vigor 1900-01-01). Vehicles (alínea o)) at most 20 % of the other
eligible expenses. -/
def limiteVeiculos43 (veiculos consultoria outras : Cents) : Bool :=
  withinPct veiculos (consultoria + outras) 20

/-- Source: Portaria 186/2023 [anexo] art. 43 n.º 4 (vigor 1900-01-01). Consultancy and studies (alínea r)) at most 6 %
of the other eligible expenses. -/
def limiteConsultoria43 (veiculos consultoria outras : Cents) : Bool :=
  withinPct consultoria (veiculos + outras) 6

/-- Equivalent form of the 20 % cap: vehicles are at most one sixth of total eligible expenses. -/
theorem limiteVeiculos43_sexto (v c o : Int) :
    limiteVeiculos43 v c o = true ↔ 6 * v ≤ v + c + o := by
  simp only [limiteVeiculos43, withinPct, decide_eq_true_eq, Cents]
  constructor <;> intro h <;> omega

/-- Equivalent form of the 6 % cap: consultancy is at most 6/106 of total eligible expenses. -/
theorem limiteConsultoria43_total (v c o : Int) :
    limiteConsultoria43 v c o = true ↔ 106 * c ≤ 6 * (v + c + o) := by
  simp only [limiteConsultoria43, withinPct, decide_eq_true_eq, Cents]
  constructor <;> intro h <;> omega

/-! ## Arts. 44 and 55 — unit costs and flat rate -/

/-- Source: Portaria 186/2023 [anexo] art. 44 n.º 2 b) i) 1) (vigor 1900-01-01). Annual cost of a profile: base pay,
holiday and Christmas allowances capped by the public-administration pay table, plus meal allowance and contributions. -/
def custoAnual44 (remuneracoes tetoAP subsidioRefeicao contribuicoes : Cents) : Cents :=
  min remuneracoes tetoAP + subsidioRefeicao + contribuicoes

/-- Source: Portaria 186/2023 [anexo] art. 44 n.º 2 b) i) 2) (vigor 1900-01-01). Eligible direct staff cost: hourly rate
(annual cost of the previous calendar year / 1720 h) times hours allocated; rounded down to the cent. -/
def custoPessoal44 (custoAnual : Cents) (horas : Nat) : Cents := custoAnual * (horas : Int) / 1720

/-- Source: Portaria 186/2023 [anexo] art. 44 n.º 2 b) ii) (vigor 1900-01-01). All other eligible costs: flat 40 % of
direct staff costs. -/
def restantesCustos44 (pessoal : Cents) : Cents := pessoal * 40 / 100

/-- Source: Portaria 186/2023 [anexo] art. 44 n.º 1 e n.º 2 (vigor 1900-01-01). Non-repayable grant; unit costs and
flat rate only in co-promotion projects for a beneficiary of 41 n.º 2, otherwise reimbursement of costs paid. -/
def custosUnitarios44 (copromocao beneficiario41n2 : Bool) : Bool := copromocao && beneficiario41n2

/-- Source: Portaria 186/2023 [anexo] art. 55 n.º 2 b) (vigor 1900-01-01). Same unit-cost rule in Secção IV, for a
beneficiary of 52 n.º 2 in co-promotion; 1720 h divisor and 40 % flat rate. -/
def custosUnitarios55 (copromocao beneficiario52n2 : Bool) : Bool := copromocao && beneficiario52n2

/-- Source: Portaria 186/2023 [anexo] art. 55 n.º 2 b) i) e ii) (vigor 1900-01-01). Eligible total under unit costs:
staff cost plus the 40 % flat rate. -/
def totalCustosUnitarios55 (custoAnual : Cents) (horas : Nat) : Cents :=
  let p := custoPessoal44 custoAnual horas
  p + restantesCustos44 p

/-! ## Support rates -/

/-- Facts deciding the rate of an operation of Secções III / IV. -/
structure OpEmpresa where
  pme : Bool
  aquiculturaSustentavel : Bool
  startupSpinoff : Bool
  copromocaoInovadora : Bool
  organismoPublico : Bool

/-- Source: Portaria 186/2023 [anexo] art. 45 (vigor 1900-01-01). Maximum rate in Secção III: 50 %; 60 % for PME
sustainable aquaculture; 75 % for start-ups, spin-offs, innovative co-promotion; 100 % for public bodies; the highest
applicable one. -/
def taxaMax45 (o : OpEmpresa) : Rate :=
  if o.organismoPublico then 100000
  else if o.startupSpinoff || o.copromocaoInovadora then 75000
  else if o.pme && o.aquiculturaSustentavel then 60000
  else 50000

/-- Source: Portaria 186/2023 [anexo] art. 56 (vigor 1900-01-01). Maximum rate in Secção IV: 50 %; 75 % for start-ups,
spin-offs, innovative co-promotion; 100 % for public bodies; the highest applicable one. -/
def taxaMax56 (o : OpEmpresa) : Rate :=
  if o.organismoPublico then 100000
  else if o.startupSpinoff || o.copromocaoInovadora then 75000
  else 50000

/-- Source: Portaria 186/2023 [anexo] art. 65 (vigor 1900-01-01). Secção V: up to 100 %. -/
def taxaMax65 : Rate := 100000

/-- Source: Portaria 186/2023 [anexo] art. 76 (vigor 2023-10-31). Secção VI (young fishers): up to 40 %. -/
def taxaMax76 : Rate := 40000

/-- Processing never gets a higher ceiling than aquaculture for the same facts; it is lower exactly for PME
sustainable-aquaculture operations without another uplift. -/
theorem taxa56_le_45 (o : OpEmpresa) : taxaMax56 o ≤ taxaMax45 o := by
  unfold taxaMax56 taxaMax45; split <;> (try split) <;> (try split) <;> decide

theorem taxa45_bounds (o : OpEmpresa) : 50000 ≤ taxaMax45 o ∧ taxaMax45 o ≤ 100000 := by
  unfold taxaMax45; split <;> (try split) <;> (try split) <;> decide

/-- The young-fisher ceiling is below the base ceiling of every other section in this batch. -/
theorem taxa76_abaixo (o : OpEmpresa) : taxaMax76 < taxaMax45 o ∧ taxaMax76 < taxaMax56 o := by
  have := taxa45_bounds o
  have h : 50000 ≤ taxaMax56 o := by unfold taxaMax56; split <;> (try split) <;> decide
  unfold taxaMax76; unfold Rate at *; omega

/-- Facts deciding the rate of a fisheries operation (Secções VII, VIII, IX). -/
structure OpPesca where
  orgPescadoresOuColetivo : Bool   -- a)
  orgProdutores : Bool             -- OP or association of OPs
  capturasIndesejadas : Bool       -- 88 n.º 2 b) i)
  seletividade : Bool              -- 98 n.º 2 c) i)
  pequenaPescaCosteira : Bool
  organismoPublico : Bool
  interesseColetivo : Bool
  beneficiarioColetivo : Bool
  inovadoraOuAcessoPublico : Bool

/-- 100 % limb common to 88, 98, 108: collective interest, collective beneficiary, innovative or public access. -/
def coletivoInovador (o : OpPesca) : Bool :=
  o.interesseColetivo && o.beneficiarioColetivo && o.inovadoraOuAcessoPublico

/-- Source: Portaria 186/2023 [anexo] art. 88 (vigor 2023-10-31). Secção VII: 50 %; 60 % fishers' organisations or
collective beneficiaries; 75 % unwanted catches or producer organisations; 100 % small-scale coastal fishing, public
body, or collective-innovative; the highest applicable one. -/
def taxaMax88 (o : OpPesca) : Rate :=
  if o.pequenaPescaCosteira || o.organismoPublico || coletivoInovador o then 100000
  else if o.capturasIndesejadas || o.orgProdutores then 75000
  else if o.orgPescadoresOuColetivo then 60000
  else 50000

/-- Source: Portaria 186/2023 [anexo] art. 98 (vigor 2023-10-31). Secção VIII: 50 %; 60 %; 75 % producer organisations;
100 % selectivity, small-scale coastal fishing, public body, or collective-innovative. -/
def taxaMax98 (o : OpPesca) : Rate :=
  if o.seletividade || o.pequenaPescaCosteira || o.organismoPublico || coletivoInovador o then 100000
  else if o.orgProdutores then 75000
  else if o.orgPescadoresOuColetivo then 60000
  else 50000

/-- Source: Portaria 186/2023 [anexo] art. 108 (vigor 2023-10-31). Secção IX: 50 %; 60 %; 75 % producer organisations;
100 % public body or collective-innovative. -/
def taxaMax108 (o : OpPesca) : Rate :=
  if o.organismoPublico || coletivoInovador o then 100000
  else if o.orgProdutores then 75000
  else if o.orgPescadoresOuColetivo then 60000
  else 50000

/-- Secção IX is never more generous than Secção VIII for the same facts. -/
theorem taxa108_le_98 (o : OpPesca) : taxaMax108 o ≤ taxaMax98 o := by
  cases o with
  | mk a b c d e f g h i =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> cases g <;> cases h <;> cases i <;> decide

/-- Secções VII and VIII are not ordered: unwanted catches get 75 % only in VII, selectivity 100 % only in VIII. -/
theorem taxa88_98_incomparaveis :
    let a : OpPesca := ⟨false, false, true, false, false, false, false, false, false⟩
    let b : OpPesca := ⟨false, false, false, true, false, false, false, false, false⟩
    taxaMax98 a < taxaMax88 a ∧ taxaMax88 b < taxaMax98 b := by decide

/-! ## Art. 51 — eligibility of operations, Secção IV -/

/-- Facts of a processing operation. -/
structure Op51 where
  analiseEstrategica : Bool
  limiteAviso : Option Bool       -- verdict on the aviso's own investment limit, if it sets one
  investimentoElegivel : Cents
  investimentoTotal : Cents
  algarve : Bool                  -- NUTS II Algarve
  planoEmpresarial : Bool         -- viability shown in a business plan
  estudoViabilidade : Bool
  capitaisProprios : Cents        -- own funds guaranteed for the operation
  fontesAsseguradas : Bool
  entidade52n2 : Bool             -- co-promoter of 52 n.º 2
  previstoOrcamentoOuDeclaracao : Bool
  menosDeUmAno : Bool
  relatorioComercializacaoIndependente : Bool
  analiseHistoricaClientes : Bool

/-- Source: Portaria 186/2023 [anexo] art. 51 n.º 1 b) (vigor 1900-01-01). Investment limits: the aviso's, or
supplementarily eligible ≥ 10 000 € and total ≤ 20 M€ (4 M€ in the Algarve). -/
def limitesInvestimento51 (o : Op51) : Bool :=
  match o.limiteAviso with
  | some ok => ok
  | none => decide (1000000 ≤ o.investimentoElegivel) &&
      decide (o.investimentoTotal ≤ (if o.algarve then 400000000 else 2000000000))

/-- Source: Portaria 186/2023 [anexo] art. 51 n.º 1 (vigor 1900-01-01). Specific eligibility: strategic analysis,
investment limits, viability (study needed above 50 000 €), financing secured with ≥ 20 % own funds, market prospects
(independent report for firms under one year, client history otherwise).
Source: Portaria 186/2023 [anexo] art. 51 n.º 3 (vigor 1900-01-01). For 52 n.º 2 entities, financing is secured when
budgeted or declared for future years. -/
def elegivel51 (o : Op51) : Bool :=
  o.analiseEstrategica && limitesInvestimento51 o &&
  o.planoEmpresarial && (decide (o.investimentoTotal ≤ 5000000) || o.estudoViabilidade) &&
  (if o.entidade52n2 && o.previstoOrcamentoOuDeclaracao then true
   else o.fontesAsseguradas && decide (100 * o.capitaisProprios ≥ 20 * o.investimentoTotal)) &&
  (if o.menosDeUmAno then o.relatorioComercializacaoIndependente else o.analiseHistoricaClientes)

/-! ## Art. 53 — eligibility of beneficiaries, Secção IV -/

/-- Source: Portaria 186/2023 [anexo] art. 53 n.os 2 e 3 (vigor 1900-01-01). Financial autonomy CP / AT × 100 ≥ 15 %,
last closed year (CP includes shareholder loans to be capitalised by the first payment claim). -/
def autonomiaOK53 (cp ativo : Cents) : Bool := decide (15 * ativo ≤ 100 * cp)

/-- Source: Portaria 186/2023 [anexo] art. 53 n.º 4 (vigor 1900-01-01). Firms with no activity or accounts yet, and sole
traders without organised accounts: balanced if own funds cover ≥ 20 % of total investment cost; others use n.º 2. -/
def equilibrada53 (semHistorico : Bool) (cp ativo cpInvestimento custoTotal : Cents) : Bool :=
  if semHistorico then decide (20 * custoTotal ≤ 100 * cpInvestimento) else autonomiaOK53 cp ativo

/-- Facts of a Secção IV beneficiary. -/
structure Benef53 where
  estatutoPME : Bool
  novoEstabelecimento : Bool
  autorizacaoInstalacao : Bool
  modernizacao : Bool
  licencaExploracaoENCV : Bool
  alteracaoComLicenciamento : Bool
  autorizacaoAlteracao : Bool
  equilibrada : Bool              -- result of `equilibrada53`

/-- Source: Portaria 186/2023 [anexo] art. 53 n.º 1 (vigor 1900-01-01). Only beneficiaries with PME status, installation
authorisation (new establishments), licence and veterinary number (modernisation), authorisation of licensed
alterations, and a balanced financial situation. -/
def elegivel53 (b : Benef53) : Bool :=
  b.estatutoPME && (!b.novoEstabelecimento || b.autorizacaoInstalacao) &&
  (!b.modernizacao || b.licencaExploracaoENCV) &&
  (!b.alteracaoComLicenciamento || b.autorizacaoAlteracao) && b.equilibrada

/-- Kinds of Secção IV beneficiary (art. 52, read for the finding). -/
inductive Entidade52 where
  | pmeCAE                          -- 52 n.º 1
  | ensinoSuperior                  -- 52 n.º 2 a)
  | laboratorio                     -- 52 n.º 2 b)
  | ipsflID                         -- 52 n.º 2 c)
  | outraSFL (publica : Bool)       -- 52 n.º 2 d)
  deriving DecidableEq, Repr

def Entidade52.copromotor : Entidade52 → Bool
  | .pmeCAE => false
  | _ => true

/-- Finding (depends on the reading): if 53 n.º 1 a) binds every beneficiary, a co-promoter of 52
n.º 2 without PME status is never eligible, whatever else holds. If it binds only the companies of
52 n.º 1, there is no such defect. -/
theorem copromotor_52n2_inelegivel (e : Entidade52) (b : Benef53) (_he : e.copromotor = true)
    (hpme : b.estatutoPME = false) : elegivel53 b = false := by
  simp [elegivel53, hpme]

/-- Finding (depends on the reading): if 53 n.º 1 a) binds every beneficiary and public bodies never
hold PME status, an eligible Secção IV beneficiary is never a public body, so the 100 % rate of 56
n.º 2 b) is unreachable and the ceiling is at most 75 %. If 53 n.º 1 a) binds only the companies of
52 n.º 1, a public co-promoter can reach that rate. -/
theorem taxa56_organismo_publico_inalcancavel (b : Benef53) (o : OpEmpresa)
    (hel : elegivel53 b = true) (hpub : o.organismoPublico = true → b.estatutoPME = false) :
    taxaMax56 o ≤ 75000 := by
  have hp : b.estatutoPME = true := by
    simp [elegivel53] at hel; exact hel.1.1.1.1
  have ho : o.organismoPublico = false := by
    cases h : o.organismoPublico
    · rfl
    · rw [hpub h] at hp; cases hp
  unfold taxaMax56; rw [ho]; simp only [Bool.false_eq_true, if_false]; split <;> decide

/-! ## Art. 54 — eligible expenses, Secção IV -/

/-- Source: Portaria 186/2023 [anexo] art. 54 n.º 3 (vigor 1900-01-01). Vehicles (alínea q)) at most 20 % of the other
eligible expenses. -/
def limiteVeiculos54 (veiculos consultoria outras : Cents) : Bool :=
  withinPct veiculos (consultoria + outras) 20

/-- Source: Portaria 186/2023 [anexo] art. 54 n.º 4 (vigor 1900-01-01). Consultancy (alínea t)) at most 6 % of the
other eligible expenses. -/
def limiteConsultoria54 (veiculos consultoria outras : Cents) : Bool :=
  withinPct consultoria (veiculos + outras) 6

/-- Source: Portaria 186/2023 [anexo] art. 54 n.º 1 b), p), t) (vigor 1900-01-01). Building purchase net of land;
social facilities only for new establishments; works supervision only by an external entity, deeds and fees
excluded. -/
def itemCondicional54 (novoEstabelecimento : Bool) (instalacoesSociais fiscalizacaoObra entidadeExterna
    escrituraTaxaEmolumento : Bool) : Bool :=
  (!instalacoesSociais || novoEstabelecimento) && !escrituraTaxaEmolumento && (!fiscalizacaoObra || entidadeExterna)

/-! ## Art. 67 — advances, Secção V -/

/-- Source: Portaria 186/2023 [anexo] art. 67 n.os 2 e 3 (vigor 1900-01-01). At most two advances a year within the
ceiling; the second only after expenditure of ≥ 50 % of the previous advance is justified. -/
def adiantamentoAceite67 (concedidosNoAno : Nat) (montante limite anterior justificado : Cents) : Bool :=
  decide (montante ≤ limite) &&
  (concedidosNoAno == 0 || (concedidosNoAno == 1 && decide (anterior ≤ 2 * justificado)))

/-- Source: Portaria 186/2023 [anexo] art. 67 n.º 4 (vigor 1900-01-01). Advances granted in year `ano` not used by
31 January of the next year are returned or placed at IFAP's disposal, unless IFAP authorises carry-over. -/
def devolucaoDevida67 (ano : Nat) (hoje : Date) (naoUtilizado : Cents) (autorizacaoIFAP : Bool) : Bool :=
  decide (0 < naoUtilizado) && decide ((⟨ano + 1, 1, 31⟩ : Date) < hoje) && !autorizacaoIFAP

theorem sem_terceiro_adiantamento (m l a j : Int) : adiantamentoAceite67 2 m l a j = false := by
  simp [adiantamentoAceite67]

/-! ## Arts. 70 to 78 — young fishers, Secção VI -/

/-- Source: Portaria 186/2023 [anexo] art. 70 (vigor 2023-10-31). Covered operation: a young fisher's first acquisition of
a fishing vessel, or of control of it through partial ownership or equivalent shares of at least 33 %. -/
def operacaoAbrangida70 (jovemPescador primeiraAquisicao : Bool) (quota : Rate) : Bool :=
  jovemPescador && primeiraAquisicao && decide (33000 ≤ quota) && decide (quota ≤ 100000)

/-- A vessel offered for a young-fisher operation. -/
structure Embarcacao71 where
  portoContinente : Bool
  licenciadaOuLicenciavel : Bool
  comprimentoCm : Nat              -- length overall, cm
  equipadaPescaProfissional : Bool
  anosCivisRegisto : Nat           -- whole calendar years on the fleet register before the year of application
  pequenaPescaCosteira : Bool
  segmentoEquilibrado : Bool       -- latest capacity report shows balance for its segment
  ultimaTransacao : Option Date

/-- Source: Portaria 186/2023 [anexo] art. 71 (vigor 2023-10-31). Vessel registered in a mainland port and licensed or
licensable, ≤ 24 m, equipped for professional fishing, on the register at most 30 and at least 3 (small-scale coastal)
or 5 (other) calendar years, in a balanced segment; no commercial transaction in the 12 months before application. -/
def elegivel71 (candidatura : Date) (e : Embarcacao71) : Bool :=
  e.portoContinente && e.licenciadaOuLicenciavel && e.comprimentoCm ≤ 2400 && e.equipadaPescaProfissional &&
  e.anosCivisRegisto ≤ 30 && (if e.pequenaPescaCosteira then 3 else 5) ≤ e.anosCivisRegisto &&
  e.segmentoEquilibrado &&
  (match e.ultimaTransacao with
   | none => true
   | some t => !(decide (subMonths candidatura 12 < t) && decide (t ≤ candidatura)))

/-- Source: Portaria 186/2023 [anexo] art. 72 (vigor 2023-10-31). Young fisher: aged ≤ 40 with recognised competence to
fish professionally aboard a vessel registered in a national port. -/
def jovemPescador72 (idade : Nat) (competenciaReconhecida : Bool) : Bool :=
  idade ≤ 40 && competenciaReconhecida

/-- A natural person applying under Secção VI. -/
structure Pessoa73 where
  idadeCandidatura : Nat
  cedulaMaritimaValida : Bool
  anosPescador : Nat
  qualificacaoAdequada : Bool
  jaFoiProprietario : Bool

/-- Source: Portaria 186/2023 [anexo] art. 73 a) (vigor 2023-10-31). Not over 40 at application, valid cédula marítima,
fisher for ≥ 5 years or adequate qualification, never owner or co-owner of a fishing vessel. -/
def pessoaElegivel73 (p : Pessoa73) : Bool :=
  p.idadeCandidatura ≤ 40 && p.cedulaMaritimaValida && (5 ≤ p.anosPescador || p.qualificacaoAdequada) &&
  !p.jaFoiProprietario

/-- Source: Portaria 186/2023 [anexo] art. 73 b) (vigor 2023-10-31). Commercial company wholly held by one or more
persons meeting a). -/
def sociedadeElegivel73 (detidaTotalmentePorSocios : Bool) (socios : List Pessoa73) : Bool :=
  detidaTotalmentePorSocios && !socios.isEmpty && socios.all pessoaElegivel73

/-- The age limits of 72 and 73 coincide: an eligible person under 73 a) meets the age limb of 72. -/
theorem idade73_implica_72 (p : Pessoa73) (h : pessoaElegivel73 p = true) :
    jovemPescador72 p.idadeCandidatura true = true := by
  simp [pessoaElegivel73] at h; simp [jovemPescador72]; omega

/-- Source: Portaria 186/2023 [anexo] art. 74 n.os 3 e 4 (vigor 2023-10-31). Maximum eligible vessel investment: the
independent valuation, times the acquired share when only partial control (≥ 33 %) is acquired. -/
def investimentoMaxEmbarcacao74 (avaliacao : Cents) (quota : Rate) : Cents :=
  if quota < 100000 then avaliacao * quota / 100000 else avaliacao

/-- Source: Portaria 186/2023 [anexo] art. 74 n.º 1 a) e n.º 3 (vigor 2023-10-31). Eligible vessel expense: cost capped
by the ceiling of n.os 3–4. -/
def despesaEmbarcacao74 (custo avaliacao : Cents) (quota : Rate) : Cents :=
  min custo (investimentoMaxEmbarcacao74 avaliacao quota)

/-- Source: Portaria 186/2023 [anexo] art. 74 n.º 2 (vigor 2023-10-31). Management consultancy, training and capacity
building (b) i) to iii)) together at most 20 % of the vessel expense of a); the valuation consultancy b) iv) is not
capped. -/
def limiteCriacaoEmpresa74 (consultoria formacao capacitacao despesaEmbarcacao : Cents) : Bool :=
  withinPct (consultoria + formacao + capacitacao) despesaEmbarcacao 20

/-- Partial control never raises the ceiling above the valuation. -/
theorem investimentoMax74_le (av : Int) (q : Int) (hav : 0 ≤ av) (hq : 0 ≤ q) :
    investimentoMaxEmbarcacao74 av q ≤ av := by
  unfold investimentoMaxEmbarcacao74
  split
  · rename_i hlt
    have hlt' : q < 100000 := hlt
    have h1 : av * q ≤ av * 100000 := Int.mul_le_mul_of_nonneg_left (by omega) hav
    have h2 : av * q / 100000 ≤ av * 100000 / 100000 := Int.ediv_le_ediv (by decide) h1
    rw [Int.mul_ediv_cancel _ (by decide)] at h2; exact h2
  · exact Int.le_refl _

/-- Source: Portaria 186/2023 [anexo] art. 78 n.º 1 a) e b) e n.º 2 (vigor 2026-06-02). Acquire and register the
vessel within 180 days, and complete the operation within 18 months, of the planned start date in the approval
decision; either deadline may be extended by the managing authority. -/
def prazosCumpridos78 (inicioPrevisto aquisicaoRegisto conclusao : Date)
    (prorrogAquisicao prorrogConclusao : Option Date) : Bool :=
  decide (aquisicaoRegisto ≤ prazoEfetivo (inicioPrevisto.addDays 180) prorrogAquisicao) &&
  decide (conclusao ≤ prazoEfetivo (addMonths inicioPrevisto 18) prorrogConclusao)

/-- Source: Portaria 186/2023 [anexo] art. 78 n.º 1 c) (vigor 2026-06-02). By the final balance claim, hull insurance
extending to dry dock for at least the public support, except for local-fishing vessels. -/
def seguroOK78 (pescaLocal : Bool) (capitalSeguro apoioPublico : Cents) : Bool :=
  pescaLocal || decide (apoioPublico ≤ capitalSeguro)

/-- Example: from a planned start of 2024-01-15 the acquisition deadline is 2024-07-13 and the conclusion deadline is
2025-07-15. -/
theorem prazos78_exemplo :
    (Date.addDays ⟨2024, 1, 15⟩ 180) = ⟨2024, 7, 13⟩ ∧ addMonths ⟨2024, 1, 15⟩ 18 = ⟨2025, 7, 15⟩ := by
  decide

/-! ## Arts. 82 and 85 — ports, Secção VII -/

/-- Source: Portaria 186/2023 [anexo] art. 82 (vigor 2023-10-31). Within an approved multiannual investment plan,
eligible investment ≥ 10 000 €; no new ports or lotas, except justified relocation of infrastructure. -/
def elegivel82 (planoPlurianualAprovado : Bool) (investimentoElegivel : Cents)
    (novoPortoOuLota deslocalizacaoFundamentada : Bool) : Bool :=
  planoPlurianualAprovado && decide (1000000 ≤ investimentoElegivel) &&
  (!novoPortoOuLota || deslocalizacaoFundamentada)

/-- Source: Portaria 186/2023 [anexo] art. 85 n.º 2 (vigor 2023-10-31). Logistics for transfer of fish (alínea s)) at most
20 % of the expenses of alíneas a) to r). -/
def limiteLogistica85 (logistica despesasAaR : Cents) : Bool := withinPct logistica despesasAaR 20

/-- Source: Portaria 186/2023 [anexo] art. 85 n.º 3 (vigor 2023-10-31). Audits, studies, projects (alínea t)) at most
10 % of the other eligible expenses (a) to s) and u)). -/
def limiteEstudos85 (estudos despesasAaR logistica fiscalizacao : Cents) : Bool :=
  withinPct estudos (despesasAaR + logistica + fiscalizacao) 10

/-- Source: Portaria 186/2023 [anexo] art. 85 n.º 1 d) e u) (vigor 2023-10-31). Buildings only if not for new ports or
lotas; works supervision only by an entity external to contractor and promoter. -/
def itemCondicional85 (edificioNovoPortoOuLota fiscalizacaoObra entidadeExterna : Bool) : Bool :=
  !edificioNovoPortoOuLota && (!fiscalizacaoObra || entidadeExterna)

/-- Equivalent form of the 10 % cap: studies are at most one eleventh of total eligible expenses. -/
theorem limiteEstudos85_onze (e ar l f : Int) :
    limiteEstudos85 e ar l f = true ↔ 11 * e ≤ e + ar + l + f := by
  simp only [limiteEstudos85, withinPct, decide_eq_true_eq, Cents]
  constructor <;> intro h <;> omega

end Law.Acts.Portaria_186_2023.P020
