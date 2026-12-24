import Law.Common

/-!
# DL 181/2012 — rent-a-car and vehicle sharing, batch 007

## Articles formalized
[corpo] 1 (scope, exclusions, long-term = 12 months or more), 2 (vehicle categories per activity, sharing
= at most 12 h and 100 km), 3 (comunicação prévia, 20 business days, tacit habilitation),
4 (cumulative access requirements, minimum fleet 7 / 3, contributory proof after 3 months of registration,
nine-month provisional permit, 30 business days to report changes), 6 (vehicle requirements: registration,
title, age at most five years extendable by 1-year steps to two more, 10 % EURO 6, sublease, parking),
10 (prior filing of standard terms, AMT 20 business days, silence = favourable),
11 / 11-A (reservation information, 15-day refund unless not imputable), 12 (lessor duties: free 24-h
assistance, equivalent or higher-range vehicle at no cost), 14 / 14-A (two-year contract registers),
18 (coima frames), 20 (interdiction up to two years), 22 (split of coima proceeds 60/20/20),
27 (entry into force 180 days after publication).

## Modelling choices and readings
* Periods in business days (dias úteis) are taken as an elapsed business-day count (`Nat`) supplied by the
  caller; calendar periods use `Law.Date`. Months are added on the same day number (`addMonths`, day not
  normalised; immaterial for the comparisons made).
* Art. 18 n.º 1: «de (euro) 1500 a (euro) 2500, no caso de pessoas singulares, ou até (euro) 7500,
  no caso de pessoas coletivas» gives no separate minimum for legal persons; we read the 1 500 €
  minimum as shared.
* Art. 17 n.º 2 (halving of both limits for attempt and negligence) is used for the coima frames and
  defined locally with its own Source line.
* Art. 4 n.º 2 b) «salvo se já se encontrar cumprido o limite referido na alínea anterior» is read as: an
  operator already holding 7 light passenger cars needs no separate minimum of 3 for other categories.
* Judgment elements (idoneidade, «motivo imputável», AMT finding clauses non-conforming, inspection result)
  are `Bool` inputs.
* Publication date 2012-08-06 is from the DB header of the act; entry into force = 2013-02-02.

## Findings
1. Art. 4 n.º 7: the IMT notifies the provisional permit «no prazo definido no n.º 2 do artigo anterior»,
   but art. 3 n.º 2 (portal integration) sets no period; the 20 business days are in art. 3 n.º 3. Read
   literally, the notification has no deadline (`art4n7_literal_deadline_none`, `art4n7_readings_differ`).
2. Art. 4 n.º 6 grants a provisional permit for nine months to an applicant lacking only the minimum fleet,
   while art. 18 n.º 3 a) fines «a inexistência do número mínimo de veículos ... por período superior a 180
   dias». An operator holding a valid provisional permit is fineable from day 181 to the end of month nine
   (`provisional_holder_fineable`). Depends on reading the 180 days as running during the provisional period.

## Notes (not findings)
* Art. 1 n.º 3 and art. 4 n.º 6-7 still speak of a «permissão administrativa», while art. 3 (vigor
  2026-06-23) replaced it by a comunicação prévia com prazo; art. 10 n.º 1 still names the Balcão do
  Empreendedor while art. 3 n.º 1 names gov.pt. Terminology lag only.
* Art. 18 n.º 3 h) fines breaches of art. 11 n.º 1 and 3 and art. 11-A n.º 1 and 4; the 15-day refund duties
  (art. 11 n.º 2, art. 11-A n.º 3) are not listed (`refund_breach_not_fined`). Civil liability remains
  (the articles say so), so noted only.
* Art. 14 n.º 2 is always satisfiable from the art. 14 n.º 1 register (`art14_demand_covered`).
* Art. 6 n.º 2 caps the extended vehicle age at seven years (`max_vehicle_age`).

## Left out
Art. 3 n.º 2, 5-10 (digital channels, signatures, payment platform, public list), art. 10 n.º 3, 7, 8
(AMT review procedure), art. 11 n.º 1 / 11-A n.º 1 information lists (encoded as a single completeness
flag), art. 12 n.º 2 and 4, art. 14 n.º 3-4, art. 14-A n.º 2 (information powers).
-/

