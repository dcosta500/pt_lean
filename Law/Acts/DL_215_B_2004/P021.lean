import Law.Common
import Law.Prazos.Counting

/-!
# DL 215-B/2004 (Litoral Centro motorway concession, BRISAL), anexo (bases), batch 021

## Articles formalized
* Base LXXVIII (sequestro): grounds (grave breach; the n.º 2 list "nomeadamente", imputable to the
  concessionaire), the prior cure process (n.º 4, via Base LXXIX n.º 3, with the urgency bypass of Base LXXIX
  n.º 7), the revenue waterfall during sequestro (n.º 5: costs first, debt service second, remainder to the
  concessionaire at the end), the concessionaire's duty to pay any cost shortfall with the caução as fallback
  (n.º 6), and the concessionaire's rescission option six months after normal operation is restored (n.º 8).
* Base LXXXI (reversion): standards of delivery (n.º 4: ≥ 50 % residual useful life of every component of goods
  not in the n.º 3 table; n.º 5: 100 % for the lanço of Base II n.º 2 at its entry into service), the
  retention of revenues in the last five years (n.º 6) and their refund after the inspection at 15 months from
  the end (n.º 7).
* Base LXXXIV (financial rebalancing): the four entitlement grounds and the exclusion of general-law changes
  (n.os 1–2), the 60-day negotiation window and the default mechanism (two of three key criteria, four values;
  n.os 3–5), the materiality thresholds (n.º 6), the direct-compensation default in the Initial Period (n.º 8)
  and the 30-day notification period (n.º 10).
* Base LXXXVI (entry into force at 24:00 of the signing day).
* Base LXXXVII — in the DB this record also carries the full text of Base LXXXVIII (communications), which has
  no record of its own; the LXXXVIII rules (form, n.º 1; deemed-effective day, n.º 4) are formalized under the
  LXXXVII label. Base LXXXVII proper (entire-agreement declaration) has nothing to compute.
* Base XCIII (reimbursement of 604 000 € within 30 days of signature; payment of 46 745 027 € within 60 days of
  the Tribunal de Contas visto decision).
