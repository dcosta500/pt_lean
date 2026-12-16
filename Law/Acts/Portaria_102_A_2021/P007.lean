import Law.Common

/-!
# Portaria n.º 102-A/2021 (novo incentivo à normalização; apoio simplificado para microempresas) — batch 007

Articles formalized (context `corpo`): 7, 8, 9, 10, 12, 14, 15, 16. Nothing triaged
(`results/triage/Portaria_102_A_2021_007.jsonl` is empty).

## Modelling choices and readings
* Money: the RMMG is a parameter in cents (`rmmg`). Amounts are exact integers; the equal split of art. 15 n.º 1
  is exact because the total is `2 · rmmg · n`.
* Worker counts (art. 7 n.º 2–3, art. 12 n.º 2–3) are `Nat` inputs: the workforce in the calendar month before the
  application, and the workers covered by the previous supports in their last 30 consecutive days (each worker
  counted once even if covered by both supports). The base is the minimum of the two. For art. 7 n.º 2 the cap
  counts only covered workers who, in 2021 and up to the entry into force, had been covered for ≥ 30 days; that
  filtered number is the input `coveredQualifying` (the per-worker filtering is outside the model).
* Art. 7 n.º 1: modality a) for applications up to 2021-05-31, modality b) for applications after that day and up
  to 2021-08-31; later applications get neither (`ninModality = none`).
* "Dias úteis" periods (art. 8 n.º 2, art. 10, art. 15) use `addBusinessDays` (Monday–Friday, not a holiday; the
  holiday calendar is a parameter), the trigger day not counted. Art. 8 n.º 3 suspensions are counted as a number
  of business days added to the 15 (an input). "N meses" is `addMonths` (same day, clamped).
* Art. 9 n.º 2 / art. 14 n.º 2: the start of the "período de concessão" is not defined in these articles; it is an
  input date. Duties run to `addDays (addMonths start k) 90` with k = 6 or 3.
* Art. 9 n.º 3: an employment-level fall does not count when it is excused under DL 23-A/2021 art. 5 n.º 6 (a
  `Bool` input; that article was not read) or results from a transfer of establishment with a legal or contractual
  guarantee that the acquirer keeps the contracts.
* Art. 7 n.º 4: the 50 % exemption (`50000` milli-percent) applies to the employer's contributions for the
  workers covered, in the first two calendar months from the month after the first-instalment payment.
* Art. 16: supports are a small enumeration; the predicates encode n.º 1, 2, 3, 5, 7 and 8. Whether a support is
  "direct employment support" (n.º 8) is a `Bool` input.

## Notes (not findings)
* Art. 10 n.º 1 splits modality a) into two instalments without saying their proportion (art. 15 n.º 1 says "de
  igual valor" for the simplified support). The instalment split is an input (`firstShare`); the total is fixed.
* Art. 7 n.º 1 a) and b) give the same monthly rate (2 RMMG over 6 months = 1 RMMG over 3 months):
  `nin_same_monthly_rate`. The deadline 2021-05-31 is a cliff only through the length of the period and the 50 %
  exemption of n.º 4: `nin_cliff_may31`.
* The portaria entered into force the day after publication (art. 20 n.º 1; published 2021-05-14), so modality a)
  could be requested on at most 17 days (2021-05-15 to 2021-05-31), subject to the IEFP application window (art. 5
  n.º 1). Likewise art. 12 n.º 4 "durante o primeiro semestre de 2021" can only be met from 2021-05-15.
* Art. 16 n.º 3 a) cites "Decreto-Lei n.º 23-A/2021, de 23 de março", while art. 9 n.º 1 cites the same decree as
  "de 24 de março": a date slip that changes nothing.
* The second instalment (art. 10 n.º 1 b), art. 15 n.º 1 b)) falls due within 6 months of the approval, i.e.
  before the 90-day tail of the duties (art. 9 n.º 2, art. 14 n.º 2) ends, so the compliance check of art. 10
  n.º 2 / art. 15 n.º 2 cannot cover that tail (`second_payment_before_duty_end_example`).

## Findings
None.

