import Law.Common

/-!
# DR 3/2006 — Regulation of the complemento solidário para idosos (CSI), batch 007

Decreto Regulamentar n.º 3/2006 regulates the CSI created by DL 232/2005. Text: DB consolidated version
(vigor as stated per definition).

## Articles formalized
* [corpo] art. 4 (residence period: continuous count, ≥ 270 days per civil year; emigrants: count from the start
  of residence after the foreign pension began; suspension until the remainder elapses; resumption on proof);
* art. 5 (household: spouse unless judicially separated de pessoas e bens; de facto partner for more than 2 years);
* art. 17 (capital income = 5 % of movable assets);
* art. 19 (immovable assets at 31 December, 5 % of their value, applicant's permanent home excluded; evidence order);
* art. 22 (realisation value of sales: value minus loans; fully reinvested → 0; partly reinvested → 5 % of the
  non-reinvested part);
* art. 28 (10 working days from notification to supply missing evidence; otherwise CPA art. 91);
* art. 31 (monthly payment; amounts under 5 € accumulate until 5 €; amounts under 1 € raised to 1 €);
* art. 32 n.º 2–4 (renewal of the means test: non-annual pension changes trigger it; second application within one
  year exempts the holder). N.º 1 is revoked.

## Modelling choices and readings
* Money in `Cents`; rates in milli-percent (5 % = `5000`); `Cents × Rate` kept exact (units of 10⁻⁵ cent).
  Art. 31 uses `Nat` cents (a monthly amount is non-negative).
* Art. 4 n.º 1: the required number of years is a parameter (`requiredYears`); `dlResidenceYears` records the six
  years read from DL 232/2005 art. 4 n.º 1 d). The window is a list of per-civil-year residence day counts, most
  recent first. The article tests whole civil years while the DL window ("últimos seis anos imediatamente
  anteriores à data da apresentação do requerimento") is rolling; how the two partial civil years at the ends of
  the window are tested is not said, so the caller supplies the counts.
* Art. 4 n.º 2: the relevant residence starts at the start of residence in Portugal, but not before the start of the
  foreign pension ("após o início da pensão"): `max`. N.º 3: the comparison period (pension start → application)
  is fixed at the application date, so the remaining wait is `relevantStart − pensionStart` days after the
  application (`remainder_eq_gap`). N.º 4: the procedure resumes on the day proof is submitted, if not earlier.
* Art. 5 "há mais de dois anos": strictly after the second anniversary of the start of the union. Relations other
  than spouse/partner are not addressed by this article (`false` here, not a decision about them).
* Art. 22 n.º 2: value minus loans, floored at 0 (the text does not say what happens if loans exceed the value).
  N.º 3 "integralmente convertido": reinvested ≥ value. N.º 4 applies to any positive partial
  reinvestment and is encoded without deducting loans; it can also be read on the value that n.º 2
  has already reduced by the loans.
* Art. 28: working days are Monday–Friday and not a holiday (holidays a parameter); the count starts the day after
  notification. Day numbers are `Date.toDays`. The consequence of CPA art. 91 is not encoded (reference only).
* Art. 31 n.º 3: "considera-se este como o valor mensal" read as: the 1 € is taken as the monthly amount (floor).
  Payment every ⌈500 / amount⌉ months of the accumulated amount.
* Art. 32 n.º 2's reservation of art. 24 n.º 4 (dependency supplement counted at the 1st-degree amount) is an input:
  a change of a supplement that is counted at the fixed 1st-degree amount does not trigger renewal.
  N.º 4 "podendo ainda o requerente ... ficar isento": discretionary, a Bool input. "No prazo de um ano": on or
  before the first anniversary of the recognition.

## Findings
* `partial_reinvestment_cliff`, `one_cent_cliff_example`: by art. 22 n.º 2 the whole value of the
  sale, less loans, counts as income when nothing is reinvested. By n.º 4, when it is «parcialmente
  convertido em património», the value that counts «é 5% do valor de realização não convertido em
  património». No minimum reinvestment is set, so reinvesting one cent makes the counted value drop
  from the whole to less than 5 %.

## Notes (not findings)
* Art. 4 n.º 1 cites "alínea c) do n.º 1 do artigo 4.º" of DL 232/2005. In the DB text of that article (amended by
  DL 166/2026, vigor 2026-08-14, "com efeitos a partir de 2026-12-31") the residence period is in alínea d) and
  alínea c) has no period. The amendment is not yet effective at the snapshot and the earlier text is not in the
  DB, so the reference cannot be checked against the text in force; noted only.
