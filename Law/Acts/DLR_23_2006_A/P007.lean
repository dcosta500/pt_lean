import Law.Common

/-!
# DLR 23/2006/A (Azores): collective transport of children, articles 2 to 47 (batch 007)

## Articles formalized
* 2: what counts as collective transport of children (≤ 16 years), private vs public transport (accessory function,
  owned / leased vehicle, own staff driving), long-term lease (> 1 year, n.º 2).
* 4: seat belts in every seat; special retention systems (heavy vehicles: under 6; light vehicles: under 12 and under
  135 cm); lap-belt-only seats dispensed from Group III; medical exemption.
* 5: seated capacity, forbidden seats for children under 12 and under 135 cm unless retained, no double-deck vehicles.
* 8: doors (command, or exterior-only opening with emergency exit) and windows (fixed or locked at one third).
* 14, 25: who may operate (licensed public operator with alvará ≤ 5 years, renewable; regular-passenger licence holders
  by accessory title; private transport with a 5-year certificate and no licence).
* 19: the three cumulative conditions for the drivers' certificate.
* 21: minimum share capital (9 000 € for one vehicle + 5 000 € per additional vehicle).
* 23, 24: 30-day duty to communicate; one year to remedy a supervening lack of access requirements, else lapse.
* 29: vehicle licence (prior inspection, at most 20 years since first registration), suspension and lapse.
* 32-39: the coima frames; 40: accessory suspension; 42: the 20 % / 80 % split of coima proceeds.
* 46, 47: the 120-day regulation deadline and the transitional regime (capital increase within one year; age limit
  suspended until 2009-12-31; pre-2000 vehicles until 2007-12-31; heavy vehicles without tachograph until 2011-12-31).

## Modelling choices and readings
* Money in cents. Ages in completed years, heights in cm, durations as `Date`s. "Um ano"/"cinco anos"/"20 anos" are
  counted by calendar anniversary (`plusYears`; a 29 February start maps to an invalid 29 February, which the order
  still places between 28 February and 1 March).
* 2 a) "até aos 16 anos" is read inclusively (age ≤ 16).
* 4 n.º 4, light vehicles: the duty applies to children under 12 *and* under 135 cm (the "desde que" condition is read
  as attaching to the light-vehicle clause only). Read literally, a light-vehicle child under 6 who is already 135 cm
  tall has no retention duty, while in a heavy vehicle a child under 6 always has one
  (`art4_light_vs_heavy_under6`). Note, not a finding: the case is practically empty.
* 5 n.º 2 and 4 n.º 4 combine: a 6-to-11-year-old under 135 cm in a heavy vehicle needs no retention system, but then
  may not sit in the listed seats (`art5_heavy_6to11_seat_restriction`).
* 32 n.º 8 (attempt and negligence punishable) is recorded as a flag; the act sets no special frame for them, so the
  general regime's reductions are not modelled here.
* 32 n.º 2 is "por unidade": the frame is multiplied by the number of children affected (input `units`).
* 46 / 47: the entry into force is a parameter. Art. 48 says the act enters into force the day after publication
  (DR of 2006-06-12, so 2006-06-13) but "reporta os seus efeitos" to the entry into force of Lei 13/2006, whose date
  was not read here; we give `entryIntoForceDayAfterPublication` as the default value only.
* 40 n.º 2 is read as a repeat-offence rule: a new art. 34/36/37 offence committed within one year from the first
  final conviction (or voluntary payment).

## Notes (not findings)
* 32 n.º 3 reads "(euro) l000" (letter l): a typographical artefact for 1 000 €.
* 29: a licence cannot be granted to a vehicle "com mais de 20 anos" but lapses when the vehicle "atinja o limite";
  on the exact 20th anniversary a licence is grantable and lapsed at once (`art29_anniversary_grant_and_lapse`). A
  one-day edge with no practical effect.
