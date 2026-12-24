import Law.Common
import Law.Prazos.Auxiliares
import Law.Prazos.Counting

/-!
# Varios batch 1975: fishing VMS exemption (Portaria 286-D/2014), FATCA reporting (Portaria 302-A/2016),
# Maritime Police training course (Portaria 251/2016), sugar-drinks tax warehouses (Portaria 32/2017),
# hunting training grounds (Portaria 147/2018), Portaria 303/2018 entry into force, LPG solidarity tariff
# pilot (Portaria 240/2018), consortium board (Portaria 60/2021)

## Articles formalized
* Portaria 286-D/2014 art. 3 (who may declare, vessel length 12-15 m, 20th working day before the start).
* Portaria 302-A/2016 art. 3 (31 July deadline, balance reference date, items per account type, date of birth
  fallback, 2015-2016 NPFI payments) and art. 6 (2014-2015 information by 2016-12-31).
* Portaria 251/2016 art. 4 (1413 h, 15 months, 2-month stage), art. 5 (four attendance regimes), art. 6
  (interruption and readmission within 2 years), art. 8 (exclusion: grade, absences 15 %, extension to 20 %, stage
  absences), art. 12 (0-20 scale, approval ≥ 10 in each module).
* Portaria 32/2017 art. 5 (tax warehouse requirements, 10-day decision), art. 13 (semiannual declaration
  deadlines), art. 15 (transitional regime: 15 + 5 days, stock at 2017-02-01, communication by 15 April unless
  tax < 10 €, exception for non-retailers).
* Portaria 147/2018 art. 3 (area and number caps), art. 4 (dog trial window, 15-day notice, use after signalling),
  art. 5 (revocation), art. 7 (6 years, 2-month renewal notice, concession term, 10-day trial grounds), art. 8
  (one year to inform ICNF).
* Portaria 303/2018 art. 23 (entry into force the day after publication, retroactive effects of arts. 14 and 19).
* Portaria 240/2018 art. 1 (one-year pilot), art. 2 (eligibility, monthly bottle caps), art. 3 (municipalities:
  30 days, 7 h/day, 5 working days), art. 4 (operators: 48 h, 30 days), art. 5 (solidarity price formula), art. 7
  (quarterly reports, final report within 30 days).
* Portaria 60/2021 art. 12 (11-member board, 4-year term, absolute majority of those present, casting vote).

## Modelling choices and readings
* Lengths in centimetres, areas in hundredths of a hectare, power in tenths of kVA, money in cents (the LPG price
  components in cents per tonne, so the 410 €/t and 495 €/t spreads are exact).
* Working days are an input predicate `isWorkingDay`; "até ao 20.º dia útil anterior" is read as: at least 20 working
  days in [submission, start).
* Periods in days are calendar days counted from the day after the trigger (`addDays`); periods in months or years
  end on the corresponding day, or the last day of the month if there is none (`addMonths`). Entry-into-force dates
  not stated in the batch articles are parameters.
* Portaria 251/2016 art. 8 n.º 2 / n.º 5 «ampliar até 20 % do número de faltas»: reading A (main) raises the absence
  threshold from 15 % up to 20 % of the hours; reading B raises the number of admissible absences by up to 20 %
  (15 % × 1,2 = 18 %). They differ for absences between 18 % and 20 % (`extension_readings_differ`).
* Portaria 251/2016 art. 8 n.º 4: one absence = one full day or two half-days, so stage absences are
  `fullDays + halfDays / 2`.
* Portaria 240/2018 art. 2 n.º 8: the T3 and T5 caps are read as independent caps per type. N.º 9 replaces the T5
  monthly cap by an annual cap of 16 for households of more than 4 members, so such a household may buy all 16 in one
  month (`large_household_t5_in_one_month`); its cumulative cap is never below the base one within 16 months.
* Portaria 240/2018 art. 5: the price is kept exact, in units of 10⁻⁵ cent per tonne (`(sum) × (100000 + IVA)`);
  the statute states no rounding.
* Portaria 60/2021 art. 12 n.º 6: a motion passes when yes votes exceed half the members present; on a tie (yes =
  no) the president's vote decides. With abstentions a motion may have more yes than no and still fail
  (`abstention_blocks_plurality`).
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Notes (not findings)
* Portaria 302-A/2016 art. 6 sets 2016-12-31 for the 2014 and 2015 information; art. 3 n.º 1 alone would give
  2015-07-31 and 2016-07-31, both before the Portaria's publication (2016-12-02); art. 6 is the special rule
  (`art6_later_than_art3`).
