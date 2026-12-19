import Law.Common

/-!
# Decreto 9/2020 (regulation of the state of emergency, November 2020): arts. 5, 16, 19, 21, 27, 34, 37, 44

## Articles formalized
* art. 5: body-temperature checks (lawful measurement, ban on recording linked to identity unless expressly
  authorised, refusal of access on refusal or ≥ 38 ºC, justified absence of the worker kept out for fever).
* art. 16: conditions for restaurants (50 % occupancy or barriers + 1.5 m between tables, no new admissions from
  00:00, closing at 01:00, booking, groups of at most six; four within 300 m of schools until 20:00 of business days
  and in food-courts).
* art. 19: private vehicles with more than five seats (two thirds of capacity unless one household; mask or visor).
* art. 21: RT-PCR test within 72 h before boarding, test on arrival for nationals / residents / diplomats, the
  38 ºC airport screening (not in the Madeira and Azores airports, n.º 8) and the conditions to leave the airport.
* art. 27: conditions for cultural venues (seat gap and staggered rows, 2 m stage distance, 1.5 m outdoor
  distancing, no food or drink inside the halls).
* art. 34: events in moderate-risk municipalities (six persons unless one household; family events 50, except
  weddings and baptisms scheduled by 23:59 of 2020-10-14 with the celebrant's declaration; ministerial authorisation;
  cultural events under art. 27).
* art. 37: closing times in high-risk municipalities (22:00; 22:30 for restaurants, cultural venues and federated
  sport; 01:00 for delivery-only restaurants; the mayor may only reduce, with favourable opinions).
* art. 44: weekend / holiday suspension outside 08:00-13:00 (08:00-15:00 on 30 November and 7 December) in
  very-high / extreme-risk municipalities, its exceptions, habitual opening before 08:00 and 24-hour establishments.

## Modelling choices and readings
* Times of day are minutes from the midnight that starts the trading day; times after midnight continue past 1440
  (00:00 of the next day = 1440, 01:00 = 1500). Temperatures are tenths of a degree (38 ºC = 380). Distances are
  centimetres (except the 300 m radius, in metres). Test ages are whole hours before boarding.
* "encerram até às X" / "encerrem à X": operating at minute `t` is allowed only if `t < X`. `none` = no closing time.
* Judgments (DGS instructions observed, "se a avaliação da situação o justificar", inclusion of the origin country by
  despacho, mayor's decisions, "situações devidamente justificadas") are Boolean inputs. The capacity of art. 133.º of
  the annex to DL 10/2015 (art. 16 n.º 1 b)) is a parameter.
* Art. 34 n.º 3: "até às 23:59 h do dia 14 de outubro de 2020" is read as any scheduling on or before that day.
* Art. 19: "com dois terços da sua capacidade" is read as at most two thirds (3·occupants ≤ 2·seats).
* Art. 44 n.º 1: "30 de novembro e 7 de dezembro" carry no year; they are a Boolean input `specialDay`, taking the
  08:00-15:00 window instead of 08:00-13:00.
* Art. 44 n.ºs 3 and 5 overlap for 24-hour establishments (whose habitual opening is arguably before 08:00); n.º 5 is
  read as the special rule: reopening from 08:00.

## Findings
None.

## Notes (not findings)
* Art. 19 creates a cliff: a five-seat car may carry five people of different households, a six-seat vehicle only
  four (`art19_six_seater_carries_fewer`). Deliberate capacity-based rule.
* Art. 5 n.º 7 justifies the absence only for exclusion under n.º 6 b) (fever), not under a) (refusal to be
  measured) (`art5_refusal_without_fever_not_justified`). Art. 5 n.º 6 b) and art. 21 n.º 5 use the same threshold.
* Art. 37 n.º 1 a) (22:30) is stricter than art. 16 n.º 1 c)-d) (00:00 / 01:00), as art. 16 n.º 1 allows ("regras
  especiais mais restritivas"); the delivery-only exception of art. 37 n.º 1 b) keeps the 01:00 of art. 16 n.º 1 d)
  (`art37_restaurant_stricter_than_art16`).
* Art. 44 n.º 2 c) reads "ao abrigo do 35.º, aplicável por força do artigo 40.º" (missing "artigo"): drafting slip,
  no effect; the authorised-trip condition is a Boolean input.