namespace Law.Acts.DL_181_2012.P007

open Law

/-! ## Art. 1 — scope -/

/-- Kind of contract considered for the scope of the decree-law. -/
inductive ContractKind
  | rental            -- ordinary rental of a passenger vehicle without driver
  | financialLease     -- locação financeira
  | privateSharing     -- non-public sharing, e.g. internal fleet management
  | touristAnimation   -- under DL 108/2009 (animação turística)
  deriving DecidableEq, Repr

/-- Source: DL 181/2012 [corpo] art. 1 n.º 5 (vigor 2026-06-23). Long-term rental: 12 months or more. -/
def isLongTerm (months : Nat) : Bool := months ≥ 12

/-- Source: DL 181/2012 [corpo] art. 1 n.º 2 (vigor 2026-06-23). Source: DL 181/2012 [corpo] art. 1 n.º 4 (vigor 2026-06-23).
Scope: established in Portugal, and not excluded by n.º 4 a)-d) (long-term rental, n.º 4 c), per n.º 5;
`accessoryServices`: contract includes services accessory to the rental, also excluded by n.º 4 c)). -/
def inScope (establishedInPT : Bool) (k : ContractKind) (months : Nat) (accessoryServices : Bool) : Bool :=
  establishedInPT && k == .rental && !isLongTerm months && !accessoryServices

/-- Source: DL 181/2012 [corpo] art. 1 n.º 3 (vigor 2026-06-23). Platforms facilitating rentals may be used
only if their operators hold the IMT access title. -/
def platformMayBeUsed (operatorHoldsTitle : Bool) : Bool := operatorHoldsTitle

theorem eleven_months_in_scope : inScope true .rental 11 false = true := by decide
theorem twelve_months_out_of_scope : inScope true .rental 12 false = false := by decide

/-! ## Art. 2 — vehicles and sharing -/

inductive VehicleCat
  | lightPassenger | motorcycle | moped | tricycle | quadricycle | bicycle
  deriving DecidableEq, Repr

inductive Activity | rentACar | sharing
  deriving DecidableEq, Repr

/-- Source: DL 181/2012 [corpo] art. 2 n.º 1 (vigor 2018-07-01). Source: DL 181/2012 [corpo] art. 2 n.º 2 (vigor 2018-07-01).
Source: DL 181/2012 [corpo] art. 2 n.º 5 (vigor 2018-07-01).
Vehicles that may be rented: n.º 1 list for both; bicycles only in sharing; special vehicles as defined by IMT. -/
def mayBeRented (a : Activity) (c : VehicleCat) (specialDefinedByIMT : Bool := false) : Bool :=
  specialDefinedByIMT ||
  match c with
  | .bicycle => a == .sharing
  | _ => true

/-- Source: DL 181/2012 [corpo] art. 2 n.º 4 (vigor 2018-07-01). Short duration / short distance: use of at
most 12 hours, during which the vehicle should not travel more than 100 km. -/
def isShortUse (hours km : Nat) : Bool := hours ≤ 12 && km ≤ 100

theorem bicycle_only_sharing :
    mayBeRented .rentACar .bicycle = false ∧ mayBeRented .sharing .bicycle = true := by decide

/-- The sharing short-use ceiling (12 h) is far below the long-term threshold of art. 1 n.º 5: the two
categories cannot overlap. -/
theorem short_use_not_long_term (h km : Nat) (hs : isShortUse h km = true) :
    isLongTerm (h / (24 * 28)) = false := by
  simp [isShortUse, isLongTerm] at *
  have : h / (24 * 28) = 0 := Nat.div_eq_of_lt (by omega)
  omega

/-! ## Art. 3 — comunicação prévia com prazo -/

/-- Source: DL 181/2012 [corpo] art. 3 n.º 3 (vigor 2026-06-23). IMT verification period: 20 business days. -/
def imtVerificationDays : Nat := 20

