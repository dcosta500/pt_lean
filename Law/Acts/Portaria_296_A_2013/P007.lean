import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 296-A/2013 — transitional rules and annex III (ICP-ANACOM fees), batch 007

## Articles formalized
* [decreto] art. 9 — transitional rules: the 10-business-day deadlines of n.ºs 1, 4 and 7
  (`revisedIncomeDuty`, `approvalRevisionDuty`, `postalDecl2013Deadline`), the exclusion of n.º 5
  (`annexIIRulesApply`), the 2013 pro rata split of n.º 6 (`postalFee2013`) and the escalão-1 floor
  of n.º 9 (`escalao2Liquidated`, floor 2 500 €). The phasing formula of n.º 8 is only an image
  ("ver documento original"): it is the parameter `phasedFormula`.
* [anexo3] art. 3 — annual declaration by 30 June on the previous year's relevant income, and who
  must sign it (`declOnTime`, `signatoryOk`).
* [anexo3] art. 4 — declaration within 15 days of a cessation before 30 June (`cessationDeclDeadline`),
  end date of the fee for electronic communications (n.º 2) and postal providers (n.º 3), the
  presumptions of n.ºs 4 and 5 (`presumedCessationLate`, `presumedCessation90`).
* [anexo3] art. 15 — 50 % reduction for the first three years for new entrants in a band, with the
  > 60 MHz / > 3 years exclusion (`art15Reduced`).
* [anexo3] art. 16 — 70 % reduction for the entities of DL 151-A/2000 art. 19 n.º 5 (`art16Fee`).
* [anexo3] art. 17 — temporary licences: fee × days/360, +50 % with a 75 € minimum if requested less
  than 10 days ahead, 50 € minimum for temporary events (`tempFeeA`, `tempFeeB`).
* [anexo3] art. 21 — numbering fee: proportional to assigned quantity, monthly pro rata with any
  fraction of a month counted as a whole month, same-year liquidation for assignments before
  September, transferee liable from the month after the transfer takes effect (`numberFee`).

## Modelling choices
* Days are `Date.toDays` numbers; business days are a calendar predicate `biz` (parameter), counted
  with `Law.Prazos.addC` (start day excluded). The entry-into-force date of the portaria is a
  parameter (the DB shows only the publication, 2013-10-02).
* Money in cents. Percentage reductions use `Rate` (milli-percent): results are in 10⁻⁵ cent.
  Art. 17 pro rata is kept exact in units of 1/720 cent (×360 for the day fraction, ×2 for the
  50 % surcharge); art. 21 in units of 1/12 cent. The statute never says how to round.
* "15 dias" (art. 4 n.º 1) and "90 dias" (n.º 5) say nothing about business days: counted as
  calendar days.
* Judgment-laden or external facts (whether an approval decision exists, whether the band is
  subject to rights of use under the QNAF, whether the entity is one of DL 151-A/2000 art. 19
  n.º 5) are `Bool` inputs.

## Notes (not findings)
* Art. 9 n.º 6: read literally, a) covers the period "anterior" and b) the period "posterior" to the
  entry into force, so the entry day itself is in neither (`prorata_literal_gap`: 364 of 365 days).
  The pro rata principle settles it; the model lets the caller put the day in either parcel.
* Art. 9 n.º 9: the floor equals escalão 1, 2 500 € (`escalao2_ge_floor`).
* Art. 17 b): "acrescida em 50 % do seu valor, com um limite mínimo de 75 €" can bound the
  surcharge (reading A) or the surcharged total (reading B). They agree exactly when the base fee
  is ≥ 150 € (or nil) and otherwise differ (`tempFee_readings_agree_iff`); under reading B the 75 € floor
  never binds for an event licence, since c) already makes the base ≥ 50 € (`tempFeeB_event_floor_idle`).
  Also, a licence of more than 360 days costs more than the annual fee (`tempFee_over_annual`).
* Art. 4 n.º 1: a cessation between 16 and 29 June gives a deadline after the 30 June deadline of
  art. 3 (`cessation_deadline_after_june30`); art. 4 is the special rule.