* Art. 44 n.º 2 b) take-away / delivery exception has no time limit inside art. 44.

## Left out
* Art. 16 n.ºs 2, 4, 6 (reference to arts. 33, 37, 42; terraces under art. 18; licence dispensation and consent of
  workers), art. 21 n.ºs 3, 6 (who performs the tests), art. 27 n.º 1 a), d)-h), art. 34 n.ºs 2 a), c), 4, 5
  (DGS guidance, references to arts. 13 and 16, risk assessment): competence, guidance or reference with no
  decidable condition.
-/

namespace Law.Acts.Decreto_9_2020.P007

/-! ## Art. 5 — body temperature -/

/-- Source: Decreto 9/2020 [decreto] art. 5 n.º 6 b) (vigor 1900-01-01). Fever threshold: ≥ 38 ºC, in tenths. -/
def feverThreshold : Nat := 380

/-- Whether a measured temperature reaches the threshold (`none`: no measurement). -/
def hasFever (temp : Option Nat) : Bool :=
  match temp with | some t => decide (feverThreshold ≤ t) | none => false

/-- Source: Decreto 9/2020 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Access to a place of n.º 1 may be refused if
the person refuses the measurement (a) or measures ≥ 38 ºC (b). -/
def accessMayBeRefused (refusesMeasurement : Bool) (temp : Option Nat) : Bool :=
  refusesMeasurement || hasFever temp

/-- Source: Decreto 9/2020 [decreto] art. 5 n.º 7 (vigor 1900-01-01). A worker kept out of the workplace under
n.º 6 b) (fever) has a justified absence; exclusion for refusing the measurement (a) is not covered. -/
def absenceJustified (isWorker refusedAccess : Bool) (temp : Option Nat) : Bool :=
  isWorker && refusedAccess && hasFever temp

/-- Source: Decreto 9/2020 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Recording the temperature linked to the
person's identity is forbidden unless the person expressly authorises it. -/
def recordingLinkedToIdentityAllowed (expressConsent : Bool) : Bool := expressConsent

/-- Source: Decreto 9/2020 [decreto] art. 5 n.ºs 1, 2, 4 (vigor 1900-01-01). A measurement is lawful at access to a
place listed in n.º 1 (or on a citizen of art. 6, n.º 2), by non-invasive means, by a worker serving the entity
responsible for the place, with adequate equipment keeping no memory or records, and with no physical contact. -/
def measurementLawful (placeListed personOfArt6 nonInvasive byEntityWorker equipmentAdequate
    equipmentHasMemory physicalContact : Bool) : Bool :=
  (placeListed || personOfArt6) && nonInvasive && byEntityWorker && equipmentAdequate &&
    !equipmentHasMemory && !physicalContact

theorem art5_refusal_without_fever_not_justified (w : Bool) :
    absenceJustified w true none = false := by cases w <;> rfl

/-- Any measured temperature of at least 38 ºC makes access refusable; 37.9 ºC alone does not. -/
theorem art5_fever_refusable (t : Nat) (h : 380 ≤ t) :
    accessMayBeRefused false (some t) = true ∧ accessMayBeRefused false (some 379) = false := by
  simp [accessMayBeRefused, hasFever, feverThreshold, h]

/-! ## Art. 16 — restaurants -/

/-- Source: Decreto 9/2020 [decreto] art. 16 n.º 1 c) (vigor 1900-01-01). No new admissions from 00:00
(minute 1440 of the trading day). -/
def restaurantLastAdmission : Nat := 1440

/-- Source: Decreto 9/2020 [decreto] art. 16 n.º 1 d) (vigor 1900-01-01). Closing at 01:00 (minute 1500). -/
def restaurantClosing : Nat := 1500

