import Law.Common

/-!
# DL 93/1998 (customs-sector workers after the end of internal EU customs): support measures, selected articles

## Articles formalized
* 8: employment supports; 20 % increase of the hiring subsidy for hires aged 40 or more (n.º 2) and of the
  self-employment supports (n.º 3).
* 9: geographic-mobility incentives: daily subsidy 1/20 of the minimum wage (a), reinstallation subsidy 10 x the
  minimum wage (c), residence subsidy 50/30/20 % by contract year (d), non-pecuniary incentives (e), exclusion of
  Portaria 474/87 for d) (n.º 2).
* 10: duration of unemployment benefits by age/contribution bracket (24/27/30 months plus 15 months of social
  subsidy), temporal scope (n.º 2), age measured on 1997-12-31 (n.º 3).
* 12: duration of the «compensação remuneratória» (six-month periods up to the next bracket; six months before the
  next bracket; fallback of six months after the end of the unemployment subsidy).
* 18: application for new benefit periods within 90 days of publication (n.º 1); application for the compensation
  (n.º 2).
* 19: early old-age pension for despachantes oficiais (a) and for employed workers from 60 (b).
* 21: application deadline (six months from publication) for 19 a).
* 22: who bears each charge (IEFP / social-security budget / State budget).

## Modelling choices and readings
* Publication date 1998-04-14 is the DR date shown by the DB for the act.
* The minimum wage ("valor máximo do salário mínimo nacional"), transport costs, the hiring and self-employment
  subsidies and the base of the residence subsidy come from other acts and are parameters.
* 9 d): "com excepção do seu valor, que será igual a 50% ... 30% ... 20%" does not say 50 % *of what*; the base
  (the rent or loan charge as defined in DL 225/87 art. 4) is a parameter `base`. From the 4th contract year
  nothing is due.
* 10 n.º 1: read literally, a) ("idade igual ou superior a 45 anos", no upper bound) overlaps b) and c).
  `bracketsOverlap` shows the overlap; `benefitMonths` resolves it by the most favourable/specific bracket
  (b or c over a). A worker of 60 or more on 1997-12-31 only fits a): 24 months, fewer than at 55-59
  (`cliff_at_60`). This is noted, not a finding: the specific brackets clearly prevail, and from 60 art. 19 b)
  opens the pension.
* 10 n.º 2: read as "customs-sector termination AND (unemployment up to 1998-06-30 inclusive OR already
  exhausted earlier)".
* 12: the brackets are the thresholds 45/50/55/60 of art. 10 n.º 1 (n.º 4); "escalão seguinte" is the smallest
  threshold above the current age. Time is counted in whole months from the month the unemployment benefits
  end (`exhaust`) to the month the next bracket is reached (`nextBracket`).
* 12 n.º 3: "não haja lugar à atribuição ... no período anterior" is read in two ways: (A) the six-month window
  before the bracket is not wholly after the end of benefits; (B) not a single month of it is.
  `fallback_readings_differ` gives the exact cases (0 < gap < 6). Under (B) a worker whose benefits end 3 months
  before the bracket gets 3 months, under (A) 6.
* 18 n.º 1 and 21: "no prazo de X a contar da data da publicação" is counted from the day after publication; the
  six months of art. 21 end on the corresponding day of the sixth month (1998-10-14).
* 19 a): the 1997-12-31 age, inactivity since that date or income of the preceding civil year not above the
  income registered on 1992-12-31, plus the prazo de garantia and the requerimento, are inputs.

## Findings
None.

## Left out
* 8 n.º 1 and 9 b): remissions to the general employment/mobility legislation (no own rule beyond the parameter).
* 9 e) beyond the condition for the spouse's placement.
-/

namespace Law.Acts.DL_93_1998.P007

open Law

/-- Publication date of DL 93/1998 (DR n.º 87/1998, Série I-A). -/
def publication : Date := ⟨1998, 4, 14⟩

/-! ## Article 8 -/

/-- Source: DL 93/1998 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Hiring subsidy (cents): +20 % when the hired
worker is 40 or older; `base` is the general-regime non-repayable subsidy. Exact value in cents × 100. -/
def hiringSubsidyX100 (base : Cents) (ageAtHiring : Nat) : Int :=
  if ageAtHiring ≥ 40 then base * 120 else base * 100

/-- Source: DL 93/1998 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Self-employment / business-creation supports
increased by 20 % (cents × 100). -/
def selfEmploymentSupportX100 (base : Cents) : Int := base * 120