* Art. 21 d) says only when the fee is liquidated in the same year (assignment before September);
  for later assignments it is silent (`liquidatedSameYear` returns `false`, no year is invented).
  e) fixes the transferee's liability from the following month; the transfer month is not assigned.

## Left out
Art. 9 n.ºs 2–3 (ANACOM's revision of the liquidation; "ter em conta a metodologia") are procedure
and judgment; the n.º 8 table (image); the amounts of the fees themselves (other annexes).
Art. 10 is triaged `data-gap` (its factor table is an image).
-/

namespace Law.Acts.Portaria_296_A_2013.P007

open Law
open Law.Prazos (addC)

/-! ## [decreto] art. 9 -/

/-- Outcome of a duty to submit revised relevant-income values. -/
inductive Duty where
  /-- must be submitted by this day (a `Date.toDays` number) -/
  | by (day : Nat)
  /-- must be submitted when requested; no statutory deadline -/
  | onRequest
  /-- no duty (already submitted) -/
  | none
  deriving DecidableEq, Repr

/-- Source: Portaria 296-A/2013 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Within 10 business days
of notification of the approval of the net-cost calculation, submit revised income values, except
when already submitted (no duty) or requested by ANACOM (no statutory deadline). -/
def approvalRevisionDuty (biz : Nat → Bool) (notification : Nat)
    (alreadySubmitted requested : Bool) : Duty :=
  if alreadySubmitted then .none
  else if requested then .onRequest
  else .by (addC biz notification 10)

/-- Source: Portaria 296-A/2013 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Revised income for a year:
10 business days from the entry into force, except for years whose net-cost calculation had been
approved (Lei 5/2004 art. 96 n.º 4), which follow n.º 4. -/
def revisedIncomeDuty (biz : Nat → Bool) (entryIntoForce : Nat) (yearApproved : Bool)
    (notification : Nat) (alreadySubmitted requested : Bool) : Duty :=
  if yearApproved then approvalRevisionDuty biz notification alreadySubmitted requested
  else .by (addC biz entryIntoForce 10)

/-- Source: Portaria 296-A/2013 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Annex II n.º 4 a)–b) and
n.º 5 of Portaria 1473-B/2008 do not apply to a provider designated under the procedure of Lei
5/2004 art. 99 n.ºs 2–3. -/
def annexIIRulesApply (designatedByProcedure : Bool) : Bool := !designatedByProcedure

/-- Source: Portaria 296-A/2013 [decreto] art. 9 n.º 7 (vigor 1900-01-01). Postal providers send the
declaration on 2012 relevant income within 10 business days of the entry into force. -/
def postalDecl2013Deadline (biz : Nat → Bool) (entryIntoForce : Nat) : Nat :=
  addC biz entryIntoForce 10

/-- Income year declared under art. 9 n.º 7. -/
def postalDecl2013IncomeYear : Nat := 2012

/-- Days of 2013 (not a leap year). -/
def days2013 : Nat := 365

/-- Source: Portaria 296-A/2013 [decreto] art. 9 n.º 6 a) b) (vigor 1900-01-01). 2013 postal fee in
two pro rata parcels: old-regime annual fee for the days before the entry into force, new-regime
annual fee (which under n.ºs 8–9 may be the phased amount) for the days after. `e` is the day of
the year (1-based) of the entry into force; `entryDayInSecond` assigns that day, which the text
leaves in neither period. Result in units of 1/365 cent. -/
def postalFee2013 (oldAnnual newAnnual : Cents) (e : Nat) (entryDayInSecond : Bool) : Int :=
  let before := e - 1
  let after := if entryDayInSecond then days2013 - before else days2013 - e
  let before' := if entryDayInSecond then before else before + 1
  oldAnnual * before' + newAnnual * after

/-- Literal coverage of art. 9 n.º 6: days strictly before plus days strictly after the entry day. -/
def literalCoveredDays (e : Nat) : Nat := (e - 1) + (days2013 - e)

theorem prorata_literal_gap (e : Nat) (h1 : 1 ≤ e) (h2 : e ≤ days2013) :
    literalCoveredDays e = days2013 - 1 := by
  unfold literalCoveredDays days2013 at *; omega

