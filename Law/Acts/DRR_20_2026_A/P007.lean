import Law.Common

/-!
# DRR 20/2026/A batch 007 — Azores regulation of care support for persons with Machado-Joseph
disease: eligibility, clarifications, ranking of applications, preliminary report, choice of the
home caregiver, the companion subsidy, its procedure, and the pilot project

## Articles formalized (text read from `data/dre.sqlite3`)
* `[anexo] art. 10`: eligibility (incapacity ≥ 60 % or loss of locomotion) and the supporting
  document (`supportEligible`).
* `[anexo] art. 14` n.º 2: clarifications within 5 working days (`clarificationTimely`).
* `[anexo] art. 15`: the 0–20 score in hundredths without rounding (`truncatedScore`), the 7-hour
  daily cap of the support network (`networkHoursOk`), decreasing order with the three tie-breakers
  (`ranksBefore`), ranking per municipality of residence (`sameRankingPool`).
* `[anexo] art. 22` n.º 2: prior hearing on the preliminary report within 10 working days
  (`preliminaryHearingTimely`).
* `[anexo] art. 30`: who may be the home caregiver (`caregiverAdmissible`), the validation of a
  caregiver chosen by the applicant (`contractMayBeConcluded`), selection methods
  (`selectionMethodAllowed`).
* `[anexo] art. 33`: who may be a companion and the ≥ 6 h/day condition of the subsidy
  (`companionSubsidyDue`).
* `[anexo] art. 34`: the subsidy request (`subsidyRequestGrantable`), false declarations as ground
  for refusal, hearing within 10 working days (`subsidyHearingTimely`).
* `[anexo] art. 37` n.os 1 and 3: three-month pilot (`pilotEnd`) and the final report within 30 days
  of its end (`pilotReportDue`).

## Modelling choices and readings
* Working days: `addWorkingDays` skips Saturdays, Sundays and a holiday predicate supplied as an
  input. A deadline of `n` working days from a notification ends on the `n`-th working day after it.
* Art. 37 n.º 3 says "30 dias" (not "úteis"); it is counted here as calendar days. Whether CPA
  counting applies was not examined.
* Art. 37 n.º 1 "três meses": month arithmetic, clamping the day to the last day of the target month.
* Art. 10: "grau de incapacidade igual ou superior a 60 %" with the degree in whole percent.
* Art. 15 n.º 4: "até às centésimas e sem arredondamento" = truncation of the exact score to
  hundredths; the score is given as a fraction `num/den` of points.
* Art. 15 n.º 5: the tie-breakers are sub-scores (higher wins). After the three tie-breakers two
  applications can still be tied (`tie_can_survive_all_breakers`); the text gives no further rule.
* Art. 30 n.º 2: "parente ou afim até ao 2.º grau da linha reta": only the straight line is barred,
  so siblings (2nd degree, collateral line) are admissible (`sibling_admissible`). The requirements of
  art. 11 of DLR 39/2023/A (not read) are an opaque `Bool` input. The public-interest waiver of n.º 3
  ("razões atendíveis de interesse público") is an input.
* Art. 34 n.º 2: the documents of art. 13 n.º 3 (not read) are an opaque `Bool` input.

## Notes (not findings)
* Art. 15 n.º 5 c) uses "condição funcional do candidato, aferida nos termos do Anexo II", which is
  not one of the n.º 3 criteria a)–g); Anexo II is not formalized here.
* Art. 33 n.º 1 requires regular and "não permanente" care; n.º 3 requires ≥ 6 h per day. Both are
  encoded; there is no upper bound in hours, so "não permanente" stays a judgment input.

## Left out
* Art. 14 n.º 1, art. 15 n.os 1–3 (who evaluates, list of criteria, Anexo II weights), art. 22 n.º 1,
  art. 30 n.º 5, art. 34 n.os 1, 3, 6, 7 and art. 37 n.º 2: procedure/competence without a decidable
  condition beyond what is encoded.

## Findings
None.
-/

namespace Law.Acts.DRR_20_2026_A.P007

open Law

/-! ## Working-day arithmetic -/

/-- Saturday (5) or Sunday (6). -/
def isWeekend (t : Date) : Bool := t.weekday ≥ 5