/-- Source: DL 181/2012 [corpo] art. 3 n.º 4 (vigor 2026-06-23). Source: DL 181/2012 [corpo] art. 3 n.º 1 (vigor 2026-06-23).
After a comunicação prévia, the operator may start once the 20 business days elapsed without contrary
pronouncement by IMT (without prejudice to art. 10). -/
def mayStartActivity (communicated : Bool) (businessDaysElapsed : Nat) (imtObjected : Bool) : Bool :=
  communicated && businessDaysElapsed ≥ imtVerificationDays && !imtObjected

/-- Paragraphs of art. 3, with the period each sets (if any). -/
inductive Art3Para | n1 | n2 | n3 | n4
  deriving DecidableEq, Repr

/-- Source: DL 181/2012 [corpo] art. 3 n.º 2 (vigor 2026-06-23). n.º 2 (portal integration) sets no period;
only n.º 3 does (20 business days). -/
def art3Period : Art3Para → Option Nat
  | .n3 => some imtVerificationDays
  | _ => none

/-! ## Art. 4 — access requirements -/

/-- Source: DL 181/2012 [corpo] art. 4 n.º 2 (vigor 2026-06-23). Minimum fleet (owned or financially leased):
7 light passenger cars if renting them; 3 of other categories if renting those, unless 7 cars are held. -/
def minFleetMet (rentsCars rentsOthers : Bool) (cars others : Nat) : Bool :=
  (!rentsCars || cars ≥ 7) && (!rentsOthers || others ≥ 3 || cars ≥ 7)

/-- Source: DL 181/2012 [corpo] art. 4 n.º 1 (vigor 2026-06-23). Source: DL 181/2012 [corpo] art. 4 n.º 3 (vigor 2026-06-23).
Cumulative access requirements. Contributory proof (d) only if registered for more than 3 months; a fixed
establishment (c) only for rent-a-car; sharing adds n.º 3 a)-d) (`sharingExtras`). -/
def accessRequirements (a : Activity) (idoneo fleetOK hasFixedEstablishment : Bool)
    (monthsRegistered : Nat) (contributionsRegular sharingExtras : Bool) : Bool :=
  idoneo && fleetOK &&
  (a != .rentACar || hasFixedEstablishment) &&
  (monthsRegistered ≤ 3 || contributionsRegular) &&
  (a != .sharing || sharingExtras)

/-- Outcome of the IMT verification. -/
inductive AccessOutcome | granted | provisional | refused
  deriving DecidableEq, Repr

/-- Source: DL 181/2012 [corpo] art. 4 n.º 6 (vigor 2026-06-23). If everything but the minimum fleet is met,
a provisional title for nine months is granted. -/
def accessOutcome (a : Activity) (idoneo fleetOK est : Bool) (months : Nat) (contrib extras : Bool) :
    AccessOutcome :=
  if accessRequirements a idoneo fleetOK est months contrib extras then .granted
  else if accessRequirements a idoneo true est months contrib extras then .provisional
  else .refused

/-- Same day number `k` months later (not normalised). -/
def addMonths (t : Date) (k : Nat) : Date :=
  ⟨t.y + (t.m - 1 + k) / 12, (t.m - 1 + k) % 12 + 1, t.d⟩

/-- Source: DL 181/2012 [corpo] art. 4 n.º 6 (vigor 2026-06-23). Source: DL 181/2012 [corpo] art. 4 n.º 7 (vigor 2026-06-23).
The provisional title lasts nine months from grant; failure to notify the vehicles within nine months
revokes it. -/
def provisionalValid (grant t : Date) (vehiclesNotified : Bool) : Bool :=
  vehiclesNotified || decide (t < addMonths grant 9)

/-- Source: DL 181/2012 [corpo] art. 4 n.º 7 (vigor 2026-06-23). Deadline (business days) for notifying the
provisional title, read literally as «o prazo definido no n.º 2 do artigo anterior». -/
def art4n7DeadlineLiteral : Option Nat := art3Period .n2

