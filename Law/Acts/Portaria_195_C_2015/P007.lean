import Law.Common

/-!
# Portaria 195-C/2015 (medicine price regime), batch Portaria_195_C_2015_007

## Articles formalized (all `[corpo]`)
* art. 3: price authorisation requests; prices may be practised on receipt of INFARMED's communication or, absent any
  communication within 15 days of receipt, tacitly at the proposed price; the period is suspended while the applicant
  is notified for elements.
* art. 4: conditions a)–d) for revoking a maximum PVP; one-year bar on a new approval request (n.º 2).
* art. 7: entry ceiling for generics (at least 50 % below the reference, 25 % if every reference presentation has a
  PVA below 10 €), reference price as the two-year average (n.º 3).
* art. 8: parallel import at least 5 % below the considered medicine and every identical / essentially similar one.
* art. 9: nearest-size comparator (ties → smaller), dose proportionality, size-ratio adjustments of n.º 5, date of the
  exchange rate (first business day of the month of registration).
* art. 12: the six bands of maximum wholesale and pharmacy margins; scope; n.º 3 (notified-price regime) as an input.
* art. 13: price variations up to the authorised maximum, return to the maximum, 20 days' notice, effect on the 1st.
* art. 16: annual revision of non-generics (15 Dec / 1 Jan, comparison date, never upwards, no comparator ⇒
  unchanged, exemption ≤ 5,00 €).
* art. 17: annual revision of generics (15 Jan / 1 Feb, 50 % / 75 % of the reference, never upwards, no reference ⇒
  unchanged, exemption ≤ 3,25 €).
* art. 18: exceptional revision (REP): first request after the first annual revision, 3 years after a grant (even
  partial), 6 months + supervening change after a refusal, 2-year shield from annual reductions; the n.º 3 merits
  are a `Bool` input.
* art. 19: REP file contents (n.ºs 2–3), 10 working days for missing elements (else liminar refusal), 75 working
  days to decide from the complete request.
* art. 20: hospital maximum acquisition prices (non-generics ≤ lowest PVA in the reference countries; generics at
  least 30 % below the reference; art. 16 applied to a)).
* art. 21: no other prices after entry into force; grace of 30 days (wholesalers) and then 60 days (pharmacies).

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent; ceilings are compared exactly in units of 10⁻⁵ cent (no
  rounding: the Portaria never says how to round).
* Day counts (arts. 3, 21) are on abstract day numbers; the Portaria does not say whether art. 3's 15 days are
  working days, so the counting convention is the caller's (the day number scale). "Contados da data de receção"
  is read as excluding the start day (deadline = receipt + 15 + suspension). A communication arriving after the
  tacit authorisation formed is not modelled as reversing it.
* Working days (art. 19) = Monday–Friday (`Law.Date.weekday` convention) minus a holiday predicate (input).
* Month/year periods (arts. 4 n.º 2, 18) are computed on the calendar date by shifting the month/year and comparing
  keys, so an inexistent corresponding day (31 April, 29 February) is passed on the first day of the next month; a
  period "decorrido" is read as passed on the corresponding day itself (`≥`).
* Art. 4 n.º 1 a)/b): for hospital-dispensed special-regime medicines b) (no consumption at all) is applied instead
  of a); c) binds only reimbursed medicines ("o medicamento comparticipado"). Essentiality and pack adequacy are
  judgments (`Bool` inputs).
* Art. 7 n.º 3: the reference price is the average of the maximum-PVP observations over the two years (how they are
  sampled is not stated: the list is an input). n.º 2 reads "em todas as apresentações" over the reference's list
  of presentation PVAs. n.ºs 5, 6 refer to art. 6 (not in this batch): its result is an input.
* Art. 9 n.º 5: direction of the adjustment (reduction or increase) is not tied by the text to which presentation
  is larger; both directions are allowed as written ("redução ... ou aumento"). a) allows any adjustment up to 3 %;
  b) exactly 5 %.
* Art. 12: the band sum `pvaPlusMargins` is PVA + wholesale + pharmacy margin, before any tax (taxes are not in
  this article).