* Portaria 251/2016: the fixed regimes (≥ 7 + 30 + 120 days) leave the open regime from day 157 at the earliest (`fixed_regimes_fit`).
  Art. 12 n.º 2 approval coincides with not being excluded under art. 8 n.º 1 a) apart from the extracurricular
  module (`approval_iff_no_grade_exclusion`).
* Portaria 147/2018 art. 4 n.º 3 (trial days + 5 preceding days) and art. 7 n.º 4 (at most 10 days including the 5
  preceding) both apply; they agree exactly when the trial lasts at most 5 days (`trial_windows_agree`); for longer
  trials the 10-day cap is the binding one. The area cap of art. 3 n.º 1 is monotone and continuous at 1000 ha
  (`areaCap_mono`, `areaCap_continuous_at_1000`).
* Portaria 32/2017 art. 15 n.º 2: the 15-day request period (from 2017-01-18) ends after the 2017-02-01 reference
  date of n.º 3. Portaria 240/2018 art. 3 n.º 1 c) cites "Portaria n.º 240/2018" (itself) — a self-reference.
* Portaria 60/2021 art. 12: 2 × 4 (art. 1 a) to d)) + 1 + 2 = 11, consistent with the stated total.

## Left out
Content of the FATCA items (names, NIF, account numbers) beyond which items are due; the Anexo models; DGEG/ENSE
data-flow details (art. 2 n.º 4, 6, 7; art. 3 n.º 1 d)-n)); judgement-based exclusion grounds (inputs).
-/

namespace Law.Acts.Varios.P1975

open Law
open Law.Prazos (dentroDeDiasUteis mesesAntes porData)

/-! ## Date helpers -/

/-- Add `k` calendar months; if the target month is shorter, end on its last day. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Number of working days `d` with `a ≤ d < b`. -/
def workingDaysIn (isWorkingDay : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter (fun k => isWorkingDay (a.addDays k))).length

/-! ## Portaria 286-D/2014 -/

/-- Who files the declaration. -/
inductive Declarant | holder | legalRepresentative | delegatedProducerOrg | delegatedAssociation | other
  deriving DecidableEq, Repr

/-- Source: Portaria 286-D/2014 [decreto] art. 3 n.º 1 (vigor 1900-01-01). The holder or legal representative files; n.º 2: or a producer organisation / sector association the holder belongs to and has delegated. -/
def declarantAllowed : Declarant → (memberAndDelegated : Bool) → Bool
  | .holder, _ => true
  | .legalRepresentative, _ => true
  | .delegatedProducerOrg, d => d
  | .delegatedAssociation, d => d
  | .other, _ => false

/-- Source: Portaria 286-D/2014 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Vessel length overall (cm) at least 12 m and below 15 m, meeting art. 2 n.º 1 a) or b) (inputs). -/
def vesselCovered (lengthCm : Nat) (territorialWatersOnly atSeaAtMost24h : Bool) : Bool :=
  decide (1200 ≤ lengthCm) && decide (lengthCm < 1500) && (territorialWatersOnly || atSeaAtMost24h)

/-- Source: Portaria 286-D/2014 [decreto] art. 3 n.º 3 (vigor 1900-01-01). The e-mail must be sent on or before the 20th working day before the intended start: at least 20 working days in [submission, start). -/
def declarationTimely (isWorkingDay : Date → Bool) (submission start : Date) : Bool :=
  decide (20 ≤ workingDaysIn isWorkingDay submission start)

/-- Source: Portaria 286-D/2014 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Valid exemption declaration: covered vessel, allowed declarant, timely e-mail. -/
def declarationValid (isWorkingDay : Date → Bool) (lengthCm : Nat) (tw h24 : Bool)
    (who : Declarant) (memberAndDelegated : Bool) (submission start : Date) : Bool :=
  vesselCovered lengthCm tw h24 && declarantAllowed who memberAndDelegated &&
    declarationTimely isWorkingDay submission start

/-- 20 working days need at least 20 calendar days. -/
theorem timely_needs_20_days (w : Date → Bool) (s t : Date)
    (h : declarationTimely w s t = true) : 20 ≤ t.toDays - s.toDays := by
  simp only [declarationTimely, workingDaysIn, decide_eq_true_eq] at h
  have := List.length_filter_le (fun k => w (s.addDays k)) (List.range (t.toDays - s.toDays))
  simp at this
  omega

