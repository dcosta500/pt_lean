import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 97-A/2015 batch 013 — Regulamento Específico do Domínio da Inclusão Social e Emprego
(PO ISE / Portugal 2020): general rules (anexo arts. 2, 3, 5, 9, 10, 12, 12-A, 13, 14) and
selected typology rules (arts. 110–112, 153, 167-G, 190, 214, 215-A, 221-B, 221-C)

## Articles formalized (text read from `data/dre.sqlite3`)
* art. 2 r), m), s), t), u): NEET (15–29), inativo, micro / small / SME thresholds
  (`isNEET`, `isInativo`, `isMicro`, `isPequena`, `isPME`; `micro_pequena_pme`).
* art. 3: general eligibility (n.º 1), out-of-area PO ISE spending (n.º 2), the 67 % FSE share
  (n.º 3, `art3n3FseShare`), the 3 % cap for actions outside the EU (n.º 4).
* art. 5 n.os 4–7: raising of the (table) maximum rate to 100 %, and who bears the national public
  contribution (`art5MaxRate`, `bearsOwnNationalContribution`). The tables of n.os 1–2 are
  "(ver documento original)": the table rate is a parameter.
* art. 9: application modes, invitation only exceptionally with CIC approval (n.º 6), maximum
  duration 36 months and the exceptions of n.º 4 a)–h) (`art9MaxMonths`, `art9DurationOk`).
* art. 10 n.º 3: acceptance term within 30 dias úteis from receipt of the approval notice.
* art. 12: right to financing on acceptance, 15 % advance per civil/school year under three
  cumulative conditions, bimonthly reimbursement requests, annual report by 31 March (plurianual).
* art. 12-A: start within 90 dias úteis from the later of planned start / knowledge of approval;
  caducidade unless justified, not imputable and accepted (`art12AStartDeadline`, `art12ALapses`).
* art. 13: tacit approval of alteration requests after 30 dias úteis, except financial-plan changes;
  the n.º 3 case needs an express decision within 60 dias úteis (`art13Status`).
* art. 14: payment suspension triggers and their limits: until regularisation (n.º 1), reversion
  after one year (n.º 2), 60 / 40 / 30 dias úteis then revocation (n.os 3–5) (`curedOrRevoked`).
* arts. 110, 112: target group of the Azores internship typology (unsubsidised unemployed, ≥ 4
  months registered, 18–29). art. 111: six-month internship in agricultural/industrial areas.
* art. 153: recipients of initial / continuous training for disabled persons, the schooling
  requirement and the minor exception (n.º 4), reingress = ≥ 6 months of contributions (n.º 6),
  interventions a)–c) of n.º 7 only through IEFP-accredited non-profit resource centres (n.º 8).
* art. 167-G n.º 2 a): equipment of alínea g) ≤ 15 % of the operation's total cost.
* art. 190: early-childhood actions for children aged 0–6. art. 214: Escolhas participants 6–25.
* art. 215-A: Escolhas operations max 36 months, 42 with art. 32 projects (`escolhas_consistent`
  checks it against art. 9 n.º 4 a)).
* art. 221-B: formação-ação max 6 (+3) / 12 (+6) months; training hours = 2 × consulting hours.
* art. 221-C: social-economy entities with ≤ 100 workers; three-year cool-off between interventions.

## Modelling choices and readings
* Days are `Date.toDays` numbers; "dias úteis" are counted with `Law.Prazos.addC C.biz` over a
  holiday calendar `C` (start day excluded); the portaria gives no counting rule of its own.
  "Um ano" (art. 14 n.º 2) and "três anos" (art. 221-C n.º 3) use `Law.Prazos.addMonths`.
* Money in cents, rates in milli-percent (`Law.Common`); percentages are kept exact (scaled units).
* Art. 9 n.º 4: an annual application is read as lasting at most 12 months; "cinco anos" (b) = 60
  months. The exceptions apply only to plurianual applications ("neste último caso").
* Art. 5 n.º 4 "o aumento até 100 % da taxa máxima" is read as "raising the maximum rate up to
  100 %" (reading A), consistent with n.º 5 ("taxas máximas até 100 %"). Reading B (an increase of
  up to 100 % of the table rate, i.e. doubling) would give ceilings above 100 % whenever the table
  rate exceeds 50 % (`art5n4_readingB_exceeds`), so it is not used.