* Art. 20 n.º 5: art. 16 n.º 3 b)–c) are applied (never upwards, no comparator ⇒ unchanged); whether the 5,00 €
  exemption of art. 16 n.º 4 carries over "com as necessárias adaptações" is left open (not applied).
* Art. 21 n.º 2: "30 dias ... contados a partir da data da entrada em vigor" read as start day excluded.

## Findings
* art. 13 n.º 3 vs arts. 16 n.º 1 and 17 n.º 1 (`annual_revision_deadline_breaches_notice`,
  `generic_revision_deadline_breaches_notice`, `latest_compliant_nongeneric_filing`; depends on the
  reading): art. 13 n.º 3 requires that «As alterações dos preços autorizados de todos os
  medicamentos devem ser sempre comunicadas até 20 dias antes da data da sua concretização», but
  art. 16 n.º 1 lets holders file the annual-revision price lists «até 15 de dezembro de cada ano»
  for entry into force on 1 January, and art. 17 n.º 1 «até 15 de janeiro de cada ano» for
  1 February: 17 days in every year.
  - If those price lists are also «alterações dos preços autorizados», a holder using the full art.
    16/17 window breaches art. 13 n.º 3; the last compliant days are 12 December / 12 January.
  - If arts. 16 and 17 are special rules, whose own deadlines displace the 20 days of art. 13 n.º 3
    for the annual revision, there is no clash and the defect disappears. No definition encodes that
    second reading.

## Notes (not findings)
* Art. 12: every band edge raises both margins, so PVA + margins is strictly increasing in the PVA
  (`pvaPlusMargins_strictMono`): no order reversal at the band edges.
* Arts. 7 and 17 use the same factors (50 % / 75 %) and the same 10 € PVA test (`entry_and_revision_factors_agree`).
* Art. 17 n.º 8: a generic at 3,26 € can be cut far below 3,25 € while one at 3,25 € is untouched
  (`generic_exemption_order_reversal`); designed cliff. Same at 5,00 € for art. 16 (`nongeneric_exemption_cliff`).
* Art. 18: a partial grant bars a new REP for 3 years, a refusal for only 6 months
  (`partial_grant_waits_longer_than_refusal`); and the 2-year shield of n.º 4 ends a year before a new REP is
  possible (`rep_unshielded_year`). Design choices, stated by the text ("ainda que ... parcial").
* Art. 9 n.º 5: adjustment jumps from "até 3 %" to exactly 5 % past ratio 3 (`size_adjustment_gap`).
* Art. 12 n.º 2 and art. 20 n.ºs 4, 6 are revoked in the DB text.

## Left out
* Art. 19 n.ºs 1, 4, 7, 8, 9 (filing, opinion, hearing, publication, requests by INFARMED) and
  art. 21 n.º 4 (reassessment "para 2025"): procedural, with nothing to compute.
* Art. 7 n.ºs 4, 5 and 6 (which medicine is the reference; the art. 6 rules, not in this batch) and
  art. 9 n.ºs 2 and 4 (same packaging first; proportion between the substances of an association).

## Triaged
None.
-/

namespace Law.Acts.Portaria_195_C_2015.P007

open Law

/-! ## Art. 3 — authorisation requests and tacit authorisation -/

/-- Source: Portaria 195-C/2015 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Tacit-authorisation day: 15 days from
receipt, extended by the days of suspension of n.º 3. -/
def tacitDay (receipt suspension : Nat) : Nat := receipt + 15 + suspension

/-- Source: Portaria 195-C/2015 [corpo] art. 3 n.ºs 1–3 (vigor 1900-01-01). Price the AIM holder may practise on day
`today`: the communicated decision (an authorised price or `none` for refusal) once received if it came within the
period; otherwise, from the tacit day, the proposed price. -/
def practicablePrice (receipt suspension today : Nat) (proposed : Cents)
    (comm : Option (Nat × Option Cents)) : Option Cents :=
  match comm with
  | some (c, decision) =>
      if c ≤ tacitDay receipt suspension then (if c ≤ today then decision else none)
      else if tacitDay receipt suspension ≤ today then some proposed else none
  | none => if tacitDay receipt suspension ≤ today then some proposed else none