* 40: a child-seat offence (32 n.º 2, coima from 100 € per unit) can carry a suspension of at least two years, while
  an unlicensed-vehicle offence (34, coima up to 2 500 €) carries at most two years and only on repetition
  (`art40_safety_floor_ge_repeat_cap`). A policy choice favouring safety rules, not an error.
* 33: the frames for natural and legal persons do not overlap (`art33_frames_disjoint`).
* 42: 20 % + 80 % = 100 % (`art42_split_total`).

## Left out
Definitions without a decidable test (2 b, e-h), the content of the portarias (exam matters, vehicle requirements,
certificate conditions), and the proof means of 21 n.º 3 / 24 n.º 1 (kept as `Bool` inputs).
-/

namespace Law.Acts.DLR_23_2006_A.P007

open Law

/-- Calendar anniversary `k` years after `t` (helper for "um ano", "cinco anos", "20 anos"). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 2: concepts -/

inductive VehicleKind | light | heavy
  deriving DecidableEq, Repr

/-- Source: DLR 23/2006/A [corpo] art. 2 n.º 1 a) (vigor 2016-04-27). Collective transport of children: a regular
specialised or occasional service carrying children and young people up to 16 years (inclusive), in a light or heavy
passenger vehicle, by any public or private entity. -/
def isChildrenCollectiveTransport (maxAgeCarried : Nat) (passengerVehicle regularSpecialisedOrOccasional : Bool) :
    Bool :=
  maxAgeCarried ≤ 16 && passengerVehicle && regularSpecialisedOrOccasional

/-- Source: DLR 23/2006/A [corpo] art. 2 n.º 2 (vigor 2016-04-27). A long-term lease is one concluded for a period
longer than one year. -/
def isLongTermLease (start finish : Date) : Bool := decide (plusYears start 1 < finish)

inductive VehicleTitle
  | owned
  | financialLease
  | lease (start finish : Date)
  | other

inductive Operator | natural | legal
  deriving DecidableEq, Repr

/-- Source: DLR 23/2006/A [corpo] art. 2 n.º 1 c) (vigor 2016-04-27). Private transport (even if paid): accessory to
the carrier's trade or industry, vehicle owned / under financial lease / under long-term lease, driven by staff or (for
a natural person) by the person himself. Everything else is public transport (al. b)). -/
def isPrivateTransport (accessoryFunction : Bool) (title : VehicleTitle) (op : Operator)
    (drivenByStaff drivenByOwner : Bool) : Bool :=
  let titleOk := match title with
    | .owned => true
    | .financialLease => true
    | .lease s f => isLongTermLease s f
    | .other => false
  accessoryFunction && titleOk && (drivenByStaff || (op == .natural && drivenByOwner))

/-- Source: DLR 23/2006/A [corpo] art. 2 n.º 1 b) (vigor 2016-04-27). Public transport: offered to the public or to
categories of users and not private under al. c). -/
def isPublicTransport (accessoryFunction : Bool) (title : VehicleTitle) (op : Operator)
    (drivenByStaff drivenByOwner : Bool) : Bool :=
  !isPrivateTransport accessoryFunction title op drivenByStaff drivenByOwner

/-- A lease of exactly one year is not long-term: it must be "superior a um ano". -/
theorem art2_one_year_lease_not_long_term (s : Date) : isLongTermLease s (plusYears s 1) = false := by
  simp only [isLongTermLease]; exact decide_eq_false (Nat.lt_irrefl _)

/-! ## Art. 4: seat belts and retention systems -/

/-- Source: DLR 23/2006/A [corpo] art. 4 n.º 1 (vigor 2016-04-27). Every seat must have a seat belt, correctly used
while the vehicle is in circulation. True when compliant. -/
def art4_beltsCompliant (allSeatsEquipped : Bool) (inCirculation beltsCorrectlyUsed : Bool) : Bool :=
  allSeatsEquipped && (!inCirculation || beltsCorrectlyUsed)