* Art. 12 n.º 3 "periodicidade mínima bimestral" is read as "at least once every two months"; the
  aviso may set another period.
* Art. 14 n.º 3 does not say from when the 60 dias úteis run; the start day is a parameter
  (notification of the suspension is the natural choice).
* Art. 153 n.º 4 a) and b) are alternatives (full regime vs transitional regime of Lei 85/2009),
  although introduced by "cumpram os seguintes requisitos".
* Art. 190 "entre os 0 e os 6 anos" and art. 214 "entre os 6 e os 25 anos", art. 2 r) "entre os 15
  e os 29 anos", art. 112 "entre os 18 e os 29 anos" are read inclusively (age in completed years).
* Judgment facts ("devidamente justificados", "motivo justificado", "benefícios diretos",
  "contextos socioeconómicos mais vulneráveis", "garantia idónea") are `Bool` inputs.

## Notes (not findings)
* Art. 13 n.os 2–3: n.º 3 says unexecuted annual financing of plurianual applications transfers
  "automaticamente" to the next year, while n.º 2 says "a situação prevista no n.º 3 ... exige
  decisão expressa a ser proferida no prazo de 60 dias úteis". Read as: the transfer is automatic,
  but a request to alter the plan in that situation is decided expressly within 60 dias úteis
  (no tacit approval). `art13Status` encodes this reading.
* Art. 3 n.º 2 ends alínea b) with ";" and no alínea c): presumably a DB/drafting artefact; the two
  listed requirements are encoded as cumulative.
* Art. 9 n.º 4 a) (42 months "nos casos previstos no artigo 215.º-A") agrees with art. 215-A
  (`escolhas_consistent`).
* Art. 14 n.º 1 (tax / social-security debts, reposições, bank change) has no time limit, while
  n.º 5 (debts to trainees) revokes after 30 dias úteis: different regimes for different triggers,
  not a conflict.
* Cross-references to DL 137/2014, DL 159/2014, Portaria 60-A/2015 and to arts. 15, 28, 153, 166,
  175, 201, 211, 242 are not followed (they only scope the cases); those cases are enum labels.

## Findings
None.

## Left out
The FSE/IEJ and FEDER repartition tables of art. 5 n.os 1–2 (DB: "ver documento original"); purely
descriptive definitions of art. 2 (a, b, d–l, n–q); art. 9 n.os 2, 3, 5, 7, 8; art. 10 n.º 1
(competences); the indicator lists of arts. 22, 73, 87, 151 and the typology list of art. 147
(triaged); the descriptive action lists of art. 153 n.os 9–11 and art. 167-G n.º 1.
-/

namespace Law.Acts.Portaria_97_A_2015.P013

open Law
open Law.Prazos (Cal addC addMonths)

/-! ## Art. 2 — definitions with decidable thresholds -/

/-- An undertaking as seen by art. 2 s)–u): headcount, annual turnover, annual balance-sheet total. -/
structure Empresa where
  employees : Nat
  turnover : Cents
  balance : Cents
  deriving Repr

/-- Source: Portaria 97-A/2015 [anexo] art. 2 s) (vigor 2018-02-02). Microempresa: < 10 persons and
annual turnover or balance-sheet total ≤ 2 M€. -/
def isMicro (e : Empresa) : Bool :=
  e.employees < 10 && (decide (e.turnover ≤ 200000000) || decide (e.balance ≤ 200000000))

/-- Source: Portaria 97-A/2015 [anexo] art. 2 u) (vigor 2018-02-02). Pequena empresa: < 50 persons
and annual turnover or balance-sheet total ≤ 10 M€. -/
def isPequena (e : Empresa) : Bool :=
  e.employees < 50 && (decide (e.turnover ≤ 1000000000) || decide (e.balance ≤ 1000000000))

/-- Source: Portaria 97-A/2015 [anexo] art. 2 t) (vigor 2018-02-02). PME: < 250 persons and annual
turnover ≤ 50 M€ or balance-sheet total ≤ 43 M€. -/
def isPME (e : Empresa) : Bool :=
  e.employees < 250 && (decide (e.turnover ≤ 5000000000) || decide (e.balance ≤ 4300000000))