/-! ## Portaria 302-A/2016 -/

/-- Source: Portaria 302-A/2016 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Information on calendar year `y` is due by 31 July of the following year. -/
def reportDeadline (y : Nat) : Date := ⟨y + 1, 7, 31⟩

/-- Moment of the reported balance. -/
inductive BalanceMoment | jan1st2015 | yearEnd (y : Nat) | beforeClosure
  deriving DecidableEq, Repr

/-- Source: Portaria 302-A/2016 [decreto] art. 3 n.º 1 d) (vigor 1900-01-01). Balance at 0 h of 2015-01-01 for the first report, then at the end of each calendar year, or immediately before closure if the account was closed that year. -/
def balanceMoment (reportYear : Nat) (closedInYear : Bool) : BalanceMoment :=
  if reportYear ≤ 2014 then .jan1st2015
  else if closedInYear then .beforeClosure else .yearEnd reportYear

inductive AccountType | custodial | depository | other
  deriving DecidableEq, Repr

/-- Additional items of n.º 2. -/
inductive Item | grossInterest | grossDividends | grossOtherIncome | grossProceeds | depositInterest
  | grossPaymentsIncludingRedemptions
  deriving DecidableEq, Repr

/-- Source: Portaria 302-A/2016 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Additional items per account type. -/
def additionalItems : AccountType → List Item
  | .custodial => [.grossInterest, .grossDividends, .grossOtherIncome, .grossProceeds]
  | .depository => [.depositInterest]
  | .other => [.grossPaymentsIncludingRedemptions]

/-- Source: Portaria 302-A/2016 [decreto] art. 3 n.º 5 (vigor 1900-01-01). Date of birth is reported for accounts held on 2014-06-30 when the US TIN is not in the records and the date of birth is. -/
def reportDateOfBirth (heldOn20140630 tinInRecords dobInRecords : Bool) : Bool :=
  heldOn20140630 && !tinInRecords && dobInRecords

/-- Source: Portaria 302-A/2016 [decreto] art. 3 n.º 6 (vigor 1900-01-01). Payments to non-participating FIs are reported only for 2015 and 2016. -/
def reportNpfiPayments (y : Nat) : Bool := y == 2015 || y == 2016

/-- Source: Portaria 302-A/2016 [decreto] art. 6 (vigor 1900-01-01). Information on 2014 and 2015 is due by 2016-12-31; other years follow art. 3 n.º 1. -/
def effectiveDeadline (y : Nat) : Date :=
  if y == 2014 || y == 2015 then ⟨2016, 12, 31⟩ else reportDeadline y

theorem art6_later_than_art3 :
    reportDeadline 2014 < effectiveDeadline 2014 ∧ reportDeadline 2015 < effectiveDeadline 2015 ∧
    effectiveDeadline 2016 = ⟨2017, 7, 31⟩ := by decide

/-! ## Portaria 251/2016 -/

/-- Source: Portaria 251/2016 [corpo] art. 4 n.º 1 (vigor 2022-01-21). CFAPM hours. -/
def courseHours : Nat := 1413

/-- Source: Portaria 251/2016 [corpo] art. 4 n.º 2 (vigor 2022-01-21). The course, breaks included, must end within 15 months of its start. -/
def courseWithinMaxDuration (start finish : Date) : Bool := decide (finish ≤ addMonths start 15)

/-- Source: Portaria 251/2016 [corpo] art. 4 n.º 3 (vigor 2022-01-21). The 2-month stage follows course completion; returns its last day. -/
def stageEnd (courseCompletion : Date) : Date := addMonths courseCompletion 2

inductive Regime | embarque | internato | semiaberto | aberto
  deriving DecidableEq, Repr

/-- Source: Portaria 251/2016 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Regime on course day `d` (0-based): boarding for `e` days (at least 7, checked by `boardingValid`), then 30 days boarding school, 120 days semi-open, then open. -/
def regimeOnDay (e d : Nat) : Regime :=
  if d < e then .embarque
  else if d < e + 30 then .internato
  else if d < e + 150 then .semiaberto
  else .aberto

/-- Source: Portaria 251/2016 [corpo] art. 5 n.º 1 a) (vigor 1900-01-01). Boarding period never under 7 days. -/
def boardingValid (e : Nat) : Bool := decide (7 ≤ e)