* Art. 4 n.º 3: under the `max` reading, suspension happens exactly when residence began after the pension
  (`suspends_iff_late_residence`).
* Art. 31: with the 1 € floor every beneficiary is paid at least every 5 months, and each payment is between 5 € and
  10 € when the monthly amount is under 5 € (`payment_at_most_every_5_months`, `small_payment_bounds`).
* `countedRealisation_zero_then_pos_if_n4_ignores_loans`: holds only for n.º 4 of art. 22 as
  encoded, without deducting loans. By n.º 2 the value is «deduzido de eventuais empréstimos, sem
  prejuízo do disposto nos números seguintes», and n.º 4 can be read on that reduced value. It is
  then not claimed that the loans stop counting when there is reinvestment.

## Left out
* Art. 22 n.º 5 (documents that may be asked for) and art. 32 n.º 3 (renewal proved with the
  documents of this regulation): procedural, no separate definition.
-/

namespace Law.Acts.DR_3_2006.P007

open Law

/-! ## Art. 4 — residence period -/

/-- Source: DL 232/2005 [corpo] art. 4 n.º 1 d) (vigor 2026-08-14). Residence in Portugal during at least the last six years before the application. -/
def dlResidenceYears : Nat := 6

/-- Source: DR 3/2006 [corpo] art. 4 n.º 1 (vigor 2017-10-07). Minimum days of residence in each civil year. -/
def minDaysPerYear : Nat := 270

/-- Source: DR 3/2006 [corpo] art. 4 n.º 1 (vigor 2017-10-07). Continuous, uninterrupted count: the last `requiredYears` civil years (most recent first) must each have ≥ 270 days of residence. -/
def residencePeriodMet (requiredYears : Nat) (daysPerYear : List Nat) : Bool :=
  requiredYears ≤ daysPerYear.length && (daysPerYear.take requiredYears).all (fun d => minDaysPerYear ≤ d)

/-- One short year inside the window breaks the whole count ("contínua e ininterrupta"). -/
theorem short_year_breaks (req : Nat) (d : Nat) (ds : List Nat) (hreq : 0 < req) (hd : d < 270) :
    residencePeriodMet req (d :: ds) = false := by
  cases req with
  | zero => omega
  | succ n =>
    simp [residencePeriodMet, List.take, minDaysPerYear]
    intro _; omega

/-- Source: DR 3/2006 [corpo] art. 4 n.º 2 (vigor 2017-10-07). Emigrant nationals: the relevant residence period starts at the start of residence in Portugal after the foreign pension began (day numbers). -/
def relevantStart (pensionStart residenceStart : Date) : Nat :=
  max residenceStart.toDays pensionStart.toDays

/-- Source: DR 3/2006 [corpo] art. 4 n.º 3 (vigor 2017-10-07). Suspend when residence time up to the application is shorter than the time between pension start and application. -/
def suspends (pensionStart residenceStart application : Date) : Bool :=
  decide (application.toDays - relevantStart pensionStart residenceStart
          < application.toDays - pensionStart.toDays)

/-- Source: DR 3/2006 [corpo] art. 4 n.º 3 (vigor 2017-10-07). Remaining days to wait after the application ("até que decorra o remanescente deste período"). -/
def remainder (pensionStart residenceStart application : Date) : Nat :=
  (application.toDays - pensionStart.toDays)
    - (application.toDays - relevantStart pensionStart residenceStart)

/-- Source: DR 3/2006 [corpo] art. 4 n.º 4 (vigor 2017-10-07). The procedure resumes on the day the missing proof of residence is submitted, provided the remainder has elapsed. -/
def resumeDay (pensionStart residenceStart application : Date) (proofDay : Nat) : Option Nat :=
  if application.toDays + remainder pensionStart residenceStart application ≤ proofDay then some proofDay
  else none

/-- When the application follows the start of residence, the wait equals the gap between pension start and
residence start. -/
theorem remainder_eq_gap (p r a : Date) (h : relevantStart p r ≤ a.toDays) :
    remainder p r a = relevantStart p r - p.toDays := by
  unfold remainder relevantStart at *
  omega

