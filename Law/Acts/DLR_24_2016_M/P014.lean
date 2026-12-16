import Law.Common

/-!
# Decreto Legislativo Regional n.º 24/2016/M (Código Fiscal do Investimento na RAM) — batch 014

Articles formalized (context `anexo`): 40 (SIFIDE-RAM ancillary obligations and deadlines), 45 (regional-aid
ceilings), 46 (no-relocation conditions and recovery on breach). Nothing triaged
(`results/triage/DLR_24_2016_M_014.jsonl` is empty).

## Modelling choices and readings
* Art. 40: the exercise is identified by the calendar year in which it ends (`exerciseYear`). "Até ao final do 5.º
  mês do ano seguinte ao do exercício" is 31 May of `exerciseYear + 1`. "Não sendo aceites candidaturas referentes a
  anos anteriores a esse período de tributação" is read as: an application filed in a year only covers the
  immediately preceding exercise, which the on-time test already enforces.
* Art. 40 n.º 8 b): "nos 15 dias úteis após o termo do prazo" is counted on a caller-supplied business-day calendar
  (`isBusinessDay`), starting the day after the application deadline. N.º 8 c): the APA opinion is due 15 November of
  the same year as the application deadline (the text gives no year; read as the same campaign).
* Art. 40 n.os 1, 2, 4: the documentary file and the cooperation duties are `Bool` inputs; the deduction of art. 38
  is "justificada" only when the ARDITI declaration, or proof of having requested it, is in the file, together with the
  benefit computation and the proof of the art. 39 b) condition (no tax / social-security debts).
* Art. 40 n.º 9: results are reported within two months after the close of each exercise, for the three years after
  approval. Compared with the national SIFIDE II (DL 162/2014 anexo art. 40 n.º 11, five years): `regional_reporting_shorter`.
* Art. 45: rates in milli-percent (`40 % = 40000`). The size classes are those of Recomendação 2003/361/CE (input).
  For projects whose relevant applications exceed 50 000 000,00 € the ceiling follows RGIC art. 2 par. 20, a formula not
  in this act: it is a parameter (`adjustedCeiling`), and no size bonus applies (n.º 2 "exceto", n.º 3
  "independentemente da dimensão da empresa").
* Art. 46: "nos dois anos anteriores ao pedido" = relocation date in `[request − 2 years, request)`; "por um período de
  dois anos após a conclusão" = `(completion, completion + 2 years]`. Years are shifted on the calendar date (a 29
  February anchor maps to an invalid 29 February in a common year, which still orders correctly by `Date.key`). The
  30-day payment period is counted in continuous days from notification (`Date.addDays`); proof of breach
  ("comprovado incumprimento") is an input.

## Findings
None.

## Notes (not findings)
* Art. 40 n.º 5: ARDITI reports to AT-RAM by the end of February "as despesas consideradas elegíveis reportadas ao ano
  anterior ao da comunicação". If "reportadas ao ano anterior" means expenses of the previous exercise, the February
  deadline falls before that exercise's own application deadline (31 May) and APA opinion (15 November):
  `communication_precedes_applications`. Read as the certifications issued in the previous year, the sequence is
  consistent (`communication_after_apa_opinion`). The wording is identical to DL 162/2014 anexo art. 40 n.º 5.
* Art. 46 n.º 1 b) cites "alínea e) do n.º 2 do artigo 22.º", but art. 22 n.º 2 (in force 2024-07-30) has only
  alíneas a) to c); the asset-maintenance condition is now art. 22 n.º 4 c). The reference is a "sem prejuízo" saving
  clause, so it removes no rule.
* Art. 46 n.º 1 applies to all regimes of art. 1 n.º 1 (including DLRR-RAM and SIFIDE-RAM), although only two of
  them are regional-aid schemes (art. 1 n.º 2); encoded as written.
* Art. 45 n.º 2 says "os limites previstos no número anterior" (plural) although n.º 1 now states a single 40 % ceiling
  for the whole region; harmless. The national text (DL 162/2014 anexo art. 43 n.º 3) refers to the OAR instead of
  the RGIC for the large-project adjustment.
* Art. 40 n.º 8 b) with a weekends-only calendar: `apa_referral_before_opinion_2025` checks the 2025 campaign.