/-- Under either placement of the entry day, the two parcels cover the whole year: with equal
annual fees the 2013 fee is exactly that annual fee. -/
theorem postalFee2013_same_fee (fee : Cents) (e : Nat) (b : Bool) (h1 : 1 ≤ e) (h2 : e ≤ days2013) :
    postalFee2013 fee fee e b = fee * days2013 := by
  unfold postalFee2013 days2013 at *
  cases b
  · simp only [Bool.false_eq_true, if_false]
    rw [← Int.mul_add]
    have : ((e - 1 + 1 : Nat) : Int) + ((365 - e : Nat) : Int) = ((365 : Nat) : Int) := by omega
    rw [this]
  · simp only [if_true]
    rw [← Int.mul_add]
    have : ((e - 1 : Nat) : Int) + ((365 - (e - 1) : Nat) : Int) = ((365 : Nat) : Int) := by omega
    rw [this]

/-- Source: Portaria 296-A/2013 [decreto] art. 9 n.º 9 (vigor 1900-01-01). Escalão 1 fixed fee, 2 500 €. -/
def escalao1Fee : Cents := 250000

/-- Source: Portaria 296-A/2013 [decreto] art. 9 n.º 9 (vigor 1900-01-01). Escalão-2 fee during the
phasing of n.º 8: the formula result (`phasedFormula`, a parameter since the n.º 8 table is only an
image), but never below the escalão-1 fee. -/
def escalao2Liquidated (phasedFormula : Cents) : Cents :=
  if phasedFormula < escalao1Fee then escalao1Fee else phasedFormula

theorem escalao2_ge_floor (x : Cents) : escalao1Fee ≤ escalao2Liquidated x := by
  unfold escalao2Liquidated escalao1Fee; simp only [Cents] at *; split <;> omega

theorem escalao2_mono (x y : Cents) (h : x ≤ y) : escalao2Liquidated x ≤ escalao2Liquidated y := by
  unfold escalao2Liquidated escalao1Fee; simp only [Cents] at *; split <;> split <;> omega

/-! ## [anexo3] art. 3 -/

/-- Source: Portaria 296-A/2013 [anexo3] art. 3 (vigor 1900-01-01). Annual declaration for year `y`
is due by 30 June of `y` and reports the relevant income of `y - 1`. -/
def declDeadline (y : Nat) : Date := ⟨y, 6, 30⟩

/-- Source: Portaria 296-A/2013 [anexo3] art. 3 (vigor 1900-01-01). Income year reported. -/
def declIncomeYear (y : Nat) : Nat := y - 1

/-- Source: Portaria 296-A/2013 [anexo3] art. 3 (vigor 1900-01-01). Filed on time. -/
def declOnTime (y : Nat) (filed : Date) : Bool := decide (filed ≤ declDeadline y)

/-- Source: Portaria 296-A/2013 [anexo3] art. 3 (vigor 1900-01-01). Signed by the provider itself if a
natural person, otherwise by someone with powers to bind the legal person, recognised as such. -/
def signatoryOk (naturalPerson signedBySelf signerBindsAndRecognised : Bool) : Bool :=
  if naturalPerson then signedBySelf else signerBindsAndRecognised

/-! ## [anexo3] art. 4 -/

/-- Source: Portaria 296-A/2013 [anexo3] art. 4 n.º 1 (vigor 1900-01-01). Cessation before 30 June:
declaration of the previous year's income within 15 days of the cessation, for immediate
liquidation; otherwise no special declaration (`none`). -/
def cessationDeclDeadline (cessation : Date) : Option Date :=
  if cessation < (⟨cessation.y, 6, 30⟩ : Date) then some (cessation.addDays 15) else none

theorem cessation_deadline_after_june30 :
    ∀ k, k < 14 → ((cessationDeclDeadline ⟨2025, 6, k + 16⟩).any
      (fun dl => decide (declDeadline 2025 < dl))) = true := by
  decide