/-- The open regime starts on day `e + 150`, at the earliest day 157 (boarding of 7 days). -/
theorem fixed_regimes_fit (e d : Nat) (h : boardingValid e = true) :
    (regimeOnDay e d = .aberto ↔ e + 150 ≤ d) ∧ 157 ≤ e + 150 := by
  simp only [boardingValid, decide_eq_true_eq] at h
  simp only [regimeOnDay]
  constructor
  · split <;> (try split) <;> (try split) <;> simp <;> omega
  · omega

/-- Source: Portaria 251/2016 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Interruption: at the trainee's request, or justified sickness absences reaching one tenth of the course days when the Pedagogical Council finds they impede progress; n.º 2: decided by the Commander-General on a favourable opinion. -/
def interruptionAllowed (requested : Bool) (sickAbsenceDays courseDays : Nat)
    (councilFindsImpediment councilFavourable : Bool) : Bool :=
  (requested || (decide (courseDays ≤ 10 * sickAbsenceDays) && councilFindsImpediment)) && councilFavourable

/-- Source: Portaria 251/2016 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Readmission to the next course starting within 2 years of the interruption request; n.º 4: council opinion, medical exams and fitness tests; n.º 5 applies the same to the stage. -/
def readmissionAllowed (interruptionRequest nextCourseStart : Date)
    (councilFavourable medicalOk fitnessOk : Bool) : Bool :=
  decide (nextCourseStart ≤ addMonths interruptionRequest 24) && councilFavourable && medicalOk && fitnessOk

/-- A module grade (0-20) and whether it is the extracurricular module. -/
structure ModuleResult where
  grade : Nat
  extracurricular : Bool

/-- Source: Portaria 251/2016 [corpo] art. 8 n.º 1 a) (vigor 1900-01-01). Excluded when any module other than Atividades Extracurriculares is graded below 10. -/
def gradeExclusion (rs : List ModuleResult) : Bool :=
  rs.any (fun r => !r.extracurricular && decide (r.grade < 10))

/-- Source: Portaria 251/2016 [corpo] art. 8 n.º 1 c) (vigor 1900-01-01). Absence threshold in per mille: 150 (15 %), raised under n.º 2 by an exceptional decision up to 200 (reading A). -/
def absenceThresholdA (grantedPerMille : Nat) : Nat := max 150 (min grantedPerMille 200)

/-- Source: Portaria 251/2016 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Reading B: the admissible number of absences grows by up to 20 %, i.e. the 15 % threshold up to 18 %. -/
def absenceThresholdB (increasePct : Nat) : Nat := 150 * (100 + min increasePct 20) / 100

/-- Source: Portaria 251/2016 [corpo] art. 8 n.º 1 c) (vigor 1900-01-01). Excluded when absences in some discipline reach the threshold (per mille of the hours foreseen). -/
def absenceExclusion (thresholdPerMille : Nat) (perDiscipline : List (Nat × Nat)) : Bool :=
  perDiscipline.any (fun (absent, hours) => decide (thresholdPerMille * hours ≤ 1000 * absent))

/-- Source: Portaria 251/2016 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Exclusion from the CFAPM: grade, misconduct (input), absences, criminal conviction affecting police functions (input). -/
def courseExclusion (rs : List ModuleResult) (misconduct : Bool) (thresholdPerMille : Nat)
    (absences : List (Nat × Nat)) (conviction : Bool) : Bool :=
  gradeExclusion rs || misconduct || absenceExclusion thresholdPerMille absences || conviction

/-- Source: Portaria 251/2016 [corpo] art. 8 n.º 4 (vigor 1900-01-01). A stage absence is a full day or two half-days, consecutive or not. -/
def stageAbsences (fullDays halfDays : Nat) : Nat := fullDays + halfDays / 2

/-- Source: Portaria 251/2016 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Exclusion from the EFAPM: conduct, technical difficulty beyond inexperience, misconduct, conviction, failure (inputs), or absences reaching 15 % of the stage days (n.º 5: up to 20 %). -/
def stageExclusion (ethics technical misconduct conviction failed : Bool) (thresholdPerMille : Nat)
    (fullDays halfDays stageDays : Nat) : Bool :=
  ethics || technical || misconduct || conviction || failed ||
    decide (thresholdPerMille * stageDays ≤ 1000 * stageAbsences fullDays halfDays)