/-- The three size classes of art. 2 are nested: micro ⊆ pequena ⊆ PME. -/
theorem micro_pequena_pme (e : Empresa) :
    (isMicro e = true → isPequena e = true) ∧ (isPequena e = true → isPME e = true) := by
  obtain ⟨n, t, b⟩ := e
  simp only [isMicro, isPequena, isPME, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
  unfold Cents at *
  constructor
  · rintro ⟨h1, h2 | h2⟩
    · exact ⟨by omega, Or.inl (by omega)⟩
    · exact ⟨by omega, Or.inr (by omega)⟩
  · rintro ⟨h1, h2 | h2⟩
    · exact ⟨by omega, Or.inl (by omega)⟩
    · exact ⟨by omega, Or.inr (by omega)⟩

/-- Source: Portaria 97-A/2015 [anexo] art. 2 m) (vigor 2018-02-02). Inativo: in the reference
period neither employed nor unemployed, whatever the age. -/
def isInativo (employed unemployed : Bool) : Bool := !employed && !unemployed

/-- Source: Portaria 97-A/2015 [anexo] art. 2 r) (vigor 2018-02-02). Jovem NEET: aged 15–29, not
working, not studying, not in training. -/
def isNEET (age : Nat) (works studies inTraining : Bool) : Bool :=
  decide (15 ≤ age) && decide (age ≤ 29) && !works && !studies && !inTraining

/-! ## Art. 3 — eligibility of operations -/

/-- Source: Portaria 97-A/2015 [anexo] art. 3 n.º 1 (vigor 1900-01-01). General eligibility
criteria (without prejudice to specific ones): fits the PO priority axis and investment priority,
complete application within the aviso's conditions and deadlines, legal conformity. -/
def art3n1Eligible (fitsAxis completeOnTime legalConformity : Bool) : Bool :=
  fitsAxis && completeOnTime && legalConformity

/-- Source: Portaria 97-A/2015 [anexo] art. 3 n.º 2 (vigor 1900-01-01). PO ISE spending on actions
outside the programme area is eligible when, cumulatively, promoted by a national-scope beneficiary
and with direct benefits on the Norte, Centro and Alentejo NUTS II population. -/
def art3n2OutOfAreaEligible (nationalScope directBenefitNCA : Bool) : Bool :=
  nationalScope && directBenefitNCA

/-- Source: Portaria 97-A/2015 [anexo] art. 3 n.º 3 (vigor 1900-01-01). In the n.º 2 case only 67 %
of eligible expenditure counts as FSE financing; the rest is national public contribution.
Returns (FSE part, national part) in units of 10⁻⁵ cent. -/
def art3n3FseShare (eligible : Cents) : Int × Int :=
  (scaled eligible 67000, scaled eligible (100000 - 67000))

theorem art3n3_parts_sum (x : Cents) :
    (art3n3FseShare x).1 + (art3n3FseShare x).2 = scaled x 100000 := by
  simp only [art3n3FseShare, scaled]; omega

/-- Source: Portaria 97-A/2015 [anexo] art. 3 n.º 4 (vigor 1900-01-01). FSE-cofinanced actions
outside the EU: eligible expenditure limited to 3 % of the FSE budget of each PO. -/
def art3n4OutsideEuWithinCap (outsideEuSpend fseBudget : Cents) : Bool :=
  decide (outsideEuSpend * 100000 ≤ fseBudget * 3000)

/-! ## Art. 5 — financing rates -/

/-- Source: Portaria 97-A/2015 [anexo] art. 5 n.os 4–5 (vigor 2020-06-16). Maximum rate: the table
rate (n.os 1–2, not in the DB), raised up to 100 % when the managing authority shows the axis
cofinancing rate is respected and the CIC specialised commission authorises (n.º 4), or when the
CIC authorises in exceptional situations arising from EU law (n.º 5). -/
def art5MaxRate (tableRate : Rate) (axisRateRespected cicSpecialisedAuth : Bool)
    (exceptionalEuLaw cicAuth : Bool) : Rate :=
  if (axisRateRespected && cicSpecialisedAuth) || (exceptionalEuLaw && cicAuth) then 100000
  else tableRate

/-- Reading B of n.º 4 ("increase by up to 100 % of the maximum rate", i.e. doubling) would exceed
100 % for any table rate above 50 %; reading A (used) never does for table rates ≤ 100 %. -/
theorem art5n4_readingB_exceeds (r : Rate) (h : 50000 < r) : 100000 < r + r := by
  unfold Rate at *; omega

theorem art5MaxRate_le_100 (r : Rate) (hr : r ≤ 100000) (a b c d : Bool) :
    art5MaxRate r a b c d ≤ 100000 := by
  unfold art5MaxRate Rate at *; split <;> omega