/-- Termination case for the electronic-communications fee (n.º 2). -/
inductive EcsEnd where
  /-- a) cessation communicated under Lei 5/2004 art. 21 n.º 7 -/
  | communicated (cessation : Date)
  /-- b) cessation communicated after it occurred: date fixed in the cancellation act -/
  | communicatedLate (cancellationDate : Date)
  /-- c) cases of Lei 5/2004 art. 21-A n.º 2 b): date fixed in the cancellation act -/
  | art21A (cancellationDate : Date)

/-- Source: Portaria 296-A/2013 [anexo3] art. 4 n.º 2 (vigor 1900-01-01). Last date until which the
electronic-communications annual fee is due. -/
def ecsFeeDueUntil : EcsEnd → Date
  | .communicated c => c
  | .communicatedLate d => d
  | .art21A d => d

/-- Termination case for the postal fee (n.º 3). -/
inductive PostalEnd where
  /-- a) revocation or lapse of the licence (Lei 17/2012 art. 33): date in that act -/
  | licence (actDate : Date)
  /-- b) general authorisation: date in the cancellation act -/
  | generalAuth (cancellationDate : Date)
  /-- c) Lei 17/2012 art. 26 n.º 2: date in the suspension act -/
  | suspension (suspensionDate : Date)

/-- Source: Portaria 296-A/2013 [anexo3] art. 4 n.º 3 (vigor 1900-01-01). Last date until which the
postal annual fee is due. -/
def postalFeeDueUntil : PostalEnd → Date
  | .licence d => d
  | .generalAuth d => d
  | .suspension d => d

/-- Source: Portaria 296-A/2013 [anexo3] art. 4 n.º 4 (vigor 1900-01-01). Cessation not communicated
in time: presumed to occur on the day ANACOM receives the communication, if later than the date
declared by the entity. -/
def presumedCessationLate (declared received : Date) : Date :=
  if declared < received then received else declared

theorem presumedCessationLate_ge (d r : Date) :
    d ≤ presumedCessationLate d r ∧ r ≤ presumedCessationLate d r := by
  unfold presumedCessationLate
  show _ ∧ _
  by_cases h : d < r
  · simp only [h, if_true]; exact ⟨Nat.le_of_lt h, Nat.le_refl _⟩
  · simp only [h, if_false]; exact ⟨Nat.le_refl _, Nat.le_of_not_lt h⟩

/-- Source: Portaria 296-A/2013 [anexo3] art. 4 n.º 5 (vigor 1900-01-01). In the cases of Lei 5/2004
art. 21-A n.º 2 b) and Lei 17/2012 art. 26 n.º 2, cessation or suspension is presumed once the
90-day period has run from its start (`periodStart`, a `Date.toDays` number). -/
def presumedCessation90 (periodStart : Nat) : Nat := periodStart + 90

/-! ## [anexo3] art. 15 -/

/-- Source: Portaria 296-A/2013 [anexo3] art. 15 n.º 1 (vigor 1900-01-01). Reduction rate, 50 %. -/
def art15Rate : Rate := 50000

/-- Source: Portaria 296-A/2013 [anexo3] art. 15 n.º 2 (vigor 1900-01-01). Spectrum threshold, 60 MHz
(in kHz), and holding period, three years (in months). -/
def art15ThresholdKHz : Nat := 60000
def art15HoldingMonths : Nat := 36

/-- Source: Portaria 296-A/2013 [anexo3] art. 15 n.º 1 (vigor 1900-01-01). The 50 % reduction applies
to a band subject to rights of use under the QNAF where the entity holds no frequencies, in the
first three years from issue of the title (`yearIndex` = 0, 1, 2), unless excluded by n.º 2: at
assignment the entity has held for more than three years, cumulatively, more than 60 MHz in the
bands of annex IV sections 1.1, 1.2.1 and 1.2.2. (Other networks of annex IV are outside the model.) -/
def art15Reduced (bandSubjectToRights holdsInBand : Bool) (yearIndex : Nat)
    (heldKHz heldMonths : Nat) : Bool :=
  bandSubjectToRights && !holdsInBand && decide (yearIndex < 3) &&
    !(decide (heldKHz > art15ThresholdKHz) && decide (heldMonths > art15HoldingMonths))