/-- The deadline under the corrected reading (art. 3 n.º 3). -/
def art4n7DeadlineCorrected : Option Nat := art3Period .n3

/-- Finding 1: read literally, the provisional-title notification has no deadline. -/
theorem art4n7_literal_deadline_none : art4n7DeadlineLiteral = none := rfl

theorem art4n7_readings_differ : art4n7DeadlineLiteral ≠ art4n7DeadlineCorrected := by decide

/-- Source: DL 181/2012 [corpo] art. 4 n.º 8 (vigor 2026-06-23). Changes affecting permanent requirements must
be reported within 30 business days. -/
def changeReportedInTime (businessDaysAfterChange : Nat) : Bool := businessDaysAfterChange ≤ 30

theorem seven_cars_cover_others : minFleetMet true true 7 0 = true := by decide
theorem six_cars_two_motorbikes_fail : minFleetMet true true 6 2 = false := by decide
/-- Only one element short (the fleet) yields a provisional title, never a refusal. -/
theorem fleet_only_shortfall_provisional (a : Activity) (est : Bool) (m : Nat) (c x : Bool)
    (h : accessRequirements a true true est m c x = true) :
    accessOutcome a true false est m c x = .provisional := by
  have h0 : accessRequirements a true false est m c x = false := by simp [accessRequirements]
  simp only [accessOutcome, h0, h]; rfl

/-! ## Art. 6 — vehicles -/

/-- Source: DL 181/2012 [corpo] art. 6 n.º 2 (vigor 2026-06-23). Extensions by whole years, at most two. -/
def maxExtensionYears : Nat := 2

/-- Source: DL 181/2012 [corpo] art. 6 n.º 1 (vigor 2026-06-23). Source: DL 181/2012 [corpo] art. 6 n.º 2 (vigor 2026-06-23).
Age limit (vehicles subject to registration, not special): at most 5 years from first registration, plus the
extension years granted after inspection (capped at 2). -/
def ageOK (ageYears extensionYears : Nat) : Bool :=
  ageYears ≤ 5 + min extensionYears maxExtensionYears

/-- Source: DL 181/2012 [corpo] art. 6 n.º 1 (vigor 2026-06-23). Cumulative vehicle requirements a)-d)
(age only for registered, non-special vehicles; `euro6Cars`/`cars` refer to the whole fleet). -/
def vehicleOK (registeredOrId titleOK subjectToAgeLimit : Bool) (age ext : Nat) : Bool :=
  registeredOrId && titleOK && (!subjectToAgeLimit || ageOK age ext)

/-- Source: DL 181/2012 [corpo] art. 6 n.º 1 (vigor 2026-06-23). At least 10 % of light passenger cars EURO 6. -/
def euro6ShareOK (euro6Cars cars : Nat) : Bool := 10 * euro6Cars ≥ cars

/-- Source: DL 181/2012 [corpo] art. 6 n.º 3 (vigor 2026-06-23). Sublease allowed only by a firm entitled
to rent-a-car. -/
def subleaseAllowed (sublessorIsRentACar : Bool) : Bool := sublessorIsRentACar

/-- Source: DL 181/2012 [corpo] art. 6 n.º 5 (vigor 2026-06-23). Unrented rent-a-car vehicles may park on the
public road only in places fixed for that purpose. -/
def parkingAllowed (rented onPublicRoad inFixedPlace : Bool) : Bool :=
  rented || !onPublicRoad || inFixedPlace

theorem max_vehicle_age (age ext : Nat) (h : ageOK age ext = true) : age ≤ 7 := by
  simp [ageOK, maxExtensionYears] at h; omega

theorem euro6_ten_cars_one : euro6ShareOK 1 10 = true ∧ euro6ShareOK 1 11 = false := by decide

/-! ## Art. 10 — standard terms -/

/-- Source: DL 181/2012 [corpo] art. 10 n.º 1 (vigor 2026-06-23). Copy of the standard terms must be sent to
AMT before starting, or before adopting new clauses restricting consumer rights. -/
def mustFileTerms (adhesionContract startingActivity newRestrictiveClauses : Bool) : Bool :=
  adhesionContract && (startingActivity || newRestrictiveClauses)