/-- Source: Portaria 251/2016 [corpo] art. 12 (vigor 1900-01-01). Grades on 0-20; approval requires at least 10 in every module (art. 8 n.º 1 a) exempts the extracurricular module). -/
def courseApproved (rs : List ModuleResult) : Bool :=
  rs.all (fun r => r.extracurricular || decide (10 ≤ r.grade))

theorem approval_iff_no_grade_exclusion (rs : List ModuleResult) :
    courseApproved rs = !gradeExclusion rs := by
  induction rs with
  | nil => rfl
  | cons r rs ih =>
    simp only [courseApproved, gradeExclusion, List.all_cons, List.any_cons] at *
    rw [ih]; cases r.extracurricular <;> by_cases h : 10 ≤ r.grade <;> simp [h] <;> omega

/-- 19 % absences in a 100-hour discipline: excluded under reading B, not under reading A, both at maximum extension. -/
theorem extension_readings_differ :
    absenceExclusion (absenceThresholdA 200) [(19, 100)] = false ∧
    absenceExclusion (absenceThresholdB 20) [(19, 100)] = true := by decide

/-! ## Portaria 32/2017 -/

inductive Warehouse | production | storage
  deriving DecidableEq, Repr

/-- Source: Portaria 32/2017 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Production: non-alcoholic beverage manufacturing activity and an annual production plan; n.º 3 storage: wholesale licence unless the main activity is storage services. -/
def warehouseRequirementsMet : Warehouse → (manufactures plan wholesale storageServices : Bool) → Bool
  | .production, m, p, _, _ => m && p
  | .storage, _, _, w, s => w || s

/-- Source: Portaria 32/2017 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Once requirements are met, the director communicates the authorisation within 10 days. -/
def authorisationDeadline (requirementsVerified : Date) : Date := requirementsVerified.addDays 10

/-- Source: Portaria 32/2017 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Semiannual declaration for exempt drinks: first half by 15 July of the year, second half by 15 January of the next year. -/
def semiannualDeadline (y : Nat) (firstHalf : Bool) : Date :=
  if firstHalf then ⟨y, 7, 15⟩ else ⟨y + 1, 1, 15⟩

/-- Source: Portaria 32/2017 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Publication date (DR of 2017-01-18); requests within 15 days of it. -/
def publication32 : Date := ⟨2017, 1, 18⟩

/-- Source: Portaria 32/2017 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Last day to request the status; the director decides within 5 days of the request. -/
def transitionalRequestDeadline : Date := publication32.addDays 15

/-- Source: Portaria 32/2017 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Decision deadline for a request filed on `r`. -/
def transitionalDecisionDeadline (r : Date) : Date := r.addDays 5

/-- Source: Portaria 32/2017 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Stock held on 2017-02-01 is taxed, deemed produced, imported or acquired on that date. -/
def stockReferenceDate : Date := ⟨2017, 2, 1⟩

/-- Source: Portaria 32/2017 [corpo] art. 15 n.º 7 (vigor 1900-01-01). Retailers holding untaxed drinks after 2017-03-31 communicate quantities by 15 April unless the tax due is under 10 €; n.º 8: sellers without direct sales to final consumers must instead release for consumption immediately. -/
def mustCommunicate (holdsUntaxedAfterMarch31 sellsToFinalConsumers : Bool) (taxDue : Cents) : Bool :=
  holdsUntaxedAfterMarch31 && sellsToFinalConsumers && decide (1000 ≤ taxDue)

/-- Source: Portaria 32/2017 [corpo] art. 15 n.º 7 (vigor 1900-01-01). Communication deadline. -/
def communicationDeadline : Date := ⟨2017, 4, 15⟩

theorem request_period_ends_after_stock_date :
    transitionalRequestDeadline = ⟨2017, 2, 2⟩ ∧ stockReferenceDate < transitionalRequestDeadline := by
  decide +kernel

/-! ## Portaria 147/2018 -/

/-- Source: Portaria 147/2018 [corpo] art. 3 n.º 1 (vigor 2018-12-12). Maximum area (hundredths of ha) of a training ground or contiguous grounds: 100 ha, or 10 % of the hunting zone if it exceeds 1000 ha; n.º 4: dog / Saint Hubert trials up to 1000 ha. -/
def areaCap (zoneArea : Option Nat) (dogTrial : Bool) : Nat :=
  if dogTrial then 100000
  else match zoneArea with
    | some z => if 100000 < z then z / 10 else 10000
    | none => 10000