theorem hiring_cliff_at_40 (base : Cents) :
    hiringSubsidyX100 base 40 - hiringSubsidyX100 base 39 = base * 20 := by
  simp [hiringSubsidyX100]; omega

/-! ## Article 9 -/

/-- Source: DL 93/1998 [corpo] art. 9 n.º 1 a) (vigor 1900-01-01). Contacts and selection tests: transport paid
plus a daily subsidy of 1/20 of the minimum wage, per day (cents × 20, exact). -/
def selectionTestsX20 (smn transport : Cents) (days : Nat) : Int :=
  transport * 20 + smn * days

/-- Source: DL 93/1998 [corpo] art. 9 n.º 1 c) (vigor 1900-01-01). Reinstallation subsidy: 10 x the minimum
wage. -/
def reinstallationSubsidy (smn : Cents) : Cents := 10 * smn

/-- Source: DL 93/1998 [corpo] art. 9 n.º 1 d) (vigor 1900-01-01). Residence-subsidy rate (milli-percent) by year
of the lease or loan contract: 50 % in year 1, 30 % in year 2, 20 % in year 3, nothing after. -/
def residenceRate : Nat → Rate
  | 1 => 50000
  | 2 => 30000
  | 3 => 20000
  | _ => 0

/-- Source: DL 93/1998 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Residence subsidy for a contract year, on the
DL 225/87 base, without applying Portaria 474/87 (units of 10⁻⁵ cent). -/
def residenceSubsidy (base : Cents) (contractYear : Nat) : Int := scaled base (residenceRate contractYear)

theorem residence_total_is_base (base : Cents) :
    residenceSubsidy base 1 + residenceSubsidy base 2 + residenceSubsidy base 3 = base * 100000 := by
  simp [residenceSubsidy, residenceRate, scaled]; omega

theorem residence_decreasing (y : Nat) (h : 1 ≤ y) : residenceRate (y + 1) ≤ residenceRate y := by
  match y, h with
  | 1, _ | 2, _ | 3, _ => decide
  | n + 4, _ => simp [residenceRate]

/-- Source: DL 93/1998 [corpo] art. 9 n.º 1 e) (vigor 1900-01-01). Placement of the spouse in the destination
or a neighbouring municipality is guaranteed only when the spouse is a funcionário or agente of the central or
local administration; school transfer of the children is always guaranteed. -/
def spousePlacementGuaranteed (spouseIsCentralOrLocalCivilServant : Bool) : Bool :=
  spouseIsCentralOrLocalCivilServant

/-! ## Article 10 -/

/-- Source: DL 93/1998 [corpo] art. 10 n.º 1 a) (vigor 1900-01-01). Bracket a): age ≥ 45 or contribution record
≥ 25 years (age on 1997-12-31, n.º 3). -/
def bracketA (age career : Nat) : Bool := age ≥ 45 || career ≥ 25

/-- Source: DL 93/1998 [corpo] art. 10 n.º 1 b) (vigor 1900-01-01). Bracket b): 50 ≤ age < 55. -/
def bracketB (age : Nat) : Bool := 50 ≤ age && age < 55

/-- Source: DL 93/1998 [corpo] art. 10 n.º 1 c) (vigor 1900-01-01). Bracket c): 55 ≤ age < 60. -/
def bracketC (age : Nat) : Bool := 55 ≤ age && age < 60

/-- Source: DL 93/1998 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Months of unemployment subsidy, most specific
bracket first (c, b, then a); `none` if the worker fits no bracket. -/
def benefitMonths (age career : Nat) : Option Nat :=
  if bracketC age then some 30
  else if bracketB age then some 27
  else if bracketA age career then some 24
  else none

/-- Source: DL 93/1998 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Subsequent social unemployment subsidy: 15
months in every bracket. -/
def socialMonths (age career : Nat) : Option Nat := (benefitMonths age career).map fun _ => 15

/-- Source: DL 93/1998 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Temporal scope: termination in the customs
sector and either unemployment up to 1998-06-30 inclusive or an earlier unemployment whose periods were
exhausted. -/
def periodsApply (customsTermination : Bool) (unemploymentStart : Date) (alreadyExhausted : Bool) : Bool :=
  customsTermination && (decide (unemploymentStart ≤ ⟨1998, 6, 30⟩) || alreadyExhausted)

/-- Source: DL 93/1998 [corpo] art. 10 n.º 3 (vigor 1900-01-01). The age that places the worker in a bracket is
the age on 1997-12-31. -/
def bracketReferenceDate : Date := ⟨1997, 12, 31⟩