/-- Without any communication the proposed price becomes practicable exactly on the tacit day. -/
theorem tacit_exactly_at_deadline (r s t : Nat) (p : Cents) :
    practicablePrice r s t p none = some p ↔ r + 15 + s ≤ t := by
  unfold practicablePrice tacitDay; split <;> simp_all <;> omega

/-! ## Art. 4 — revocation of a maximum PVP -/

/-- Inputs of an art. 4 revocation request; `essential` and `packSizeAdequate` are judgments. -/
structure RevocationCase where
  hospitalSpecialRegime : Bool
  reimbursed : Bool
  ambulatoryConsumption2y : Bool
  anyConsumption2y : Bool
  essential : Bool
  packSizeAdequate : Bool

/-- Source: Portaria 195-C/2015 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Conditions a)–d) for requesting the
revocation of a maximum PVP (b) replaces a) for hospital-dispensed special-regime medicines; c) only if reimbursed). -/
def revocationAllowed (c : RevocationCase) : Bool :=
  (if c.hospitalSpecialRegime then !c.anyConsumption2y else !c.ambulatoryConsumption2y)
  && (!c.reimbursed || !c.essential) && c.packSizeAdequate

/-- Source: Portaria 195-C/2015 [corpo] art. 4 n.º 2 (vigor 1900-01-01). A new approval request for the revoked PVP
is admissible only once one year has run from the date the revocation took effect. -/
def newApprovalAllowed (effect request : Date) : Prop :=
  (⟨effect.y + 1, effect.m, effect.d⟩ : Date) ≤ request

instance (e r : Date) : Decidable (newApprovalAllowed e r) := by
  unfold newApprovalAllowed; infer_instance

/-! ## Art. 7 — entry price of generics -/

/-- Source: Portaria 195-C/2015 [corpo] art. 7 n.º 2 (vigor 2019-12-20). The 25 % case: the reference has a PVA
below 10 € in all its presentations. -/
def lowPriceReference (refPVAs : List Cents) : Bool := refPVAs.all (· < 1000)

/-- Source: Portaria 195-C/2015 [corpo] art. 7 n.ºs 1–2 (vigor 2019-12-20). Minimum reduction below the reference
PVP: 50 %, or 25 % in the low-price case. -/
def genericMinReduction (low : Bool) : Rate := if low then 25000 else 50000

/-- Source: Portaria 195-C/2015 [corpo] art. 7 n.ºs 1–3 (vigor 2019-12-20). The proposed generic PVP is at least the
minimum reduction below the reference PVP, taken as the average of the maximum-PVP observations of the two years
before the request (exact comparison, average not rounded). -/
def genericEntryOk (price : Cents) (refSamples : List Cents) (refPVAs : List Cents) : Prop :=
  price * 100000 * refSamples.length ≤ refSamples.foldl (· + ·) 0 * (100000 - genericMinReduction (lowPriceReference refPVAs))

/-! ## Art. 8 — parallel import -/

/-- Source: Portaria 195-C/2015 [corpo] art. 8 n.ºs 1–2 (vigor 1900-01-01). The parallel-import PVP is at least 5 %
below the PVP of the considered medicine (or the price computed under n.º 2) and of every identical or essentially
similar medicine with an AIM in Portugal. -/
def parallelImportOk (price : Cents) (comparators : List Cents) : Prop :=
  ∀ p ∈ comparators, price * 100000 ≤ p * 95000

/-! ## Art. 9 — price comparison criteria -/

def sizeDist (a b : Nat) : Nat := if a ≤ b then b - a else a - b

/-- Source: Portaria 195-C/2015 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Foreign presentation compared with the
smallest Portuguese presentation of size `s`: nearest size, and on a tie the smaller one. -/
def nearestSize (s : Nat) : List Nat → Option Nat
  | [] => none
  | x :: xs =>
    match nearestSize s xs with
    | none => some x
    | some y =>
      if sizeDist s x < sizeDist s y || (sizeDist s x == sizeDist s y && x < y) then some x else some y

