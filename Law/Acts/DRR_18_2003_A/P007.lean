import Law.Common

/-!
# DRR 18/2003/A (Azores): aerodrome and air-terminal fees, articles 3 to 25 (batch 007)

## Articles formalized
* 3: landing/take-off fee per tonne of MTOW, rounded up to the tonne (1 lb = 0,4536 kg); the five exemptions of
  n.º 4 (with their conditions), the reductions of up to 50 % of n.º 5 (test/training flights, technical stop),
  lighting-only operations without landing charged under art. 13 n.º 1 (n.º 6), and the proof demand of n.º 7.
* 4: terminal-control fee per landing, same tonnage; exemptions by reference to art. 3 n.º 4, with the humanitarian
  status judged by the terminal-control entity; reduction of up to 50 % only for test/training flights.
* 5: parking fee by periods and tonnage, excluding the period already included in the landing fee; the
  15-minute surcharge counted from 10 minutes after the scheduled removal, with a removal order at least 20 minutes
  in advance; the 48-hour exemption for art. 3 n.º 4 aircraft away from their base.
* 6: shelter fee per 24 hours or fraction, by tonnage.
* 7: passenger-service fee: the three-class flight classification of n.º 2, the exemptions of n.º 4, and the
  24-hour transfer window of n.º 6.
* 8: opening/extension fee, the three-hour minimum notice, and the exemption for urgent SAR/humanitarian missions.
* 11: turnover-based settlement: monthly reporting, the minimum one-week periodicity for continuous service, the
  exclusions from turnover (n.º 4), the grounds for suspension/cancellation (n.º 3) and per-category invoicing with
  the global-invoice exception (n.º 5-6).
* 15: consumption fee as a percentage of cost; the electricity formula T = C × Pu1 + Pot × Pu2, plus VAT.
* 17: storage fee with a franchise of at least two working days from 0 h of the working day after reception
  starts; exemptions (art. 16 n.º 3 cargo, diplomatic bag).
* 23: advertising fee (fixed and/or percentage of turnover), settlement per art. 11 n.º 1-3, reduction up to 50 %.
* 25: entry into force 30 days after publication (2003-04-01), i.e. 2003-05-01.

## Modelling choices and readings
* Money in cents (`Cents`), reductions as `Rate` in milli-percent (50 % = 50000). The unit amounts of every fee are
  set elsewhere (not in these articles), so they are parameters. Fee results are exact, in units of 10⁻⁵ cent
  (`Cents × Rate`), as in `Law.Common`.
* Mass is carried in decigrams so that both kg (×10) and lb (×4536, from 1 lb = 0,4536 kg) are exact.
* "Até 50 %": the actual reduction is a parameter, capped at 50 %. When both reductions of art. 3 n.º 5 apply,
  they are not cumulated (the larger one is taken): the text gives no cumulation rule.
* Judgments by competent entities (humanitarian status, force majeure, proof, interest for environment/culture/
  tourism) are `Bool` inputs.
* Times in minutes. Art. 5 n.º 6: the surcharge is read as applicable only when the removal order respected the
  20-minute notice.
* Art. 5 n.º 7: the 48-hour exemption and the period included in the landing fee (art. 3 n.º 3) both run from
  landing; they overlap, so the free time after landing is their maximum.
* Art. 17: days are day numbers with a caller-supplied working-day predicate; the franchise is a parameter of at
  least two working days.

## Notes (not findings)
* Art. 3 n.º 5 b) (technical stop) has no counterpart in art. 4 n.º 5: a technical stop is reduced on the landing
  fee but not on the terminal-control fee (`technicalStop_reduces_landing_not_terminal`).
* Art. 7 n.º 4 e) exempts passengers only of the aircraft in art. 3 n.º 4 a)-c); passengers of SAR/humanitarian or
  forced-return aircraft (d, e) rely on their own grounds (n.º 4 d covers forced return; SAR/humanitarian has none)
  (`humanitarian_aircraft_passengers_not_exempt`). Plausibly intended.
* Art. 8 n.º 5 is narrower than art. 3 n.º 4 d): only "urgentes e inadiáveis" missions are exempt from the opening
  fee (`nonurgent_humanitarian_pays_opening`).
* Art. 3 n.º 6 sends lighting-only operations to "a taxa especificada no n.º 1 do artigo 13.º", which (read from the
  DB) is the equipment fee, defined by unit and time of operation without an amount. Aircraft of n.º 5 are excluded
  from n.º 6, but art. 13 n.º 1 applies to them on its own terms (art. 13 n.º 2 exempts only n.º 4 aircraft), so no
  gap arises.