* Base XCV (arbitral tribunal: 20 business days for the respondent, 10 business days for the third arbitrator
  with the President of the Tribunal Central Administrativo as fallback, constitution on acceptance, decision
  within six months).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`; days are `Date.toDays` numbers; "dias" without qualification are calendar days; the
  *dias úteis* of LXXXVIII n.º 4 and XCV are counted with `Law.Prazos.addC` over an arbitrary business-day
  predicate `biz`, so every theorem holds for every calendar. Months use `Law.Prazos.addMonths`.
* Judgment facts (gravidade, "consequências significativas", sanável, urgência fundamentada, "não se mostra
  capaz", carácter específico/geral of a law) are `Bool` inputs.
* LXXVIII n.º 2 is "nomeadamente": a listed situation is one sufficient way to meet n.º 1, not the only one.
* LXXXI n.º 6 "até ao montante necessário para levar a efeito os trabalhos": read literally as the whole cost of
  the works (`retentionCapLiteral`); an alternative reading caps it at the part not covered by the caução
  (`retentionCapNet`). They differ whenever the caução is positive (`retention_readings_differ`).
* LXXXIV n.º 6 b) "redução da TIR ... em mais de 0,01%": reading P (percentage points, adopted) vs reading R
  (relative to the TIR); they differ (`tir_readings_differ`). Ratios are in units of 1/10 000.
* LXXXI n.º 7: the EURIBOR interest is an input (day-count and compounding are not in the text).
* The n.º 3 table of Base LXXXI is missing from the DB ("ver quadro no documento original"); the goods it covers
  are a parameter (`inTable`) and only the n.º 4 fallback standard is encoded.

## Findings
* `deemedDay_eq_none_before_nine`: Base LXXXVIII n.º 4 a) (which the DB joins to the previous one,
  under the label Base LXXXVII) deems hand and fax communications made the same day «se entregues ou
  recebidas entre as 9 e as 17 horas, ou no dia útil imediatamente seguinte, no caso de serem
  efectuadas após as 17 horas». A delivery or fax received before 9:00 is in neither branch:
  n.º 4 a) does not provide for it. Only this omission is claimed. That such a communication has no
  day of effect is not: under the general rule of the Código Civil, art. 224 n.º 1, a declaration
  «torna-se eficaz logo que chega ao seu poder ou é dele conhecida».

## Notes (not findings)
* LXXVIII n.º 6 makes the concessionaire bear only the *cost* shortfall; unpaid debt service during sequestro is
  neither paid by the grantor nor charged (`shortfall_means_no_debt_service`); it stays the concessionaire's own
  debt under the financing contracts.
* LXXXIV n.º 10 sets the 30-day notification period but no consequence for missing it.
* LXXXIV n.º 5 "Os quatro valores": a) bundles two ratios, so the three criteria of n.º 4 carry four values
  (`four_values`); choosing two criteria fixes two or three values (`choice_values`).
* XCV n.º 3: no period is fixed after which the TCA President appoints a party's missing arbitrator.
* XCIII n.º 2 calls a payment by the concessionaire to the grantor a "compensação directa"; drafting only.

## Left out
Rules of conduct, procedure and form with nothing to compute: LXXVIII n.os 3, 7; LXXXI n.os 1, 2, 8,
and the table of n.º 3 (not in the DB); LXXXIV n.º 9; LXXXVIII n.os 2, 3, 5; XCV n.os 5, 6, 7, 9,
10.
-/

namespace Law.Acts.DL_215_B_2004.P021

open Law Law.Prazos

/-! ## Base LXXVIII — Sequestro -/

/-- The situations listed in Base LXXVIII n.º 2 a)–c). -/
inductive SeqGround
  | cessation      -- a) cessation/interruption of works or services
  | deficiencies   -- b) grave deficiencies in organisation or state of installations
  | delays         -- c) construction delays not resolved under base XXXIII
  deriving DecidableEq, Repr

structure SeqCase where
  /-- n.º 1: "incumprimento grave" (judgment). -/
  graveBreach : Bool
  /-- n.º 2: a listed situation that is present, if any. -/
  ground : Option SeqGround
  /-- n.º 2: the qualifying words of the alínea hold (significant consequences, compromise, not resolved). -/
  groundQualifies : Bool
  /-- n.º 2: "por motivos imputáveis à Concessionária". -/
  imputable : Bool
  /-- Base LXXIX n.º 3: the breach is "não sanável". -/
  nonCurable : Bool
  /-- Base LXXIX n.º 3: notice to cure was given and its period ran out. -/
  cureNoticeExpired : Bool
  /-- The concessionaire cured within the period. -/
  cured : Bool
  /-- Base LXXIX n.º 7: "fundamentada urgência". -/
  urgency : Bool

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVIII n.º 1 n.º 2 (vigor 1900-01-01). A breach that grounds
sequestro: grave breach, or a listed situation that qualifies and is imputable to the concessionaire. -/
def breachGrounds (c : SeqCase) : Bool :=
  c.graveBreach || (c.ground.isSome && c.groundQualifies && c.imputable)

/-- Source: DL 215-B/2004 [anexo] art. Base LXXIX n.º 3 n.º 7 (vigor 1900-01-01). Cure process (notice to cure
except for a non-curable breach) and immediate sequestro in case of reasoned urgency. -/
def cureStageMet (c : SeqCase) : Bool :=
  c.nonCurable || (c.cureNoticeExpired && !c.cured) || c.urgency

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVIII n.º 1 n.º 4 (vigor 1900-01-01). The grantor may sequester:
ground present and the cure process of Base LXXIX n.os 3–5 observed beforehand. -/
def maySequester (c : SeqCase) : Bool := breachGrounds c && cureStageMet c

/-- A cured, curable breach never permits sequestro, absent urgency. -/
theorem cured_blocks_sequestro (c : SeqCase) (h1 : c.cured = true) (h2 : c.nonCurable = false)
    (h3 : c.urgency = false) : maySequester c = false := by
  cases c; simp_all [maySequester, cureStageMet]

/-- A listed situation not imputable to the concessionaire grounds sequestro only via n.º 1 gravity. -/
theorem not_imputable_needs_gravity (c : SeqCase) (h : c.imputable = false) (hg : c.graveBreach = false) :
    maySequester c = false := by
  cases c; simp_all [maySequester, breachGrounds]

structure SeqAccounts where
  /-- Revenues realised during sequestro (tolls etc.). -/
  revenue : Cents
  /-- Maintenance of services and restoration of normal operation. -/
  costs : Cents
  /-- Debt service under the Contratos de Financiamento. -/
  debtService : Cents

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVIII n.º 5 (vigor 1900-01-01). First: costs of maintenance and
restoration. -/
def toCosts (a : SeqAccounts) : Cents := max 0 (min a.revenue a.costs)

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVIII n.º 5 (vigor 1900-01-01). Second: debt service. -/
def toDebt (a : SeqAccounts) : Cents := max 0 (min (a.revenue - toCosts a) a.debtService)

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVIII n.º 5 (vigor 1900-01-01). Remainder handed to the
concessionaire at the end of the sequestro. -/
def remainder (a : SeqAccounts) : Cents := a.revenue - toCosts a - toDebt a

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVIII n.º 6 (vigor 1900-01-01). Cost shortfall borne by the
concessionaire. -/
def shortfall (a : SeqAccounts) : Cents := max 0 (a.costs - a.revenue)

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVIII n.º 6 (vigor 1900-01-01). The grantor may draw on the caução
if the shortfall is not paid within the period fixed. -/
def mayDrawCaucao (a : SeqAccounts) (paidInTime : Bool) : Bool := shortfall a > 0 && !paidInTime

theorem waterfall_conserves (a : SeqAccounts) : toCosts a + toDebt a + remainder a = a.revenue := by
  unfold remainder Cents; omega

/-- With non-negative inputs the remainder is never negative and is positive only when costs and debt
service are both paid in full. -/
theorem remainder_only_after_full_payment (a : SeqAccounts) (h0 : 0 ≤ a.revenue) (h1 : 0 ≤ a.costs)
    (h2 : 0 ≤ a.debtService) :
    0 ≤ remainder a ∧ (0 < remainder a → toCosts a = a.costs ∧ toDebt a = a.debtService) := by
  unfold remainder toDebt toCosts Cents at *
  constructor <;> (try intro) <;> omega

theorem shortfall_means_no_debt_service (a : SeqAccounts) (h0 : 0 ≤ a.revenue)
    (h : 0 < shortfall a) : toDebt a = 0 ∧ remainder a = 0 := by
  unfold shortfall remainder toDebt toCosts Cents at *
  omega

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVIII n.º 8 (vigor 1900-01-01). The concessionaire may rescind
if, at date `t`, the sequestro still lasts and six months have run since normal operation was restored. -/
def mayRescindForSequestro (restored t : Date) (stillSequestered : Bool) : Bool :=
  stillSequestered && decide (addMonths restored 6 ≤ t)

/-! ## Base LXXXI — Reversion of assets -/

/-- A component: residual and total useful life (same unit). -/
structure Component where
  residual : Nat
  total : Nat

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXI n.º 4 (vigor 1900-01-01). Goods not in the n.º 3 table:
every component keeps at least 50 % of its useful life. -/
def halfLifeOk (cs : List Component) : Bool := cs.all fun c => c.total ≤ 2 * c.residual

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXI n.º 5 (vigor 1900-01-01). The lanço of Base II n.º 2 reverts on
entry into service with 100 % of the useful life of each component. -/
def fullLifeOk (cs : List Component) : Bool := cs.all fun c => c.total ≤ c.residual

theorem full_implies_half (cs : List Component) (h : fullLifeOk cs = true) : halfLifeOk cs = true := by
  simp only [fullLifeOk, halfLifeOk, List.all_eq_true, decide_eq_true_eq] at *
  intro c hc; have := h c hc; omega

/-- `k` months before `t` (day clamped to the month's length). -/
def subMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) - k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXI n.º 6 (vigor 1900-01-01). `t` lies in the last five years of
a concession ending at `endD`. -/
def inLastFiveYears (endD t : Date) : Bool := decide (subMonths endD 60 ≤ t) && decide (t < endD)

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXI n.º 6 (vigor 1900-01-01). The grantor may require the
handover of revenues of the last five years: concessionaire not capable of meeting n.º 3, caução insufficient
for the works, no acceptable bank guarantee given. -/
def mayRetainRevenues (endD t : Date) (notCapable : Bool) (caucao worksCost : Cents)
    (bankGuarantee : Bool) : Bool :=
  inLastFiveYears endD t && notCapable && decide (caucao < worksCost) && !bankGuarantee

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXI n.º 6 (vigor 1900-01-01). Literal cap: revenues up to the
amount needed for the works. -/
def retentionCapLiteral (revenues worksCost : Cents) : Cents := max 0 (min revenues worksCost)

/-- Alternative reading of LXXXI n.º 6: only the part of the cost not covered by the caução. -/
def retentionCapNet (revenues worksCost caucao : Cents) : Cents := max 0 (min revenues (worksCost - caucao))

theorem retention_readings_differ :
    retentionCapLiteral 1000 600 ≠ retentionCapNet 1000 600 200 := by decide

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXI n.º 7 (vigor 1900-01-01). Inspection point: 15 months before
the end of the concession. -/
def inspectionPoint (endD : Date) : Date := subMonths endD 15

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXI n.º 7 (vigor 1900-01-01). If the inspection (at the
concessionaire's request) finds the n.º 3 conditions safeguarded, retained sums are refunded with EURIBOR 3M
interest; if a bank guarantee replaced them, its proven cost is reimbursed. -/
def refundDue (safeguarded usedGuarantee : Bool) (retained euriborInterest guaranteeCost : Cents) : Cents :=
  if !safeguarded then 0
  else if usedGuarantee then guaranteeCost
  else retained + euriborInterest

example : inspectionPoint ⟨2034, 9, 16⟩ = ⟨2033, 6, 16⟩ := by decide
example : inLastFiveYears ⟨2034, 9, 16⟩ (inspectionPoint ⟨2034, 9, 16⟩) = true := by decide

/-! ## Base LXXXIV — Reposição do equilíbrio financeiro -/

/-- The events of Base LXXXIV n.º 1. -/
inductive Event
  /-- a) unilateral modification; flag: direct cost increase or revenue loss. -/
  | unilateral (directLoss : Bool)
  /-- b) force majeure; flag: it led to resolution under Base LXXVI n.º 4 / n.º 6 c). -/
  | forceMajeure (resolved : Bool)
  /-- c) legislative change; flags: specific (not general law, n.º 2) and direct impact. -/
  | legislation (specific directImpact : Bool)
  /-- d) a right expressly given in the contract. -/
  | contractual
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXIV n.º 1 n.º 2 (vigor 1900-01-01). Entitlement grounds; changes
to general law (fiscal, environmental) are excluded from c). -/
def entitledEvent : Event → Bool
  | .unilateral l => l
  | .forceMajeure r => !r
  | .legislation s d => s && d
  | .contractual => true

theorem general_law_never_entitles (d : Bool) : entitledEvent (.legislation false d) = false := rfl

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXIV n.º 6 a) (vigor 1900-01-01). Some debt-cover ratio (ADSCR or
LLCR, units of 1/10 000) falls by more than 0,01 points. -/
def ratioTrigger (ratios : List (Int × Int)) : Bool := ratios.any fun (b, a) => b - a > 100

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXIV n.º 6 b) (vigor 1900-01-01). Shareholder IRR (milli-percent)
falls by more than 0,01 % — reading P, percentage points (adopted). -/
def tirTriggerP (before after : Rate) : Bool := before - after > 10

/-- Reading R of LXXXIV n.º 6 b): the fall exceeds 0,01 % of the IRR itself. -/
def tirTriggerR (before after : Rate) : Bool := (before - after) * 10000 > before

theorem tir_readings_differ : tirTriggerR 10000 9995 = true ∧ tirTriggerP 10000 9995 = false := by decide

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXIV n.º 1 n.º 6 (vigor 1900-01-01). Rebalancing is due: an
entitling event and a material impact. -/
def rebalancingDue (events : List Event) (ratios : List (Int × Int)) (tirBefore tirAfter : Rate) : Bool :=
  events.any entitledEvent && (ratioTrigger ratios || tirTriggerP tirBefore tirAfter)

/-- The key criteria of LXXXIV n.º 4. -/
inductive Criterion | adscr | llcr | tir
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXIV n.º 4 n.º 5 (vigor 1900-01-01). Number of Caso Base values per
criterion: a) bundles the ADSCR with and without cash. -/
def valuesOf : Criterion → Nat
  | .adscr => 2
  | .llcr => 1
  | .tir => 1

theorem four_values : valuesOf .adscr + valuesOf .llcr + valuesOf .tir = 4 := rfl

theorem choice_values (x y : Criterion) (h : x ≠ y) :
    valuesOf x + valuesOf y = 2 ∨ valuesOf x + valuesOf y = 3 := by
  cases x <;> cases y <;> simp_all [valuesOf]

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXIV n.º 3 n.º 4 (vigor 1900-01-01). The Caso Base default
mechanism applies once 60 days have run since the request to negotiate without agreement. -/
def defaultMechanismApplies (requestDay day : Nat) (agreed : Bool) : Bool :=
  !agreed && decide (requestDay + 60 ≤ day)

inductive Modality | extension | directCompensation | other
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXIV n.º 7 n.º 8 (vigor 1900-01-01). Modality: by agreement; in
the Initial Period, direct compensation unless agreed otherwise. -/
def modality (initialPeriod : Bool) (agreed : Option Modality) : Option Modality :=
  match agreed with
  | some m => some m
  | none => if initialPeriod then some .directCompensation else none

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXIV n.º 10 (vigor 1900-01-01). Notice of an event within 30 days
of the day the concessionaire knew or should have known of it. -/
def notifiedInTime (knowledgeDay notifyDay : Nat) : Bool := decide (notifyDay ≤ knowledgeDay + 30)

/-! ## Base LXXXVI — Entrada em vigor -/

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXVI (vigor 1900-01-01). The contract is in force from 24:00 of
the signing day, i.e. from the following day on; the term counts from the signing date. -/
def inForce (signingDay day : Nat) : Bool := decide (signingDay < day)

/-! ## Base LXXXVIII (DB label Base LXXXVII) — Communications -/

inductive Means | hand | fax | registeredMail
  deriving DecidableEq, Repr

structure Comm where
  means : Means
  /-- Protocol (hand), uninterrupted-transmission receipt (fax) or acknowledgement of receipt (mail). -/
  proof : Bool
  written : Bool
  day : Nat
  /-- Minutes after midnight of delivery/receipt (hand, fax). -/
  minute : Nat

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXVII n.º 1 (vigor 1900-01-01). (Text of Base LXXXVIII n.º 1.)
Written, and sent by hand with protocol, fax with transmission receipt or registered mail with AR. -/
def validForm (c : Comm) : Bool := c.written && c.proof

/-- Source: DL 215-B/2004 [anexo] art. Base LXXXVII n.º 4 (vigor 1900-01-01). (Text of Base LXXXVIII n.º 4.)
Deemed-effective day: hand/fax the same day if between 9:00 and 17:00, the next business day if after 17:00;
mail three business days after posting. `none`: no rule. -/
def deemedDay (biz : Nat → Bool) (c : Comm) : Option Nat :=
  match c.means with
  | .registeredMail => some (addC biz c.day 3)
  | .hand | .fax =>
    if 540 ≤ c.minute ∧ c.minute ≤ 1020 then some c.day
    else if 1020 < c.minute then some (addC biz c.day 1)
    else none

/-- Finding: Base LXXXVIII n.º 4 a) has no branch for a hand delivery or fax before 9:00. Only the
omission is claimed, not that the communication has no day of effect: the Código Civil, art. 224
n.º 1, supplies it. -/
theorem deemedDay_eq_none_before_nine (biz : Nat → Bool) (c : Comm) (hm : c.means ≠ .registeredMail)
    (h : c.minute < 540) : deemedDay biz c = none := by
  obtain ⟨means, proof, written, day, minute⟩ := c
  simp only at h hm
  have h1 : ¬ (540 ≤ minute ∧ minute ≤ 1020) := by omega
  have h2 : ¬ (1020 < minute) := by omega
  cases means
  · simp [deemedDay, h1, h2]
  · simp [deemedDay, h1, h2]
  · exact absurd rfl hm

/-- A fax at 17:01 is effective strictly later than one at 17:00 on the same day. -/
theorem late_fax_later (biz : Nat → Bool) (d : Nat) :
    deemedDay biz ⟨.fax, true, true, d, 1020⟩ = some d ∧
    ∃ e, deemedDay biz ⟨.fax, true, true, d, 1021⟩ = some e ∧ d < e := by
  refine ⟨by simp [deemedDay], addC biz d 1, by simp [deemedDay], addC_lt biz d 0⟩

/-! ## Base XCIII — Costs payable by the concessionaire -/

/-- Source: DL 215-B/2004 [anexo] art. Base XCIII n.º 1 (vigor 1900-01-01). Tender costs to reimburse to the
IEP: 604 000 €. -/
def tenderCosts : Cents := 60400000

/-- Source: DL 215-B/2004 [anexo] art. Base XCIII n.º 1 (vigor 1900-01-01). Due within 30 days of signature. -/
def tenderCostsDue (signingDay : Nat) : Nat := signingDay + 30

/-- Source: DL 215-B/2004 [anexo] art. Base XCIII n.º 2 (vigor 1900-01-01). Payment to the grantor:
46 745 027 €. -/
def directPayment : Cents := 4674502700

/-- Source: DL 215-B/2004 [anexo] art. Base XCIII n.º 2 (vigor 1900-01-01). Due within 60 days of the
Tribunal de Contas decision on the visto. -/
def directPaymentDue (vistoDecisionDay : Nat) : Nat := vistoDecisionDay + 60

/-! ## Base XCV — Arbitral tribunal -/

/-- Source: DL 215-B/2004 [anexo] art. Base XCV n.º 2 (vigor 1900-01-01). The respondent designates its
arbitrator and answers within 20 business days of receipt of the request. -/
def respondentDeadline (biz : Nat → Bool) (receiptDay : Nat) : Nat := addC biz receiptDay 20

/-- Source: DL 215-B/2004 [anexo] art. Base XCV n.º 3 (vigor 1900-01-01). The two arbitrators designate the
third within 10 business days of the second designation. -/
def thirdArbDeadline (biz : Nat → Bool) (secondDesignationDay : Nat) : Nat := addC biz secondDesignationDay 10

inductive Appointer | partyArbitrators | presidentTCA
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base XCV n.º 3 (vigor 1900-01-01). Who designates the third arbitrator:
the party arbitrators if within the period, otherwise the President of the Tribunal Central Administrativo. -/
def thirdAppointer (biz : Nat → Bool) (secondDesignationDay : Nat) (designatedOn : Option Nat) : Appointer :=
  match designatedOn with
  | some d => if d ≤ thirdArbDeadline biz secondDesignationDay then .partyArbitrators else .presidentTCA
  | none => .presidentTCA

/-- Source: DL 215-B/2004 [anexo] art. Base XCV n.º 1 n.º 4 n.º 8 (vigor 1900-01-01). Three members; the tribunal
is constituted when the third arbitrator accepts and tells both parties; decision within six months of that. -/
def decisionDeadline (constitution : Date) : Date := addMonths constitution 6

/-- Source: DL 215-B/2004 [anexo] art. Base XCV n.º 1 (vigor 1900-01-01). Number of arbitrators. -/
def arbitrators : Nat := 3

/-- If the respondent designates in time, the party arbitrators' window for the third arbitrator closes at the
latest 30 business days after receipt of the request, for every calendar. -/
theorem third_within_30 (biz : Nat → Bool) (receipt second : Nat)
    (h : second ≤ respondentDeadline biz receipt) :
    thirdArbDeadline biz second ≤ addC biz receipt 30 := by
  unfold thirdArbDeadline respondentDeadline at *
  rw [show (30 : Nat) = 20 + 10 from rfl, addC_add]
  exact addC_mono_s biz h 10

end Law.Acts.DL_215_B_2004.P021