/-- Source: DLR 23/2006/A [corpo] art. 4 n.º 4 (vigor 2016-04-27). Duty of a special homologated retention system:
heavy vehicles, children under 6; light vehicles, children under 12 with height under 135 cm. -/
def retentionRequired (v : VehicleKind) (age heightCm : Nat) : Bool :=
  match v with
  | .heavy => age < 6
  | .light => age < 12 && heightCm < 135

/-- Source: DLR 23/2006/A [corpo] art. 4 n.º 5 (vigor 2016-04-27). A seat with only a lap belt by construction is
dispensed from a Group III retention system. -/
def groupIIIRequired (retentionDuty isGroupIII lapBeltOnlySeat : Bool) : Bool :=
  retentionDuty && !(isGroupIII && lapBeltOnlySeat)

/-- Source: DLR 23/2006/A [corpo] art. 4 n.º 6 (vigor 2016-04-27). A child with a medical exemption certificate
(serious health reasons, issued by the local health authority) is exempt from belt and retention system. -/
def art4_childCompliant (v : VehicleKind) (age heightCm : Nat) (medicalExemption usesBelt usesRetention
    systemIsGroupIII lapBeltOnlySeat : Bool) : Bool :=
  medicalExemption ||
    (usesBelt && (!groupIIIRequired (retentionRequired v age heightCm) systemIsGroupIII lapBeltOnlySeat
      || usesRetention))

/-- Literal reading: a child under 6 always needs retention in a heavy vehicle, but not in a light vehicle if
already 135 cm tall. -/
theorem art4_light_vs_heavy_under6 :
    retentionRequired .heavy 5 135 = true ∧ retentionRequired .light 5 135 = false := by decide

/-- Medical exemption is unconditional. -/
theorem art4_exemption_total (v : VehicleKind) (a h : Nat) (b r g l : Bool) :
    art4_childCompliant v a h true b r g l = true := by simp [art4_childCompliant]

/-! ## Art. 5: capacity and seating -/

/-- Source: DLR 23/2006/A [corpo] art. 5 n.º 2 (vigor 2016-04-27). Restricted seats (front seats; seats next to the
rear door; centre rear seat of a heavy vehicle opening onto the aisle) are forbidden to children under 12 and under
135 cm unless a homologated adapted retention system is used. -/
def art5_seatAllowed (age heightCm : Nat) (restrictedSeat usesRetention : Bool) : Bool :=
  !(age < 12 && heightCm < 135) || !restrictedSeat || usesRetention

/-- Source: DLR 23/2006/A [corpo] art. 5 n.º 1, n.º 3 (vigor 2016-04-27). At most as many children as seated places
in the vehicle's capacity; never in a double-deck vehicle. -/
def art5_capacityCompliant (children seatedPlaces : Nat) (doubleDeck : Bool) : Bool :=
  children ≤ seatedPlaces && !doubleDeck

/-- A child aged 6-11 under 135 cm in a heavy vehicle has no retention duty (4 n.º 4) but, without one, may not sit
in the restricted seats (5 n.º 2). -/
theorem art5_heavy_6to11_seat_restriction (a h : Nat) (ha1 : 6 ≤ a) (ha2 : a < 12) (hh : h < 135) :
    retentionRequired .heavy a h = false ∧ art5_seatAllowed a h true false = false := by
  simp [retentionRequired, art5_seatAllowed]; omega

/-! ## Art. 8: doors and windows -/

/-- Source: DLR 23/2006/A [corpo] art. 8 n.º 1, n.º 2 (vigor 1900-01-01). Doors open by command or, failing that,
only from outside with an emergency exit; windows within the children's reach are fixed or locked at one third of the
full opening (`opening * 3 ≤ fullOpening`). -/
def art8_compliant (commandDoors exteriorOnly emergencyExit : Bool) (windowInReach fixedPane : Bool)
    (opening fullOpening : Nat) : Bool :=
  (commandDoors || (exteriorOnly && emergencyExit)) &&
    (!windowInReach || fixedPane || opening * 3 ≤ fullOpening)