* Art. 4 n.º 4 lets the terminal-control entity decide humanitarian status, so the same flight may be exempt from
  one fee and not the other (`humanitarian_status_can_split`). This follows the text.
* Art. 15 n.º 3 prices all metered consumption at the 7-23 h tariff (Pu1), even night consumption.
* Art. 23 n.º 3 cites art. 22 n.º 3 of DLR 35/2002/A; that article was not read and nothing is stated about it.

## Findings
None.
-/

namespace Law.Acts.DRR_18_2003_A.P007

open Law

/-! ## Tonnage (art. 3 n.º 1-2, art. 4 n.º 1-2) -/

/-- Maximum take-off weight as stated in the airworthiness certificate. -/
inductive Mtow where
  | grams (g : Nat)
  | pounds (lb : Nat)
  deriving Repr

/-- Source: DRR 18/2003/A [corpo] art. 3 n.º 2 (vigor 1900-01-01). MTOW in decigrams, with 1 lb = 0,4536 kg. -/
def Mtow.decigrams : Mtow → Nat
  | .grams g => g * 10
  | .pounds lb => lb * 4536

/-- One metric tonne in decigrams. -/
def tonneDg : Nat := 10000000

/-- Source: DRR 18/2003/A [corpo] art. 3 n.º 2 (vigor 1900-01-01). MTOW rounded up ("por excesso") to the tonne. -/
def tonnes (m : Mtow) : Nat := (m.decigrams + tonneDg - 1) / tonneDg

/-- Rounding is upward and by less than one tonne. -/
theorem tonnes_round_up (m : Mtow) :
    m.decigrams ≤ tonnes m * tonneDg ∧ tonnes m * tonneDg < m.decigrams + tonneDg := by
  unfold tonnes tonneDg; omega

/-- A 1 kg excess over a whole tonne costs a full extra tonne. -/
example : tonnes (.grams 5001000) = 6 := by decide
example : tonnes (.pounds 2205) = 2 := by decide

/-! ## Landing and take-off fee (art. 3) -/

/-- Facts relevant to the exemptions of art. 3 n.º 4 and the proof of n.º 7. -/
structure Art3Facts where
  /-- a) exclusive transport service in an official trip of a reigning monarch and family, head of State or
  government, minister or member of the regional organs. -/
  officialTrip : Bool
  /-- a) the status is indicated in the flight plan. -/
  statusInFlightPlan : Bool
  /-- b) reciprocity agreement ... -/
  reciprocity : Bool
  /-- b) ... confirmed by the Ministry of Foreign Affairs. -/
  reciprocityConfirmed : Bool
  /-- c) military aircraft on an unpaid official mission or under a special agreement binding the State ... -/
  militaryMission : Bool
  /-- c) ... confirmed by the diplomatic or military entities. -/
  militaryConfirmed : Bool
  /-- d) search-and-rescue or humanitarian mission, as considered by the competent entities. -/
  sarOrHumanitarian : Bool
  /-- e) forced return for technical defects, weather or force majeure, duly proven. -/
  forcedReturn : Bool
  /-- e) the aircraft did use another airport or aerodrome. -/
  usedOtherAerodrome : Bool
  /-- n.º 7: the services demanded proof of the justifying conditions. -/
  proofDemanded : Bool
  /-- n.º 7: that proof was provided. -/
  proofGiven : Bool
  deriving Repr

/-- Source: DRR 18/2003/A [corpo] art. 3 n.º 4 a) (vigor 1900-01-01). Official-transport exemption. -/
def Art3Facts.exA (f : Art3Facts) : Bool := f.officialTrip && f.statusInFlightPlan
/-- Source: DRR 18/2003/A [corpo] art. 3 n.º 4 b) (vigor 1900-01-01). Reciprocity exemption. -/
def Art3Facts.exB (f : Art3Facts) : Bool := f.reciprocity && f.reciprocityConfirmed
/-- Source: DRR 18/2003/A [corpo] art. 3 n.º 4 c) (vigor 1900-01-01). Military exemption. -/
def Art3Facts.exC (f : Art3Facts) : Bool := f.militaryMission && f.militaryConfirmed
/-- Source: DRR 18/2003/A [corpo] art. 3 n.º 4 e) (vigor 1900-01-01). Forced return, no other aerodrome used. -/
def Art3Facts.exE (f : Art3Facts) : Bool := f.forcedReturn && !f.usedOtherAerodrome

