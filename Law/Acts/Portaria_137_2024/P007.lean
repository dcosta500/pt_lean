import Law.Common

/-!
# Portaria 137/2024 (exceptional State co-payment of formulas for children with cow's-milk protein allergy,
APLV), batch 007

## Articles formalized
art. 3 (State share: 90 % of the maximum PVP for FAA, 70 % for FEH), 4 (per-gram PVP ceilings of n.º 3, the
annex-I list condition of n.º 2), 5 (PVP effective from notification of the final decision; downward revision on the
applicant's initiative; labelling; 20-day prior notice of price changes, effective on a first day of a month),
6 (INFARMED 20-day check, applicant 10-day reply, the three grounds of «indeferimento liminar»), 7 (10-day objection
window, 10-day submission to the Government after validation, content of a refusal), 8 (20-day prior notice of
start/suspension/end of marketing, effect on the first day of the following month; availability duty),
13 (price variations up to the authorised maximum, return to the maximum, 20-day notice and effect date),
14 (transition: no new placing of packages with a different PVP; sell-off of 30 days for wholesalers and 60 for
pharmacies; remarking allowed), 16 (effects 5 working days after publication).

Triaged: none.

## Modelling choices and readings
* Prices per gram are in units of 10⁻⁴ € (`PerGram`), so 0,0950 € = `950`; rates are milli-percent (`Law.Rate`).
  The State share `price * rate` is kept exact (unit 10⁻⁹ €), never rounded.
* Art. 4 n.º 3 values are read as the per-gram ceiling for the product category; the PVP of a package may not exceed
  grams × ceiling (art. 5 n.º 1 lets the applicant propose a figure, art. 13 n.º 1 lets prices vary below it).
* Product categories follow the labels of art. 4 n.º 3 (they classify products, not children), so the overlap of
  FEH «até 6 meses» / «a partir dos 6 meses» / «a partir do nascimento» and of FAA «até 12 meses» / «a partir de 1
  ano» is a classification of formulas and is not modelled as an age test.
* Day counts of art. 6, 7, 14 are taken as given counts; the portaria does not fix the counting method.
  Art. 16 «5 dias úteis» = the fifth working day after publication (2024-04-03, from the DRE header), weekends
  excluded, public holidays a parameter.
* Art. 8 n.º 1 and art. 13 n.º 3: «primeiro dia do mês seguinte» read as the month after the communication;
  the 20-day notice is measured from the communication to the effect date.
* Judgment calls («proposta fundamentada», «elementos suficientes», «sempre que se revele necessário») are `Bool`
  inputs.

## Findings
none.

## Notes (not findings)
* Art. 3 + 4: the patient's per-gram share is higher for every FEH category than for every FAA category
  (`patientShare_FEH_gt_FAA`), although every FEH ceiling is lower than every FAA ceiling (`ceiling_FEH_lt_FAA`).
  A policy outcome of the 90 % / 70 % split, not an error.
* Art. 8 n.º 1: the 20-day notice and the «primeiro dia do mês seguinte ao da sua comunicação» effect can only both
  hold if the communication is made by day (length of month − 19): by the 12th in January, the 9th in a
  28-day February (`art8_notice_jan`, `art8_notice_feb2025`). The text does not say what happens to a later
  communication; read as a timing constraint, not a contradiction.
* Art. 5 n.º 4 (any first day of a month, ≥ 20 days ahead) and art. 13 n.º 3 (first day of the month after the
  communication) both govern price changes; art. 13 is stricter (`art5_vs_art13_differ`). Applied cumulatively they
  do not conflict, so a note.
* Art. 14 n.º 2 lets packages with a different (possibly higher) old PVP be sold off for 30/60 days, a transitional
  exception to art. 13 n.º 1.
* Left out: art. 4 n.º 1 (price components: margins and VAT, no figures) and n.º 4 (periodic evaluation),
  art. 6 n.º 5 / 7 n.º 4 (electronic communications), art. 7 n.º 1 (competence), kept only as docstring context.
-/

namespace Law.Acts.Portaria_137_2024.P007

open Law

/-- Price per gram in units of 10⁻⁴ € (0,0950 € = 950). -/
abbrev PerGram := Int

/-- Source: Portaria 137/2024 [decreto] art. 4 n.º 3 (vigor 1900-01-01). The five product categories with a
per-gram PVP ceiling: FAA (a) i), ii)) and FEH (b) i), ii), iii)). -/
inductive Category
  | faaUpTo12m      -- a) i)  aminoácidos, até 12 meses
  | faaFrom1y       -- a) ii) aminoácidos, a partir de 1 ano
  | fehUpTo6m       -- b) i)  extensamente hidrolisada, até 6 meses
  | fehFrom6m       -- b) ii) extensamente hidrolisada, a partir dos 6 meses
  | fehFromBirth    -- b) iii) extensamente hidrolisada, a partir do nascimento
  deriving DecidableEq, Repr