/-- Beneficiary categories of art. 5 n.º 6. -/
inductive Beneficiario
  | adminCentral | adminRegional | adminAutarquica
  | institutoPublicoPersonalizado | fundoPublico
  | associacaoPublicaSoPessoasPublicas
  | empresaPublica | outraSetorPublicoEmpresarial
  | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 97-A/2015 [anexo] art. 5 n.os 6–7 (vigor 2020-06-16). Public-sector
beneficiaries bear the national public contribution themselves, unless the CIC Portugal 2020
deliberates different conditions (n.º 7). -/
def bearsOwnNationalContribution (b : Beneficiario) (cicDifferentConditions : Bool) : Bool :=
  b != .outro && !cicDifferentConditions

/-! ## Art. 9 — applications -/

/-- Application access modes of art. 9 n.º 1. -/
inductive Modo | concurso | convite
  deriving DecidableEq, Repr

/-- Source: Portaria 97-A/2015 [anexo] art. 9 n.os 1, 6 (vigor 2022-11-03). Applications by
competition, or by invitation only in exceptional, duly justified cases approved by the CIC
Portugal 2020 (or the specialised CIC by delegation). -/
def art9ModeAllowed (m : Modo) (exceptionalJustified cicApproved : Bool) : Bool :=
  match m with
  | .concurso => true
  | .convite => exceptionalJustified && cicApproved

/-- Duration cases of art. 9 n.º 4 (with the article each one points to). -/
inductive DurCase
  | geral
  | escolhas215A               -- a)
  | titulosImpactoSocial242    -- b)
  | iefp153n1c                 -- c)
  | apoiosContratacao28ab      -- d)
  | redeLocal201n1             -- e)
  | clds211                    -- f)
  | vidaIndependente175c       -- g)
  | violenciaDomestica166      -- h)
  deriving DecidableEq, Repr

/-- Source: Portaria 97-A/2015 [anexo] art. 9 n.º 4 (vigor 2022-11-03). Maximum duration in months
of a plurianual application: 36, or 42 / 60 (cinco anos) / 48 / 48 / 48 / 48 / 55 / 48. -/
def art9MaxMonths : DurCase → Nat
  | .geral => 36
  | .escolhas215A => 42
  | .titulosImpactoSocial242 => 60
  | .iefp153n1c => 48
  | .apoiosContratacao28ab => 48
  | .redeLocal201n1 => 48
  | .clds211 => 48
  | .vidaIndependente175c => 55
  | .violenciaDomestica166 => 48

/-- Source: Portaria 97-A/2015 [anexo] art. 9 n.º 4 (vigor 2022-11-03). Duration check: annual
(≤ 12 months) or plurianual within the case maximum. -/
def art9DurationOk (plurianual : Bool) (c : DurCase) (months : Nat) : Bool :=
  if plurianual then months ≤ art9MaxMonths c else months ≤ 12

/-- No exception is shorter than the general 36 months; the longest is five years. -/
theorem art9_bounds (c : DurCase) : 36 ≤ art9MaxMonths c ∧ art9MaxMonths c ≤ 60 := by
  cases c <;> decide

/-! ## Art. 10 — acceptance term -/

/-- Source: Portaria 97-A/2015 [anexo] art. 10 n.º 3 (vigor 2019-02-21). After approval the
acceptance term is submitted within 30 dias úteis counted from receipt of the approval notice;
returns the last admissible day. -/
def art10AcceptanceDeadline (C : Cal) (receipt : Nat) : Nat := addC C.biz receipt 30

def art10AcceptanceTimely (C : Cal) (receipt submitted : Nat) : Bool :=
  decide (submitted ≤ art10AcceptanceDeadline C receipt)

/-! ## Art. 12 — payments -/

/-- Source: Portaria 97-A/2015 [anexo] art. 12 n.º 1 (vigor 2020-07-02). Acceptance of the approval
decision confers the right to receive the financing. -/
def art12RightToFinancing (accepted : Bool) : Bool := accepted

/-- Source: Portaria 97-A/2015 [anexo] art. 12 n.º 2 (vigor 2020-07-02). Advance of 15 % of the
financing approved for each civil or school year, processed when cumulatively: acceptance term
submitted, tax and social-security situation regular, start (or restart) communicated.
In units of 10⁻⁵ cent. -/
def art12Advance (yearFinancing : Cents) (termSubmitted taxSsRegular startCommunicated : Bool) : Int :=
  if termSubmitted && taxSsRegular && startCommunicated then scaled yearFinancing 15000 else 0