/-- Source: DL 181/2012 [corpo] art. 10 n.º 2 (vigor 2026-06-23). AMT may order corrections within 20 business
days; absence of notification counts as favourable. -/
def termsFavourable (amtNotifiedCorrection : Bool) (notificationBusinessDay : Nat) : Bool :=
  !(amtNotifiedCorrection && notificationBusinessDay ≤ 20)

/-! ## Art. 11 / 11-A — reservations -/

/-- Source: DL 181/2012 [corpo] art. 11 n.º 2 (vigor 2018-07-01). Source: DL 181/2012 [corpo] art. 11-A n.º 3 (vigor 2018-07-01).
On lessor's breach of a reservation, the amount paid must be returned within 15 days, unless the breach
is not attributable to the lessor. Returns `true` iff the lessor complied. -/
def refundCompliant (lessorBreached imputable refunded : Bool) (daysToRefund : Nat) : Bool :=
  !(lessorBreached && imputable) || (refunded && daysToRefund ≤ 15)

/-- Source: DL 181/2012 [corpo] art. 11 n.º 1 (vigor 2018-07-01). Source: DL 181/2012 [corpo] art. 11-A n.º 1 (vigor 2018-07-01).
Source: DL 181/2012 [corpo] art. 11-A n.º 2 (vigor 2018-07-01).
Reservation information duty (all listed items given beforehand); for bicycles in sharing, personal-
accident and civil-liability insurance must be available. -/
def reservationOK (allInfoGiven isSharedBicycle insuranceAvailable : Bool) : Bool :=
  allInfoGiven && (!isSharedBicycle || insuranceAvailable)

/-! ## Art. 12 — lessor duties -/

/-- Source: DL 181/2012 [corpo] art. 12 n.º 1 (vigor 2026-06-23). Source: DL 181/2012 [corpo] art. 12 n.º 3 (vigor 2026-06-23).
Free 24-hour assistance; in rent-a-car, if the booked vehicle is unavailable, an equivalent service or a
higher-range vehicle at no extra cost. -/
def lessorDutiesOK (assistanceHours : Nat) (assistanceFee : Cents) (a : Activity)
    (bookedUnavailable equivalentOrHigher : Bool) (extraCharge : Cents) : Bool :=
  assistanceHours == 24 && assistanceFee == 0 &&
  (a != .rentACar || !bookedUnavailable || (equivalentOrHigher && extraCharge == 0))

/-! ## Art. 14 / 14-A — registers -/

/-- Source: DL 181/2012 [corpo] art. 14 n.º 1 (vigor 2018-07-01). Rent-a-car contracts kept for two years from
their end (`t` = today, dates as day numbers). -/
def mustKeepRAC (endDay today : Nat) : Bool := today ≤ endDay + 730

/-- Source: DL 181/2012 [corpo] art. 14 n.º 2 (vigor 2018-07-01). AMT may demand copies of contracts concluded
in the last two years. -/
def amtMayDemand (concludedDay today : Nat) : Bool := today ≤ concludedDay + 730

/-- Source: DL 181/2012 [corpo] art. 14-A n.º 1 (vigor 2018-07-01). Sharing: contracts and uses of the last two
years kept and accessible to the user. -/
def mustKeepSharing (useDay today : Nat) : Bool := today ≤ useDay + 730

/-- Every contract AMT may demand is still in the mandatory register (end is never before conclusion). -/
theorem art14_demand_covered (c e t : Nat) (hce : c ≤ e) (h : amtMayDemand c t = true) :
    mustKeepRAC e t = true := by
  simp [amtMayDemand, mustKeepRAC] at *; omega

/-! ## Art. 17 / 18 / 20 / 22 — sanctions -/

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

inductive Person | singular | collective
  deriving DecidableEq, Repr