/-- Suspension happens exactly when residence began after the pension (application after both). -/
theorem suspends_iff_late_residence (p r a : Date) (h : relevantStart p r ≤ a.toDays) :
    suspends p r a = true ↔ p.toDays < r.toDays := by
  unfold suspends relevantStart at *
  simp only [decide_eq_true_eq]
  omega

/-! ## Art. 5 — household -/

/-- Relationship of a person to the applicant, as far as art. 5 addresses it. -/
inductive Relation where
  | spouse (judiciallySeparated : Bool)
  | deFactoPartner (unionStart : Date)
  | other

/-- Second anniversary of a date. -/
def twoYearsAfter (t : Date) : Date := ⟨t.y + 2, t.m, t.d⟩

/-- Source: DR 3/2006 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Source: DR 3/2006 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Spouse (unless judicially separated de pessoas e bens) or de facto partner for more than two years at the reference date. -/
def inHousehold (ref : Date) : Relation → Bool
  | .spouse sep => !sep
  | .deFactoPartner start => decide ((twoYearsAfter start).key < ref.key)
  | .other => false

/-! ## Art. 17, 19 — movable and immovable assets -/

/-- Source: DR 3/2006 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Source: DR 3/2006 [corpo] art. 19 n.º 2 (vigor 1900-01-01). 5 % (milli-percent). -/
def assetIncomeRate : Rate := 5000

/-- Source: DR 3/2006 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Capital income = 5 % of the total movable assets of the household (exact, 10⁻⁵ cent). -/
def capitalIncome (movableAssets : Cents) : Int := scaled movableAssets assetIncomeRate

/-- A property of a household member. -/
structure Property where
  value : Cents
  ownedOnDec31 : Bool
  applicantPermanentHome : Bool

/-- Source: DR 3/2006 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Source: DR 3/2006 [corpo] art. 19 n.º 4 (vigor 1900-01-01). Counted properties: owned on 31 December, not the applicant's permanent home. -/
def countedProperty (p : Property) : Bool := p.ownedOnDec31 && !p.applicantPermanentHome

/-- Source: DR 3/2006 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Income from immovable assets = 5 % of the total value of counted properties. -/
def immovableIncome (ps : List Property) : Int :=
  scaled ((ps.filter countedProperty).map (·.value)).sum assetIncomeRate

/-- Evidence of a property's value. -/
inductive Evidence where
  | cadernetaPredial | certidaoTeorMatricial | tituloAquisicao

/-- Source: DR 3/2006 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Updated caderneta predial; the other documents only in its absence. -/
def evidenceAdmissible (cadernetaAvailable : Bool) : Evidence → Bool
  | .cadernetaPredial => true
  | .certidaoTeorMatricial => !cadernetaAvailable
  | .tituloAquisicao => !cadernetaAvailable

/-- The applicant's permanent home never contributes. -/
theorem permanent_home_ignored (p : Property) (ps : List Property) (h : p.applicantPermanentHome = true) :
    immovableIncome (p :: ps) = immovableIncome ps := by
  simp [immovableIncome, List.filter, countedProperty, h]

/-! ## Art. 22 — realisation value -/

/-- A sale (or other disposal) in the civil year. Amounts non-negative, reinvestment in the same year. -/
structure Sale where
  value : Cents
  loans : Cents
  reinvested : Cents

/-- Source: DR 3/2006 [corpo] art. 22 n.º 2 (vigor 2007-03-25). Source: DR 3/2006 [corpo] art. 22 n.º 3 (vigor 2007-03-25). Source: DR 3/2006 [corpo] art. 22 n.º 4 (vigor 2007-03-25). Counted income (10⁻⁵ cent): none reinvested → value − loans; fully → 0; partly → 5 % of the non-reinvested part. -/
def countedRealisation (s : Sale) : Int :=
  if s.reinvested ≤ 0 then max (s.value - s.loans) 0 * 100000
  else if s.value ≤ s.reinvested then 0
  else scaled (s.value - s.reinvested) assetIncomeRate