/-- Source: Portaria 97-A/2015 [anexo] art. 12 n.º 3 (vigor 2020-07-02). Reimbursement requests at
least every two months, unless the aviso sets another periodicity (reading: maximum gap in months). -/
def art12MaxGapMonths (avisoPeriod : Option Nat) : Nat := avisoPeriod.getD 2

def art12ReimbursementCadenceOk (avisoPeriod : Option Nat) (gapMonths : Nat) : Bool :=
  decide (gapMonths ≤ art12MaxGapMonths avisoPeriod)

/-- Source: Portaria 97-A/2015 [anexo] art. 12 n.º 4 (vigor 2020-07-02). Plurianual applications:
annual physical and financial execution report, referred to 31 December of year `y − 1`, due by
31 March of year `y`. -/
def art12AnnualReportTimely (plurianual : Bool) (y : Nat) (submitted : Date) : Bool :=
  !plurianual || decide (submitted ≤ (⟨y, 3, 31⟩ : Date))

def art12AnnualReportReference (y : Nat) : Date := ⟨y - 1, 12, 31⟩

/-! ## Art. 12-A — start of the operation -/

/-- Source: Portaria 97-A/2015 [anexo] art. 12-A n.º 1 (vigor 2022-11-03). Operations start within
90 dias úteis from the planned start date or from knowledge of the approval, when later, unless a
typology-specific period applies. Returns the last admissible start day. -/
def art12AStartDeadline (C : Cal) (plannedStart approvalKnown : Nat) (specific : Option Nat) : Nat :=
  addC C.biz (max plannedStart approvalKnown) (specific.getD 90)

/-- Source: Portaria 97-A/2015 [anexo] art. 12-A n.º 2 (vigor 2022-11-03). Missing the start
deadline lapses the approval, unless the reason is justified, not imputable to the beneficiary and
accepted by the managing authority. -/
def art12ALapses (C : Cal) (plannedStart approvalKnown : Nat) (specific : Option Nat)
    (actualStart : Nat) (justified notImputable acceptedByAG : Bool) : Bool :=
  decide (art12AStartDeadline C plannedStart approvalKnown specific < actualStart) &&
    !(justified && notImputable && acceptedByAG)

/-- A later planned start or a later knowledge of the approval never shortens the start deadline. -/
theorem art12A_deadline_mono (C : Cal) (p p' k k' : Nat) (hp : p ≤ p') (hk : k ≤ k')
    (s : Option Nat) :
    art12AStartDeadline C p k s ≤ art12AStartDeadline C p' k' s := by
  unfold art12AStartDeadline
  exact Law.Prazos.addC_mono_s _ (by omega) _

/-! ## Art. 13 — alteration of the operation -/

/-- Kinds of alteration request distinguished by art. 13 n.º 2. -/
inductive Alteracao
  | ordinaria              -- no change to the approved annual financial plan
  | planoFinanceiro        -- changes the financial plan approved in the annual programming
  | transicaoN3            -- the n.º 3 situation (unexecuted annual financing of plurianual ops)
  deriving DecidableEq, Repr

inductive Art13Status
  | pending | tacitlyApproved | decidedExpressly | expressDeadlineMissed
  deriving DecidableEq, Repr

/-- Source: Portaria 97-A/2015 [anexo] art. 13 n.os 2–3 (vigor 1900-01-01). Status of an alteration
request filed on day `filed`, evaluated on day `today`, given the day the decision was notified (if
any): tacit approval after 30 dias úteis without notification, except financial-plan changes; the
n.º 3 case needs an express decision within 60 dias úteis. -/
def art13Status (C : Cal) (k : Alteracao) (filed today : Nat) (notified : Option Nat) : Art13Status :=
  match notified with
  | some d =>
      if k = .transicaoN3 && decide (addC C.biz filed 60 < d) then .expressDeadlineMissed
      else if k = .ordinaria && decide (addC C.biz filed 30 < d) then .tacitlyApproved
      else .decidedExpressly
  | none =>
      match k with
      | .ordinaria => if addC C.biz filed 30 < today then .tacitlyApproved else .pending
      | .transicaoN3 => if addC C.biz filed 60 < today then .expressDeadlineMissed else .pending
      | .planoFinanceiro => .pending