## Left out
Art. 40 n.º 7 (the declaration is an administrative decision for CIRC art. 122 n.º 3) and n.º 11 (non-binding
declaration of conformity) carry no computable condition. Art. 46 n.º 2 (definition of relocation) is an input
(`relocated`), as it turns on judgment ("servir, pelo menos parcialmente, os mesmos fins").
-/

namespace Law.Acts.DLR_24_2016_M.P014

open Law

/-! ## Art. 40 — SIFIDE-RAM ancillary obligations -/

/-- Last day of February of year `y`. -/
def endOfFebruary (y : Nat) : Date := ⟨y, 2, Date.daysInMonth y 2⟩

/-- Source: DLR 24/2016/M [anexo] art. 40 n.º 3 (vigor 2023-08-02). Application deadline for the exercise ending in
`exerciseYear`: end of the 5th month of the following year (31 May). -/
def applicationDeadline (exerciseYear : Nat) : Date := ⟨exerciseYear + 1, 5, 31⟩

/-- Source: DLR 24/2016/M [anexo] art. 40 n.º 3 (vigor 2023-08-02). An application for the exercise ending in
`exerciseYear`, filed on `filed`, is accepted only if filed by the deadline. -/
def applicationAccepted (exerciseYear : Nat) (filed : Date) : Bool :=
  decide (filed ≤ applicationDeadline exerciseYear)

/-- Inputs for the documentary file of art. 40 n.os 1 and 2. -/
structure TaxFile where
  arditiDeclaration : Bool        -- n.º 1: declaração comprovativa issued by ARDITI
  proofOfRequest : Bool           -- n.º 1: proof that the declaration was requested
  benefitComputation : Bool       -- n.º 2: document showing the computation of the benefit
  proofNoDebts : Bool             -- n.º 2: proof of the art. 39 b) condition
  deriving Repr

/-- Source: DLR 24/2016/M [anexo] art. 40 n.os 1-2 (vigor 2023-08-02). The art. 38 deduction is justified when the
tax file holds the ARDITI declaration (or proof of its request), the benefit computation and proof of no debts. -/
def deductionJustified (f : TaxFile) : Bool :=
  (f.arditiDeclaration || f.proofOfRequest) && f.benefitComputation && f.proofNoDebts

/-- Source: DLR 24/2016/M [anexo] art. 40 n.os 4, 6 (vigor 2023-08-02). Cooperation duty: information supplied in
time and acceptance of technological audits (judgment inputs). -/
def cooperationMet (infoSuppliedInTime acceptsAudits : Bool) : Bool :=
  infoSuppliedInTime && acceptsAudits

/-- Source: DLR 24/2016/M [anexo] art. 40 n.º 5 (vigor 2023-08-02). ARDITI's electronic report to AT-RAM in year `y`
is due by the end of February. -/
def communicationDeadline (y : Nat) : Date := endOfFebruary y