/-- Source: DRR 18/2003/A [corpo] art. 3 n.º 7 (vigor 1900-01-01). A demanded proof that is not given defeats the
claim to an exemption or reduction. -/
def Art3Facts.proofOk (f : Art3Facts) : Bool := !f.proofDemanded || f.proofGiven

/-- Source: DRR 18/2003/A [corpo] art. 3 n.º 4 (vigor 1900-01-01). The aircraft falls in one of a)-e), with the
humanitarian status of d) given as `humanitarian` (the deciding entity differs between articles). -/
def art3ListedWith (f : Art3Facts) (humanitarian : Bool) : Bool :=
  f.exA || f.exB || f.exC || humanitarian || f.exE

/-- Source: DRR 18/2003/A [corpo] art. 3 n.º 4 (vigor 1900-01-01). Aircraft listed in n.º 4 (a-e). -/
def art3Listed (f : Art3Facts) : Bool := art3ListedWith f f.sarOrHumanitarian

/-- Source: DRR 18/2003/A [corpo] art. 3 n.º 4 (vigor 1900-01-01). Exempt from the landing/take-off fee
(including the n.º 7 proof condition). -/
def art3Exempt (f : Art3Facts) : Bool := art3Listed f && f.proofOk

/-- 50 % in milli-percent. -/
def half : Rate := 50000

/-- Cap a chosen reduction at "até 50 %" (and at 0 from below). -/
def capHalf (r : Rate) : Rate := max 0 (min r half)

/-- Source: DRR 18/2003/A [corpo] art. 3 n.º 5 (vigor 1900-01-01). Reduction of the landing fee: up to 50 % for
local test, trial, instruction, training or exam flights (a), and up to 50 % of the aerodrome's rate for a
technical stop (b); not cumulated. -/
def art3Reduction (testOrTraining technicalStop : Bool) (rTraining rTechStop : Rate) (proofOk : Bool) : Rate :=
  if !proofOk then 0 else
  max (if testOrTraining then capHalf rTraining else 0) (if technicalStop then capHalf rTechStop else 0)

/-- A fee per tonne, reduced, in units of 10⁻⁵ cent. -/
def perTonneFee (ratePerTonne : Cents) (t : Nat) (red : Rate) : Int :=
  ratePerTonne * t * (100000 - red)

/-- Source: DRR 18/2003/A [corpo] art. 3 n.º 1 (vigor 1900-01-01). Landing/take-off fee for one operation
(n.º 1 per tonne, n.º 4 exemptions, n.º 5 reductions), in 10⁻⁵ cent. -/
def landingFee (ratePerTonne : Cents) (m : Mtow) (f : Art3Facts)
    (testOrTraining technicalStop : Bool) (rTraining rTechStop : Rate) : Int :=
  if art3Exempt f then 0
  else perTonneFee ratePerTonne (tonnes m) (art3Reduction testOrTraining technicalStop rTraining rTechStop f.proofOk)

/-- Source: DRR 18/2003/A [corpo] art. 13 n.º 1 (vigor 1900-01-01). Equipment fee: unit rate × time of
operation, with an optional minimum period of use. Used by art. 3 n.º 6. -/
def art13EquipmentFee (ratePerUnitTime : Cents) (units time minTime : Nat) : Int :=
  ratePerUnitTime * units * (max time minTime)

/-- Source: DRR 18/2003/A [corpo] art. 3 n.º 6 (vigor 1900-01-01). An operation using the runway lighting without
landing, by an aircraft not referred to in n.º 4 or 5, is charged the art. 13 n.º 1 fee; `none` = n.º 6 does not
apply (the aircraft is in n.º 4/5, or it landed). -/
def lightingOnlyFee (landed inN4orN5 : Bool) (ratePerUnitTime : Cents) (units time minTime : Nat) : Option Int :=
  if landed || inN4orN5 then none else some (art13EquipmentFee ratePerUnitTime units time minTime)

theorem capHalf_bounds (r : Rate) : 0 ≤ capHalf r ∧ capHalf r ≤ 50000 := by
  unfold capHalf half; unfold Rate at *; omega