example : nearestSize 30 [20, 40, 60] = some 20 := by decide

/-- Source: Portaria 195-C/2015 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Foreign price brought to the Portuguese
dosage in proportion to the dosages of the active substance (truncated to the cent; rounding not stated). -/
def doseProportional (foreignPrice : Cents) (ptDose foreignDose : Nat) : Cents :=
  foreignPrice * ptDose / foreignDose

/-- Source: Portaria 195-C/2015 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Ratio class of two presentation sizes:
"um para até três, inclusive, ou o inverso". -/
def smallRatio (a b : Nat) : Bool := max a b ≤ 3 * min a b

/-- Source: Portaria 195-C/2015 [corpo] art. 9 n.º 5 a)–b) (vigor 1900-01-01). Price `price` for a presentation of
size `newSize` given the comparison price `refPrice` of size `refSize`: proportional price adjusted by up to ±3 %
(ratio ≤ 3) or by exactly ±5 % (ratio > 3). -/
def sizeAdjustedOk (refPrice : Cents) (refSize newSize : Nat) (price : Cents) : Prop :=
  let lhs := price * refSize * 100000
  let base := refPrice * newSize
  if smallRatio refSize newSize then base * 97000 ≤ lhs ∧ lhs ≤ base * 103000
  else lhs = base * 95000 ∨ lhs = base * 105000

/-- Past ratio 3 nothing between a 3 % and a 5 % adjustment is allowed (e.g. a 4 % reduction). -/
theorem size_adjustment_gap :
    sizeAdjustedOk 10000 10 30 29100 ∧ ¬ sizeAdjustedOk 10000 10 31 29760 ∧
    sizeAdjustedOk 10000 10 31 29450 := by
  unfold sizeAdjustedOk smallRatio; decide

/-- Business day on a day number of `Law.Date.toDays` (Monday–Friday, minus holidays). -/
def isBizDay (hol : Nat → Bool) (n : Nat) : Bool := (n + 2) % 7 < 5 && !hol n

/-- Source: Portaria 195-C/2015 [corpo] art. 9 n.º 6 (vigor 1900-01-01). Day of the Banco de Portugal rate used for
non-euro prices: first business day of the month of registration of the request. -/
def exchangeRateDay (hol : Nat → Bool) (registration : Date) : Option Date :=
  ((List.range 31).map (fun i => (⟨registration.y, registration.m, i + 1⟩ : Date))).find?
    (fun t => t.valid && isBizDay hol t.toDays)

example : exchangeRateDay (fun _ => false) ⟨2026, 11, 20⟩ = some ⟨2026, 11, 2⟩ := by decide

/-! ## Art. 12 — maximum distribution margins -/

/-- Source: Portaria 195-C/2015 [corpo] art. 12 n.ºs 1, 3 (vigor 2016-10-08). The table applies to prescription
medicines and reimbursed non-prescription ones, unless the notified-price regime sets other margins. -/
def marginTableApplies (prescription reimbursed notifiedRegimeOther : Bool) : Bool :=
  (prescription || reimbursed) && !notifiedRegimeOther

/-- Source: Portaria 195-C/2015 [corpo] art. 12 n.º 1 a)–f) (vigor 2016-10-08). Maximum wholesale margin on PVA
`pva` (cents), in units of 10⁻⁵ cent: rate on the PVA plus the fixed amount of the band. -/
def wholesaleMargin (pva : Int) : Int :=
  if pva ≤ 500 then pva * 2240 + 25 * 100000
  else if pva ≤ 700 then pva * 2170 + 52 * 100000
  else if pva ≤ 1000 then pva * 2120 + 71 * 100000
  else if pva ≤ 2000 then pva * 2000 + 112 * 100000
  else if pva ≤ 5000 then pva * 1840 + 220 * 100000
  else pva * 1180 + 368 * 100000