/-- Finding: without loans, reinvesting any positive amount below the value cuts the counted income
by more than 95 % (art. 22 n.º 2 against n.º 4). -/
theorem partial_reinvestment_cliff (v r : Int) (hr : 0 < r) (hrv : r < v) :
    20 * countedRealisation ⟨v, 0, r⟩ < countedRealisation ⟨v, 0, 0⟩ := by
  have e1 : countedRealisation ⟨v, 0, r⟩ = (v - r) * 5000 := by
    simp only [countedRealisation, scaled, assetIncomeRate]
    rw [if_neg (show ¬ r ≤ 0 by omega), if_neg (show ¬ v ≤ r by omega)]
  have e0 : countedRealisation ⟨v, 0, 0⟩ = v * 100000 := by
    simp only [countedRealisation]
    rw [if_pos (show (0 : Int) ≤ 0 by omega)]
    have : max (v - 0) 0 = v := by omega
    rw [this]
  rw [e1, e0]
  omega

/-- Finding, with numbers. A 100 000 € sale: nothing reinvested → 100 000 € counted; 1 cent
reinvested → 4 999,9995 €. -/
theorem one_cent_cliff_example :
    countedRealisation ⟨10000000, 0, 0⟩ = 10000000 * 100000 ∧
    countedRealisation ⟨10000000, 0, 1⟩ = 9999999 * 5000 := by decide

/-- Not a finding: with n.º 4 encoded without deducting loans, a sale fully financed by loans counts
0 with no reinvestment and a positive amount with a small one. N.º 4 can also be read on the value
that n.º 2 has already reduced by the loans. -/
theorem countedRealisation_zero_then_pos_if_n4_ignores_loans :
    countedRealisation ⟨10000000, 10000000, 0⟩ = 0 ∧
    0 < countedRealisation ⟨10000000, 10000000, 100⟩ := by decide

/-! ## Art. 28 — missing evidence -/

/-- Source: DR 3/2006 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Working days to supply missing evidence. -/
def evidenceDeadlineWorkingDays : Nat := 10

/-- Working day: Monday–Friday (weekday of `Date.toDays`) and not a holiday. -/
def isWorkingDay (holiday : Nat → Bool) (n : Nat) : Bool := (n + 2) % 7 < 5 && !holiday n

/-- Next working day after `n` (search bounded by `fuel`). -/
def nextWorkingDay (holiday : Nat → Bool) : Nat → Nat → Nat
  | n, 0 => n + 1
  | n, fuel + 1 => if isWorkingDay holiday (n + 1) then n + 1 else nextWorkingDay holiday (n + 1) fuel

/-- `k` working days after day `n`. -/
def addWorkingDays (holiday : Nat → Bool) (n : Nat) : Nat → Nat
  | 0 => n
  | k + 1 => addWorkingDays holiday (nextWorkingDay holiday n 60) k

theorem nextWorkingDay_gt (h : Nat → Bool) (n fuel : Nat) : n < nextWorkingDay h n fuel := by
  induction fuel generalizing n with
  | zero => simp [nextWorkingDay]
  | succ f ih =>
    simp only [nextWorkingDay]
    split
    · omega
    · have := ih (n + 1); omega

theorem addWorkingDays_ge (h : Nat → Bool) (n k : Nat) : n + k ≤ addWorkingDays h n k := by
  induction k generalizing n with
  | zero => simp [addWorkingDays]
  | succ k ih =>
    simp only [addWorkingDays]
    have := ih (nextWorkingDay h n 60)
    have := nextWorkingDay_gt h n 60
    omega

/-- Source: DR 3/2006 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Last day to supply the evidence: 10 working days counted from the notification. -/
def evidenceDeadline (holiday : Nat → Bool) (notification : Date) : Nat :=
  addWorkingDays holiday notification.toDays evidenceDeadlineWorkingDays

/-- Outcome of the request for missing evidence. -/
inductive EvidenceOutcome where
  | instructionComplete
  | cpaArt91  -- consequence governed by CPA art. 91 (not encoded)
  deriving DecidableEq

/-- Source: DR 3/2006 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Not supplying the evidence within the deadline triggers CPA art. 91. -/
def evidenceOutcome (holiday : Nat → Bool) (notification : Date) (submitted : Option Nat) : EvidenceOutcome :=
  match submitted with
  | some d => if d ≤ evidenceDeadline holiday notification then .instructionComplete else .cpaArt91
  | none => .cpaArt91