## Left out
Art. 8 n.º 1 (documents) is encoded only as the two document flags; art. 8 n.º 4, art. 9 n.º 4, art. 14 n.º 3 and
art. 16 n.º 6 (information exchange, who verifies) are organisational. Art. 16 n.º 4 is revoked.
-/

namespace Law.Acts.Portaria_102_A_2021.P007

open Law

/-! ## Calendar helpers -/

def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

/-- First business day strictly after `t` (searching the next 31 days). -/
def nextBusinessDay (holiday : Date → Bool) (t : Date) : Date :=
  ((List.range 31).map (fun k => t.addDays (k + 1))).find? (isBusinessDay holiday) |>.getD (t.addDays 31)

/-- The `n`-th business day after `t` (the day `t` itself not counted). -/
def addBusinessDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextBusinessDay holiday (addBusinessDays holiday t n)

/-- Same day `n` months later, clamped to the last day of a shorter month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.m - 1 + n
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 7 — novo incentivo à normalização -/

inductive NinModality | phased6 | single3
  deriving DecidableEq, Repr

/-- Source: Portaria 102-A/2021 [corpo] art. 7 n.º 1 a) (vigor 1900-01-01). Last day for modality a). -/
def modalityADeadline : Date := ⟨2021, 5, 31⟩

/-- Source: Portaria 102-A/2021 [corpo] art. 7 n.º 1 b) (vigor 1900-01-01). Last day for modality b). -/
def modalityBDeadline : Date := ⟨2021, 8, 31⟩

/-- Source: Portaria 102-A/2021 [corpo] art. 7 n.º 1 a) b) (vigor 1900-01-01). Modality by application date:
a) up to 31 May 2021; b) after that and up to 31 August 2021; none afterwards. -/
def ninModality (applied : Date) : Option NinModality :=
  if applied ≤ modalityADeadline then some .phased6
  else if applied ≤ modalityBDeadline then some .single3
  else none

/-- Source: Portaria 102-A/2021 [corpo] art. 7 n.º 1 a) b) (vigor 1900-01-01). RMMG multiple per worker
(2 or 1) and the concession period in months (6 or 3). -/
def NinModality.rmmgMultiple : NinModality → Int
  | .phased6 => 2
  | .single3 => 1

/-- Source: Portaria 102-A/2021 [corpo] art. 7 n.º 1 a) b) (vigor 1900-01-01). Concession period in months. -/
def NinModality.months : NinModality → Nat
  | .phased6 => 6
  | .single3 => 3

/-- Source: Portaria 102-A/2021 [corpo] art. 7 n.º 2 e n.º 3 (vigor 1900-01-01). Worker base: workforce in the
calendar month before the application, capped by the covered workers (last 30 consecutive days, counted once)
who were covered ≥ 30 days in 2021 up to the entry into force. -/
def ninWorkerBase (workforcePrevMonth coveredQualifying : Nat) : Nat :=
  min workforcePrevMonth coveredQualifying

/-- Source: Portaria 102-A/2021 [corpo] art. 7 n.º 1 e n.º 2 (vigor 1900-01-01). Amount of the new incentive
(cents), or `none` if applied after 31 August 2021. -/
def ninAmount (rmmg : Cents) (applied : Date) (workforcePrevMonth coveredQualifying : Nat) : Option Cents :=
  (ninModality applied).map fun m => m.rmmgMultiple * rmmg * (ninWorkerBase workforcePrevMonth coveredQualifying)

/-- Source: Portaria 102-A/2021 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Partial exemption rate (milli-percent)
of the employer's contributions, only for modality a). -/
def ninExemptionRate : NinModality → Rate
  | .phased6 => 50000
  | .single3 => 0