/-- Source: Portaria 97-A/2015 [anexo] art. 13 n.º 3 (vigor 1900-01-01). In plurianual applications
the unexecuted part of a civil year's approved financing transfers automatically to the next year.
Returns next year's available financing. -/
def art13CarryOver (plurianual : Bool) (approvedThisYear executedThisYear approvedNextYear : Cents) :
    Cents :=
  if plurianual then approvedNextYear + max 0 (approvedThisYear - executedThisYear)
  else approvedNextYear

/-- A financial-plan change is never tacitly approved, however long the authority stays silent. -/
theorem art13_plan_never_tacit (C : Cal) (f t : Nat) (n : Option Nat) :
    art13Status C .planoFinanceiro f t n ≠ .tacitlyApproved := by
  unfold art13Status; cases n <;> simp

/-! ## Art. 14 — suspension of payments -/

/-- Source: Portaria 97-A/2015 [anexo] art. 14 n.º 1 (vigor 2019-02-21). Payments are suspended
(until regularisation) on supervening irregular tax or social-security situation, outstanding
reposições of FEEI financing, or uncommunicated change of bank account. -/
def art14n1Suspended (taxIrregular ssIrregular reposicoesDue bankChangeUncommunicated : Bool) : Bool :=
  taxIrregular || ssIrregular || reposicoesDue || bankChangeUncommunicated

/-- Source: Portaria 97-A/2015 [anexo] art. 14 n.º 2 (vigor 2019-02-21). One year after notice of a
n.º 1 suspension still in force, the credited amounts revert to the Agência, I. P., and the support
is reduced by the same amount. `true` = reversion has occurred on `today`. -/
def art14n2Reverts (notice today : Date) (stillSuspended : Bool) : Bool :=
  stillSuspended && decide ((addMonths notice 12).toDays < today.toDays)

inductive SuspOutcome | suspended | resumed | revoked
  deriving DecidableEq, Repr

/-- Generic bounded suspension: cured on or before the `limit`-th dia útil after `start` → payments
resume; not cured by then → support revoked; otherwise still suspended on `today`. -/
def curedOrRevoked (C : Cal) (start limit today : Nat) (curedOn : Option Nat) : SuspOutcome :=
  let last := addC C.biz start limit
  match curedOn with
  | some c => if c ≤ last then .resumed else .revoked
  | none => if last < today then .revoked else .suspended

/-- Source: Portaria 97-A/2015 [anexo] art. 14 n.º 3 (vigor 2019-02-21). DL 159/2014 art. 14 n.º 2
situations or signs of criminal misuse: suspension until a suitable guarantee is given, within at
most 60 dias úteis, on pain of revocation. -/
def art14n3 (C : Cal) (start today : Nat) (guaranteeGiven : Option Nat) : SuspOutcome :=
  curedOrRevoked C start 60 today guaranteeGiven

/-- Source: Portaria 97-A/2015 [anexo] art. 14 n.º 4 (vigor 2019-02-21). Organisational deficiencies
of the files: suspension up to 40 dias úteis from the notice; revocation if the requested elements
are not sent within that period. -/
def art14n4 (C : Cal) (notice today : Nat) (elementsSent : Option Nat) : SuspOutcome :=
  curedOrRevoked C notice 40 today elementsSent

/-- Source: Portaria 97-A/2015 [anexo] art. 14 n.º 5 (vigor 2019-02-21). Debts to trainees (FSE):
suspension until regularisation, but not beyond 30 dias úteis, on pain of revocation. -/
def art14n5 (C : Cal) (start today : Nat) (debtsPaid : Option Nat) : SuspOutcome :=
  curedOrRevoked C start 30 today debtsPaid

/-- A cure in time under the 30-day rule (n.º 5) would also be in time under the 40- and 60-day
rules (n.os 4, 3): the limits are ordered. -/
theorem art14_limits_ordered (C : Cal) (s t c : Nat) (h : art14n5 C s t (some c) = .resumed) :
    art14n4 C s t (some c) = .resumed ∧ art14n3 C s t (some c) = .resumed := by
  simp only [art14n5, art14n4, art14n3, curedOrRevoked] at *
  have h30 : c ≤ addC C.biz s 30 := by
    by_cases hc : c ≤ addC C.biz s 30
    · exact hc
    · simp [hc] at h
  have h40 := Law.Prazos.addC_mono_k C.biz s (show 30 ≤ 40 by omega)
  have h60 := Law.Prazos.addC_mono_k C.biz s (show 30 ≤ 60 by omega)
  constructor
  · simp [show c ≤ addC C.biz s 40 by omega]
  · simp [show c ≤ addC C.biz s 60 by omega]