/-- Offence groups of art. 18 (by paragraph). -/
inductive Offence
  | n1 (letter : Char)   -- a) art. 3, b) idoneidade, c)-d) art. 6 n.º 1 a)-c), e) sublease, f) art. 7 n.º 3
  | n2 (letter : Char)   -- a) no fixed establishment, b) EURO 6 share
  | n3 (letter : Char)   -- a) fleet below minimum > 180 days, c)-l)
  | n4                   -- parking on the public road
  deriving DecidableEq, Repr

/-- Source: DL 181/2012 [corpo] art. 18 n.º 1 (vigor 2026-06-23). Source: DL 181/2012 [corpo] art. 18 n.º 2 (vigor 2026-06-23).
Source: DL 181/2012 [corpo] art. 18 n.º 3 (vigor 2026-06-23). Source: DL 181/2012 [corpo] art. 18 n.º 4 (vigor 2026-06-23).
Coima frames in cents (n.º 1 minimum read as shared by legal persons). -/
def frame : Offence → Person → Frame
  | .n1 _, .singular => ⟨150000, 250000⟩
  | .n1 _, .collective => ⟨150000, 750000⟩
  | .n2 _, _ => ⟨50000, 250000⟩
  | .n3 _, _ => ⟨25000, 125000⟩
  | .n4, _ => ⟨6000, 15000⟩

/-- Source: DL 181/2012 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Attempt and negligence are punishable, with
both limits halved. -/
def frameFor (o : Offence) (p : Person) (negligentOrAttempt : Bool) : Frame :=
  let f := frame o p
  if negligentOrAttempt then ⟨f.lo / 2, f.hi / 2⟩ else f

/-- Source: DL 181/2012 [corpo] art. 18 n.º 3 (vigor 2026-06-23). n.º 3 a): fleet below the art. 4 minimum for
more than 180 days. -/
def fleetShortfallFineable (fleetOK : Bool) (daysShort : Nat) : Bool := !fleetOK && daysShort > 180

/-- Provisions whose breach art. 18 n.º 3 h) fines: art. 11 n.º 1, 3 and art. 11-A n.º 1, 4
(encoded as (article, paragraph); 111 stands for 11-A). -/
def reservationFined : List (Nat × Nat) := [(11, 1), (11, 3), (111, 1), (111, 4)]

theorem refund_breach_not_fined : (11, 2) ∉ reservationFined ∧ (111, 3) ∉ reservationFined := by decide

/-- Source: DL 181/2012 [corpo] art. 20 (vigor 1900-01-01). Accessory interdiction for offences of arts. 17-18,
at most two years. -/
def interdictionOK (months : Nat) : Bool := months ≤ 24

/-- Source: DL 181/2012 [corpo] art. 22 (vigor 2018-07-01). Split of coima proceeds (milli-percent): State 60 %,
processing entity 20 %, inspecting entity 20 %. -/
def proceedsSplit : Rate × Rate × Rate := (60000, 20000, 20000)

theorem frames_well_formed (o : Offence) (p : Person) (n : Bool) :
    (frameFor o p n).lo ≤ (frameFor o p n).hi := by
  cases o <;> cases p <;> cases n <;> simp [frameFor, frame]

theorem split_complete : proceedsSplit.1 + proceedsSplit.2.1 + proceedsSplit.2.2 = 100000 := by decide

/-- Finding 2: a holder of a valid provisional title (granted 2026-01-05, no vehicles yet) is fineable
under art. 18 n.º 3 a) on 2026-08-05, day 212, still within the nine months. -/
theorem provisional_holder_fineable :
    let g : Date := ⟨2026, 1, 5⟩
    let t : Date := ⟨2026, 8, 5⟩
    provisionalValid g t false = true ∧
    fleetShortfallFineable false (t.toDays - g.toDays) = true := by
  decide

/-! ## Art. 27 — entry into force -/

/-- Source: DL 181/2012 [corpo] art. 27 (vigor 1900-01-01). Entry into force 180 days after publication
(2012-08-06, DB header). -/
def entryIntoForce : Date := Date.addDays ⟨2012, 8, 6⟩ 180

theorem entry_2013_02_02 : entryIntoForce = ⟨2013, 2, 2⟩ := by decide

end Law.Acts.DL_181_2012.P007