theorem art3Reduction_bounds (a b : Bool) (ra rb : Rate) (p : Bool) :
    0 ≤ art3Reduction a b ra rb p ∧ art3Reduction a b ra rb p ≤ 50000 := by
  have h1 := capHalf_bounds ra
  have h2 := capHalf_bounds rb
  unfold art3Reduction
  unfold Rate at *
  cases p <;> cases a <;> cases b <;> simp <;> omega

/-- Halving lemma: a reduction of at most 50 % leaves at least half. -/
theorem half_lemma (x r : Int) (hx : 0 ≤ x) (h0 : 0 ≤ r) (h1 : r ≤ 50000) :
    2 * (x * (100000 - r)) ≥ x * (100000 - 0) := by
  have hm : x * 100000 ≤ x * (200000 - 2 * r) := Int.mul_le_mul_of_nonneg_left (by omega) hx
  have e1 : x * (200000 - 2 * r) = x * 200000 - 2 * (x * r) := by
    rw [Int.mul_sub, Int.mul_left_comm]
  have e2 : x * (100000 - r) = x * 100000 - x * r := Int.mul_sub _ _ _
  rw [e2]; rw [e1] at hm; omega

/-- The reductions of art. 3 n.º 5 never take the fee below half the full fee. -/
theorem landingFee_at_least_half (rate : Cents) (hr : 0 ≤ rate) (m : Mtow) (f : Art3Facts)
    (a b : Bool) (ra rb : Rate) (hex : art3Exempt f = false) :
    2 * landingFee rate m f a b ra rb ≥ perTonneFee rate (tonnes m) 0 := by
  have hred := art3Reduction_bounds a b ra rb f.proofOk
  unfold landingFee perTonneFee
  rw [hex]
  simp only [Bool.false_eq_true, if_false]
  exact half_lemma _ _ (Int.mul_nonneg hr (Int.natCast_nonneg _)) hred.1 hred.2

/-! ## Terminal-control fee (art. 4) -/

/-- Source: DRR 18/2003/A [corpo] art. 4 n.º 4 (vigor 1900-01-01). Exempt from the terminal-control fee: the
aircraft of art. 3 n.º 4, the humanitarian status being judged by the terminal-control entity; n.º 6 proof. -/
def art4Exempt (f : Art3Facts) (humanitarianPerATC : Bool) : Bool :=
  art3ListedWith f humanitarianPerATC && f.proofOk

/-- Source: DRR 18/2003/A [corpo] art. 4 n.º 5 (vigor 1900-01-01). Reduction of up to 50 % only for test,
trial, instruction, training or exam flights. -/
def art4Reduction (testOrTraining : Bool) (rTraining : Rate) (proofOk : Bool) : Rate :=
  if testOrTraining && proofOk then capHalf rTraining else 0

/-- Source: DRR 18/2003/A [corpo] art. 4 n.º 1 (vigor 1900-01-01). Terminal-control fee per landing, per tonne
of MTOW rounded up (n.º 2), with the exemptions and reduction of n.º 4-5, in 10⁻⁵ cent. -/
def terminalControlFee (ratePerTonne : Cents) (m : Mtow) (f : Art3Facts) (humanitarianPerATC : Bool)
    (testOrTraining : Bool) (rTraining : Rate) : Int :=
  if art4Exempt f humanitarianPerATC then 0
  else perTonneFee ratePerTonne (tonnes m) (art4Reduction testOrTraining rTraining f.proofOk)

/-- A technical stop reduces the landing fee (art. 3 n.º 5 b) but never the terminal-control fee. -/
theorem technicalStop_reduces_landing_not_terminal (rT : Rate) (h : 0 < rT) (proofOk : Bool) (hp : proofOk = true) :
    art3Reduction false true 0 rT proofOk > 0 ∧ art4Reduction false 0 proofOk = 0 := by
  subst hp
  have : capHalf rT > 0 := by unfold capHalf half; unfold Rate at *; omega
  simp [art3Reduction, art4Reduction]; unfold Rate at *; omega

/-- The same flight can be exempt from the landing fee and not from the terminal-control fee when the airport
and the terminal-control entity judge its humanitarian status differently (art. 4 n.º 4). -/
theorem humanitarian_status_can_split :
    ∃ f : Art3Facts, art3Exempt f = true ∧ art4Exempt f false = false := by
  refine ⟨⟨false, false, false, false, false, false, true, false, false, false, false⟩, ?_, ?_⟩ <;> decide

/-! ## Parking fee (art. 5) -/

/-- Parking area (n.º 2). -/
inductive ParkingArea | traffic | maintenance | other
  deriving DecidableEq, Repr