/-! ## Arts. 14, 25: who may operate -/

/-- Source: DLR 23/2006/A [corpo] art. 14 n.º 3 (vigor 1900-01-01). The alvará is issued for at most five years and
renewable for an equal period on proof that access requirements are still met. -/
def alvaraTermOk (issued expiry : Date) : Bool := decide (expiry ≤ plusYears issued 5)

/-- Source: DLR 23/2006/A [corpo] art. 14 n.º 3 (vigor 1900-01-01). Renewal: same length as the original term and
only if requirements are still met. -/
def alvaraRenewalOk (origTermDays renewalTermDays : Nat) (requirementsMaintained : Bool) : Bool :=
  renewalTermDays == origTermDays && requirementsMaintained

/-- Source: DLR 23/2006/A [corpo] art. 25 n.º 2 (vigor 2016-04-27). The private-transport certificate is valid for
five years. -/
def certificateValid (issued today : Date) : Bool := decide (issued ≤ today ∧ today < plusYears issued 5)

/-- Source: DLR 23/2006/A [corpo] art. 14 n.º 1, n.º 4 (vigor 1900-01-01). Public collective transport of children:
needs a valid alvará, or a current licence for regular collective passenger transport (accessory title, still bound by
the safety rules of chapter II). -/
def mayOperatePublic (validAlvara regularPassengerLicence : Bool) : Bool :=
  validAlvara || regularPassengerLicence

/-- Source: DLR 23/2006/A [corpo] art. 25 n.º 1, n.º 2 (vigor 2016-04-27). Private collective transport of children:
no licence or access requirements, but a valid certificate. -/
def mayOperatePrivate (certIssued : Option Date) (today : Date) : Bool :=
  match certIssued with
  | some d => certificateValid d today
  | none => false

/-! ## Art. 19: drivers' certificate -/

/-- Source: DLR 23/2006/A [corpo] art. 19 n.º 1 a)-c) (vigor 2016-04-27). Certificate of technical and professional
capacity: exam passed after training, compulsory schooling, at least two years (24 months) of driving experience. -/
def driverCertificateGranted (examPassedAfterTraining compulsorySchooling : Bool) (experienceMonths : Nat) : Bool :=
  examPassedAfterTraining && compulsorySchooling && 24 ≤ experienceMonths

/-! ## Art. 21: financial capacity -/

/-- Source: DLR 23/2006/A [corpo] art. 21 n.º 2 (vigor 1900-01-01). Minimum share capital: 9 000 € for one licensed
vehicle plus 5 000 € per additional vehicle (owned, financial lease or long-term lease). -/
def minCapital (vehicles : Nat) : Cents :=
  if vehicles = 0 then 0 else 900000 + 500000 * ((vehicles : Int) - 1)

/-- Source: DLR 23/2006/A [corpo] art. 21 n.º 2 (vigor 1900-01-01). Capital requirement met. -/
def capitalOk (capital : Cents) (vehicles : Nat) : Bool := decide (minCapital vehicles ≤ capital)

theorem minCapital_step (n : Nat) (h : 1 ≤ n) : minCapital (n + 1) = minCapital n + 500000 := by
  unfold minCapital
  rw [if_neg (by omega), if_neg (by omega)]
  show (_ : Int) = _; push_cast; omega

/-! ## Arts. 23, 24: communication and supervening lack of requirements -/

/-- Source: DLR 23/2006/A [corpo] art. 23 n.º 1, n.º 2 (vigor 1900-01-01). Changes to the articles of association
(management, seat) and cessation of the transport manager who ensures professional capacity must be communicated within
30 days of their occurrence. Last day. -/
def communicationDeadline (occurrence : Date) : Date := occurrence.addDays 30

/-- Source: DLR 23/2006/A [corpo] art. 24 n.º 2, n.º 3 (vigor 1900-01-01). A supervening lack of an access requirement
must be remedied within one year of its occurrence; otherwise the licence or alvará lapses. -/
def licenceLapsed (lackOccurred today : Date) (remedied : Bool) : Bool :=
  !remedied && decide (plusYears lackOccurred 1 < today)