/-- First working day strictly after `t` (searches at most `fuel` days). -/
def nextWorkingDay (hol : Date → Bool) (t : Date) : (fuel : Nat) → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
      let u := t.addDays 1
      if isWeekend u || hol u then nextWorkingDay hol u fuel else u

/-- The `n`-th working day after `t`. -/
def addWorkingDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextWorkingDay hol (addWorkingDays hol t n) 30

/-- `d` is on or before the `n`-th working day after `start`. -/
def withinWorkingDays (hol : Date → Bool) (start d : Date) (n : Nat) : Bool :=
  decide (d ≤ addWorkingDays hol start n)

/-! ## Art. 10 — eligibility -/

/-- Source: DRR 20/2026/A [anexo] art. 10 n.º 1 (vigor 1900-01-01). Incapacity threshold in percent. -/
def incapacityThreshold : Nat := 60

/-- Source: DRR 20/2026/A [anexo] art. 10 n.os 1–2 (vigor 1900-01-01). Support (art. 9) is due to a
person diagnosed with Machado-Joseph disease with incapacity ≥ 60 % or, whatever the degree, who
lost locomotion, if a multi-purpose medical certificate or other suitable document is presented. -/
def supportEligible (diagnosedMJD : Bool) (incapacityPct : Nat) (lostLocomotion : Bool)
    (documentPresented : Bool) : Bool :=
  diagnosedMJD && (decide (incapacityThreshold ≤ incapacityPct) || lostLocomotion) &&
    documentPresented

theorem locomotion_loss_suffices_at_any_degree (pct : Nat) :
    supportEligible true pct true true = true := by
  simp [supportEligible]

theorem below_threshold_needs_locomotion_loss (pct : Nat) (h : pct < 60) (doc : Bool) :
    supportEligible true pct false doc = false := by
  simp [supportEligible, incapacityThreshold]; omega

/-! ## Art. 14 — clarifications -/

/-- Source: DRR 20/2026/A [anexo] art. 14 n.º 2 (vigor 1900-01-01). Clarifications requested under
n.º 1 must be sent by the applicant (or legal representative) within 5 working days of the request. -/
def clarificationTimely (hol : Date → Bool) (requested sent : Date) : Bool :=
  withinWorkingDays hol requested sent 5

-- Request on Friday 2026-12-11: the 5th working day (no holidays) is Friday 2026-12-18.
example : clarificationTimely (fun _ => false) ⟨2026, 12, 11⟩ ⟨2026, 12, 18⟩ = true := by decide +kernel
example : clarificationTimely (fun _ => false) ⟨2026, 12, 11⟩ ⟨2026, 12, 19⟩ = false := by decide +kernel

/-! ## Art. 15 — score and ranking -/

/-- Source: DRR 20/2026/A [anexo] art. 15 n.º 4 (vigor 1900-01-01). Final score in hundredths of a
point (0..2000), truncated ("sem arredondamento") from the exact score `num/den` points, capped at 20. -/
def truncatedScore (num den : Nat) : Nat := min 2000 ((100 * num) / den)

theorem truncatedScore_le_exact (num den : Nat) :
    truncatedScore num den * den ≤ 100 * num := by
  unfold truncatedScore
  have h := Nat.div_mul_le_self (100 * num) den
  have : min 2000 (100 * num / den) ≤ 100 * num / den := Nat.min_le_right _ _
  exact Nat.le_trans (Nat.mul_le_mul_right den this) h

theorem truncatedScore_le_20 (num den : Nat) : truncatedScore num den ≤ 2000 :=
  Nat.min_le_left _ _

/-- Source: DRR 20/2026/A [anexo] art. 15 n.º 3 g) (vigor 1900-01-01). The support network to
implement has a maximum amplitude of seven hours per day. -/
def networkHoursOk (dailyHours : Nat) : Bool := decide (dailyHours ≤ 7)