/-- Inputs to the parking fee. Times in minutes. -/
structure ParkingCase where
  parkedMinutes : Nat
  /-- art. 3 n.º 3: parking included in the landing fee immediately after landing ... -/
  includedAfterLanding : Nat
  /-- ... and immediately before take-off. -/
  includedBeforeTakeoff : Nat
  /-- The aircraft is one of those of art. 3 n.º 4. -/
  art3Listed : Bool
  /-- The aerodrome is the aircraft's base. -/
  atBase : Bool
  deriving Repr

/-- Source: DRR 18/2003/A [corpo] art. 5 n.º 7 (vigor 1900-01-01). Art. 3 n.º 4 aircraft are exempt for the first
48 hours after landing, unless the aerodrome is their base. -/
def exemptWindow (c : ParkingCase) : Nat := if c.art3Listed && !c.atBase then 48 * 60 else 0

/-- Source: DRR 18/2003/A [corpo] art. 5 n.º 3 (vigor 1900-01-01). Chargeable parking minutes: the period included
in the landing fee (art. 3 n.º 3) is excluded, and the n.º 7 window overlaps the post-landing part. -/
def chargeableMinutes (c : ParkingCase) : Nat :=
  c.parkedMinutes - c.includedBeforeTakeoff - max c.includedAfterLanding (exemptWindow c)

/-- Ceiling division. -/
def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Source: DRR 18/2003/A [corpo] art. 5 n.º 1 (vigor 1900-01-01). Parking fee: rate per tonne per period (by
area, n.º 2, and aerodrome) × tonnes × periods started, with a minimum amount; 0 when nothing is chargeable. -/
def parkingFee (rate : ParkingArea → Cents) (area : ParkingArea) (periodMinutes : Nat) (minimum : Cents)
    (m : Mtow) (c : ParkingCase) : Int :=
  let ch := chargeableMinutes c
  if ch = 0 then 0 else max minimum (rate area * tonnes m * ceilDiv ch periodMinutes)

/-- Source: DRR 18/2003/A [corpo] art. 5 n.º 6 (vigor 1900-01-01). The removal order must be given at least twenty
minutes before the scheduled removal time. -/
def removalOrderValid (orderAt scheduledAt : Nat) : Bool := orderAt + 20 ≤ scheduledAt

/-- Source: DRR 18/2003/A [corpo] art. 5 n.º 6 (vigor 1900-01-01). Number of surcharge units: one per 15-minute
period or fraction, counted from ten minutes after the scheduled removal; none if the order was not valid. -/
def surchargeUnits (orderAt scheduledAt removedAt : Nat) : Nat :=
  if removalOrderValid orderAt scheduledAt then ceilDiv (removedAt - (scheduledAt + 10)) 15 else 0

/-- Removal up to 10 minutes late costs nothing; one minute more costs a full 15-minute unit. -/
theorem surcharge_cliff (o s : Nat) (h : o + 20 ≤ s) :
    surchargeUnits o s (s + 10) = 0 ∧ surchargeUnits o s (s + 11) = 1 := by
  unfold surchargeUnits removalOrderValid ceilDiv
  simp [h]

/-- A surcharge can only accrue at least 30 minutes after the removal order. -/
theorem surcharge_needs_30_minutes (o s r : Nat) (h : surchargeUnits o s r > 0) : r > o + 30 := by
  unfold surchargeUnits removalOrderValid ceilDiv at h
  split at h <;> simp_all <;> omega

/-- An art. 3 n.º 4 aircraft at its own base gets no 48-hour exemption. -/
theorem exempt_aircraft_at_base_no_window (c : ParkingCase) (h : c.atBase = true) : exemptWindow c = 0 := by
  unfold exemptWindow; simp [h]

/-! ## Shelter fee (art. 6) -/

/-- Source: DRR 18/2003/A [corpo] art. 6 n.º 1 (vigor 1900-01-01). Shelter fee: rate per tonne per 24-hour
period or fraction × tonnes (MTOW as in art. 3 n.º 1-2). -/
def shelterFee (ratePerTonneDay : Cents) (m : Mtow) (minutes : Nat) : Int :=
  ratePerTonneDay * tonnes m * ceilDiv minutes (24 * 60)

/-- One minute in the shelter costs as much as a full day. -/
theorem shelter_fraction_is_full_day (r : Cents) (m : Mtow) : shelterFee r m 1 = shelterFee r m 1440 := by
  unfold shelterFee ceilDiv; rfl