/-! ## Art. 29: vehicle licence -/

/-- Source: DLR 23/2006/A [corpo] art. 29 n.º 2 a), b) (vigor 1900-01-01). A licence needs a prior inspection and is
not given to vehicles more than 20 years past their first registration. -/
def vehicleLicensable (firstRegistration today : Date) (priorInspectionPassed : Bool) : Bool :=
  priorInspectionPassed && decide (today ≤ plusYears firstRegistration 20)

/-- Source: DLR 23/2006/A [corpo] art. 29 n.º 3 (vigor 1900-01-01). The licence is suspended when the vehicle fails a
periodic inspection or lacks compulsory motor insurance. -/
def vehicleLicenceSuspended (failedPeriodicInspection noInsurance : Bool) : Bool :=
  failedPeriodicInspection || noInsurance

/-- Source: DLR 23/2006/A [corpo] art. 29 n.º 4 (vigor 1900-01-01). The licence lapses when the vehicle reaches the
age limit of n.º 2 b). -/
def vehicleLicenceLapsedByAge (firstRegistration today : Date) : Bool :=
  decide (plusYears firstRegistration 20 ≤ today)

theorem art29_anniversary_grant_and_lapse (r : Date) :
    vehicleLicensable r (plusYears r 20) true = true ∧
      vehicleLicenceLapsedByAge r (plusYears r 20) = true := by
  simp only [vehicleLicensable, vehicleLicenceLapsedByAge, Bool.true_and]
  exact ⟨decide_eq_true (Nat.le_refl _), decide_eq_true (Nat.le_refl _)⟩

/-! ## Arts. 32-39: coimas -/

structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DLR 23/2006/A [corpo] art. 32 n.º 1 (vigor 2016-04-27). Breach of art. 4 n.º 1 (seat belts): 500-1 500 €. -/
def coimaBelts : Frame := ⟨50000, 150000⟩

/-- Source: DLR 23/2006/A [corpo] art. 32 n.º 2 (vigor 2016-04-27). Breach of art. 4 n.º 4 or art. 5: 100-250 € per
unit. -/
def coimaRetentionCapacity (units : Nat) : Frame := ⟨10000 * units, 25000 * units⟩

/-- Source: DLR 23/2006/A [corpo] art. 32 n.º 3 (vigor 2016-04-27). Breach of art. 6 n.os 1-3 or art. 7: 500-1 000 €. -/
def coimaArts6_7 : Frame := ⟨50000, 100000⟩

/-- Source: DLR 23/2006/A [corpo] art. 32 n.º 4 (vigor 2016-04-27). Breach of art. 8 (doors, windows): 250-500 €. -/
def coimaDoorsWindows : Frame := ⟨25000, 50000⟩

/-- Source: DLR 23/2006/A [corpo] art. 32 n.º 5 (vigor 2016-04-27). Breach of art. 10: 100-250 €. -/
def coimaArt10 : Frame := ⟨10000, 25000⟩

/-- Source: DLR 23/2006/A [corpo] art. 32 n.º 6 (vigor 2016-04-27). Breach of arts. 11, 12, 13: 200-350 €. -/
def coimaArts11_13 : Frame := ⟨20000, 35000⟩

/-- Source: DLR 23/2006/A [corpo] art. 32 n.º 7 (vigor 2016-04-27). Driver without (or with lapsed) art. 19
certificate: 250-500 €. -/
def coimaDriverNoCertificate : Frame := ⟨25000, 50000⟩

/-- Source: DLR 23/2006/A [corpo] art. 32 n.º 8 (vigor 2016-04-27). Attempt and negligence are punishable. -/
def punishable (completed attempt negligent : Bool) : Bool := completed || attempt || negligent