/-! ## Arts. 110–112 — Azores internship typology -/

/-- Source: Portaria 97-A/2015 [anexo] art. 110 (vigor 1900-01-01). Objective: insertion of unsubsidised unemployed registered ≥ 4 months with the Azores AQE.
Source: Portaria 97-A/2015 [anexo] art. 112 (vigor 1900-01-01). Recipients: the same, aged 18–29. -/
def art112Recipient (unemployed subsidised : Bool) (monthsRegistered age : Nat) : Bool :=
  unemployed && !subsidised && decide (4 ≤ monthsRegistered) && decide (18 ≤ age) && decide (age ≤ 29)

inductive AreaEstagio | agricola | industrial | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 97-A/2015 [anexo] art. 111 n.º 1 (vigor 1900-01-01). Eligible action: specific
training plus on-the-job training through a six-month internship in the agricultural or industrial
area (avisos may add criteria, n.º 2: `avisoCriteriaMet`). -/
def art111ActionEligible (specificTraining onTheJob : Bool) (internshipMonths : Nat)
    (area : AreaEstagio) (avisoCriteriaMet : Bool) : Bool :=
  specificTraining && onTheJob && internshipMonths == 6 && area != .outra && avisoCriteriaMet

/-! ## Art. 153 — qualification of persons with disabilities -/

/-- Source: Portaria 97-A/2015 [anexo] art. 153 n.º 3 (vigor 1900-01-01). Initial-training
recipients: disabled persons wishing to (re)enter the labour market without a compatible
professional qualification, or who worked before, are unemployed, registered with the IEFP and
wish to upskill in other areas. -/
def art153n3InitialRecipient (disabled wantsEnter compatibleQualification previouslyWorked
    unemployed registeredIEFP wantsOtherArea : Bool) : Bool :=
  disabled &&
    ((wantsEnter && !compatibleQualification) ||
     (previouslyWorked && unemployed && registeredIEFP && wantsOtherArea))

/-- Source: Portaria 97-A/2015 [anexo] art. 153 n.º 4 (vigor 1900-01-01). Schooling requirement:
compulsory schooling under Lei 85/2009, or under its transitional provisions; exceptionally a
candidate under 18 when the school proves incapacity to attend. -/
def art153n4Covered (compulsoryDone transitionalDone : Bool) (age : Nat)
    (schoolProvesIncapacity : Bool) : Bool :=
  compulsoryDone || transitionalDone || (decide (age < 18) && schoolProvesIncapacity)

/-- Source: Portaria 97-A/2015 [anexo] art. 153 n.os 5–6 (vigor 1900-01-01). Continuous-training
recipients: employed or unemployed disabled persons seeking to keep employment, progress or
re-enter; "reingresso" requires ≥ 6 months (consecutive or not) of contributions from work, proved
by the trainee. -/
def art153n6Reingresso (contributionMonths : Nat) (proofSubmitted : Bool) : Bool :=
  decide (6 ≤ contributionMonths) && proofSubmitted

def art153n5ContinuousRecipient (disabled employed unemployed : Bool)
    (goal : Bool) : Bool :=
  disabled && (employed || unemployed) && goal

/-- Interventions of art. 153 n.º 7. -/
inductive Intervencao | informacaoAvaliacao | apoioColocacao | posColocacao | adaptacaoPostos
  deriving DecidableEq, Repr

/-- Source: Portaria 97-A/2015 [anexo] art. 153 n.º 8 (vigor 1900-01-01). Interventions a)–c) of
n.º 7 are executed only through public or private non-profit entities accredited by the IEFP as
resource centres; d) is not so restricted. -/
def art153n8ExecutorOk (i : Intervencao) (nonProfit accreditedResourceCentre : Bool) : Bool :=
  i == .adaptacaoPostos || (nonProfit && accreditedResourceCentre)

/-! ## Art. 167-G — homeless typology, expenditure cap -/