/-- Source: Decreto 9/2020 [decreto] art. 16 n.º 1 b) (vigor 1900-01-01). Indoor occupancy at most 50 % of the
capacity of art. 133.º of the annex to DL 10/2015, or impermeable barriers between clients face to face and 1.5 m
(150 cm) between tables. -/
def occupancyOk (occupants capacity : Nat) (barriers : Bool) (tableGapCm : Nat) : Bool :=
  decide (2 * occupants ≤ capacity) || (barriers && decide (150 ≤ tableGapCm))

/-- Source: Decreto 9/2020 [decreto] art. 16 n.ºs 1 f), 3, 5 (vigor 1900-01-01). Largest group allowed to stay
(unless one household): four in food-courts (n.º 5) and, until 20:00 of business days, within 300 m of a basic,
secondary or higher-education establishment (n.º 3); six otherwise (n.º 1 f)). -/
def maxGroup (foodCourt businessDay : Bool) (minute distanceToSchoolM : Nat) : Nat :=
  if foodCourt || (businessDay && decide (minute < 1200) && decide (distanceToSchoolM ≤ 300)) then 4 else 6

/-- Source: Decreto 9/2020 [decreto] art. 16 n.ºs 1 f), 3, 5 (vigor 1900-01-01). Whether a group may stay. -/
def groupAllowed (sameHousehold foodCourt businessDay : Bool) (minute distanceToSchoolM size : Nat) : Bool :=
  sameHousehold || decide (size ≤ maxGroup foodCourt businessDay minute distanceToSchoolM)

/-- Source: Decreto 9/2020 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Conditions for a restaurant to operate at
minute `t`: DGS instructions (a), occupancy (b), no new admission from 00:00 (c), before 01:00 (d), prior booking
mechanisms (e). Group size (f) is `groupAllowed`. Stricter municipal rules prevail. -/
def restaurantMayOperate (dgsObserved bookingUsed : Bool) (occupants capacity : Nat) (barriers : Bool)
    (tableGapCm t : Nat) (newAdmission : Bool) : Bool :=
  dgsObserved && occupancyOk occupants capacity barriers tableGapCm &&
    (!newAdmission || decide (t < restaurantLastAdmission)) && decide (t < restaurantClosing) && bookingUsed

theorem art16_group_limit_cases (fc bd : Bool) (m d : Nat) :
    maxGroup fc bd m d = 4 ∨ maxGroup fc bd m d = 6 := by
  unfold maxGroup; split <;> simp

/-- After 20:00 the 300 m rule no longer applies: outside a food-court the limit returns to six. -/
theorem art16_after_20_six (bd : Bool) (m d : Nat) (h : 1200 ≤ m) : maxGroup false bd m d = 6 := by
  simp [maxGroup]; intro _ h'; omega

/-! ## Art. 19 — vehicles with more than five seats -/

/-- Source: Decreto 9/2020 [decreto] art. 19 (vigor 1900-01-01). A private vehicle with more than five seats may
carry at most two thirds of its capacity, unless all occupants are one household; occupants must wear a mask or
visor, save the exceptions of art. 13.º-B DL 10-A/2020 (input `maskOrExempt`). -/
def vehicleOccupancyAllowed (seats occupants : Nat) (sameHousehold maskOrExempt : Bool) : Bool :=
  (!decide (5 < seats) || sameHousehold || decide (3 * occupants ≤ 2 * seats)) &&
    (!decide (5 < seats) || maskOrExempt)

/-- Cliff: a five-seater may carry five people of different households, a six-seater only four. -/
theorem art19_six_seater_carries_fewer :
    vehicleOccupancyAllowed 5 5 false false = true ∧ vehicleOccupancyAllowed 6 5 false true = false ∧
    vehicleOccupancyAllowed 6 4 false true = true := ⟨rfl, rfl, rfl⟩

/-! ## Art. 21 — air traffic and airports -/

/-- Source: Decreto 9/2020 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Maximum age of the RT-PCR test at boarding:
72 hours. -/
def testMaxHours : Nat := 72