/-- Read literally, a) and b) / c) overlap for every age 50-59. -/
theorem bracketsOverlap (age career : Nat) (h : 50 ≤ age ∧ age < 60) :
    bracketA age career = true ∧ (bracketB age = true ∨ bracketC age = true) := by
  simp [bracketA, bracketB, bracketC]; omega

/-- From 60 only a) applies: 24 months, six fewer than at 59. -/
theorem cliff_at_60 (career : Nat) :
    benefitMonths 59 career = some 30 ∧ benefitMonths 60 career = some 24 := by
  simp [benefitMonths, bracketA, bracketB, bracketC]

/-- Below 45 only the 25-year contribution record gives access. -/
theorem under45_needs_career (age career : Nat) (h : age < 45) :
    (benefitMonths age career).isSome = true ↔ career ≥ 25 := by
  have hc : bracketC age = false := by simp [bracketC]; omega
  have hb : bracketB age = false := by simp [bracketB]; omega
  have ha : bracketA age career = decide (career ≥ 25) := by
    simp [bracketA]; omega
  by_cases h25 : career ≥ 25 <;> simp [benefitMonths, hc, hb, ha, h25]

/-- From 45 the contribution record is irrelevant. -/
theorem career_irrelevant_from_45 (age c1 c2 : Nat) (h : 45 ≤ age) :
    benefitMonths age c1 = benefitMonths age c2 := by
  have h1 : bracketA age c1 = true := by simp [bracketA]; omega
  have h2 : bracketA age c2 = true := by simp [bracketA]; omega
  simp [benefitMonths, h1, h2]

/-- Within the age brackets 45-59, duration is non-decreasing in age. -/
theorem monotone_45_to_59 : ∀ a < 60, ∀ b < 60, 45 ≤ a → a ≤ b →
    ((benefitMonths a 0).getD 0) ≤ ((benefitMonths b 0).getD 0) := by
  decide

/-! ## Article 12 -/

/-- Source: DL 93/1998 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Next age bracket of art. 10 n.º 1 (thresholds
45, 50, 55, 60): the smallest threshold above the current age, if any. -/
def nextBracketAge (age : Nat) : Option Nat :=
  if age < 45 then some 45 else if age < 50 then some 50
  else if age < 55 then some 55 else if age < 60 then some 60 else none

/-- Source: DL 93/1998 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Workers of art. 11 n.º 1 (means-tested):
compensation in six-month periods, renewable until the next bracket; months are counted from the end of
benefits (`exhaust`) to the month the next bracket is reached (`nextBracket`). Returns paid months and number of
six-month grants. -/
def compensationMeansTested (exhaust nextBracket : Nat) : Nat × Nat :=
  let m := nextBracket - exhaust
  (m, (m + 5) / 6)

/-- Source: DL 93/1998 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Workers of art. 11 n.º 2 (no means test):
compensation for the six months preceding the next bracket; only the months after the end of benefits can be
paid. -/
def windowMonthsAfterBenefits (exhaust nextBracket : Nat) : Nat := min 6 (nextBracket - exhaust)

/-- Source: DL 93/1998 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Fallback, reading (A): when the six-month
window is not wholly after the end of the subsidy, six months immediately after the subsidy ends. Returns
(first paid month, months paid). -/
def compensationNoMeansTestA (exhaust nextBracket : Nat) : Nat × Nat :=
  if windowMonthsAfterBenefits exhaust nextBracket < 6 then (exhaust, 6) else (nextBracket - 6, 6)

/-- Source: DL 93/1998 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Fallback, reading (B): only when no month of
the window is after the end of the subsidy; otherwise the months of the window that remain. Returns
(first paid month, months paid). -/
def compensationNoMeansTestB (exhaust nextBracket : Nat) : Nat × Nat :=
  if windowMonthsAfterBenefits exhaust nextBracket = 0 then (exhaust, 6)
  else (max exhaust (nextBracket - 6), windowMonthsAfterBenefits exhaust nextBracket)

/-- Under (A) the no-means-test worker always gets exactly six months. -/
theorem readingA_always_six (e b : Nat) : (compensationNoMeansTestA e b).2 = 6 := by
  unfold compensationNoMeansTestA; split <;> rfl

/-- The two readings of n.º 3 give different amounts exactly when the benefits end 1 to 5 months before the
bracket. -/
theorem fallback_readings_differ (e b : Nat) :
    (compensationNoMeansTestA e b).2 ≠ (compensationNoMeansTestB e b).2 ↔ (0 < b - e ∧ b - e < 6) := by
  rw [readingA_always_six]
  simp only [compensationNoMeansTestB, windowMonthsAfterBenefits]
  by_cases h : b - e = 0 <;> simp [h] <;> omega