/-- Example: notification Wednesday 2026-12-09, no holidays → deadline Wednesday 2026-12-23. -/
example : evidenceDeadline (fun _ => false) ⟨2026, 12, 9⟩ = Date.toDays ⟨2026, 12, 23⟩ := by decide

/-! ## Art. 31 — payment -/

/-- Source: DR 3/2006 [corpo] art. 31 n.º 1 (vigor 2007-03-25). Threshold for monthly payment: 5 € (cents). -/
def monthlyPaymentThreshold : Nat := 500

/-- Source: DR 3/2006 [corpo] art. 31 n.º 3 (vigor 2007-03-25). Monthly amounts under 1 € are taken as 1 €. -/
def effectiveMonthly (amount : Nat) : Nat := if amount < 100 then 100 else amount

/-- Source: DR 3/2006 [corpo] art. 31 n.º 1 (vigor 2007-03-25). Source: DR 3/2006 [corpo] art. 31 n.º 2 (vigor 2007-03-25). Months between payments: 1 if the monthly amount ≥ 5 €, else until the accumulated amount reaches 5 €. -/
def monthsPerPayment (amount : Nat) : Nat :=
  let e := effectiveMonthly amount
  if monthlyPaymentThreshold ≤ e then 1 else (monthlyPaymentThreshold + e - 1) / e

/-- Source: DR 3/2006 [corpo] art. 31 n.º 2 (vigor 2007-03-25). Amount of each payment (accumulated monthly amounts). -/
def paymentAmount (amount : Nat) : Nat := monthsPerPayment amount * effectiveMonthly amount

/-- With the 1 € floor, payment is never more than 5 months apart. -/
theorem payment_at_most_every_5_months : ∀ a, monthsPerPayment a ≤ 5 := by
  intro a
  by_cases h : a < 500
  · have hall : (List.range 500).all (fun a => decide (monthsPerPayment a ≤ 5)) = true := by
      decide +kernel
    have := List.all_eq_true.mp hall a (List.mem_range.mpr h)
    simpa using this
  · simp [monthsPerPayment, effectiveMonthly, monthlyPaymentThreshold]
    split <;> split <;> omega

/-- Under 5 € a month, each payment is at least 5 € and under 10 €. -/
theorem small_payment_bounds : ∀ a, a < 500 → 500 ≤ paymentAmount a ∧ paymentAmount a < 1000 := by
  intro a h
  have hall : (List.range 500).all
      (fun a => decide (500 ≤ paymentAmount a ∧ paymentAmount a < 1000)) = true := by
    decide +kernel
  have := List.all_eq_true.mp hall a (List.mem_range.mpr h)
  simpa using this

/-! ## Art. 32 — renewal of the means test -/

/-- Events concerning a pension or pension supplement of the holder, spouse or partner. -/
inductive PensionEvent where
  | attributed | ceased | newIncome
  | amountChangeAnnualUpdate
  | amountChangeOther (countedAtFixedFirstDegree : Bool)

/-- Source: DR 3/2006 [corpo] art. 32 n.º 2 (vigor 2009-08-01). Renewal by the managing entity (DL 232/2005 art. 20 n.º 1 a) i)) also covers amount changes other than the annual update, subject to art. 24 n.º 4. -/
def renewalByManager : PensionEvent → Bool
  | .attributed | .ceased | .newIncome => true
  | .amountChangeAnnualUpdate => false
  | .amountChangeOther fixed => !fixed

/-- First anniversary of a date. -/
def oneYearAfter (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-- Source: DR 3/2006 [corpo] art. 32 n.º 4 (vigor 2009-08-01). A second application within one year of the recognition of the right exempts the holder from a new means test. -/
def holderExempt (recognition secondApplication : Date) : Bool :=
  decide (recognition ≤ secondApplication) && decide (secondApplication ≤ oneYearAfter recognition)

/-- Source: DR 3/2006 [corpo] art. 32 n.º 4 (vigor 2009-08-01). The requester who triggers the renewal may also be exempted (discretionary). -/
def requesterExempt (recognition secondApplication : Date) (entityGrants : Bool) : Bool :=
  holderExempt recognition secondApplication && entityGrants

end Law.Acts.DR_3_2006.P007