/-- Source: DLR 23/2006/A [corpo] art. 33 (vigor 1900-01-01). Transport by an entity neither licensed nor certified:
750-4 000 € (natural person) or 5 000-25 000 € (legal person). -/
def coimaUnlicensedEntity : Operator → Frame
  | .natural => ⟨75000, 400000⟩
  | .legal => ⟨500000, 2500000⟩

/-- Source: DLR 23/2006/A [corpo] art. 34 (vigor 1900-01-01). Vehicle not licensed under art. 29: 500-2 500 €. -/
def coimaUnlicensedVehicle : Frame := ⟨50000, 250000⟩

/-- Source: DLR 23/2006/A [corpo] art. 35 (vigor 1900-01-01). No civil-liability insurance under art. 22:
750-2 500 €. -/
def coimaNoInsurance : Frame := ⟨75000, 250000⟩

/-- Source: DLR 23/2006/A [corpo] art. 36 n.º 1, n.º 2 (vigor 1900-01-01). Regular specialised services without the
art. 27 contract: 750-4 000 €; missing a compulsory element of that contract: 200-1 000 €. -/
def coimaRegularServices (noContract : Bool) : Frame :=
  if noContract then ⟨75000, 400000⟩ else ⟨20000, 100000⟩

/-- Source: DLR 23/2006/A [corpo] art. 37 n.º 1, n.º 2 (vigor 1900-01-01). Occasional services without the art. 28
itinerary sheet: 500-2 500 €; incorrectly filled sheet: 250-1 000 €. -/
def coimaOccasionalServices (noSheet : Bool) : Frame :=
  if noSheet then ⟨50000, 250000⟩ else ⟨25000, 100000⟩

/-- Source: DLR 23/2006/A [corpo] art. 38 (vigor 1900-01-01). Failure to show the art. 30 documents at inspection:
75-500 €. -/
def coimaNoDocuments : Frame := ⟨7500, 50000⟩

/-- Source: DLR 23/2006/A [corpo] art. 39 (vigor 1900-01-01). Breach of the art. 23 duty to communicate:
250-1 000 €. -/
def coimaNoCommunication : Frame := ⟨25000, 100000⟩

theorem art33_frames_disjoint :
    (coimaUnlicensedEntity .natural).max < (coimaUnlicensedEntity .legal).min := by decide

/-! ## Art. 40: accessory suspension -/

inductive Offence
  | art32 (n : Nat)       -- art. 32 n.º n
  | art33 | art34 | art35 | art36 | art37 | art38 | art39
  deriving DecidableEq, Repr

/-- Source: DLR 23/2006/A [corpo] art. 40 n.º 1, n.º 2 (vigor 1900-01-01). Admissible suspension of authorisations,
licences and alvarás, in years `(min, max)`: 2-5 years for art. 32 n.os 1-4; up to 2 years for art. 34, 36 or 37
committed within one year of the first final conviction or voluntary payment; otherwise none. -/
def suspensionRange (o : Offence) (repeatWithinYear : Bool) : Option (Nat × Nat) :=
  match o with
  | .art32 n => if 1 ≤ n ∧ n ≤ 4 then some (2, 5) else none
  | .art34 | .art36 | .art37 => if repeatWithinYear then some (0, 2) else none
  | _ => none

/-- A child-seat offence's suspension floor equals the cap for a repeated unlicensed-vehicle offence. -/
theorem art40_safety_floor_ge_repeat_cap :
    (suspensionRange (.art32 2) false).map Prod.fst = some 2 ∧
      (suspensionRange .art34 true).map Prod.snd = some 2 ∧
      suspensionRange .art34 false = none ∧
      (coimaRetentionCapacity 1).max < coimaUnlicensedVehicle.max := by decide

/-! ## Art. 42: proceeds -/