/-- An application as seen by the ranking. -/
structure Application where
  /-- applicant identifier -/
  id : Nat
  /-- final score, hundredths of a point (n.º 4) -/
  score : Nat
  /-- sub-score: sustainability of the available support network (n.º 5 a)) -/
  availableNetwork : Nat
  /-- sub-score: sustainability of the network to implement (n.º 5 b)) -/
  networkToImplement : Nat
  /-- sub-score: functional condition (Anexo II) (n.º 5 c)) -/
  functionalCondition : Nat
  /-- municipality of residence (n.º 6) -/
  municipality : Nat
  deriving DecidableEq, Repr

/-- Source: DRR 20/2026/A [anexo] art. 15 n.os 4–5 (vigor 1900-01-01). `a` ranks strictly before `b`:
decreasing score, then successively the available network, the network to implement and the
functional condition (higher first). -/
def ranksBefore (a b : Application) : Bool :=
  a.score > b.score ||
  (a.score == b.score && (a.availableNetwork > b.availableNetwork ||
  (a.availableNetwork == b.availableNetwork && (a.networkToImplement > b.networkToImplement ||
  (a.networkToImplement == b.networkToImplement && a.functionalCondition > b.functionalCondition)))))

/-- Source: DRR 20/2026/A [anexo] art. 15 n.º 6 (vigor 1900-01-01). Save contrary provision, two
applications are ranked against each other only within the same municipality of residence. -/
def sameRankingPool (a b : Application) : Bool := a.municipality == b.municipality

theorem higher_score_wins (a b : Application) (h : a.score > b.score) :
    ranksBefore a b = true := by
  simp [ranksBefore, h]

theorem ranksBefore_irrefl (a : Application) : ranksBefore a a = false := by
  simp [ranksBefore]

/-- After all three tie-breakers two different applicants in the same municipality may remain
tied: art. 15 has no further rule. -/
theorem tie_can_survive_all_breakers :
    ∃ a b : Application, a.id ≠ b.id ∧ sameRankingPool a b = true ∧
      ranksBefore a b = false ∧ ranksBefore b a = false :=
  ⟨⟨1, 1500, 3, 3, 3, 7⟩, ⟨2, 1500, 3, 3, 3, 7⟩, by decide, by decide, by decide, by decide⟩

/-! ## Art. 22 — preliminary report -/

/-- Source: DRR 20/2026/A [anexo] art. 22 n.º 2 (vigor 1900-01-01). Applicants may comment in writing
on the preliminary report (prior hearing) within 10 working days of its notification. -/
def preliminaryHearingTimely (hol : Date → Bool) (notified answered : Date) : Bool :=
  withinWorkingDays hol notified answered 10

/-! ## Art. 30 — home caregiver -/

/-- Relationship of the proposed caregiver to the applicant. `straightDegree k`: relative or in-law
(afim) in the straight line, degree `k`; `collateralDegree k`: relative or in-law in the collateral
line, degree `k`. -/
inductive Relation where
  | spouse
  | deFactoPartner
  | straightDegree (k : Nat)
  | collateralDegree (k : Nat)
  | none
  deriving DecidableEq, Repr

/-- Source: DRR 20/2026/A [anexo] art. 30 n.º 2 (vigor 1900-01-01). Barred relationships: spouse,
de facto partner, relative or in-law up to the 2nd degree of the straight line. -/
def barredRelation : Relation → Bool
  | .spouse => true
  | .deFactoPartner => true
  | .straightDegree k => decide (1 ≤ k ∧ k ≤ 2)
  | .collateralDegree _ => false
  | .none => false

/-- Source: DRR 20/2026/A [anexo] art. 30 n.os 1–3 (vigor 1900-01-01). The home caregiver (named by
the applicant or assigned by the framework entity) must meet art. 11 of DLR 39/2023/A (input) and
not be in a barred relationship, unless the bar is waived, with reasons, for public interest. -/
def caregiverAdmissible (meetsArt11DLR39_2023 : Bool) (rel : Relation)
    (publicInterestWaiver : Bool) : Bool :=
  meetsArt11DLR39_2023 && (!barredRelation rel || publicInterestWaiver)

/-- Source: DRR 20/2026/A [anexo] art. 30 n.º 4 (vigor 1900-01-01). When the caregiver is chosen by
the applicant, the service contract requires validation by the framework entity. -/
def contractMayBeConcluded (chosenByApplicant validatedByEntity : Bool) : Bool :=
  !chosenByApplicant || validatedByEntity