/-- Source: Portaria 195-C/2015 [corpo] art. 12 n.º 1 a)–f) (vigor 2016-10-08). Maximum pharmacy margin on PVA
`pva` (cents), in units of 10⁻⁵ cent. -/
def pharmacyMargin (pva : Int) : Int :=
  if pva ≤ 500 then pva * 5580 + 63 * 100000
  else if pva ≤ 700 then pva * 5510 + 131 * 100000
  else if pva ≤ 1000 then pva * 5360 + 179 * 100000
  else if pva ≤ 2000 then pva * 5050 + 280 * 100000
  else if pva ≤ 5000 then pva * 4490 + 532 * 100000
  else pva * 2660 + 828 * 100000

/-- PVA plus both maximum margins (before taxes), in units of 10⁻⁵ cent. -/
def pvaPlusMargins (pva : Int) : Int := pva * 100000 + wholesaleMargin pva + pharmacyMargin pva

theorem wholesaleMargin_strictMono (a b : Int) (ha : 0 ≤ a) (h : a < b) :
    wholesaleMargin a < wholesaleMargin b := by
  unfold wholesaleMargin; (repeat' split) <;> omega

theorem pharmacyMargin_strictMono (a b : Int) (ha : 0 ≤ a) (h : a < b) :
    pharmacyMargin a < pharmacyMargin b := by
  unfold pharmacyMargin; (repeat' split) <;> omega

/-- No order reversal at the band edges: a higher PVA always yields a higher PVA + margins. -/
theorem pvaPlusMargins_strictMono (a b : Int) (ha : 0 ≤ a) (h : a < b) :
    pvaPlusMargins a < pvaPlusMargins b := by
  have h1 := wholesaleMargin_strictMono a b ha h
  have h2 := pharmacyMargin_strictMono a b ha h
  unfold pvaPlusMargins; omega

/-! ## Art. 13 — alteration of authorised prices -/

/-- Source: Portaria 195-C/2015 [corpo] art. 13 n.ºs 1–2 (vigor 1900-01-01). A practised price may vary freely up
to, and back to, the authorised maximum PVP. -/
def variationOk (price maxPVP : Cents) : Prop := 0 ≤ price ∧ price ≤ maxPVP

/-- Source: Portaria 195-C/2015 [corpo] art. 13 n.º 3 (vigor 1900-01-01). A change of authorised prices is
communicated at least 20 days before it takes effect, and takes effect on the first day of a month. -/
def changeNoticeOk (comm effect : Date) : Prop :=
  effect.d = 1 ∧ comm.toDays + 20 ≤ effect.toDays

/-! ## Art. 16 — annual revision of non-generics -/

/-- Source: Portaria 195-C/2015 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Last filing day of the price lists for
the revision entering into force on 1 January of `y + 1`. -/
def nonGenericFilingDeadline (y : Nat) : Date := ⟨y, 12, 15⟩

/-- Source: Portaria 195-C/2015 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Entry into force: 1 January following. -/
def nonGenericEntry (y : Nat) : Date := ⟨y + 1, 1, 1⟩

/-- Source: Portaria 195-C/2015 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Date of the reference-country prices:
first day of the month before the month of the revision. -/
def comparisonDate (y m : Nat) : Date := if m ≤ 1 then ⟨y - 1, 12, 1⟩ else ⟨y, m - 1, 1⟩

/-- Source: Portaria 195-C/2015 [corpo] art. 16 n.ºs 3–4 (vigor 1900-01-01). Revised maximum PVP of a non-generic:
the rule result unless higher than the current price (b)); unchanged with no comparator (c) or at most 5,00 € (n.º 4). -/
def revisedNonGeneric (current : Cents) (rulesResult : Option Cents) : Cents :=
  if current ≤ 500 then current
  else match rulesResult with
    | none => current
    | some r => min r current

theorem nonGeneric_never_increases (c : Cents) (r : Option Cents) : revisedNonGeneric c r ≤ c := by
  unfold revisedNonGeneric; split
  · exact Int.le_refl _
  · cases r <;> simp [Int.min_le_right]

theorem nonGenericEntry_first_of_month (y : Nat) : (nonGenericEntry y).d = 1 := rfl

/-- The 5,00 € exemption is a cliff: 5,00 € stays, 5,01 € may fall to any lower rule result. -/
theorem nongeneric_exemption_cliff :
    revisedNonGeneric 500 (some 100) = 500 ∧ revisedNonGeneric 501 (some 100) = 100 := by decide

/-! ## Art. 17 — annual revision of generics -/

/-- Source: Portaria 195-C/2015 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Last filing day (15 January of `y`) for
the revision entering into force on 1 February of `y`. -/
def genericFilingDeadline (y : Nat) : Date := ⟨y, 1, 15⟩

/-- Source: Portaria 195-C/2015 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Entry into force: 1 February. -/
def genericEntry (y : Nat) : Date := ⟨y, 2, 1⟩

/-- Source: Portaria 195-C/2015 [corpo] art. 17 n.ºs 3–4 (vigor 1900-01-01). Target share of the reference maximum
price: 50 %, or 75 % when every reference presentation (same dosage and form) has a PVA below 10 €. -/
def genericRevisionShare (low : Bool) : Rate := if low then 75000 else 50000

/-- Source: Portaria 195-C/2015 [corpo] art. 17 n.ºs 2–8 (vigor 1900-01-01). Revised maximum PVP of a generic, in
units of 10⁻⁵ cent: reduced to the share of the reference price (nearest dosage per n.º 7, as input), never
increased (n.º 5), unchanged with no reference (n.º 6) or at most 3,25 € (n.º 8). -/
def revisedGeneric (current : Cents) (refMax : Option Cents) (refPVAs : List Cents) : Int :=
  if current ≤ 325 then current * 100000
  else match refMax with
    | none => current * 100000
    | some r => min (r * genericRevisionShare (lowPriceReference refPVAs)) (current * 100000)

theorem generic_never_increases (c : Cents) (r : Option Cents) (l : List Cents) :
    revisedGeneric c r l ≤ c * 100000 := by
  unfold revisedGeneric; split
  · exact Int.le_refl _
  · cases r <;> simp [Int.min_le_right]

/-- Arts. 7 and 17 agree: the entry ceiling share equals the revision share, for both price classes. -/
theorem entry_and_revision_factors_agree (low : Bool) :
    100000 - genericMinReduction low = genericRevisionShare low := by
  cases low <;> decide

/-- The 3,25 € exemption reverses the order: 3,26 € can be cut to 1,00 € while 3,25 € stays. -/
theorem generic_exemption_order_reversal :
    revisedGeneric 326 (some 200) [2000] < revisedGeneric 325 (some 200) [2000] := by decide

/-! ## Finding: arts. 16–17 filing deadlines vs the 20-day notice of art. 13 n.º 3 -/

/-- Finding (depends on the reading): filing on the last day allowed by art. 16 n.º 1 never meets
the 20-day notice of art. 13 n.º 3 (17 days), if that notice also applies to the annual revision. If
art. 16 is a special rule that displaces it, there is no clash. -/
theorem annual_revision_deadline_breaches_notice (y : Nat) :
    ¬ changeNoticeOk (nonGenericFilingDeadline y) (nonGenericEntry y) := by
  simp [changeNoticeOk, nonGenericFilingDeadline, nonGenericEntry, Date.toDays]

/-- Same for generics, on the same reading: 15 January → 1 February is 17 days. -/
theorem generic_revision_deadline_breaches_notice (y : Nat) :
    ¬ changeNoticeOk (genericFilingDeadline y) (genericEntry y) := by
  simp [changeNoticeOk, genericFilingDeadline, genericEntry, Date.toDays]

/-- If the notice of art. 13 n.º 3 applies to the annual revision, the last filing day compatible
with both articles is 12 December. -/
theorem latest_compliant_nongeneric_filing (y : Nat) :
    changeNoticeOk ⟨y, 12, 12⟩ (nonGenericEntry y) ∧ ¬ changeNoticeOk ⟨y, 12, 13⟩ (nonGenericEntry y) := by
  simp [changeNoticeOk, nonGenericEntry, Date.toDays]

/-! ## Art. 18 — exceptional price revision (REP) -/

/-- Shift a date by `k` months, keeping the day (no clamping; compared by key). -/
def shiftMonths (t : Date) (k : Nat) : Date :=
  ⟨t.y + (t.m - 1 + k) / 12, (t.m - 1 + k) % 12 + 1, t.d⟩

/-- Outcome of the immediately preceding REP request on the same medicine. -/
inductive PrevREP
  | none
  | granted (notified : Date)   -- total or partial grant
  | refused (notified : Date)

/-- Source: Portaria 195-C/2015 [corpo] art. 18 n.ºs 2, 5, 6 (vigor 1900-01-01). Admissibility of a holder's REP
request on `req`: after the first annual revision; after a grant (even partial) only once 3 years have run from its
notification; after a refusal only once 6 months have run and with a supervening change in the n.º 3 factors. -/
def repRequestAllowed (firstRevisionDone : Bool) (prev : PrevREP) (supervening : Bool) (req : Date) : Prop :=
  firstRevisionDone = true ∧
  match prev with
  | .none => True
  | .granted n => shiftMonths n 36 ≤ req
  | .refused n => shiftMonths n 6 ≤ req ∧ supervening = true

instance (f : Bool) (p : PrevREP) (s : Bool) (r : Date) : Decidable (repRequestAllowed f p s r) := by
  unfold repRequestAllowed; cases p <;> infer_instance

/-- Source: Portaria 195-C/2015 [corpo] art. 18 n.º 4 (vigor 1900-01-01). Maximum PVP after an annual revision on
`revDate`: a REP price decided on `repDecision` is not reduced in the two following years. -/
def priceAfterAnnualRevision (repDecision : Option Date) (revDate : Date) (current revised : Cents) : Cents :=
  match repDecision with
  | some d => if revDate < shiftMonths d 24 then current else revised
  | none => revised

/-- Source: Portaria 195-C/2015 [corpo] art. 18 n.ºs 1, 3 (vigor 1900-01-01). The REP is decided by reasoned
despacho on the n.º 3 factors (imprescindibility, budget impact, a)–e)): a judgment, taken as input. -/
def repGranted (admissible meritsFavourable : Bool) : Bool := admissible && meritsFavourable