/-- The next business day after `t`, searching at most `fuel + 1` days. -/
def nextBusinessDay (isBusinessDay : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let u := t.addDays 1
    if isBusinessDay u then u else nextBusinessDay isBusinessDay u fuel

/-- The `n`-th business day after `t` (searching at most 31 days per step). -/
def nthBusinessDayAfter (isBusinessDay : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextBusinessDay isBusinessDay (nthBusinessDayAfter isBusinessDay t n) 30

/-- Source: DLR 24/2016/M [anexo] art. 40 n.º 8 b) (vigor 2023-08-02). ARDITI sends the eco-design elements to APA
within 15 business days after the application deadline. -/
def apaReferralDeadline (isBusinessDay : Date → Bool) (exerciseYear : Nat) : Date :=
  nthBusinessDayAfter isBusinessDay (applicationDeadline exerciseYear) 15

/-- Source: DLR 24/2016/M [anexo] art. 40 n.º 8 c) (vigor 2023-08-02). APA communicates its binding opinion by
15 November (of the application campaign's year). -/
def apaOpinionDeadline (exerciseYear : Nat) : Date := ⟨exerciseYear + 1, 11, 15⟩

/-- Source: DLR 24/2016/M [anexo] art. 40 n.º 8 (vigor 2023-08-02). The 120 % eco-design uplift of art. 37 n.º 6
needs an ARDITI application with the supporting elements and a favourable binding APA opinion. -/
def ecoDesignUpliftApplies (appliedWithElements apaFavourable : Bool) : Bool :=
  appliedWithElements && apaFavourable

/-- Source: DLR 24/2016/M [anexo] art. 40 n.º 9 (vigor 2023-08-02). Years after approval during which results are
reported to ARDITI. -/
def reportingYears : Nat := 3

/-- Source: DL 162/2014 [anexo] art. 40 n.º 11 (vigor 2026-08-22). National SIFIDE II: results reported during the
five years after approval. -/
def nationalReportingYears : Nat := 5

/-- Source: DLR 24/2016/M [anexo] art. 40 n.º 9 (vigor 2023-08-02). Results report for the exercise ending
`exerciseEnd`: due two months after its close; required only for exercises closing within the three years following
the approval year. -/
def resultsReportDue (approvalYear : Nat) (exerciseEnd : Date) : Option Date :=
  if approvalYear < exerciseEnd.y ∧ exerciseEnd.y ≤ approvalYear + reportingYears then
    let m := exerciseEnd.m + 2
    let (y, m) := if m > 12 then (exerciseEnd.y + 1, m - 12) else (exerciseEnd.y, m)
    some ⟨y, m, min exerciseEnd.d (Date.daysInMonth y m)⟩
  else none

/-- Source: DLR 24/2016/M [anexo] art. 40 n.º 10 (vigor 2023-08-02). Fund managers send the audited annual report and
the proof of investments made to ARDITI by 30 June of each year. -/
def fundReportDeadline (y : Nat) : Date := ⟨y, 6, 30⟩

theorem regional_reporting_shorter : reportingYears < nationalReportingYears := by decide

/-- Literal reading of n.º 5: the February report on the previous exercise is due before that exercise's own
application deadline. -/
theorem communication_precedes_applications (y : Nat) :
    communicationDeadline (y + 1) < applicationDeadline y := by
  show Date.key _ < Date.key _
  simp only [communicationDeadline, endOfFebruary, applicationDeadline, Date.key, Date.daysInMonth]
  split <;> omega

/-- Alternative reading: the February report covers certifications of the previous year, after the APA opinion. -/
theorem communication_after_apa_opinion (y : Nat) :
    apaOpinionDeadline y < communicationDeadline (y + 2) := by
  show Date.key _ < Date.key _
  simp only [communicationDeadline, endOfFebruary, apaOpinionDeadline, Date.key, Date.daysInMonth]
  split <;> omega

/-- A weekends-only calendar (no holidays), for checking. -/
def weekdaysOnly (t : Date) : Bool := t.weekday < 5

theorem apa_referral_before_opinion_2025 :
    apaReferralDeadline weekdaysOnly 2024 = ⟨2025, 6, 20⟩ ∧
    apaReferralDeadline weekdaysOnly 2024 < apaOpinionDeadline 2024 := by decide +kernel

theorem application_on_deadline_accepted (y : Nat) : applicationAccepted y (applicationDeadline y) = true := by
  unfold applicationAccepted
  exact decide_eq_true (Nat.le_refl _)

/-! ## Art. 45 — regional-aid ceilings -/

inductive Size | micro | small | medium | large
  deriving DecidableEq, Repr

/-- Source: DLR 24/2016/M [anexo] art. 45 n.º 1 (vigor 2023-01-17). Base ceiling in the RAM, 2022-2027: 40 %. -/
def baseCeiling : Rate := 40000

/-- Source: DLR 24/2016/M [anexo] art. 45 n.º 2 (vigor 2023-01-17). Threshold of relevant applications above which
no size bonus applies: 50 000 000,00 €. -/
def largeProjectThreshold : Cents := 5000000000

/-- Source: DLR 24/2016/M [anexo] art. 45 n.º 2 (vigor 2023-01-17). Size bonus: +10 p.p. medium, +20 p.p. micro and
small. -/
def sizeBonus : Size → Rate
  | .micro | .small => 20000
  | .medium => 10000
  | .large => 0

/-- Source: DLR 24/2016/M [anexo] art. 45 n.os 1-3 (vigor 2023-01-17). Maximum aid intensity for contractual
benefits and RFAI in the RAM; above 50 M€ the RGIC art. 2 par. 20 adjusted ceiling (parameter) applies whatever the
size. -/
def aidCeiling (adjustedCeiling : Rate) (size : Size) (relevantApplications : Cents) : Rate :=
  if relevantApplications > largeProjectThreshold then adjustedCeiling
  else baseCeiling + sizeBonus size

theorem ceiling_at_most_60 (adj : Rate) (s : Size) (a : Cents) (h : a ≤ largeProjectThreshold) :
    aidCeiling adj s a ≤ 60000 := by
  unfold largeProjectThreshold Cents at h
  unfold aidCeiling largeProjectThreshold
  rw [if_neg (Int.not_lt.mpr h)]
  cases s <;> decide

/-- Above the threshold the size of the company is irrelevant. -/
theorem large_project_size_irrelevant (adj : Rate) (s t : Size) (a : Cents) (h : a > largeProjectThreshold) :
    aidCeiling adj s a = aidCeiling adj t a := by
  simp [aidCeiling, h]

/-- Cliff at 50 M€ for a small company: 60 % at the threshold, the adjusted ceiling one cent above. -/
theorem small_company_cliff (adj : Rate) :
    aidCeiling adj .small largeProjectThreshold = 60000 ∧
    aidCeiling adj .small (largeProjectThreshold + 1) = adj := by
  constructor <;> simp [aidCeiling, largeProjectThreshold, baseCeiling, sizeBonus]

/-! ## Art. 46 — relocation conditions and recovery -/

/-- The same calendar date `k` years earlier / later. -/
def yearsBefore (t : Date) (k : Nat) : Date := ⟨t.y - k, t.m, t.d⟩
def yearsAfter (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DLR 24/2016/M [anexo] art. 46 n.º 1 a) (vigor 2018-01-10). Prior condition: no relocation to the aided
establishment in the two years before the aid request. `relocationDate` is `none` if there was none. -/
def noPriorRelocation (request : Date) (relocationDate : Option Date) : Bool :=
  match relocationDate with
  | none => true
  | some r => !(decide (yearsBefore request 2 ≤ r) && decide (r < request))

/-- Source: DLR 24/2016/M [anexo] art. 46 n.º 1 b) (vigor 2018-01-10). Commitment broken: the aided establishment is
relocated within two years after completion of the investment. -/
def commitmentBroken (completion : Date) (relocationDate : Option Date) : Bool :=
  match relocationDate with
  | none => false
  | some r => decide (completion < r) && decide (r ≤ yearsAfter completion 2)