/-- Source: Portaria 137/2024 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Whether a category is FAA (a)) or FEH (b)). -/
def Category.isFAA : Category → Bool
  | .faaUpTo12m | .faaFrom1y => true
  | _ => false

/-- Source: Portaria 137/2024 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Per-gram PVP ceiling, in 10⁻⁴ €. -/
def ceiling : Category → PerGram
  | .faaUpTo12m => 950
  | .faaFrom1y => 1072
  | .fehUpTo6m => 588
  | .fehFrom6m => 643
  | .fehFromBirth => 750

/-- Source: Portaria 137/2024 [decreto] art. 4 n.º 2 (vigor 1900-01-01). A package's PVP is admissible under the
regime only if the formula is on the annex-I list and the PVP (10⁻⁴ €) does not exceed grams × the n.º 3 ceiling. -/
def pvpAdmissible (onAnnexI : Bool) (c : Category) (grams : Nat) (pvp : PerGram) : Bool :=
  onAnnexI && decide (pvp ≤ (grams : Int) * ceiling c)

/-- Source: Portaria 137/2024 [decreto] art. 3 (vigor 1900-01-01). State share of the maximum PVP:
a) 90 % for FAA, b) 70 % for FEH (milli-percent). -/
def stateRate (c : Category) : Rate := if c.isFAA then 90000 else 70000

/-- Source: Portaria 137/2024 [decreto] art. 3 (vigor 1900-01-01). State contribution on a maximum PVP `p`, exact
(units of `p` × 10⁻⁵). -/
def stateShare (c : Category) (p : Int) : Int := scaled p (stateRate c)

/-- Patient share on a maximum PVP `p` (the remainder), exact, same units as `stateShare`. -/
def patientShare (c : Category) (p : Int) : Int := scaled p (100000 - stateRate c)

theorem share_sum (c : Category) (p : Int) : stateShare c p + patientShare c p = p * 100000 := by
  have h : stateRate c + (100000 - stateRate c) = 100000 := by cases c <;> rfl
  unfold stateShare patientShare scaled; rw [← Int.mul_add, h]

/-- Every FEH ceiling is below every FAA ceiling. -/
theorem ceiling_FEH_lt_FAA : ∀ a b : Category, a.isFAA = true → b.isFAA = false → ceiling b < ceiling a := by
  intro a b ha hb; cases a <;> cases b <;> simp_all [Category.isFAA, ceiling] <;> decide

/-- Yet, per gram at the ceiling, the patient pays more for every FEH than for every FAA. -/
theorem patientShare_FEH_gt_FAA : ∀ a b : Category, a.isFAA = true → b.isFAA = false →
    patientShare a (ceiling a) < patientShare b (ceiling b) := by
  intro a b ha hb
  cases a <;> cases b <;> simp_all [Category.isFAA] <;> decide

/-- And the State pays more per gram for every FAA than for every FEH. -/
theorem stateShare_FAA_gt_FEH : ∀ a b : Category, a.isFAA = true → b.isFAA = false →
    stateShare b (ceiling b) < stateShare a (ceiling a) := by
  intro a b ha hb
  cases a <;> cases b <;> simp_all [Category.isFAA] <;> decide

/-! ### Art. 5 -/

/-- Source: Portaria 137/2024 [decreto] art. 5 n.º 1 (vigor 1900-01-01). The PVP fixed on the applicant's
(fundamentada) proposal applies on date `t` only from the notification of the final co-payment decision. -/
def pvpInForce (proposalGrounded : Bool) (notification t : Date) : Bool :=
  proposalGrounded && decide (notification ≤ t)

/-- Source: Portaria 137/2024 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Revision of the PVP on the applicant's
initiative is allowed only if the new price does not exceed the maximum PVP fixed under the portaria. -/
def revisionAllowed (applicantInitiative : Bool) (newPvp fixedMax : Int) : Bool :=
  applicantInitiative && decide (newPvp ≤ fixedMax)