/-- Under (B) the result is not monotone: benefits ending in the bracket month give 6, one month earlier 1. -/
theorem readingB_nonmonotone :
    (compensationNoMeansTestB 60 60).2 = 6 ∧ (compensationNoMeansTestB 59 60).2 = 1 := by
  decide

/-- Means-tested workers never get less than the no-means-test worker under (B) whenever the gap is positive. -/
theorem meansTested_dominates_B (e b : Nat) (h : 0 < b - e) :
    (compensationNoMeansTestB e b).2 ≤ (compensationMeansTested e b).1 := by
  simp only [compensationNoMeansTestB, compensationMeansTested, windowMonthsAfterBenefits]
  by_cases h0 : b - e = 0 <;> simp [h0] <;> omega

/-! ## Article 18 -/

/-- Source: DL 93/1998 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Deadline for applying for new benefit periods
(art. 10 cases with benefits already exhausted): 90 days from publication. -/
def newPeriodsDeadline : Date := publication.addDays 90

theorem newPeriodsDeadline_eq : newPeriodsDeadline = ⟨1998, 7, 13⟩ := by decide +kernel

/-- Source: DL 93/1998 [corpo] art. 18 n.º 1 (vigor 1900-01-01). New periods for exhausted art. 10 workers
require an application at the competent regional centre by the deadline. -/
def newPeriodsGranted (exhausted applied : Bool) (filed : Date) : Bool :=
  !exhausted || (applied && decide (filed ≤ newPeriodsDeadline))

/-- Source: DL 93/1998 [corpo] art. 18 n.º 2 (vigor 1900-01-01). The compensation depends on an application (no
deadline stated). -/
def compensationRequiresApplication (applied : Bool) : Bool := applied

/-! ## Article 19 -/

/-- Source: DL 93/1998 [corpo] art. 19 a) (vigor 1998-07-13). Despachantes oficiais: 60 or more on 1997-12-31,
and either no professional activity since that date or work income in the civil year before the application not
above the income registered on 1992-12-31; plus the prazo de garantia and an application. -/
def despachantePension (ageOn19971231 : Nat) (inactiveSince : Bool) (incomePrevYear income1992 : Cents)
    (prazoGarantia applied : Bool) : Bool :=
  applied && prazoGarantia && ageOn19971231 ≥ 60 && (inactiveSince || decide (incomePrevYear ≤ income1992))

/-- Source: DL 93/1998 [corpo] art. 19 b) (vigor 1998-07-13). Employed workers: from 60, after the benefit
periods of this decree are exhausted and while unemployment continues; plus prazo de garantia and application. -/
def employeePension (age : Nat) (exhausted stillUnemployed prazoGarantia applied : Bool) : Bool :=
  applied && prazoGarantia && age ≥ 60 && exhausted && stillUnemployed

/-! ## Article 21 -/

/-- Source: DL 93/1998 [corpo] art. 21 (vigor 1900-01-01). Deadline to apply for the early pension of art. 19 a):
six months from publication. -/
def despachanteApplicationDeadline : Date := ⟨1998, 10, 14⟩

/-- Source: DL 93/1998 [corpo] art. 21 (vigor 1900-01-01). Application for 19 a) on time. -/
def despachanteApplicationOnTime (filed : Date) : Bool := decide (filed ≤ despachanteApplicationDeadline)

/-- The 19 a) application window outlasts the 90-day window of art. 18 n.º 1. -/
theorem art21_window_longer : newPeriodsDeadline < despachanteApplicationDeadline := by
  rw [newPeriodsDeadline_eq]; decide

/-! ## Article 22 -/

/-- Charges financed under art. 22. -/
inductive Charge | training | occupational | trainingEmployment | unemploymentBenefit | oldAgePension
  | compensation
  deriving DecidableEq, Repr

inductive Funder | iefp | socialSecurityBudget | stateBudget
  deriving DecidableEq, Repr

/-- Source: DL 93/1998 [corpo] art. 22 (vigor 1900-01-01). Who bears each charge (n.º 1: IEFP at 100 % within
the individual reintegration plan; n.º 2: social-security budget; n.º 3: State budget). -/
def funder : Charge → Funder
  | .training | .occupational | .trainingEmployment => .iefp
  | .unemploymentBenefit | .oldAgePension => .socialSecurityBudget
  | .compensation => .stateBudget

/-- Source: DL 93/1998 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Share borne by the IEFP (milli-percent) of
training, occupational and training-employment charges. -/
def iefpShare : Rate := 100000

end Law.Acts.DL_93_1998.P007