theorem areaCap_mono (z₁ z₂ : Nat) (h : z₁ ≤ z₂) : areaCap (some z₁) false ≤ areaCap (some z₂) false := by
  simp only [areaCap, Bool.false_eq_true, ite_false]
  by_cases h1 : 100000 < z₁ <;> by_cases h2 : 100000 < z₂ <;> simp [h1, h2] <;> omega

theorem areaCap_continuous_at_1000 :
    areaCap (some 100000) false = 10000 ∧ areaCap (some 100010) false = 10001 := by decide

/-- Where the ground lies. -/
inductive Terrain | zcaOrZct | otherZone | unordered
  deriving DecidableEq, Repr

/-- Source: Portaria 147/2018 [corpo] art. 3 n.º 2 (vigor 2018-12-12). At most three grounds per ZCA/ZCT; n.º 3: three per entity on unordered land; n.º 4: dog trials excepted. -/
def countAllowed (t : Terrain) (dogTrial : Bool) (existing : Nat) : Bool :=
  dogTrial || match t with
    | .zcaOrZct => decide (existing + 1 ≤ 3)
    | .unordered => decide (existing + 1 ≤ 3)
    | .otherZone => true

/-- Source: Portaria 147/2018 [corpo] art. 4 n.º 3 (vigor 1900-01-01). A dog-trial ground operates only on the trial days and the five preceding days. -/
def trialOperationAllowed (firstTrialDay : Date) (trialDays : Nat) (d : Date) : Bool :=
  decide (firstTrialDay.toDays ≤ d.toDays + 5) && decide (d.toDays < firstTrialDay.toDays + trialDays)

/-- Source: Portaria 147/2018 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Trial requests at least 15 days before the trial. -/
def trialRequestTimely (request trial : Date) : Bool := decide (request.toDays + 15 ≤ trial.toDays)

/-- Source: Portaria 147/2018 [corpo] art. 4 n.º 6 (vigor 1900-01-01). Use only from signalling onwards. -/
def useAllowed (signalled : Option Date) (d : Date) : Bool :=
  match signalled with | some s => decide (s ≤ d) | none => false

/-- Source: Portaria 147/2018 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Revoked if not signalled within six months of authorisation, except in ZCA/ZCT; n.º 1: also on breach of the rules (input). -/
def revoked (t : Terrain) (authorised : Date) (signalled : Option Date) (today : Date) (breach : Bool) : Bool :=
  breach || (t != .zcaOrZct && decide (addMonths authorised 6 < today) &&
    match signalled with | some s => decide (addMonths authorised 6 < s) | none => true)

/-- Source: Portaria 147/2018 [corpo] art. 7 n.º 4 (vigor 2018-12-12). Dog-trial grounds: authorised for at most 10 days, including the 5 days before the trials. -/
def trialAuthorisationDays (trialDays : Nat) : Nat := min (trialDays + 5) 10

/-- Source: Portaria 147/2018 [corpo] art. 7 n.º 1 (vigor 2018-12-12). End of validity outside ZCA/ZCT: 6 years; for municipalities at most 6 years, ending earlier when they stop managing the municipal zone; n.º 3: in ZCA/ZCT until the concession ends. -/
def validityEnd (t : Terrain) (start : Date) (municipalityCease : Option Date) (concessionEnd : Date) : Date :=
  if t == .zcaOrZct then concessionEnd
  else
    let e := addMonths start 72
    match municipalityCease with
    | some c => if c < e then c else e
    | none => e

/-- Source: Portaria 147/2018 [corpo] art. 7 n.º 2 (vigor 2018-12-12); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Renewal outside hunting zones must be requested at least 2
months before the term. -/
def renewalTimely (request validityEnd : Date) : Bool :=
  decide (request ≤ mesesAntes validityEnd 2)

/-- Request of 31 December for a term on 28 February: the last day was 28 December. -/
example : renewalTimely ⟨2025, 12, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Art. 4 n.º 3 and art. 7 n.º 4 give the same window exactly when the trial lasts at most 5 days. -/
theorem trial_windows_agree (n : Nat) : trialAuthorisationDays n = n + 5 ↔ n ≤ 5 := by
  simp only [trialAuthorisationDays]; omega

/-- Source: Portaria 147/2018 [corpo] art. 8 (vigor 1900-01-01). Holders of grounds outside hunting zones who wish to continue inform ICNF within one year of the Portaria's entry into force (parameter). -/
def informDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 12

/-! ## Portaria 303/2018 -/