theorem partial_grant_waits_longer_than_refusal :
    let n : Date := ⟨2026, 1, 10⟩
    repRequestAllowed true (.refused n) true ⟨2026, 7, 10⟩ ∧
    ¬ repRequestAllowed true (.granted n) true ⟨2026, 7, 10⟩ := by decide

/-- Two years after a grant the REP price is exposed to annual reductions, yet a new REP is still barred. -/
theorem rep_unshielded_year :
    let d : Date := ⟨2026, 3, 1⟩
    priceAfterAnnualRevision (some d) ⟨2028, 3, 1⟩ 1000 800 = 800 ∧
    ¬ repRequestAllowed true (.granted d) false ⟨2028, 3, 1⟩ := by decide

/-! ## Art. 19 — REP procedure -/

/-- Contents of a REP request (n.º 2 a)–h)) and of its file (n.º 3 a)–e)). -/
structure RepFile where
  identification : Bool
  object : Bool
  name : Bool
  dci : Bool
  classification : Bool
  dispensing : Bool
  registrationsAndPrices : Bool
  sales3y : Bool
  refCountryInfo : Bool
  costStructure : Bool
  nonViabilityProof : Bool
  alternatives : Bool
  grounds : Bool

/-- Source: Portaria 195-C/2015 [corpo] art. 19 n.ºs 2–3 (vigor 1900-01-01). The request is duly instructed when it
has every element of n.º 2 and every document of n.º 3. -/
def repFileComplete (f : RepFile) : Bool :=
  f.identification && f.object && f.name && f.dci && f.classification && f.dispensing &&
  f.registrationsAndPrices && f.sales3y && f.refCountryInfo && f.costStructure &&
  f.nonViabilityProof && f.alternatives && f.grounds