/-- First day of the month after `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: Portaria 102-A/2021 [corpo] art. 7 n.º 4 (vigor 1900-01-01). The exemption covers the contributions of
a month `(y, m)` iff the modality is a) and the month is one of the first two from the month after the payment of
the first instalment. -/
def exemptMonth (mod : NinModality) (firstInstalmentPaid : Date) (y m : Nat) : Bool :=
  let s := firstOfNextMonth firstInstalmentPaid
  let idx := (y * 12 + m) - (s.y * 12 + s.m)
  mod == .phased6 && decide (s.y * 12 + s.m ≤ y * 12 + m) && decide (idx < 2)

/-! ## Art. 8 — requerimento e decisão -/

/-- Source: Portaria 102-A/2021 [corpo] art. 8 n.º 1 a) b) (vigor 1900-01-01). The application is complete with the
debt declaration (or online-consultation authorisation) and the acceptance term with IBAN. -/
def ninApplicationComplete (debtDeclOrAuthorisation acceptanceTermWithIban : Bool) : Bool :=
  debtDeclOrAuthorisation && acceptanceTermWithIban

/-- Source: Portaria 102-A/2021 [corpo] art. 8 n.º 2 e n.º 3 (vigor 1900-01-01). Last day for the IEFP decision:
15 business days from the application, extended by the business days of suspension (requests for clarification,
hearing of the interested party). -/
def decisionDeadline (holiday : Date → Bool) (applied : Date) (suspendedBusinessDays : Nat) : Date :=
  addBusinessDays holiday applied (15 + suspendedBusinessDays)

/-! ## Art. 9 / art. 14 — deveres do empregador -/

/-- Source: Portaria 102-A/2021 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Last day of the duties for the new
incentive: concession period (6 or 3 months) plus the following 90 days. -/
def ninDutiesEnd (mod : NinModality) (concessionStart : Date) : Date :=
  (addMonths concessionStart mod.months).addDays 90

/-- Source: Portaria 102-A/2021 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Last day of the duties for the simplified
support: 6 months plus the following 90 days. -/
def simplifiedDutiesEnd (concessionStart : Date) : Date :=
  (addMonths concessionStart 6).addDays 90

/-- Source: Portaria 102-A/2021 [corpo] art. 9 n.º 3 (vigor 1900-01-01). A fall in the employment level breaches the
maintenance duty unless excused under DL 23-A/2021 art. 5 n.º 6 or caused by a transfer of (part of) an
establishment with a legal or contractual guarantee that the acquirer keeps the transferred contracts. -/
def ninEmploymentBreach (levelFell excusedUnder5n6 transferOfEstablishment acquirerGuarantee : Bool) : Bool :=
  levelFell && !excusedUnder5n6 && !(transferOfEstablishment && acquirerGuarantee)

/-! ## Art. 10 — pagamento do novo incentivo -/

/-- Source: Portaria 102-A/2021 [corpo] art. 10 n.º 1 a) e n.º 3 (vigor 1900-01-01). Deadline for the first (or, in
modality b), only) payment: 10 business days from the communication of the approval. -/
def firstPaymentDeadline (holiday : Date → Bool) (approvalCommunicated : Date) : Date :=
  addBusinessDays holiday approvalCommunicated 10

/-- Source: Portaria 102-A/2021 [corpo] art. 10 n.º 1 b) (vigor 1900-01-01). Deadline for the second instalment of
modality a): six months from the communication of the approval. -/
def secondPaymentDeadline (approvalCommunicated : Date) : Date :=
  addMonths approvalCommunicated 6

/-- Source: Portaria 102-A/2021 [corpo] art. 10 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). What is paid of the new
incentive: modality a) in two instalments (first conditional on a regularised contributory/tax situation, second
on compliance with the duties of DL 23-A/2021 art. 5 n.º 5); modality b) once, on a regularised situation. The
split of modality a) is not stated (input `firstShare`). -/
def ninPaid (mod : NinModality) (total firstShare : Cents) (situationRegular dutiesKept : Bool) : Cents :=
  match mod with
  | .phased6 =>
      (if situationRegular then firstShare else 0) + (if dutiesKept then total - firstShare else 0)
  | .single3 => if situationRegular then total else 0

/-! ## Art. 12 — apoio simplificado -/

/-- Source: Portaria 102-A/2021 [corpo] art. 12 n.º 2 e n.º 3 (vigor 1900-01-01). Worker base: workforce in the
calendar month before the application, capped by the workers covered by the art. 11 n.º 1 supports in their last
30 consecutive days (counted once). -/
def simplifiedWorkerBase (workforcePrevMonth covered : Nat) : Nat :=
  min workforcePrevMonth covered

/-- Source: Portaria 102-A/2021 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Simplified support: 2 RMMG per worker,
phased over six months. -/
def simplifiedAmount (rmmg : Cents) (workforcePrevMonth covered : Nat) : Cents :=
  2 * rmmg * (simplifiedWorkerBase workforcePrevMonth covered)

/-- Source: Portaria 102-A/2021 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Request window for the additional support:
July to September 2021. -/
def additionalWindow (d : Date) : Bool :=
  decide ((⟨2021, 7, 1⟩ : Date) ≤ d) && decide (d ≤ (⟨2021, 9, 30⟩ : Date))

/-- Source: Portaria 102-A/2021 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Right to the additional support:
simplified support in the first half of 2021, still in business crisis in June 2021, no 2021 benefit from the
DL 6-E/2021 art. 2 support nor from the DL 46-A/2020 art. 4 support, request in July–September 2021. -/
def additionalEligible (simplifiedH1 crisisJune maintenance2021 retoma2021 : Bool) (requested : Date) : Bool :=
  simplifiedH1 && crisisJune && !maintenance2021 && !retoma2021 && additionalWindow requested

/-- Source: Portaria 102-A/2021 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Additional support: 1 RMMG per worker
covered by the simplified support, paid once. -/
def additionalAmount (rmmg : Cents) (workersCovered : Nat) : Cents := rmmg * workersCovered

/-! ## Art. 15 — pagamento do apoio simplificado -/

/-- Source: Portaria 102-A/2021 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Each of the two equal instalments. -/
def simplifiedInstalment (total : Cents) : Cents := total / 2

/-- Source: Portaria 102-A/2021 [corpo] art. 15 n.º 1 e n.º 2 (vigor 1900-01-01). Paid of the simplified support:
first half on a regularised situation (within 10 business days of approval), second half (within six months) on
compliance with the duties of DL 46-A/2020 art. 14.º-A n.º 4 and confirmation of the business crisis. -/
def simplifiedPaid (total : Cents) (situationRegular dutiesKept crisisConfirmed : Bool) : Cents :=
  (if situationRegular then simplifiedInstalment total else 0) +
  (if dutiesKept && crisisConfirmed then simplifiedInstalment total else 0)

/-- Source: Portaria 102-A/2021 [corpo] art. 15 n.º 3 (vigor 1900-01-01). The additional support is paid once,
within 10 business days of the approval, only if the duties are kept. -/
def additionalPaid (amount : Cents) (dutiesKept : Bool) : Cents := if dutiesKept then amount else 0

/-- Source: Portaria 102-A/2021 [corpo] art. 15 n.º 1 a) e n.º 3 (vigor 1900-01-01). Payment deadline of the first
instalment and of the additional support: 10 business days from the communication of the approval. -/
def simplifiedFirstPaymentDeadline (holiday : Date → Bool) (approvalCommunicated : Date) : Date :=
  addBusinessDays holiday approvalCommunicated 10

/-! ## Art. 16 — cumulação e sequencialidade -/

inductive Support
  | nin                 -- novo incentivo à normalização (this portaria)
  | simplified          -- apoio simplificado (this portaria)
  | maintenance         -- DL 10-G/2020 / DL 6-E/2021 apoio extraordinário à manutenção
  | retoma              -- DL 46-A/2020 apoio à retoma progressiva
  | layoff              -- CT art. 298.º ff. redução/suspensão
  | extraordinary27B    -- DL 27-B/2020 incentivo extraordinário à normalização
  | other (directEmployment : Bool)
  deriving DecidableEq, Repr

def Support.ofPortaria : Support → Bool
  | .nin | .simplified => true
  | _ => false

/-- Source: Portaria 102-A/2021 [corpo] art. 16 n.º 1, n.º 2, n.º 7 e n.º 8 (vigor 2022-01-07). May a support of
this portaria be held at the same time as `o`? Not the other support of the portaria, not maintenance, retoma or
lay-off; yes the DL 27-B/2020 incentive and other direct employment supports. Other supports are not regulated
here (`true`). -/
def simultaneousAllowed (o : Support) : Bool :=
  match o with
  | .nin | .simplified | .maintenance | .retoma | .layoff => false
  | .extraordinary27B => true
  | .other _ => true

/-- Source: Portaria 102-A/2021 [corpo] art. 16 n.º 3 e n.º 5 (vigor 2022-01-07). May the employer start `next`
after a support `s` of this portaria? Never the other portaria support (n.º 1); retoma after the concession period
ends, or (NIN only) after withdrawing once three full months have passed since the first-instalment payment;
lay-off after the support ends. -/
def sequentialAllowed (s next : Support) (concessionEnd firstInstalmentPaid nextStart : Date)
    (withdrew : Bool) : Bool :=
  match next with
  | .nin | .simplified => !(s.ofPortaria)
  | .retoma =>
      decide (concessionEnd < nextStart) ||
      (s == .nin && withdrew && decide (addMonths firstInstalmentPaid 3 ≤ nextStart))
  | .layoff => decide (concessionEnd < nextStart)
  | _ => true

/-- Source: Portaria 102-A/2021 [corpo] art. 16 n.º 5 (vigor 2022-01-07). In a lay-off following the supports,
CT art. 298.º-A does not apply. -/
def art298AAppliesAfter (_s : Support) : Bool := false

/-- Source: Portaria 102-A/2021 [corpo] art. 16 n.º 8 (vigor 2022-01-07). Each support of the portaria is granted at
most once per employer. -/
def grantAllowed (previousGrants : Nat) : Bool := previousGrants == 0

/-! ## Theorems -/

theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- Per-worker amount `x` = RMMG: modality a) over 6 months and modality b) over 3 months pay the same per month
(cross-multiplied). -/
theorem nin_same_monthly_rate (x : Int) :
    NinModality.phased6.rmmgMultiple * x * (NinModality.single3.months : Int) =
    NinModality.single3.rmmgMultiple * x * (NinModality.phased6.months : Int) := by
  simp only [NinModality.rmmgMultiple, NinModality.months]
  omega

/-- Applying on 31 May instead of 1 June 2021 doubles the amount and adds the 50 % exemption. -/
theorem nin_cliff_may31 (rmmg : Cents) (w c : Nat) :
    ninAmount rmmg ⟨2021, 5, 31⟩ w c = some (2 * rmmg * (min w c)) ∧
    ninAmount rmmg ⟨2021, 6, 1⟩ w c = some (1 * rmmg * (min w c)) ∧
    ninModality ⟨2021, 5, 31⟩ = some .phased6 ∧ ninModality ⟨2021, 6, 1⟩ = some .single3 ∧
    ninExemptionRate .phased6 = 50000 ∧ ninExemptionRate .single3 = 0 := by
  have ha : ninModality ⟨2021, 5, 31⟩ = some .phased6 := by decide +kernel
  have hb : ninModality ⟨2021, 6, 1⟩ = some .single3 := by decide +kernel
  refine ⟨?_, ?_, ha, hb, rfl, rfl⟩ <;>
    simp [ninAmount, ha, hb, NinModality.rmmgMultiple, ninWorkerBase]

theorem nin_none_after_aug (d : Date) (h : modalityBDeadline < d) : ninModality d = none := by
  unfold ninModality
  have h1 : ¬ d ≤ modalityADeadline := by
    simp only [date_le_iff, date_lt_iff, Date.key, modalityADeadline, modalityBDeadline] at *; omega
  have h2 : ¬ d ≤ modalityBDeadline := by
    simp only [date_le_iff, date_lt_iff, Date.key, modalityBDeadline] at *; omega
  simp [h1, h2]

/-- The worker base never exceeds either count, and grows with each. -/
theorem ninWorkerBase_bounds (w c : Nat) :
    ninWorkerBase w c ≤ w ∧ ninWorkerBase w c ≤ c := by
  unfold ninWorkerBase; omega

/-- The simplified support equals modality a) of the new incentive in amount (same 2 RMMG per worker for the
same base), but carries no contribution exemption; with the additional support it reaches 3 RMMG per worker. -/
theorem simplified_vs_nin (rmmg : Cents) (w c : Nat) :
    some (simplifiedAmount rmmg w c) = ninAmount rmmg ⟨2021, 5, 20⟩ w c ∧
    simplifiedAmount rmmg w c + additionalAmount rmmg (simplifiedWorkerBase w c) =
      3 * rmmg * (simplifiedWorkerBase w c) := by
  constructor
  · have : ninModality ⟨2021, 5, 20⟩ = some .phased6 := by decide +kernel
    simp [ninAmount, this, NinModality.rmmgMultiple, simplifiedAmount, simplifiedWorkerBase, ninWorkerBase]
  · simp only [simplifiedAmount, additionalAmount, Cents] at *
    rw [Int.mul_assoc 2, Int.mul_assoc 3]
    omega

/-- The two equal instalments of art. 15 n.º 1 add up exactly to the support (no rounding). -/
theorem simplified_instalments_exact (rmmg : Cents) (w c : Nat) :
    2 * simplifiedInstalment (simplifiedAmount rmmg w c) = simplifiedAmount rmmg w c ∧
    simplifiedPaid (simplifiedAmount rmmg w c) true true true = simplifiedAmount rmmg w c := by
  have h : simplifiedInstalment (simplifiedAmount rmmg w c) = rmmg * (min w c) := by
    simp only [simplifiedInstalment, simplifiedAmount, simplifiedWorkerBase, Cents]
    rw [Int.mul_assoc]; exact Int.mul_ediv_cancel_left _ (by decide)
  refine ⟨?_, ?_⟩
  · rw [h]; simp only [simplifiedAmount, simplifiedWorkerBase, Cents]; rw [Int.mul_assoc]
  · simp only [simplifiedPaid, if_true, Bool.and_self]; rw [h]
    simp only [simplifiedAmount, simplifiedWorkerBase, Cents]; rw [Int.mul_assoc]; omega

/-- Whatever the unstated split of art. 10 n.º 1, full compliance pays exactly the total. -/
theorem nin_paid_total (total share : Cents) (m : NinModality) : ninPaid m total share true true = total := by
  cases m <;> simp only [ninPaid, if_true] <;> unfold Cents at * <;> omega

/-- The additional support's window (July–September 2021) is disjoint from the modality-a) window. -/
theorem additional_window_after_modality_a (d : Date) (h : additionalWindow d = true) :
    ninModality d ≠ some .phased6 := by
  unfold additionalWindow at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  unfold ninModality
  have h1 : ¬ d ≤ modalityADeadline := by
    simp only [date_le_iff, Date.key, modalityADeadline] at *; omega
  simp only [h1, if_false]
  split <;> simp

/-- Art. 16 n.º 1: once a support of the portaria is held, the other can neither run alongside nor follow it. -/
theorem nin_simplified_exclusive (e f n : Date) (w : Bool) :
    simultaneousAllowed .simplified = false ∧ simultaneousAllowed .nin = false ∧
    sequentialAllowed .nin .simplified e f n w = false ∧
    sequentialAllowed .simplified .nin e f n w = false := by
  simp [simultaneousAllowed, sequentialAllowed, Support.ofPortaria]

/-- Art. 16 n.º 3 a): the early switch to retoma by withdrawal is open only to the new incentive, not to the
simplified support, which must run its course. -/
theorem early_retoma_only_for_nin (e f n : Date) (h : n ≤ e) :
    sequentialAllowed .simplified .retoma e f n true = false := by
  have : ¬ e < n := by simp only [date_le_iff, date_lt_iff] at *; omega
  simp [sequentialAllowed, this]

/-- Example (approval communicated and concession starting on 15 June 2021): the second instalment falls due
(15 Dec 2021) before the duties of art. 9 n.º 2 end (90 days after 15 Dec 2021). -/
theorem second_payment_before_duty_end_example :
    secondPaymentDeadline ⟨2021, 6, 15⟩ = ⟨2021, 12, 15⟩ ∧
    secondPaymentDeadline ⟨2021, 6, 15⟩ < ninDutiesEnd .phased6 ⟨2021, 6, 15⟩ := by
  constructor <;> decide +kernel

end Law.Acts.Portaria_102_A_2021.P007