/-- Source: Portaria 303/2018 [corpo] art. 23 n.º 1 (vigor 1900-01-01). In force the day after publication (DR of 2018-11-26). -/
def entry303 : Date := (⟨2018, 11, 26⟩ : Date).addDays 1

/-- Source: Portaria 303/2018 [corpo] art. 23 n.º 2 (vigor 1900-01-01). The amendment (art. 14) of art. 8 of Portaria 145/2016 has effect from 2018-04-30. -/
def art14AmendmentApplies (d : Date) : Bool := decide ((⟨2018, 4, 30⟩ : Date) ≤ d)

/-- Source: Portaria 303/2018 [corpo] art. 23 n.º 3 (vigor 1900-01-01). The amendment (art. 19) of art. 2 of Portaria 301-B/2016 applies from 2016-12-01 to 2018-04-13 only. -/
def art19AmendmentApplies (d : Date) : Bool :=
  decide ((⟨2016, 12, 1⟩ : Date) ≤ d) && decide (d ≤ (⟨2018, 4, 13⟩ : Date))

/-- Both effects are retroactive; the art. 19 amendment applies only to a period already over at entry into force. -/
theorem retroactive_effects :
    entry303 = ⟨2018, 11, 27⟩ ∧ art14AmendmentApplies ⟨2018, 5, 1⟩ = true ∧
    art19AmendmentApplies entry303 = false := by decide +kernel

/-! ## Portaria 240/2018 -/

/-- Source: Portaria 240/2018 [decreto] art. 1 n.º 3 (vigor 1900-01-01). The pilot lasts one year from the first Protocol. -/
def pilotEnd (firstProtocol : Date) : Date := addMonths firstProtocol 12

/-- Source: Portaria 240/2018 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Evaluation report within 30 days after the pilot; n.º 1 quarterly monitoring reports. -/
def evaluationReportDeadline (firstProtocol : Date) : Date := (pilotEnd firstProtocol).addDays 30

/-- Source: Portaria 240/2018 [decreto] art. 2 n.º 1 (vigor 2019-05-30). Eligibility: social electricity tariff beneficiary (identified by DGEG, or proved by SS/AT certificate under n.º 5), n.º 2 domestic-only permanent-home contract up to 6,9 kVA (tenths of kVA) in the municipality, n.º 3 consumption address matching SS/AT permanent address. -/
def eligible (tseeBeneficiary certificate domesticOnly homeInMunicipality addressMatches : Bool)
    (powerTenthsKVA : Nat) : Bool :=
  (tseeBeneficiary || certificate) && domesticOnly && homeInMunicipality && decide (powerTenthsKVA ≤ 69) &&
    addressMatches

/-- Source: Portaria 240/2018 [decreto] art. 2 n.º 8 (vigor 2019-05-30). Monthly T3 (8,01-15 kg) cap: 3; n.º 9: 4 for households of more than 4 members. -/
def t3MonthlyCap (householdSize : Nat) : Nat := if 4 < householdSize then 4 else 3

/-- Source: Portaria 240/2018 [decreto] art. 2 n.º 8 (vigor 2019-05-30). T5 (over 15 kg): one per month; n.º 9: 16 per year for households of more than 4 members. Checks a purchase pattern given T5 bottles this month and in the year so far (both including the purchase). -/
def t5PurchaseAllowed (householdSize thisMonth thisYear : Nat) : Bool :=
  if 4 < householdSize then decide (thisYear ≤ 16) else decide (thisMonth ≤ 1)

/-- Cumulative T5 cap after `k` months. -/
def t5CumulativeCap (householdSize k : Nat) : Nat := if 4 < householdSize then 16 else k

theorem large_household_t5_in_one_month : t5PurchaseAllowed 5 16 16 = true ∧ t5PurchaseAllowed 4 2 2 = false := by
  decide

theorem large_household_never_worse (k : Nat) (h : k ≤ 16) : t5CumulativeCap 4 k ≤ t5CumulativeCap 5 k := by
  simp [t5CumulativeCap]; omega

/-- Source: Portaria 240/2018 [decreto] art. 3 n.º 1 (vigor 2019-05-30). Municipalities manifest interest within 30 days of entry into force (parameter); also operators under art. 4 n.º 3. -/
def manifestDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-- Source: Portaria 240/2018 [decreto] art. 3 n.º 1 b) (vigor 2019-05-30). Opening of at least 7 hours on every working day. -/
def openingHoursOk (hoursPerWorkingDay : List Nat) : Bool := hoursPerWorkingDay.all (fun h => decide (7 ≤ h))

