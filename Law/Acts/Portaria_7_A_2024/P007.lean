import Law.Common

/-!
# Portaria 7-A/2024 (free public-transport passes for young people, sub18+TP / sub23+TP), batch 007

## Articles formalized
art. 1 (age ranges of the two modalities), 2 (reference title, already-free titles, regional price ceilings of
40 / 70 / 110 € for new CIM titles, multi-region proof, exclusion of the passe ferroviário verde, at most one free
title at a time), 3 (beneficiaries: 4–18 and 18–23, 24 for integrated-cycle students; validity until the last day of
the month of the 19th / 24th birthday), 6 (card cost: 50 % of the card price), 7 (compensation per pass: 5 % per
validation up to 20 in the AM, 10 % per validation up to 10 in the CIM, nothing without validations; 2024 top-up
capped at the reference title; payment conditional on art. 8), 8 (monthly data by the 15th of the following month,
5-year records, annual forecast by 30 June), 9 (remittance by the last day of the month with at most 3 months' lag,
ETF payment on account by day 15 equal to the average of the first nine months of the previous year, IMT
communication by day 5, monthly adjustment, real values when there was no activity, payment to operators within 5
days), 11 (transitional: Q1 2024 payments on account capped at the twelfths of the 2024 appropriation, the
10 + 15 + 30 + 5 day chain of n.º 5, the 180-day deadline for automatic validation).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`; percentages are milli-percent (`Rate`). Products are kept exact in units of 10⁻⁵ cent
  (`Law.scaled`): the portaria never says how to round.
* Ages are completed years. Art. 3 n.º 1 / n.º 2 give eligibility by age and validity by date; both are modelled.
* Art. 2 n.º 5 "jovens até aos 23 anos": adopted reading, the sub23+TP modality only; the literal reading (every
  young person up to 23, which includes sub18+TP holders) differs exactly for sub18+TP (`verde_readings_differ`).
* Art. 7 n.º 2: "até se atingir 20 validações" / "Atingidas 20 validações, inclusive": below the threshold the
  per-validation share, from the threshold on the full price. The schedule is continuous at the threshold
  (`am_continuous_at_20`, `cim_continuous_at_10`), so n.º 2 c) is already implied by the formula (`no_validation_zero`).
* Art. 7 n.os 3 and 7: the 2024 top-up is added to the base compensation and the total per pass is capped at the
  reference title and is zero without validations.
* Art. 9 n.º 5: the on-account payment is kept exact as nine times its value equal to the nine-month sum.
* Art. 11 n.º 7: the entry-into-force date is not in the article text; it is a parameter.

## Notes (not findings)
* Art. 7 n.º 3 and art. 11 n.º 6 refer to "n.º 6 do artigo 9.º" for AMT overcompensation checks; the current art. 9
  n.º 6 (vigor 2026-07-08) is about IMT communicating the on-account amount to the ETF. Art. 9 n.º 11 still gives
  the AMT the annual supervision, so no rule is lost; the reference is stale.
* Art. 11 n.º 5 says "Para o efeito do número anterior" (the 2025 settlement) but governs the Q1 2024 estimates of
  n.º 3.
* Art. 1 n.º 2 describes sub23+TP as "até aos 23 anos" with no lower bound; art. 3 n.º 2 sets 18–23. The two
  modalities overlap at 18 (`overlap_at_18`); art. 2 n.º 6 forbids holding both at once.
* Art. 3 n.º 3 extends access to "até aos 24 anos, inclusive" for integrated-cycle students, but n.º 2's validity
  clause (last day of the month of the 24th birthday) is not adjusted. Read literally, an integrated-cycle student
  aged 24 is eligible but the pass expires within the month of the 24th birthday (`integrated_extension_cut`). The
  intended reading (validity extended to the 25th birthday month) is plausible; left as a note.
* Art. 7 n.º 7 caps the 2024 top-up per pass at the reference title: on a pass already at full compensation
  (≥ 20 validations in an AM) no top-up can be paid (`topup_useless_at_full`).
* Art. 9 n.º 8 covers only total absence of activity in the first nine months; partial activity still divides by 9.
* Art. 6 vigor date is shown in the DB as 1900-01-01 (DB artefact).
-/

namespace Law.Acts.Portaria_7_A_2024.P007

open Law

/-! ## Arts. 1 and 3: beneficiaries and validity -/

inductive Modality | sub18 | sub23
  deriving DecidableEq, Repr

/-- Source: Portaria 7-A/2024 [corpo] art. 3 n.º 1 (vigor 2024-11-29). sub18+TP: children and young people aged
4 to 18 (also art. 1 n.º 2). -/
def sub18Eligible (age : Nat) : Bool := 4 ≤ age && age ≤ 18

/-- Source: Portaria 7-A/2024 [corpo] art. 3 n.º 2 (vigor 2024-11-29). sub23+TP: aged 18 to 23; n.º 3 extends the
upper age to 24 inclusive for students in integrated-cycle higher-education courses. -/
def sub23Eligible (age : Nat) (integratedCycle : Bool) : Bool :=
  18 ≤ age && age ≤ (if integratedCycle then 24 else 23)

/-- Source: Portaria 7-A/2024 [corpo] art. 1 n.º 2 (vigor 2024-11-29). Age ranges stated in the objective:
sub18+TP 4–18 inclusive, sub23+TP up to 23 inclusive (no lower bound stated). -/
def art1Range : Modality → Nat → Bool
  | .sub18, a => 4 ≤ a && a ≤ 18
  | .sub23, a => a ≤ 23

/-- Last day of the month in which someone born on `b` completes `k` years. -/
def endOfBirthdayMonth (b : Date) (k : Nat) : Date :=
  ⟨b.y + k, b.m, Date.daysInMonth (b.y + k) b.m⟩

/-- Source: Portaria 7-A/2024 [corpo] art. 3 n.º 1 (vigor 2024-11-29). Validity end of the pass: last day of the month
of the 19th birthday (sub18+TP) or, by n.º 2, of the 24th birthday (sub23+TP); no annual renewal. -/
def validUntil (birth : Date) : Modality → Date
  | .sub18 => endOfBirthdayMonth birth 19
  | .sub23 => endOfBirthdayMonth birth 24

/-- Pass valid on day `t`. -/
def passValidOn (birth : Date) (m : Modality) (t : Date) : Bool := decide (t ≤ validUntil birth m)

theorem overlap_at_18 : sub18Eligible 18 = true ∧ sub23Eligible 18 false = true := by decide

/-- A pass with modality sub23+TP is open to a 10-year-old under the art. 1 description but not under art. 3. -/
theorem art1_art3_differ : art1Range .sub23 10 = true ∧ sub23Eligible 10 false = false := by decide

/-- Art. 3 n.º 3: an integrated-cycle student born 2000-03-10 is eligible at 24 (e.g. on 2024-12-01) but, read
literally, the sub23+TP pass expired on 2024-03-31. -/
theorem integrated_extension_cut :
    sub23Eligible 24 true = true ∧
    passValidOn ⟨2000, 3, 10⟩ .sub23 ⟨2024, 12, 1⟩ = false := by decide

/-! ## Art. 2: reference titles, ceilings, exclusions -/

/-- Source: Portaria 7-A/2024 [corpo] art. 2 n.º 1 (vigor 2024-11-29). Reference price: the current price of the
title (net of PART / Incentiva+TP discounts) or, if the title is already free, the price of the reference title
with the same geographic coverage. -/
def referencePrice (price : Cents) (alreadyFree : Bool) (priceSameCoverage : Cents) : Cents :=
  if alreadyFree then priceSameCoverage else price

inductive NewTitleScope | sameCIM | twoCIM | moreThanTwoCIM
  deriving DecidableEq, Repr

/-- Source: Portaria 7-A/2024 [corpo] art. 2 n.º 3 (vigor 2024-11-29). Ceiling on the reference price of new
regional / supra-regional titles in CIM without area or network titles: 40 € / 70 € / 110 €. -/
def newTitleCeiling : NewTitleScope → Cents
  | .sameCIM => 4000
  | .twoCIM => 7000
  | .moreThanTwoCIM => 11000

/-- Source: Portaria 7-A/2024 [corpo] art. 2 n.º 3 (vigor 2024-11-29). Reference price counted for compensation of
a new title: its price, capped at the ceiling of its scope. -/
def newTitleCompensablePrice (s : NewTitleScope) (price : Cents) : Cents :=
  min price (newTitleCeiling s)

theorem newTitleCeiling_increasing :
    newTitleCeiling .sameCIM < newTitleCeiling .twoCIM ∧
    newTitleCeiling .twoCIM < newTitleCeiling .moreThanTwoCIM := by decide

theorem newTitle_price_le_ceiling (s : NewTitleScope) (p : Cents) :
    newTitleCompensablePrice s p ≤ newTitleCeiling s := by
  unfold newTitleCompensablePrice; exact Int.min_le_right _ _

/-- Source: Portaria 7-A/2024 [corpo] art. 2 n.º 4 (vigor 2024-11-29). A pass covering more than one AM / CIM
requires proof of residence and study / work in distinct and contiguous regions (art. 5 n.º 1 c)). -/
def multiRegionAllowed (coversMoreThanOneArea provedDistinctContiguous : Bool) : Bool :=
  !coversMoreThanOneArea || provedDistinctContiguous

/-- Source: Portaria 7-A/2024 [corpo] art. 2 n.º 5 (vigor 2024-11-29). The gratuity does not apply to the passe
ferroviário verde. Adopted reading: only for sub23+TP. -/
def verdeExcluded (m : Modality) : Bool := m == .sub23

/-- Literal alternative of art. 2 n.º 5: every young person up to 23, both modalities. -/
def verdeExcludedLiteral (_m : Modality) : Bool := true

theorem verde_readings_differ (m : Modality) :
    verdeExcluded m ≠ verdeExcludedLiteral m ↔ m = .sub18 := by cases m <;> decide

/-- Source: Portaria 7-A/2024 [corpo] art. 2 n.º 6 (vigor 2024-11-29). At most one free title at a time; a breach may
(per regulation of the transport authority) bar access. -/
def singleTitleOk (freeTitlesHeld : Nat) : Bool := freeTitlesHeld ≤ 1

/-- Free-pass eligibility for a chosen title, combining arts. 2 and 3. -/
def freeTitleAllowed (m : Modality) (age : Nat) (integratedCycle isVerde coversMoreThanOneArea proof : Bool)
    (freeTitlesHeldAfter : Nat) : Bool :=
  (match m with
    | .sub18 => sub18Eligible age
    | .sub23 => sub23Eligible age integratedCycle) &&
  !(isVerde && verdeExcluded m) &&
  multiRegionAllowed coversMoreThanOneArea proof &&
  singleTitleOk freeTitlesHeldAfter

/-! ## Art. 6: card -/

/-- Source: Portaria 7-A/2024 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Cost to the beneficiary of buying or replacing
the support card: 50 % of the card price (exact, 10⁻⁵ cent). -/
def cardCostScaled (cardPrice : Cents) : Int := scaled cardPrice 50000

theorem cardCost_half (p : Cents) : 2 * cardCostScaled p = p * 100000 := by
  unfold cardCostScaled scaled; omega

/-! ## Art. 7: compensation -/

inductive Area | AM | CIM
  deriving DecidableEq, Repr

/-- Share per validation (milli-percent) and the validation count giving full price. -/
def perValidation : Area → Int | .AM => 5000 | .CIM => 10000
def fullAt : Area → Nat | .AM => 20 | .CIM => 10

/-- Source: Portaria 7-A/2024 [corpo] art. 7 n.º 2 (vigor 2024-11-29). Share of the reference title paid per pass,
in milli-percent: AM 5 % per validation below 20, 100 % from 20; CIM 10 % per validation below 10, 100 % from 10;
nothing without validations (c)). -/
def share (a : Area) (validations : Nat) : Int :=
  if validations = 0 then 0
  else if fullAt a ≤ validations then 100000
  else perValidation a * validations

/-- Source: Portaria 7-A/2024 [corpo] art. 7 n.º 1 (vigor 2024-11-29). Compensation per free pass, exact in 10⁻⁵
cent: the reference-title price times the share of n.º 2. -/
def compensationScaled (a : Area) (ref : Cents) (validations : Nat) : Int := scaled ref (share a validations)

theorem no_validation_zero (a : Area) (ref : Cents) : compensationScaled a ref 0 = 0 := by
  simp [compensationScaled, share, scaled]

/-- n.º 2 c) is implied by the per-validation formula: dropping it changes nothing. -/
theorem c_redundant (a : Area) (n : Nat) :
    share a n = (if fullAt a ≤ n then 100000 else perValidation a * n) := by
  cases a <;> by_cases h : n = 0 <;> simp_all [share, fullAt]

/-- The schedule is continuous at the threshold: the last step reaches exactly 100 %. -/
theorem am_continuous_at_20 : perValidation .AM * (20 : Nat) = 100000 := by decide
theorem cim_continuous_at_10 : perValidation .CIM * (10 : Nat) = 100000 := by decide

theorem share_bounds (a : Area) (n : Nat) : 0 ≤ share a n ∧ share a n ≤ 100000 := by
  unfold share; cases a <;> simp only [fullAt, perValidation] <;> split <;> (try split) <;> omega

theorem share_mono (a : Area) (n : Nat) : share a n ≤ share a (n + 1) := by
  unfold share; cases a <;> simp only [fullAt, perValidation] <;>
    by_cases h0 : n = 0 <;> simp_all <;> split <;> (try split) <;> omega

theorem share_cim_ge_am (n : Nat) : share .AM n ≤ share .CIM n := by
  unfold share; simp only [fullAt, perValidation]
  by_cases h0 : n = 0 <;> simp_all <;> split <;> split <;> omega

/-- The compensation never exceeds the reference title (art. 7 n.º 1 "até se atingir a tarifa"). -/
theorem compensation_le_ref (a : Area) (ref : Cents) (h : 0 ≤ ref) (n : Nat) :
    compensationScaled a ref n ≤ ref * 100000 :=
  Int.mul_le_mul_of_nonneg_left (share_bounds a n).2 h

/-- Monotone in the number of validations. -/
theorem compensation_mono (a : Area) (ref : Cents) (h : 0 ≤ ref) (n : Nat) :
    compensationScaled a ref n ≤ compensationScaled a ref (n + 1) :=
  Int.mul_le_mul_of_nonneg_left (share_mono a n) h

/-- With the same validations, the CIM never pays less than the AM. -/
theorem cim_ge_am (ref : Cents) (h : 0 ≤ ref) (n : Nat) :
    compensationScaled .AM ref n ≤ compensationScaled .CIM ref n :=
  Int.mul_le_mul_of_nonneg_left (share_cim_ge_am n) h

/-- Source: Portaria 7-A/2024 [corpo] art. 7 n.º 3 (vigor 2024-11-29). In 2024 a top-up may be added (to reach the
revenue due on 2023 sales); by n.º 7 the total per pass never exceeds the reference title and passes without
validations get nothing. By n.º 8 nothing is due unless art. 8 is complied with. Exact, 10⁻⁵ cent. -/
def totalPerPassScaled (year : Nat) (a : Area) (ref : Cents) (n : Nat) (topUp : Int) (art8Complied : Bool) : Int :=
  if !art8Complied || n = 0 then 0
  else if year = 2024 then min (compensationScaled a ref n + topUp) (ref * 100000)
  else compensationScaled a ref n

/-- Art. 7 n.º 7: an AM pass with at least 20 validations cannot receive any 2024 top-up. -/
theorem topup_useless_at_full (ref : Cents) (n : Nat) (hn : 20 ≤ n) (t : Int) (ht : 0 ≤ t) :
    totalPerPassScaled 2024 .AM ref n t true = ref * 100000 := by
  have h0 : n ≠ 0 := by omega
  have hs : share .AM n = 100000 := by simp [share, fullAt, h0, hn]
  simp [totalPerPassScaled, compensationScaled, scaled, hs, h0]
  omega

/-! ## Art. 8: reporting duties -/

def nextMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Source: Portaria 7-A/2024 [corpo] art. 8 n.º 4 (vigor 2024-11-29). The monthly data of n.os 1 and 2 are due by
the 15th day of the month following the one they concern. -/
def monthlyDataDeadline (y m : Nat) : Date :=
  let p := nextMonth y m
  ⟨p.1, p.2, 15⟩

/-- Source: Portaria 7-A/2024 [corpo] art. 8 n.º 3 a) (vigor 2024-11-29). Sales/use records kept for 5 years. -/
def recordRetentionYears : Nat := 5

/-- Source: Portaria 7-A/2024 [corpo] art. 8 n.º 3 c) (vigor 2024-11-29). The forecast of compensation for year `y+1`
is due by 30 June of year `y`. -/
def forecastDeadline (forYear : Nat) : Date := ⟨forYear - 1, 6, 30⟩

theorem december_data_due_january : monthlyDataDeadline 2024 12 = ⟨2025, 1, 15⟩ := by decide

/-! ## Art. 9: payments -/

/-- Source: Portaria 7-A/2024 [corpo] art. 9 n.º 2 (vigor 2026-07-08). AM / CIM remit monthly, by the last day of the
month, the compensation of a month with at most 3 months' lag: the amount for month (y, m) is due by the last day of
month m + 3. -/
def remittanceDeadline (y m : Nat) : Date :=
  let i := y * 12 + (m - 1) + 3
  let y' := i / 12
  let m' := i % 12 + 1
  ⟨y', m', Date.daysInMonth y' m'⟩

theorem october_remitted_by_january : remittanceDeadline 2025 10 = ⟨2026, 1, 31⟩ := by decide

/-- Source: Portaria 7-A/2024 [corpo] art. 9 n.º 4 (vigor 2026-07-08). ETF pays the on-account amount by day 15;
by n.º 6 IMT communicates it to the ETF by day 5. -/
def etfPaymentDay : Nat := 15
/-- Source: Portaria 7-A/2024 [corpo] art. 9 n.º 6 (vigor 2026-07-08). IMT communicates the amount by day 5. -/
def imtCommunicationDay : Nat := 5

/-- Source: Portaria 7-A/2024 [corpo] art. 9 n.º 5 (vigor 2026-07-08). The on-account payment equals the average of
the real values of the first nine months of the previous year (kept exact: 9 × payment = sum); by n.º 8, with no
activity in those nine months, the real value of the month is paid instead; by n.º 7 the result is adjusted by the
difference between real values and earlier on-account payments. -/
def onAccountOk (firstNine : List Cents) (realThisMonth adjustment payment : Int) : Prop :=
  if firstNine.all (· = 0) then payment = realThisMonth + adjustment
  else 9 * (payment - adjustment) = firstNine.foldl (· + ·) 0

/-- Source: Portaria 7-A/2024 [corpo] art. 9 n.º 7 (vigor 2026-07-08). Monthly adjustment: real values found minus
on-account payments made before. -/
def adjustment (realSoFar paidOnAccountSoFar : Cents) : Cents := realSoFar - paidOnAccountSoFar

/-- Source: Portaria 7-A/2024 [corpo] art. 9 n.º 9 (vigor 2026-07-08). AM / CIM pay each issuer within 5 days of
receiving the ETF payment. -/
def operatorPaymentDeadline (etfReceipt : Date) : Date := etfReceipt.addDays 5

theorem communication_before_payment : imtCommunicationDay < etfPaymentDay := by decide

/-- If the ETF pays on the 15th of a 30-or-31-day month, operators must be paid by the 20th. -/
theorem operators_paid_by_20 : operatorPaymentDeadline ⟨2026, 9, 15⟩ = ⟨2026, 9, 20⟩ := by decide

/-! ## Art. 11: transitional rules for 2024 -/

/-- Source: Portaria 7-A/2024 [corpo] art. 11 n.º 3 (vigor 2024-11-29). Payments on account for January, February and
March 2024, each capped at one twelfth of the 2024 State Budget appropriation. -/
def q1PaymentWithinCap (month : Nat) (payment appropriation : Cents) : Bool :=
  1 ≤ month && month ≤ 3 && 12 * payment ≤ appropriation

/-- Source: Portaria 7-A/2024 [corpo] art. 11 n.º 5 (vigor 2024-11-29). Chain for month `m` (1–3 of 2024): estimate
by day 10, IMT within 15 consecutive days, DGTF transfer within 30 days, AM / CIM pay operators within 5 days. Latest
operator payment date when every step uses its full period. -/
def q1LatestOperatorPayment (m : Nat) : Date := (Date.mk 2024 m 10).addDays (15 + 30 + 5)

theorem january_chain_end : q1LatestOperatorPayment 1 = ⟨2024, 2, 29⟩ := by decide
theorem march_chain_end : q1LatestOperatorPayment 3 = ⟨2024, 4, 29⟩ := by decide

/-- Source: Portaria 7-A/2024 [corpo] art. 11 n.º 7 (vigor 2024-11-29). Operators without automatic validation have
180 days from entry into force to install it, unless IMT validates a justified impossibility and sets a new period. -/
def validationDeadline (entryIntoForce : Date) (imtNewDeadline : Option Date) : Date :=
  match imtNewDeadline with
  | some d => d
  | none => entryIntoForce.addDays 180

end Law.Acts.Portaria_7_A_2024.P007