/-- Source: DLR 24/2016/M [anexo] art. 46 n.º 1 (vigor 2018-01-10). Application admissible on this ground: proof of
no prior relocation and the commitment given. -/
def relocationConditionsMet (request : Date) (priorRelocation : Option Date) (commitmentGiven : Bool) : Bool :=
  noPriorRelocation request priorRelocation && commitmentGiven

/-- Source: DLR 24/2016/M [anexo] art. 46 n.º 3 (vigor 2018-01-10). Payment deadline after notification: 30 days. -/
def paymentDeadline (notification : Date) : Date := notification.addDays 30

/-- Outcome of art. 46 n.º 3 for a proven breach. -/
structure Recovery where
  totalLoss : Bool
  amountDue : Cents          -- tax revenue not collected plus compensatory interest
  enforcement : Bool         -- debt certificate extracted for tax enforcement
  deriving Repr

/-- Source: DLR 24/2016/M [anexo] art. 46 n.º 3 (vigor 2018-01-10). On proven breach of n.º 1, total loss of the
benefits; the beneficiary owes the uncollected revenue plus LGT compensatory interest (inputs) within 30 days of
notification; if unpaid by then, a debt certificate is extracted for enforcement. -/
def recovery (provenBreach : Bool) (revenueNotCollected compensatoryInterest : Cents)
    (notification : Date) (paidOn : Option Date) : Option Recovery :=
  if provenBreach then
    let paidInTime := match paidOn with
      | some p => decide (p ≤ paymentDeadline notification)
      | none => false
    some { totalLoss := true, amountDue := revenueNotCollected + compensatoryInterest,
           enforcement := !paidInTime }
  else none

/-- No recovery without proven breach (n.º 3 "em caso de comprovado incumprimento"). -/
theorem no_recovery_without_proof (r i : Cents) (n : Date) (p : Option Date) :
    recovery false r i n p = none := rfl

end Law.Acts.DLR_24_2016_M.P014