/-- Source: Portaria 240/2018 [decreto] art. 3 n.º 1 e) (vigor 2019-05-30). The municipality pays the operator within 5 working days of the operator's monthly summary. -/
def paymentTimely (isWorkingDay : Date → Bool) (summary payment : Date) : Bool :=
  decide (summary ≤ payment) &&
    dentroDeDiasUteis (porData isWorkingDay) summary 5 payment

/-- From Friday, 9 January 2026, the last day is Friday the 16th, and Saturday is late. -/
example : [16, 17].map (fun d => paymentTimely (fun t => decide (t.weekday < 5))
    ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩) = [true, false] := by decide +kernel

/-- Source: Portaria 240/2018 [decreto] art. 4 n.º 2 b) (vigor 2019-05-30). Operator delivers bottles within 48 hours of the municipality's order. -/
def deliveryTimely (hoursElapsed : Nat) : Bool := decide (hoursElapsed ≤ 48)

/-- Source: Portaria 240/2018 [decreto] art. 4 n.º 2 (vigor 2019-05-30). Operator obligations a) to i) (inputs) must all hold, with the 48 h delivery. -/
def operatorQualifies (certifiedSPN itSystem capacity specs info organisation assistance emergency : Bool)
    (deliveryHours : Nat) : Bool :=
  certifiedSPN && deliveryTimely deliveryHours && itSystem && capacity && specs && info && organisation &&
    assistance && emergency

inductive Gas | butane | propane
  deriving DecidableEq, Repr

/-- Source: Portaria 240/2018 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Spread: butane 410 €/t, propane 495 €/t (cents per tonne). -/
def spread : Gas → Cents
  | .butane => 41000
  | .propane => 49500

/-- Price components in cents per tonne. -/
structure Components where
  quote : Cents
  freight : Cents
  unloadStorage : Cents
  strategicReserves : Cents
  filling : Cents
  isp : Cents

/-- Source: Portaria 240/2018 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Solidarity price = (quote + freight + unloading/storage + reserves + filling + spread + ISP) × (1 + VAT); exact, in 10⁻⁵ cent per tonne. -/
def solidarityPrice (g : Gas) (c : Components) (vat : Rate) : Int :=
  (c.quote + c.freight + c.unloadStorage + c.strategicReserves + c.filling + spread g + c.isp) * (100000 + vat)

theorem propane_minus_butane (c : Components) (vat : Rate) :
    solidarityPrice .propane c vat - solidarityPrice .butane c vat = 8500 * (100000 + vat) := by
  simp only [solidarityPrice, spread]; unfold Cents Rate at *
  rw [← Int.sub_mul]; congr 1; omega

/-! ## Portaria 60/2021 -/

/-- Source: Portaria 60/2021 [corpo] art. 12 n.º 1 (vigor 2024-04-06). Board: 2 per entity of art. 1 a) to d), 1 from ULS Matosinhos, 2 co-opted primary-care members. -/
def boardSize (entitiesAtoD : Nat) : Nat := 2 * entitiesAtoD + 1 + 2

/-- Source: Portaria 60/2021 [corpo] art. 1 (vigor 2024-04-06). Art. 1 lists four entities under a) to d). -/
def entitiesAtoD : Nat := 4

theorem board_total_matches : boardSize entitiesAtoD = 11 := rfl

/-- Source: Portaria 60/2021 [corpo] art. 12 n.º 3 (vigor 2024-04-06). Four-year mandate. -/
def mandateEnd (start : Date) : Date := addMonths start 48

/-- Source: Portaria 60/2021 [corpo] art. 12 n.º 5 (vigor 2024-04-06). Extraordinary meeting on the president's initiative or on request of the majority of the members. -/
def extraordinaryMeeting (presidentInitiative : Bool) (requesters members : Nat) : Bool :=
  presidentInitiative || decide (members < 2 * requesters)

/-- Source: Portaria 60/2021 [corpo] art. 12 n.º 6 (vigor 2024-04-06). Passes by absolute majority of votes of those present; on a tie the president's casting vote decides. -/
def motionPasses (yes no present : Nat) (presidentYes : Bool) : Bool :=
  decide (present < 2 * yes) || (yes == no && presidentYes)

theorem abstention_blocks_plurality : motionPasses 4 3 9 true = false := by decide

end Law.Acts.Varios.P1975