/-- Number of business days in `(a, b]` (day numbers). -/
def countBiz (hol : Nat → Bool) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter (fun i => isBizDay hol (a + i + 1))).length

/-- Source: Portaria 195-C/2015 [corpo] art. 19 n.º 5 (vigor 1900-01-01). Missing elements are filed within 10
working days of INFARMED's request; otherwise the request is liminarly refused (`false`). -/
def elementsTimely (hol : Nat → Bool) (askedOn filedOn : Nat) : Bool :=
  askedOn ≤ filedOn && countBiz hol askedOn filedOn ≤ 10

/-- Source: Portaria 195-C/2015 [corpo] art. 19 n.º 6 (vigor 1900-01-01). The decision is due within 75 working
days of receipt of the duly instructed request. -/
def decisionTimely (hol : Nat → Bool) (completeOn decidedOn : Nat) : Bool :=
  completeOn ≤ decidedOn && countBiz hol completeOn decidedOn ≤ 75

/-- From a Monday, without holidays, the 10th working day is the second Friday after (day + 11). -/
example : let mon := Date.toDays ⟨2026, 12, 7⟩
    elementsTimely (fun _ => false) mon (mon + 11) = true ∧
    elementsTimely (fun _ => false) mon (mon + 15) = false := by decide

/-! ## Art. 20 — hospital maximum acquisition prices -/