/-- Source: Decreto 9/2020 [decreto] art. 21 n.º 1 (vigor 1900-01-01). A passenger of a flight from a country listed
by despacho must show at departure a negative RT-PCR test taken in the 72 h before boarding; otherwise boarding and
entry are refused. `testAgeHours = none`: no negative test. -/
def boardingAllowed (originListed : Bool) (testAgeHours : Option Nat) : Bool :=
  !originListed || (match testAgeHours with | some h => decide (h ≤ testMaxHours) | none => false)

/-- Source: Decreto 9/2020 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Nationals, foreigners legally resident and
diplomatic staff posted in Portugal arriving without the test are sent, before entry, to be tested at their own
expense. -/
def testedOnArrival (originListed hasValidTest nationalResidentOrDiplomat : Bool) : Bool :=
  originListed && !hasValidTest && nationalResidentOrDiplomat

/-- Source: Decreto 9/2020 [decreto] art. 21 n.ºs 4, 8 (vigor 1900-01-01). Infrared screening of all arriving
passengers is due at the international airports managed by ANA, except in the Madeira and Azores airports. -/
def screeningDue (internationalAnaAirport autonomousRegion : Bool) : Bool :=
  internationalAnaAirport && !autonomousRegion

/-- Source: Decreto 9/2020 [decreto] art. 21 n.ºs 5, 8 (vigor 1900-01-01). Where screening is due, passengers at
≥ 38 ºC are sent at once to repeat the measurement; an RT-PCR test follows if the assessment justifies it.
Returns (remeasure, test). -/
def screeningOutcome (due : Bool) (screenedTemp : Nat) (assessmentJustifies : Bool) : Bool × Bool :=
  let remeasure := due && decide (feverThreshold ≤ screenedTemp)
  (remeasure, remeasure && assessmentJustifies)

/-- Source: Decreto 9/2020 [decreto] art. 21 n.º 7 (vigor 1900-01-01). Passengers of n.º 2, and those at ≥ 38 ºC who
take the test, may leave the airport only if they give contact data and stay in mandatory isolation at their
destination (art. 3) until the result is received. -/
def mayLeaveAirport (testedUnderN2 feverAndTested contactGiven isolationUntilResult : Bool) : Bool :=
  if testedUnderN2 || feverAndTested then contactGiven && isolationUntilResult else true

theorem art21_test_73h_refused : boardingAllowed true (some 73) = false ∧ boardingAllowed true (some 72) = true :=
  ⟨rfl, rfl⟩

/-- No fever screening consequence in the autonomous regions' airports. -/
theorem art21_no_screening_in_regions (a : Bool) (t : Nat) (j : Bool) :
    screeningOutcome (screeningDue a true) t j = (false, false) := by
  cases a <;> rfl

/-! ## Art. 27 — cultural events -/

/-- Source: Decreto 9/2020 [decreto] art. 27 n.º 1 b) ii), c) ii) (vigor 1900-01-01). Minimum distance from the
stage mouth to the first row: 2 m (200 cm). -/
def stageDistanceCm : Nat := 200

/-- Source: Decreto 9/2020 [decreto] art. 27 n.º 1 b) (vigor 1900-01-01). Indoor halls: one free seat between
non-cohabiting spectators, staggered seats in the next row, 2 m from the stage (if any). -/
def indoorSeatingOk (gapBetweenNonCohabitants staggeredRows hasStage : Bool) (stageGapCm : Nat) : Bool :=
  gapBetweenNonCohabitants && staggeredRows && (!hasStage || decide (stageDistanceCm ≤ stageGapCm))

/-- Source: Decreto 9/2020 [decreto] art. 27 n.º 1 c) (vigor 1900-01-01). Outdoor venues: seats identified in
advance, 1.5 m (150 cm) between spectators, 2 m from the stage (if any). -/
def outdoorSeatingOk (seatsIdentified : Bool) (spectatorGapCm : Nat) (hasStage : Bool) (stageGapCm : Nat) : Bool :=
  seatsIdentified && decide (150 ≤ spectatorGapCm) && (!hasStage || decide (stageDistanceCm ≤ stageGapCm))