/-! ## Passenger-service fee (art. 7) -/

/-- Where the other end of the flight is. -/
inductive Territory | national | schengenState | euNonSchengen | otherState
  deriving DecidableEq, Repr

/-- The only classes allowed for differentiation (n.º 2). -/
inductive FlightClass | schengen | intraEuNonSchengen | international
  deriving DecidableEq, Repr

/-- Source: DRR 18/2003/A [corpo] art. 7 n.º 2 (vigor 2010-01-15). Flight classification: national or Schengen
state (a), EU non-Schengen (b), any other (c). -/
def classify : Territory → FlightClass
  | .national | .schengenState => .schengen
  | .euNonSchengen => .intraEuNonSchengen
  | .otherState => .international

/-- A passenger's situation. -/
structure Passenger where
  ageMonths : Nat
  directTransit : Bool
  /-- Connecting to another flight; `connectionMinutes` from arrival to departure. -/
  connecting : Bool
  connectionMinutes : Nat
  /-- The aircraft was forced to return for technical, weather or similar reasons. -/
  forcedReturn : Bool
  deriving Repr

/-- Source: DRR 18/2003/A [corpo] art. 7 n.º 6 (vigor 2010-01-15). A transfer passenger connects within 24 hours. -/
def isTransfer (p : Passenger) : Bool := p.connecting && p.connectionMinutes ≤ 24 * 60

/-- Source: DRR 18/2003/A [corpo] art. 7 n.º 4 (vigor 2010-01-15). Exemptions from the passenger fee: under 2,
direct transit, transfer, forced return, aircraft of art. 3 n.º 4 a)-c) (with the n.º 5 proof condition). -/
def art7Exempt (p : Passenger) (f : Art3Facts) (proofOk : Bool) : Bool :=
  proofOk && (p.ageMonths < 24 || p.directTransit || isTransfer p || p.forcedReturn || f.exA || f.exB || f.exC)

/-- Source: DRR 18/2003/A [corpo] art. 7 n.º 1 (vigor 2010-01-15). Passenger fee per embarked passenger, by class
of flight, charged to the carrier (n.º 3). -/
def passengerFee (rate : FlightClass → Cents) (dest : Territory) (p : Passenger) (f : Art3Facts) (proofOk : Bool) :
    Cents :=
  if art7Exempt p f proofOk then 0 else rate (classify dest)

/-- Passengers of an aircraft exempt under art. 3 n.º 4 d) (SAR/humanitarian) are not, on that ground, exempt
from the passenger fee. -/
theorem humanitarian_aircraft_passengers_not_exempt :
    let f : Art3Facts := ⟨false, false, false, false, false, false, true, false, false, false, false⟩
    let p : Passenger := ⟨360, false, false, 0, false⟩
    art3Exempt f = true ∧ art7Exempt p f true = false := by
  decide

/-- Domestic flights fall in the Schengen class. -/
example : classify .national = .schengen := rfl

/-! ## Opening fee (art. 8) -/

/-- Source: DRR 18/2003/A [corpo] art. 8 n.º 2 (vigor 1900-01-01). The opening request must be made at least three
hours in advance (minutes). -/
def openingRequestTimely (requestAt operationAt : Nat) : Bool := requestAt + 180 ≤ operationAt

/-- Source: DRR 18/2003/A [corpo] art. 8 n.º 5 (vigor 1900-01-01). Opening fee (amount set by operation type,
time band and aircraft type, n.º 1), waived for urgent and unpostponable SAR/humanitarian missions. -/
def openingFee (amount : Cents) (sarOrHumanitarian urgent : Bool) : Cents :=
  if sarOrHumanitarian && urgent then 0 else amount

/-- A non-urgent humanitarian mission is exempt from the landing fee but pays the opening fee. -/
theorem nonurgent_humanitarian_pays_opening (a : Cents) :
    let f : Art3Facts := ⟨false, false, false, false, false, false, true, false, false, false, false⟩
    art3Exempt f = true ∧ openingFee a true false = a := by
  simp [openingFee]; decide

/-! ## Settlement (art. 11) -/

/-- Source: DRR 18/2003/A [corpo] art. 11 n.º 2 (vigor 1900-01-01). The periodicity fixed by the managing entity
for continuous service billed regularly is at least one week (days). -/
def periodicityValid (continuousRegular : Bool) (periodDays : Nat) : Bool :=
  !continuousRegular || 7 ≤ periodDays