/-- Selection methods of art. 30. -/
inductive SelectionMethod where
  | curricular | interview | psychological
  deriving DecidableEq, Repr

/-- Source: DRR 20/2026/A [anexo] art. 30 n.os 6–7 (vigor 1900-01-01). Curricular evaluation and
interview always; psychological evaluation only in justified cases. -/
def selectionMethodAllowed (justifiedCase : Bool) : SelectionMethod → Bool
  | .curricular => true
  | .interview => true
  | .psychological => justifiedCase

theorem sibling_admissible (art11 : Bool) (h : art11 = true) :
    caregiverAdmissible art11 (.collateralDegree 2) false = true := by
  simp [caregiverAdmissible, barredRelation, h]

theorem grandparent_barred_without_waiver (art11 : Bool) :
    caregiverAdmissible art11 (.straightDegree 2) false = false := by
  simp [caregiverAdmissible, barredRelation]

theorem waiver_cannot_cure_art11 (rel : Relation) (w : Bool) :
    caregiverAdmissible false rel w = false := by
  simp [caregiverAdmissible]

/-! ## Art. 33 — companion -/

/-- Source: DRR 20/2026/A [anexo] art. 33 n.º 3 (vigor 1900-01-01). Minimum effective accompaniment,
hours per day. -/
def minCompanionHours : Nat := 6

/-- Source: DRR 20/2026/A [anexo] art. 33 n.os 1–3 (vigor 1900-01-01). The companion subsidy is
granted and maintained to whoever provides regular, non-permanent care (judgment inputs) for at
least 6 hours per day; family ties and paid work are irrelevant (no parameter). -/
def companionSubsidyDue (regularCare nonPermanent : Bool) (effectiveHoursPerDay : Nat) : Bool :=
  regularCare && nonPermanent && decide (minCompanionHours ≤ effectiveHoursPerDay)

theorem companion_monotone_in_hours (r p : Bool) (x y : Nat) (hle : x ≤ y)
    (hx : companionSubsidyDue r p x = true) : companionSubsidyDue r p y = true := by
  simp only [companionSubsidyDue, minCompanionHours, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨hx.1, Nat.le_trans hx.2 hle⟩

/-! ## Art. 34 — subsidy procedure -/

/-- Source: DRR 20/2026/A [anexo] art. 34 n.os 1, 2 and 4 (vigor 1900-01-01). A companion-subsidy
request can be granted only if submitted on the form, with the documents of art. 13 n.º 3 listed in
n.º 2 (input), and without false declarations (which are ground for refusal). -/
def subsidyRequestGrantable (formSubmitted documentsDelivered falseDeclarations : Bool)
    (substantiveConditions : Bool) : Bool :=
  formSubmitted && documentsDelivered && !falseDeclarations && substantiveConditions

/-- Source: DRR 20/2026/A [anexo] art. 34 n.º 5 (vigor 1900-01-01). Prior hearing on the draft final
decision within 10 working days of its notification. -/
def subsidyHearingTimely (hol : Date → Bool) (notified answered : Date) : Bool :=
  withinWorkingDays hol notified answered 10

theorem false_declaration_bars (f d s : Bool) :
    subsidyRequestGrantable f d true s = false := by
  simp [subsidyRequestGrantable]

/-! ## Art. 37 — pilot project -/

/-- Add `k` months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DRR 20/2026/A [anexo] art. 37 n.º 1 (vigor 1900-01-01). The pilot of the home-caregiver
support lasts three months from the date fixed for the start of its operation. -/
def pilotEnd (start : Date) : Date := addMonths start 3

/-- Source: DRR 20/2026/A [anexo] art. 37 n.º 3 (vigor 1900-01-01). The final evaluation report is due
within 30 days after the end of the pilot (calendar days). -/
def pilotReportDue (start : Date) : Date := (pilotEnd start).addDays 30

example : pilotEnd ⟨2026, 11, 30⟩ = ⟨2027, 2, 28⟩ := by decide +kernel
example : pilotReportDue ⟨2026, 11, 30⟩ = ⟨2027, 3, 30⟩ := by decide +kernel

end Law.Acts.DRR_20_2026_A.P007