/-- Source: Decreto 9/2020 [decreto] art. 27 n.º 2 (vigor 1900-01-01). No food or drink inside the halls; the
venue's café / restaurant areas follow the DGS guidance for restaurants. -/
def consumptionAllowed (insideHall dgsObserved : Bool) : Bool := !insideHall && dgsObserved

/-! ## Art. 34 — events, moderate risk -/

/-- Source: Decreto 9/2020 [decreto] art. 34 n.º 3 (vigor 1900-01-01). Cut-off for scheduling weddings and baptisms
exempt from the 50-person limit: 2020-10-14 (until 23:59). -/
def schedulingCutoff : Law.Date := ⟨2020, 10, 14⟩

/-- Event categories of art. 34. -/
inductive EventKind
  | generic          -- n.º 1
  | religious        -- n.º 2 a)
  | family           -- n.º 2 b), other than weddings / baptisms
  | weddingBaptism   -- n.º 2 b)
  | corporate        -- n.º 2 c)
  | cultural         -- n.º 7, under art. 27
  deriving DecidableEq, Repr

/-- Source: Decreto 9/2020 [decreto] art. 34 n.ºs 1, 2 b), 3, 7 (vigor 1900-01-01). Numerical cap: six (n.º 1);
50 for family events (n.º 2 b)), lifted for weddings and baptisms scheduled by 2020-10-14 and proved by the
celebrant's declaration (n.º 3); none set here for religious and corporate events (DGS guidance) and cultural events
(art. 27). -/
def eventCap (k : EventKind) (scheduled : Law.Date) (declaration : Bool) : Option Nat :=
  match k with
  | .generic => some 6
  | .family => some 50
  | .weddingBaptism => if decide (scheduled.key ≤ schedulingCutoff.key) && declaration then none else some 50
  | .religious | .corporate | .cultural => none

/-- Source: Decreto 9/2020 [decreto] art. 34 n.ºs 1, 6 (vigor 1900-01-01). Whether a gathering is allowed: one
household (n.º 1), within the cap, or authorised jointly by the ministers of internal administration and health in
duly justified situations (n.º 6). -/
def eventAllowed (k : EventKind) (scheduled : Law.Date) (declaration sameHousehold ministerialAuth : Bool)
    (people : Nat) : Bool :=
  ministerialAuth || (k == .generic && sameHousehold) ||
    (match eventCap k scheduled declaration with | some c => decide (people ≤ c) | none => true)

theorem art34_wedding_after_cutoff_capped :
    eventAllowed .weddingBaptism ⟨2020, 10, 15⟩ true false false 51 = false ∧
    eventAllowed .weddingBaptism ⟨2020, 10, 14⟩ true false false 51 = true ∧
    eventAllowed .weddingBaptism ⟨2020, 10, 14⟩ false false false 51 = false := by decide

/-! ## Art. 37 — closing times, high risk -/

/-- Establishment categories used by arts. 37 and 44. -/
inductive Kind
  | general            -- retail / services (also in shopping centres)
  | restaurantOnSite
  | delivery           -- restaurant, home delivery only
  | takeAway           -- restaurant, at the door, no public access
  | cultural
  | sportsFederated    -- sports installations for federated sport
  deriving DecidableEq, Repr

/-- Source: Decreto 9/2020 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Closing time in a high-risk municipality:
22:00 for retail and services (n.º 1); 22:30 for restaurants (a), cultural venues (c) and federated sports
installations (d); 01:00 for delivery-only restaurants (b). Take-away has no separate exception and follows the
restaurant rule. -/
def highRiskClose : Kind → Nat
  | .general => 1320
  | .restaurantOnSite => 1350
  | .takeAway => 1350
  | .delivery => 1500
  | .cultural => 1350
  | .sportsFederated => 1350

/-- Source: Decreto 9/2020 [decreto] art. 37 n.º 2 (vigor 1900-01-01). The mayor may change the time only by
reducing it, with favourable opinions of the local health authority and the security forces. -/
def highRiskReductionValid (k : Kind) (newClose : Nat) (healthOpinion policeOpinion : Bool) : Bool :=
  healthOpinion && policeOpinion && decide (newClose ≤ highRiskClose k)