/-- Source: Portaria 137/2024 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Packages must show the maximum PVP and
the product identification code. -/
def labellingOk (showsMaxPvp showsCode : Bool) : Bool := showsMaxPvp && showsCode

/-- First day of the month after `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m < 12 then ⟨t.y, t.m + 1, 1⟩ else ⟨t.y + 1, 1, 1⟩

/-- At least `n` calendar days between `a` and `b`. -/
def atLeastDaysBefore (n : Nat) (a b : Date) : Bool := decide (a.toDays + n ≤ b.toDays)

/-- Source: Portaria 137/2024 [decreto] art. 5 n.º 4 (vigor 1900-01-01). A price change communicated to INFARMED on
`comm` may take effect on `eff` iff `eff` is a first day of a month and at least 20 days after `comm`. -/
def art5PriceChangeOk (comm eff : Date) : Bool :=
  eff.d == 1 && atLeastDaysBefore 20 comm eff

/-- Source: Portaria 137/2024 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Manufacturers may vary prices provided they
do not exceed the authorised maximum PVP; n.º 2 lets them return to that maximum (also `≤`). -/
def priceVariationOk (newPrice authorisedMax : Int) : Bool := decide (newPrice ≤ authorisedMax)

/-- Source: Portaria 137/2024 [decreto] art. 13 n.º 3 (vigor 1900-01-01). A change of the authorised prices
communicated on `comm` takes effect on the first day of the following month, and must be communicated at least
20 days before that date. -/
def art13PriceChangeOk (comm eff : Date) : Bool :=
  eff == firstOfNextMonth comm && atLeastDaysBefore 20 comm eff

theorem art13_implies_art5 (comm eff : Date) : art13PriceChangeOk comm eff = true → art5PriceChangeOk comm eff = true := by
  unfold art13PriceChangeOk art5PriceChangeOk firstOfNextMonth
  intro h
  simp only [Bool.and_eq_true, beq_iff_eq] at h ⊢
  obtain ⟨h1, h2⟩ := h
  subst h1
  refine ⟨?_, h2⟩
  split <;> rfl

/-- Art. 5 n.º 4 admits a change communicated 5 Jan for 1 Mar; art. 13 n.º 3 does not. -/
theorem art5_vs_art13_differ :
    art5PriceChangeOk ⟨2025, 1, 5⟩ ⟨2025, 3, 1⟩ = true ∧ art13PriceChangeOk ⟨2025, 1, 5⟩ ⟨2025, 3, 1⟩ = false := by
  decide

/-! ### Art. 6 and 7 -/

/-- Source: Portaria 137/2024 [decreto] art. 6 n.º 2 (vigor 1900-01-01). INFARMED must assess the request (and/or ask
for further elements) within 20 days. -/
def infarmedCheckInTime (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 20)

/-- Source: Portaria 137/2024 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The applicant must deliver the requested
elements within 10 days of INFARMED's notification. -/
def applicantReplyInTime (daysSinceNotification : Nat) : Bool := decide (daysSinceNotification ≤ 10)

/-- Facts of a request relevant to art. 6 n.º 4. -/
structure Request where
  elementsRequested : Bool
  /-- day (counted from INFARMED's notification) on which the elements were delivered, if ever -/
  deliveredOn : Option Nat
  correctionNotified : Bool
  corrected : Bool
  infarmedModelsUsed : Bool

/-- Source: Portaria 137/2024 [decreto] art. 6 n.º 4 (vigor 1900-01-01). «Indeferimento liminar» when a) requested
elements are not delivered within the n.º 3 period, b) the request is not corrected after notification, or c) the
INFARMED document models were not used. -/
def liminarRefusal (r : Request) : Bool :=
  (r.elementsRequested && match r.deliveredOn with
    | none => true
    | some d => !applicantReplyInTime d)
  || (r.correctionNotified && !r.corrected)
  || !r.infarmedModelsUsed

/-- Delivery on day 10 is still in time; day 11 triggers refusal (other grounds absent). -/
theorem liminar_day_10_11 :
    liminarRefusal ⟨true, some 10, false, false, true⟩ = false ∧
    liminarRefusal ⟨true, some 11, false, false, true⟩ = true := by decide

/-- Source: Portaria 137/2024 [decreto] art. 7 n.º 2 (vigor 1900-01-01). After a favourable opinion is sent, the
applicant may ask for clarification or object within 10 days. -/
def objectionAdmissible (favourableOpinionSent : Bool) (daysSinceSent : Nat) : Bool :=
  favourableOpinionSent && decide (daysSinceSent ≤ 10)

/-- Source: Portaria 137/2024 [decreto] art. 7 n.º 3 (vigor 1900-01-01). If the file is complete, INFARMED must
submit the inclusion request to the Government member for health within 10 days of validation. -/
def submissionDue (fileComplete : Bool) (daysSinceValidation : Nat) : Bool :=
  fileComplete && decide (daysSinceValidation ≤ 10)

/-- Source: Portaria 137/2024 [decreto] art. 7 n.º 5 (vigor 1900-01-01). A refusal is validly notified only with all
the elements on which it rests and the indication of judicial remedies and their time limits. -/
def refusalNoticeOk (withGrounds withRemedies : Bool) : Bool := withGrounds && withRemedies

/-! ### Art. 8 -/

/-- Source: Portaria 137/2024 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Start, suspension or end of marketing on the
applicant's initiative takes effect on the first day of the month following the communication. -/
def art8Effect (comm : Date) : Date := firstOfNextMonth comm

/-- Source: Portaria 137/2024 [decreto] art. 8 n.º 1 (vigor 1900-01-01). The communication respects the minimum
20 days' notice relative to its effect date. -/
def art8NoticeOk (comm : Date) : Bool := atLeastDaysBefore 20 comm (art8Effect comm)

/-- Source: Portaria 137/2024 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Co-paid formulas must be available for
dispensing in community pharmacies once the start of marketing has been notified. -/
def availabilityBreach (startNotified availableInPharmacies : Bool) : Bool :=
  startNotified && !availableInPharmacies

/-- In January the 20-day notice is met only for communications up to the 12th. -/
theorem art8_notice_jan : ∀ d, d < 32 → 1 ≤ d → (art8NoticeOk ⟨2025, 1, d⟩ = true ↔ d ≤ 12) := by decide

/-- In February 2025 (28 days), only up to the 9th. -/
theorem art8_notice_feb2025 : ∀ d, d < 29 → 1 ≤ d → (art8NoticeOk ⟨2025, 2, d⟩ = true ↔ d ≤ 9) := by decide

/-! ### Art. 14 -/

/-- Holder of a package in the distribution chain. -/
inductive Holder | wholesaler | pharmacy
  deriving DecidableEq, Repr

/-- Source: Portaria 137/2024 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Sell-off period: a) 30 days for wholesale
distributors, b) 60 days for pharmacies. -/
def selloffDays : Holder → Nat
  | .wholesaler => 30
  | .pharmacy => 60

/-- Source: Portaria 137/2024 [decreto] art. 14 n.º 1 (vigor 1900-01-01). From the entry into force of the new maximum
PVP, packages showing a different maximum PVP may not be placed with wholesalers or pharmacies; n.º 3 remarking
on the premises brings them into line. -/
def mayPlace (labelMatchesNew remarked : Bool) : Bool := labelMatchesNew || remarked

/-- Source: Portaria 137/2024 [decreto] art. 14 n.º 2 (vigor 1900-01-01). A package with an old maximum PVP may still
be sold off (with that PVP) by holder `h` `days` after the new PVP entered into force, within the sell-off period;
packages matching the new PVP or remarked (n.º 3) are always fine. -/
def maySell (h : Holder) (labelMatchesNew remarked : Bool) (days : Nat) : Bool :=
  labelMatchesNew || remarked || decide (days ≤ selloffDays h)

theorem pharmacy_window_strictly_longer :
    ∀ d, maySell .wholesaler false false d = true → maySell .pharmacy false false d = true := by
  intro d h; simp [maySell, selloffDays] at *; omega

theorem day45_differs : maySell .wholesaler false false 45 = false ∧ maySell .pharmacy false false 45 = true := by
  decide

/-! ### Art. 16 -/

/-- Working day: Monday–Friday and not a public holiday (holidays are a parameter). -/
def isWorkingDay (hol : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !hol t

/-- First working day on or after `t` (fuel-bounded search). -/
def nextWorkingFrom (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | f + 1 => if isWorkingDay hol t then t else nextWorkingFrom hol (t.addDays 1) f

/-- The `n`-th working day after `t`. -/
def addWorkingDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextWorkingFrom hol ((addWorkingDays hol t n).addDays 1) 14

/-- Publication date of the portaria (DR n.º 66/2024, Série I, 2024-04-03). -/
def publication : Date := ⟨2024, 4, 3⟩

/-- Source: Portaria 137/2024 [decreto] art. 16 (vigor 1900-01-01). The portaria produces effects 5 working days
after publication. -/
def effectsDate (hol : Date → Bool) : Date := addWorkingDays hol publication 5

theorem nwf_hit {hol : Date → Bool} {t : Date} {f : Nat} (h : isWorkingDay hol t = true) :
    nextWorkingFrom hol t (f + 1) = t := by simp [nextWorkingFrom, h]

theorem nwf_skip {hol : Date → Bool} {t : Date} {f : Nat} (h : isWorkingDay hol t = false) :
    nextWorkingFrom hol t (f + 1) = nextWorkingFrom hol (t.addDays 1) f := by simp [nextWorkingFrom, h]

theorem awd_succ (hol : Date → Bool) (t : Date) (n : Nat) :
    addWorkingDays hol t (n + 1) = nextWorkingFrom hol ((addWorkingDays hol t n).addDays 1) 14 := rfl

/-- If none of 4, 5, 8, 9, 10 April 2024 is a holiday, effects start on Wednesday 10 April 2024. -/
theorem effectsDate_eq (hol : Date → Bool)
    (h4 : hol ⟨2024, 4, 4⟩ = false) (h5 : hol ⟨2024, 4, 5⟩ = false) (h8 : hol ⟨2024, 4, 8⟩ = false)
    (h9 : hol ⟨2024, 4, 9⟩ = false) (h10 : hol ⟨2024, 4, 10⟩ = false) :
    effectsDate hol = ⟨2024, 4, 10⟩ := by
  have wk : ∀ t : Date, decide (t.weekday < 5) = true → hol t = false → isWorkingDay hol t = true := by
    intro t a b; simp [isWorkingDay, a, b]
  have we : ∀ t : Date, decide (t.weekday < 5) = false → isWorkingDay hol t = false := by
    intro t a; simp [isWorkingDay, a]
  have a1 : addWorkingDays hol publication 1 = ⟨2024, 4, 4⟩ := by
    rw [awd_succ, show addWorkingDays hol publication 0 = publication from rfl,
      show Date.addDays publication 1 = ⟨2024, 4, 4⟩ by decide +kernel, nwf_hit (wk ⟨2024, 4, 4⟩ (by decide) h4)]
  have a2 : addWorkingDays hol publication 2 = ⟨2024, 4, 5⟩ := by
    rw [awd_succ, a1, show Date.addDays ⟨2024, 4, 4⟩ 1 = ⟨2024, 4, 5⟩ by decide +kernel, nwf_hit (wk ⟨2024, 4, 5⟩ (by decide) h5)]
  have a3 : addWorkingDays hol publication 3 = ⟨2024, 4, 8⟩ := by
    rw [awd_succ, a2, show Date.addDays ⟨2024, 4, 5⟩ 1 = ⟨2024, 4, 6⟩ by decide +kernel, nwf_skip (we ⟨2024, 4, 6⟩ (by decide)),
      show Date.addDays ⟨2024, 4, 6⟩ 1 = ⟨2024, 4, 7⟩ by decide +kernel, nwf_skip (we ⟨2024, 4, 7⟩ (by decide)),
      show Date.addDays ⟨2024, 4, 7⟩ 1 = ⟨2024, 4, 8⟩ by decide +kernel, nwf_hit (wk ⟨2024, 4, 8⟩ (by decide) h8)]
  have a4 : addWorkingDays hol publication 4 = ⟨2024, 4, 9⟩ := by
    rw [awd_succ, a3, show Date.addDays ⟨2024, 4, 8⟩ 1 = ⟨2024, 4, 9⟩ by decide +kernel, nwf_hit (wk ⟨2024, 4, 9⟩ (by decide) h9)]
  rw [effectsDate, awd_succ, a4, show Date.addDays ⟨2024, 4, 9⟩ 1 = ⟨2024, 4, 10⟩ by decide +kernel,
    nwf_hit (wk ⟨2024, 4, 10⟩ (by decide) h10)]

end Law.Acts.Portaria_137_2024.P007