/-- Source: DRR 18/2003/A [corpo] art. 11 n.º 4 (vigor 1900-01-01). Turnover base: centralised-infrastructure fees
paid and proven subcontracting to a licensed provider are excluded (floored at 0). -/
def turnoverBase (gross centralFees provenSubcontracting : Cents) : Cents :=
  max 0 (gross - centralFees - provenSubcontracting)

/-- Source: DRR 18/2003/A [corpo] art. 11 n.º 3 (vigor 1900-01-01). Omission or breach of the n.º 1-2 duties, or
false declarations/documents, are grounds for suspension or cancellation of the licence. -/
def licenceSanctionGround (omission breach falsity : Bool) : Bool := omission || breach || falsity

/-- Source: DRR 18/2003/A [corpo] art. 11 n.º 6 (vigor 1900-01-01). Global invoicing is allowed for contracts
covering several categories whose fee uses the same percentage of turnover. -/
def mayInvoiceGlobally (multiCategoryContract samePercentage : Bool) : Bool :=
  multiCategoryContract && samePercentage

/-- Source: DRR 18/2003/A [corpo] art. 11 n.º 5 (vigor 1900-01-01). A provider licensed for more than one
category must invoice per category, save the n.º 6 case. -/
def mustInvoicePerCategory (licensedMulti multiCategoryContract samePercentage : Bool) : Bool :=
  licensedMulti && !mayInvoiceGlobally multiCategoryContract samePercentage

/-- Source: DRR 18/2003/A [corpo] art. 11 n.º 1 (vigor 1900-01-01). Turnover-based fees: documents for month `m`
are sent in month `m + 1` (months numbered consecutively). -/
def reportingMonth (operationsMonth : Nat) : Nat := operationsMonth + 1

/-! ## Consumption fee (art. 15) -/

/-- Source: DRR 18/2003/A [corpo] art. 15 n.º 2 (vigor 1900-01-01). Consumption fee: a percentage (by product) of
the cost borne, charged with that cost; result = cost + fee, in 10⁻⁵ cent. -/
def consumptionCharge (cost : Cents) (pct : Rate) : Int := cost * 100000 + cost * pct

/-- Source: DRR 18/2003/A [corpo] art. 15 n.º 3 (vigor 1900-01-01). Metered electricity: T = C × Pu1 + Pot × Pu2
(C kWh, Pu1 the 7-23 h unit price, Pot kW available, Pu2 price per kW), prices in a common money unit. -/
def electricityFee (c : Nat) (pu1 : Int) (pot : Nat) (pu2 : Int) : Int := c * pu1 + pot * pu2

/-- Source: DRR 18/2003/A [corpo] art. 15 n.º 3 (vigor 1900-01-01). T plus VAT at the legal rate (milli-percent),
in units of 10⁻⁵ of the price unit. -/
def electricityWithVat (c : Nat) (pu1 : Int) (pot : Nat) (pu2 : Int) (vat : Rate) : Int :=
  electricityFee c pu1 pot pu2 * (100000 + vat)