/-- Source: DLR 23/2006/A [corpo] art. 42 n.º 1, n.º 2 (vigor 2016-04-27). Split of the coima proceeds (exact, units
of 10⁻⁵ cent): 20 % to the inspecting entity (revenue of the Region if it belongs to the regional administration),
80 % to the FRTT. Returns (inspector, region, FRTT). -/
def proceedsSplit (amount : Cents) (inspectorRegional : Bool) : Int × Int × Int :=
  let twenty := scaled amount 20000
  if inspectorRegional then (0, twenty, scaled amount 80000) else (twenty, 0, scaled amount 80000)

theorem art42_split_total (a : Cents) (r : Bool) :
    let s := proceedsSplit a r; s.1 + s.2.1 + s.2.2 = scaled a 100000 := by
  cases r <;> simp [proceedsSplit, scaled] <;> omega

/-! ## Arts. 46, 47: regulation and transitional regime -/

/-- Source: DLR 23/2006/A [corpo] art. 48 (vigor 1900-01-01). Entry into force on the day after publication (DR of
2006-06-12); default value only, see header. -/
def entryIntoForceDayAfterPublication : Date := (Date.mk 2006 6 12).addDays 1

/-- Source: DLR 23/2006/A [corpo] art. 46 (vigor 1900-01-01). Regulations due within 120 days from entry into
force. -/
def regulationDeadline (entry : Date) : Date := entry.addDays 120

/-- Source: DLR 23/2006/A [corpo] art. 47 n.º 1 (vigor 1900-01-01). Companies below the art. 21 capital must raise
it within one year of entry into force, under penalty of suspension and then cessation of their concessions. -/
def capitalTransitionBreached (entry today : Date) (capital : Cents) (vehicles : Nat) : Bool :=
  decide (plusYears entry 1 < today) && !capitalOk capital vehicles

/-- Source: DLR 23/2006/A [corpo] art. 47 n.º 2 (vigor 1900-01-01). Until 2009-12-31 the age limit does not apply to
vehicles meeting the safety and transport conditions. Combined with art. 29 n.º 2 b). -/
def vehicleAgeOk (firstRegistration today : Date) (meetsSafetyConditions : Bool) : Bool :=
  (decide (today ≤ ⟨2009, 12, 31⟩) && meetsSafetyConditions) ||
    decide (today ≤ plusYears firstRegistration 20)

/-- Source: DLR 23/2006/A [corpo] art. 47 n.º 3 (vigor 1900-01-01). Until 2007-12-31, vehicles registered before
2000 without belt/retention anchor points by construction may carry children, except in the front seat. -/
def pre2000VehicleSeatAllowed (registrationYear : Nat) (noAnchorPoints frontSeat : Bool) (today : Date) : Bool :=
  registrationYear < 2000 && noAnchorPoints && decide (today ≤ ⟨2007, 12, 31⟩) && !frontSeat

/-- Source: DLR 23/2006/A [corpo] art. 47 n.º 4 (vigor 1900-01-01). Until 2011-12-31, heavy passenger vehicles
without tachograph acquired before entry into force may carry children. -/
def noTachographAllowed (acquired entry today : Date) : Bool :=
  decide (acquired < entry) && decide (today ≤ ⟨2011, 12, 31⟩)

/-- All transitional reliefs are spent at the DB snapshot. -/
theorem art47_spent (r : Date) (y : Nat) (a e : Date) (s nf f : Bool) :
    vehicleAgeOk r snapshot s = decide (snapshot ≤ plusYears r 20) ∧
      pre2000VehicleSeatAllowed y nf f snapshot = false ∧
      noTachographAllowed a e snapshot = false := by
  have h09 : decide (snapshot ≤ (⟨2009, 12, 31⟩ : Date)) = false := by decide
  have h07 : decide (snapshot ≤ (⟨2007, 12, 31⟩ : Date)) = false := by decide
  have h11 : decide (snapshot ≤ (⟨2011, 12, 31⟩ : Date)) = false := by decide
  simp only [vehicleAgeOk, pre2000VehicleSeatAllowed, noTachographAllowed, h09, h07, h11, Bool.false_and,
    Bool.and_false, Bool.false_or, and_self]

end Law.Acts.DLR_23_2006_A.P007