/-- Source: Portaria 97-A/2015 [anexo] art. 167-G n.º 2 a) (vigor 2019-02-21). Equipment for
individualised housing (n.º 1 g)) may not exceed 15 % of the operation's total cost. -/
def art167GEquipmentWithinCap (equipment totalCost : Cents) : Bool :=
  decide (equipment * 100000 ≤ totalCost * 15000)

/-! ## Arts. 190, 214, 215-A — children and young people -/

/-- Source: Portaria 97-A/2015 [anexo] art. 190 (vigor 2019-02-21). Early-childhood inclusion
actions are eligible for children aged 0–6 (and their families); a) referral to SNIPI further
requires the SNIPI eligibility conditions. -/
def art190Eligible (childAge : Nat) (isReferralToSNIPI snipiConditions : Bool) : Bool :=
  decide (childAge ≤ 6) && (!isReferralToSNIPI || snipiConditions)

/-- Source: Portaria 97-A/2015 [anexo] art. 214 n.º 2 (vigor 2019-02-21). Escolhas participants:
children and young people aged 6–25 from more vulnerable socioeconomic contexts, in one or more
situations such as those listed ("designadamente": non-exhaustive, so a `Bool` input). -/
def art214Participant (age : Nat) (vulnerableContext inRiskSituation : Bool) : Bool :=
  decide (6 ≤ age) && decide (age ≤ 25) && vulnerableContext && inRiskSituation

/-- Source: Portaria 97-A/2015 [anexo] art. 215-A (vigor 2016-10-14). Escolhas operations last at
most 36 months, or 42 when they include the projects of art. 32 of the Escolhas regulation. -/
def art215AMaxMonths (includesArt32Projects : Bool) : Nat :=
  if includesArt32Projects then 42 else 36

/-- Art. 9 n.º 4 and art. 215-A agree: general 36 months, Escolhas exception 42. -/
theorem escolhas_consistent :
    art215AMaxMonths false = art9MaxMonths .geral ∧
    art215AMaxMonths true = art9MaxMonths .escolhas215A := by decide

/-! ## Arts. 221-B, 221-C — formação-ação for the social economy -/

inductive FormacaoAcao | padronizada | individualizada
  deriving DecidableEq, Repr

/-- Source: Portaria 97-A/2015 [anexo] art. 221-B n.os 2–3 (vigor 2019-02-21). Maximum duration in
months: standardised 6 (+3 with PO ISE board approval), individualised 12 (+6 with approval). -/
def art221BMaxMonths (k : FormacaoAcao) (extensionApproved : Bool) : Nat :=
  match k with
  | .padronizada => if extensionApproved then 6 + 3 else 6
  | .individualizada => if extensionApproved then 12 + 6 else 12

/-- Source: Portaria 97-A/2015 [anexo] art. 221-B n.º 5 (vigor 2019-02-21). Training hours must be
twice the consulting hours. -/
def art221BHoursOk (trainingHours consultingHours : Nat) : Bool :=
  trainingHours == 2 * consultingHours

/-- Both extensions add exactly half of the base duration. -/
theorem art221B_extension_half (k : FormacaoAcao) :
    2 * art221BMaxMonths k true = 3 * art221BMaxMonths k false := by cases k <;> decide

inductive EntidadeES
  | cooperativa | mutualidade | ipss | misericordia | associacaoDesenvolvimentoLocal
  | outraFinalidadeSocial | naoEconomiaSocial
  deriving DecidableEq, Repr

/-- Source: Portaria 97-A/2015 [anexo] art. 221-C (vigor 2019-02-21). Eligible: social-economy
entity (n.º 2) with ≤ 100 workers (n.º 1); a new formação-ação intervention only after at least
three years from the conclusion of the previous participation (n.º 3). -/
def art221CEligible (e : EntidadeES) (workers : Nat) (previousConclusion : Option Date)
    (selection : Date) : Bool :=
  e != .naoEconomiaSocial && decide (workers ≤ 100) &&
    match previousConclusion with
    | none => true
    | some p => decide ((addMonths p 36).toDays ≤ selection.toDays)

example : art221CEligible .ipss 100 (some ⟨2016, 6, 30⟩) ⟨2019, 6, 30⟩ = true := by decide
example : art221CEligible .ipss 100 (some ⟨2016, 6, 30⟩) ⟨2019, 6, 29⟩ = false := by decide
example : art221CEligible .ipss 101 none ⟨2019, 6, 29⟩ = false := by decide

end Law.Acts.Portaria_97_A_2015.P013