/-- The electricity fee grows with consumption at non-negative prices. -/
theorem electricity_monotone (c c' pot : Nat) (pu1 pu2 : Int) (h : c ≤ c') (hp : 0 ≤ pu1) :
    electricityFee c pu1 pot pu2 ≤ electricityFee c' pu1 pot pu2 := by
  unfold electricityFee
  have : (c : Int) * pu1 ≤ (c' : Int) * pu1 := Int.mul_le_mul_of_nonneg_right (by omega) hp
  omega

/-! ## Storage fee (art. 17) -/

/-- Next working day after day `d` (searching at most 31 days ahead). -/
def nextWorking (working : Nat → Bool) (d : Nat) : Nat :=
  go 31 (d + 1)
where
  go : Nat → Nat → Nat
    | 0, x => x
    | n + 1, x => if working x then x else go n (x + 1)

theorem nextWorking_go_ge (w : Nat → Bool) : ∀ n x, nextWorking.go w n x ≥ x
  | 0, x => by simp [nextWorking.go]
  | n + 1, x => by
    unfold nextWorking.go
    split
    · omega
    · have := nextWorking_go_ge w n (x + 1); omega

/-- Source: DRR 18/2003/A [corpo] art. 17 n.º 1 (vigor 1900-01-01). Last day of the franchise: it starts at 0 h of
the working day after reception begins and lasts `franchiseDays` (≥ 2) working days. -/
def franchiseLastDay (working : Nat → Bool) (receptionDay franchiseDays : Nat) : Nat :=
  (List.range (franchiseDays - 1)).foldl (fun d _ => nextWorking working d) (nextWorking working receptionDay)

/-- Source: DRR 18/2003/A [corpo] art. 17 n.º 1 (vigor 1900-01-01). Chargeable storage days: days stored after the
franchise (franchise below two working days is not allowed, so it is raised to two). -/
def chargeableStorageDays (working : Nat → Bool) (receptionDay lastStoredDay franchiseDays : Nat) : Nat :=
  lastStoredDay - franchiseLastDay working receptionDay (max 2 franchiseDays)

/-- Source: DRR 18/2003/A [corpo] art. 16 n.º 3 (vigor 1900-01-01). Cargo exempt from handling: exclusively for
air transport, at most 200 kg per contramarca, moved under direct cargo. -/
def art16n3Cargo (exclusivelyAirTransport : Bool) (kgPerContramarca : Nat) (directCargo : Bool) : Bool :=
  exclusivelyAirTransport && kgPerContramarca ≤ 200 && directCargo

/-- Source: DRR 18/2003/A [corpo] art. 17 n.º 2 (vigor 1900-01-01). Storage exemption: art. 16 n.º 3 cargo, or
cargo for embassies/diplomatic missions carried as diplomatic bag. -/
def storageExempt (art16n3 diplomaticDestination diplomaticBag : Bool) : Bool :=
  art16n3 || (diplomaticDestination && diplomaticBag)

/-- Source: DRR 18/2003/A [corpo] art. 17 n.º 1 (vigor 1900-01-01). Storage fee: rate per chargeable day × units
(volume, weight, value or unit), 0 if exempt. -/
def storageFee (ratePerUnitDay : Cents) (units : Nat) (working : Nat → Bool)
    (receptionDay lastStoredDay franchiseDays : Nat) (exempt : Bool) : Int :=
  if exempt then 0
  else ratePerUnitDay * units * chargeableStorageDays working receptionDay lastStoredDay franchiseDays

/-- The franchise always covers at least the reception day and the two following calendar days. -/
theorem franchise_covers_two_days (w : Nat → Bool) (d f : Nat) :
    franchiseLastDay w d (max 2 f) ≥ d + 2 := by
  unfold franchiseLastDay
  have h1 : nextWorking w d ≥ d + 1 := by
    unfold nextWorking; have := nextWorking_go_ge w 31 (d + 1); omega
  have key : ∀ (l : List Nat) (x : Nat), (l.foldl (fun d _ => nextWorking w d) x) ≥ x + l.length := by
    intro l
    induction l with
    | nil => intro x; simp
    | cons _ t ih =>
      intro x
      simp only [List.foldl_cons, List.length_cons]
      have hx : nextWorking w x ≥ x + 1 := by
        unfold nextWorking; have := nextWorking_go_ge w 31 (x + 1); omega
      have := ih (nextWorking w x); omega
  have := key (List.range (max 2 f - 1)) (nextWorking w d)
  simp only [List.length_range] at this
  omega

/-! ## Advertising fee (art. 23) -/

/-- Source: DRR 18/2003/A [corpo] art. 23 n.º 1 (vigor 1900-01-01). Advertising fee: a fixed amount and/or a
percentage of turnover; n.º 3 reduction of up to 50 % for proven environmental, cultural or tourist interest.
Result in 10⁻⁵ cent. -/
def advertisingFee (fixed : Cents) (turnover : Cents) (pct : Rate) (interestProven : Bool) (r : Rate) : Int :=
  let base := fixed * 100000 + turnover * pct
  if interestProven then base * (100000 - capHalf r) / 100000 else base

/-- Source: DRR 18/2003/A [corpo] art. 23 n.º 2 (vigor 1900-01-01). Settlement of the advertising fee follows
art. 11 n.º 1-3: monthly reporting and the licence-sanction grounds. -/
def advertisingReportingMonth (operationsMonth : Nat) : Nat := reportingMonth operationsMonth

/-! ## Entry into force (art. 25) -/

/-- Publication date (DR n.º 77/2003, Série I-B, 2003-04-01). -/
def publication : Date := ⟨2003, 4, 1⟩

/-- Source: DRR 18/2003/A [corpo] art. 25 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

example : entryIntoForce = ⟨2003, 5, 1⟩ := by decide +kernel

end Law.Acts.DRR_18_2003_A.P007