/-- Source: Portaria 296-A/2013 [anexo3] art. 15 n.º 1 (vigor 1900-01-01). Fee after art. 15, in
10⁻⁵ cent. -/
def art15Fee (fee : Cents) (reduced : Bool) : Int :=
  if reduced then scaled fee (100000 - art15Rate) else scaled fee 100000

/-- Exactly 60 MHz, or exactly three years, does not exclude. -/
theorem art15_boundary :
    art15Reduced true false 0 60000 1000 = true ∧ art15Reduced true false 0 100000 36 = true ∧
    art15Reduced true false 0 60001 37 = false := by decide

/-- The reduction never extends to a fourth year. -/
theorem art15_three_years (b h : Bool) (k m n : Nat) (hk : 3 ≤ k) : art15Reduced b h k m n = false := by
  unfold art15Reduced
  have : decide (k < 3) = false := by simp; omega
  simp [this]

/-! ## [anexo3] art. 16 -/

/-- Source: Portaria 296-A/2013 [anexo3] art. 16 (vigor 1900-01-01). Reduction rate, 70 %. -/
def art16Rate : Rate := 70000

/-- Source: Portaria 296-A/2013 [anexo3] art. 16 (vigor 1900-01-01). Frequency-use fee for the
entities of DL 151-A/2000 art. 19 n.º 5 is reduced by 70 %; result in 10⁻⁵ cent. -/
def art16Fee (fee : Cents) (art19n5Entity : Bool) : Int :=
  if art19n5Entity then scaled fee (100000 - art16Rate) else scaled fee 100000

/-! ## [anexo3] art. 17 -/

/-- Source: Portaria 296-A/2013 [anexo3] art. 17 b) (vigor 1900-01-01). Minimum advance, 10 days;
minimum of the late surcharge, 75 €. -/
def tempMinAdvance : Nat := 10
def tempLateMin : Cents := 7500

/-- Source: Portaria 296-A/2013 [anexo3] art. 17 c) (vigor 1900-01-01). Minimum for temporary events, 50 €. -/
def tempEventMin : Cents := 5000

/-- Source: Portaria 296-A/2013 [anexo3] art. 17 a) c) (vigor 1900-01-01). Base fee
annual × days/360, floored at 50 € for temporary events; in units of 1/720 cent. -/
def tempBase (annual : Cents) (days : Nat) (event : Bool) : Int :=
  let b := annual * days * 2
  if event && b < tempEventMin * 720 then tempEventMin * 720 else b

/-- Late request (art. 17 b)): filed less than 10 days before the start of the licence. -/
def tempLate (advanceDays : Nat) : Bool := decide (advanceDays < tempMinAdvance)

/-- Source: Portaria 296-A/2013 [anexo3] art. 17 b) (vigor 1900-01-01). Reading A: the 50 % surcharge
itself is at least 75 €. Units of 1/720 cent. -/
def tempFeeA (annual : Cents) (days advance : Nat) (event : Bool) : Int :=
  let b := tempBase annual days event
  if tempLate advance then b + (if b / 2 < tempLateMin * 720 then tempLateMin * 720 else b / 2) else b

/-- Source: Portaria 296-A/2013 [anexo3] art. 17 b) (vigor 1900-01-01). Reading B: the surcharged
total is at least 75 €. Units of 1/720 cent. -/
def tempFeeB (annual : Cents) (days advance : Nat) (event : Bool) : Int :=
  let b := tempBase annual days event
  if tempLate advance then
    (if b + b / 2 < tempLateMin * 720 then tempLateMin * 720 else b + b / 2) else b