/-- Art. 37 is stricter than the general restaurant closing of art. 16 for on-site service, and equal for delivery. -/
theorem art37_restaurant_stricter_than_art16 :
    highRiskClose .restaurantOnSite < restaurantClosing ∧ highRiskClose .delivery = restaurantClosing :=
  ⟨by decide, rfl⟩

/-! ## Art. 44 — weekends and holidays, very-high and extreme risk -/

/-- Source: Decreto 9/2020 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Start of the permitted window: 08:00. -/
def windowOpen : Nat := 480

/-- Source: Decreto 9/2020 [decreto] art. 44 n.º 1 (vigor 1900-01-01). End of the permitted window: 13:00 on
Saturdays, Sundays and holidays; 15:00 on 30 November and 7 December (`specialDay`). -/
def windowClose (specialDay : Bool) : Nat := if specialDay then 900 else 780

/-- Source: Decreto 9/2020 [decreto] art. 44 n.º 2 (vigor 1900-01-01). Establishments excepted from the suspension:
food / natural / dietetic / health / hygiene retail with ≤ 200 m² and autonomous street entrance (a); restaurants,
any area, only for delivery or take-away with no public access (b); fuel stations not covered by art. 14, only for
selling fuel within the authorised trips (c). -/
def suspensionExcepted (k : Kind) (foodHealthHygieneRetail : Bool) (areaM2 : Nat) (autonomousEntrance
    fuelOnlyAuthorised notArt14 : Bool) : Bool :=
  (k == .general && foodHealthHygieneRetail && decide (areaM2 ≤ 200) && autonomousEntrance) ||
  k == .delivery || k == .takeAway ||
  (fuelOnlyAuthorised && notArt14)

/-- Source: Decreto 9/2020 [decreto] art. 44 n.ºs 1, 3, 4, 5 (vigor 1900-01-01). Start of the window for a
non-excepted establishment: its habitual opening time (as practised until Decreto 8/2020 entered into force) if
earlier than 08:00 (n.ºs 3-4); 08:00 for 24-hour establishments (n.º 5) and otherwise. -/
def windowStart (habitualOpening : Nat) (open24h : Bool) : Nat :=
  if open24h then windowOpen else min habitualOpening windowOpen

/-- Source: Decreto 9/2020 [decreto] art. 44 n.ºs 1-5 (vigor 1900-01-01). Whether a retail / services establishment
in a very-high / extreme-risk municipality may operate at minute `t` of a covered day (Saturday, Sunday, holiday,
or a special day). -/
def coveredDayMayOperate (excepted : Bool) (habitualOpening : Nat) (open24h specialDay : Bool) (t : Nat) : Bool :=
  excepted || (decide (windowStart habitualOpening open24h ≤ t) && decide (t < windowClose specialDay))

/-- Nothing that is not excepted may operate at or after 15:00, nor at or after 13:00 on an ordinary covered day. -/
theorem art44_closed_after_window (h : Nat) (o s : Bool) (t : Nat) (ht : 900 ≤ t) :
    coveredDayMayOperate false h o s t = false ∧ (780 ≤ t → coveredDayMayOperate false h o false t = false) := by
  cases s <;> simp [coveredDayMayOperate, windowClose] <;> omega

/-- Small food retail at 200 m² is excepted; at 201 m² it is not. -/
theorem art44_area_cliff :
    suspensionExcepted .general true 200 true false false = true ∧
    suspensionExcepted .general true 201 true false false = false := ⟨rfl, rfl⟩

/-- A shop habitually opening at 07:00 may open at 07:00; a 24-hour one only from 08:00. -/
theorem art44_early_vs_24h :
    coveredDayMayOperate false 420 false false 420 = true ∧
    coveredDayMayOperate false 0 true false 420 = false := ⟨rfl, rfl⟩

end Law.Acts.Decreto_9_2020.P007