/-- Source: Portaria 195-C/2015 [corpo] art. 20 n.ºs 1, 2 a), 7 (vigor 2021-12-04). Revised PVA of a hospital
non-generic does not exceed the lowest PVA of any essentially similar product in the reference countries (list
as input; the countries are fixed by DL 97/2015 art. 11 n.º 2, not read here). -/
def hospitalNonGenericOk (price : Cents) (refCountryPVAs : List Cents) : Prop :=
  ∀ p ∈ refCountryPVAs, price ≤ p

/-- Source: Portaria 195-C/2015 [corpo] art. 20 n.ºs 2 b), 3 (vigor 2021-12-04). Hospital generic: at least 30 %
below the maximum price of the reference (same dosage and form, or the nearest dosage). -/
def hospitalGenericOk (price refMax : Cents) : Prop := price * 100000 ≤ refMax * 70000

/-- Source: Portaria 195-C/2015 [corpo] art. 20 n.º 5 (vigor 2021-12-04). The a) revision follows art. 16: the
lowest reference PVA unless higher than the current price; unchanged without a comparator. -/
def hospitalNonGenericRevised (current : Cents) (refCountryPVAs : List Cents) : Cents :=
  match refCountryPVAs.min? with
  | none => current
  | some l => min l current

/-! ## Art. 21 — price transition -/

inductive Seller | wholesaler | pharmacy
  deriving DecidableEq

/-- Source: Portaria 195-C/2015 [corpo] art. 21 n.º 2 a)–b) (vigor 2024-02-16). Last day (day number) on which a
seller may still distribute or dispense at the higher price after an annual revision entering into force on day
`entry`: 30 days for wholesalers, then 60 more days for pharmacies (from the end of the wholesalers' period). -/
def graceEnd (s : Seller) (entry : Nat) : Nat :=
  match s with
  | .wholesaler => entry + 30
  | .pharmacy => entry + 30 + 60

/-- Source: Portaria 195-C/2015 [corpo] art. 21 n.ºs 1–2 (vigor 2024-02-16). On day `day` a seller may supply at
`price` if it equals the new price, or, after an annual revision and within its grace period, the higher of the old
and new prices. -/
def mayCharge (s : Seller) (annualRevision : Bool) (entry day : Nat) (oldP newP price : Cents) : Prop :=
  price = newP ∨ (annualRevision = true ∧ day ≤ graceEnd s entry ∧ price = max oldP newP)

end Law.Acts.Portaria_195_C_2015.P007