/-- The readings agree on a late request iff the base fee is nil or at least 150 €. -/
theorem tempFee_readings_agree_iff (annual : Cents) (days adv : Nat) (ev : Bool)
    (hl : tempLate adv = true) (hb : 0 ≤ tempBase annual days ev) :
    tempFeeA annual days adv ev = tempFeeB annual days adv ev ↔
      tempBase annual days ev = 0 ∨ 2 * tempLateMin * 720 ≤ tempBase annual days ev := by
  unfold tempFeeA tempFeeB
  simp only [hl, if_true]
  generalize tempBase annual days ev = b at *
  unfold tempLateMin
  simp only [Cents] at *
  constructor
  · intro h; split at h <;> split at h <;> omega
  · intro h; split <;> split <;> omega

/-- Under reading B the 75 € floor never binds for a temporary-event licence. -/
theorem tempFeeB_event_floor_idle (annual : Cents) (days adv : Nat) (hl : tempLate adv = true) :
    tempFeeB annual days adv true = tempBase annual days true + tempBase annual days true / 2 := by
  unfold tempFeeB
  simp only [hl, if_true]
  have : tempEventMin * 720 ≤ tempBase annual days true := by
    unfold tempBase; dsimp only; simp only [Bool.true_and]
    split
    · exact Int.le_refl _
    · rename_i h; unfold tempEventMin at *; simp only [Cents] at *; simp at h; omega
  unfold tempLateMin; unfold tempEventMin at this
  simp only [Cents] at *
  split <;> omega

/-- More than 360 days of temporary licence cost more than the annual fee (no events floor). -/
theorem tempFee_over_annual (annual : Cents) (days : Nat) (ha : 0 < annual) (hd : 360 < days) :
    annual * 720 < tempBase annual days false := by
  unfold tempBase
  simp only [Bool.false_and, Bool.false_eq_true, if_false]
  have : (360 : Int) < days := by omega
  have h := Int.mul_lt_mul_of_pos_left this ha
  simp only [Cents] at *
  omega

/-! ## [anexo3] art. 21 -/

/-- Source: Portaria 296-A/2013 [anexo3] art. 21 c) (vigor 1900-01-01). Months charged: whole months
plus one for any fraction of a month. -/
def chargedMonths (fullMonths extraDays : Nat) : Nat :=
  fullMonths + (if extraDays > 0 then 1 else 0)

/-- Source: Portaria 296-A/2013 [anexo3] art. 21 a) b) c) (vigor 1900-01-01). Numbering fee, equal
for assignment or reservation, proportional to the quantity assigned/reserved (not the quantity
used), pro rata by month when the duration is under a year; units of 1/12 cent. -/
def numberFee (unitAnnual : Cents) (qtyAssigned : Nat) (fullMonths extraDays : Nat) : Int :=
  if fullMonths < 12 then unitAnnual * qtyAssigned * chargedMonths fullMonths extraDays
  else unitAnnual * qtyAssigned * 12

/-- Source: Portaria 296-A/2013 [anexo3] art. 21 d) (vigor 1900-01-01). Liquidated in the same
calendar year when assigned before September (`true`); the text says nothing for later months. -/
def liquidatedSameYear (assignmentMonth : Nat) : Bool := decide (assignmentMonth < 9)

/-- Source: Portaria 296-A/2013 [anexo3] art. 21 e) (vigor 1900-01-01). On transfer of numbering
rights, the transferee owes the fee from the month after ANACOM's decision takes effect
(returned as (year, month)). -/
def transfereeLiableFrom (effect : Date) : Nat × Nat :=
  if effect.m ≥ 12 then (effect.y + 1, 1) else (effect.y, effect.m + 1)

/-- A sub-annual assignment never costs more than the annual fee. -/
theorem numberFee_le_annual (u : Cents) (q f e : Nat) (hu : 0 ≤ u) :
    numberFee u q f e ≤ u * q * 12 := by
  unfold numberFee chargedMonths
  split
  · have hq : 0 ≤ u * (q : Int) := Int.mul_nonneg hu (Int.natCast_nonneg q)
    apply Int.mul_le_mul_of_nonneg_left _ hq
    split <;> omega
  · exact Int.le_refl _

/-- One day counts as a full month. -/
theorem numberFee_one_day (u : Cents) (q : Nat) : numberFee u q 0 1 = u * q * 1 := by
  simp [numberFee, chargedMonths]

end Law.Acts.Portaria_296_A_2013.P007
