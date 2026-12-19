import Law.Common

/-!
# Decreto 11/2020 (regulation of the renewed state of emergency, December 2020):
# arts. 5, 16, 19, 21, 26, 32, 33, 36, 43

## Articles formalized
* art. 5: body-temperature checks (places, lawful measurement, ban on recording linked to identity unless the person
  expressly authorises it, refusal of access, the 38 ºC threshold, justified absence of the worker).
* art. 16: conditions for restaurants (50 % occupancy or barriers + 1.5 m between tables, no new admissions from
  00:00, closing by 01:00, groups of at most six, four near schools before 20:00 on business days and in food-courts).
* art. 19: private vehicles with more than five seats (two thirds of capacity unless one household).
* art. 21: RT-PCR test within 72 h before boarding, test on arrival for nationals / residents / diplomats, the 38 ºC
  airport screening and the conditions to leave the airport.
* art. 26: conditions for cultural venues (seat gap, 2 m stage distance, 1.5 m outdoor distancing, no food inside).
* art. 32: closing between 20:00 and 23:00 in moderate-risk municipalities and its exceptions.
* art. 33: events in moderate-risk municipalities (six persons; family events 50, except weddings and baptisms
  scheduled by 23:59 of 2020-10-14).
* art. 36: closing times in high-risk municipalities (22:00; 22:30 for the listed exceptions).
* art. 43: weekend suspension outside 08:00-13:00 in very-high / extreme-risk municipalities and its exceptions.

## Modelling choices and readings
* Times of day are minutes counted from the midnight that starts the trading day; times after midnight continue past
  1440 (00:00 of the next day = 1440, 01:00 = 1500). Temperatures are tenths of a degree (38 ºC = 380). Distances
  are centimetres. Test ages are whole hours before boarding.
* A closing time `c` means the establishment may operate at minute `t` only if `t < c`. `none` = no closing time set
  by the article.
* Judgments (DGS instructions observed, "avaliação da situação o justificar", inclusion of the origin country by
  despacho, mayor's opinions) are Boolean inputs. The capacity of art. 133.º of the annex to DL 10/2015 (art. 16
  n.º 1 b)) is a parameter.
* Art. 33 n.º 3: "até às 23:59 h do dia 14 de outubro de 2020" is read as any scheduling on or before that day.
* Art. 19: "com dois terços da sua capacidade" is read as at most two thirds (3·occupants ≤ 2·seats).

## Findings
None.

## Notes (not findings)
* Art. 19 creates a cliff: a five-seat car may carry five people of different households, a six-seat vehicle only
  four, a seven-seat one also four (`art19_six_seater_carries_fewer`). Deliberate capacity-based rule.
* Art. 16 n.º 1 c)-d) and art. 32 n.º 3 a) set the same limits (no new admissions from 00:00, close by 01:00)
  (`art16_art32_restaurant_agree`); art. 36 n.º 1 a) is stricter (22:30), as art. 16 n.º 1 allows.
* High-risk closing times (art. 36) never exceed the latest moderate-risk ones (art. 32) (`art36_not_later_than_art32`).
* Art. 5 n.º 7 justifies the absence only for refusal under n.º 6 b) (fever), not under a) (refusal to be measured)
  (`art5_refusal_without_fever_not_justified`).
* Art. 5 n.º 6 b) and art. 21 n.º 5 use the same threshold (≥ 38 ºC).
* Art. 43 n.º 3 and n.º 5 overlap for 24-hour establishments (habitual opening arguably before 08:00); n.º 5 is read
  as the special rule: reopening from 08:00.

## Left out
* Art. 16 n.ºs 2, 4, 6 (reference to arts. 32/36/41, terraces under art. 18, licence dispensation), art. 21 n.ºs 3,
  6 (who performs the tests), art. 26 n.º 1 a), d)-h), art. 32 n.º 4, art. 33 n.ºs 2 a), c), 4-6: competence, guidance
  or reference with no decidable condition.
-/

namespace Law.Acts.Decreto_11_2020.P007

/-! ## Art. 5 — body temperature -/

/-- Source: Decreto 11/2020 [decreto] art. 5 n.º 6 b) (vigor 1900-01-01). Fever threshold: ≥ 38 ºC, in tenths. -/
def feverThreshold : Nat := 380

/-- Source: Decreto 11/2020 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Access to a place of n.º 1 may be refused if
the person refuses the measurement (a) or measures ≥ 38 ºC (b). `temp = none`: no measurement taken. -/
def accessMayBeRefused (refusesMeasurement : Bool) (temp : Option Nat) : Bool :=
  refusesMeasurement || (match temp with | some t => decide (feverThreshold ≤ t) | none => false)

/-- Source: Decreto 11/2020 [decreto] art. 5 n.º 7 (vigor 1900-01-01). A worker kept out of the workplace under
n.º 6 b) (fever) has a justified absence; refusal of the measurement (a) does not justify it. -/
def absenceJustified (isWorker refusedAccess : Bool) (temp : Option Nat) : Bool :=
  isWorker && refusedAccess &&
    (match temp with | some t => decide (feverThreshold ≤ t) | none => false)

/-- Source: Decreto 11/2020 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Recording the temperature linked to the
person's identity is forbidden unless the person expressly authorises it. -/
def recordingLinkedToIdentityAllowed (expressConsent : Bool) : Bool := expressConsent

/-- Source: Decreto 11/2020 [decreto] art. 5 n.ºs 1, 2, 4 (vigor 1900-01-01). A measurement is lawful at access to
a place listed in n.º 1 (or on a person of art. 6, n.º 2), by non-invasive means, by a worker serving the entity
responsible for the place, with adequate equipment that keeps no memory or records, and with no physical contact. -/
def measurementLawful (placeListed personOfArt6 nonInvasive byEntityWorker equipmentAdequate
    equipmentHasMemory physicalContact : Bool) : Bool :=
  (placeListed || personOfArt6) && nonInvasive && byEntityWorker && equipmentAdequate &&
    !equipmentHasMemory && !physicalContact

theorem art5_refusal_without_fever_not_justified (w : Bool) :
    absenceJustified w true none = false := by cases w <;> rfl

/-- Any measured temperature of at least 38 ºC makes access refusable. -/
theorem art5_fever_refusable (t : Nat) (h : 380 ≤ t) : accessMayBeRefused false (some t) = true := by
  simp [accessMayBeRefused, feverThreshold, h]

/-! ## Art. 16 — restaurants -/

/-- Source: Decreto 11/2020 [decreto] art. 16 n.º 1 c) (vigor 1900-01-01). No new admissions from 00:00
(minute 1440 of the trading day). -/
def restaurantLastAdmission : Nat := 1440

/-- Source: Decreto 11/2020 [decreto] art. 16 n.º 1 d) (vigor 1900-01-01). Closing by 01:00 (minute 1500). -/
def restaurantClosing : Nat := 1500

/-- Source: Decreto 11/2020 [decreto] art. 16 n.º 1 b) (vigor 1900-01-01). Indoor occupancy at most 50 % of the
capacity of art. 133.º of the annex to DL 10/2015, or impermeable barriers between clients face to face and 1.5 m
(150 cm) between tables. -/
def occupancyOk (occupants capacity : Nat) (barriers : Bool) (tableGapCm : Nat) : Bool :=
  decide (2 * occupants ≤ capacity) || (barriers && decide (150 ≤ tableGapCm))

/-- Source: Decreto 11/2020 [decreto] art. 16 n.ºs 1 f), 3, 5 (vigor 1900-01-01). Largest group allowed to stay
(unless all of one household): four in food-courts (n.º 5) and, until 20:00 of business days, within 300 m of a
basic, secondary or higher-education establishment (n.º 3); six otherwise (n.º 1 f)). -/
def maxGroup (foodCourt businessDay : Bool) (minute distanceToSchoolM : Nat) : Nat :=
  if foodCourt || (businessDay && decide (minute < 1200) && decide (distanceToSchoolM ≤ 300)) then 4 else 6

/-- Source: Decreto 11/2020 [decreto] art. 16 n.ºs 1 f), 3, 5 (vigor 1900-01-01). Whether a group may stay. -/
def groupAllowed (sameHousehold foodCourt businessDay : Bool) (minute distanceToSchoolM size : Nat) : Bool :=
  sameHousehold || decide (size ≤ maxGroup foodCourt businessDay minute distanceToSchoolM)

/-- Source: Decreto 11/2020 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Conditions for a restaurant to operate at
minute `t` (admitting a new client or not): DGS instructions (a), occupancy (b), no new admission from 00:00 (c),
before 01:00 (d), prior booking mechanisms (e). Group size (f) is `groupAllowed`. Stricter municipal rules prevail. -/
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

/-- Source: Decreto 11/2020 [decreto] art. 19 (vigor 1900-01-01). A private vehicle with more than five seats may
carry at most two thirds of its capacity, unless all occupants are one household; occupants must wear a mask or
visor, save the exceptions of art. 13.º-B DL 10-A/2020 (input `maskOrExempt`). -/
def vehicleOccupancyAllowed (seats occupants : Nat) (sameHousehold maskOrExempt : Bool) : Bool :=
  (!decide (5 < seats) || sameHousehold || decide (3 * occupants ≤ 2 * seats)) &&
    (!decide (5 < seats) || maskOrExempt)

/-- Cliff: a five-seater may carry five people of different households, a six-seater only four. -/
theorem art19_six_seater_carries_fewer :
    vehicleOccupancyAllowed 5 5 false false = true ∧ vehicleOccupancyAllowed 6 5 false true = false ∧
    vehicleOccupancyAllowed 7 5 false true = false ∧ vehicleOccupancyAllowed 6 4 false true = true :=
  ⟨rfl, rfl, rfl, rfl⟩

/-! ## Art. 21 — air traffic and airports -/

/-- Source: Decreto 11/2020 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Maximum age of the RT-PCR test at boarding:
72 hours. -/
def testMaxHours : Nat := 72

/-- Source: Decreto 11/2020 [decreto] art. 21 n.º 1 (vigor 1900-01-01). A passenger of a flight from a country
listed by despacho must show a negative RT-PCR test taken within the 72 h before boarding; otherwise boarding (and
entry) is refused. `testAgeHours = none`: no negative test. -/
def boardingAllowed (originListed : Bool) (testAgeHours : Option Nat) : Bool :=
  !originListed || (match testAgeHours with | some h => decide (h ≤ testMaxHours) | none => false)

/-- Source: Decreto 11/2020 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Nationals, foreigners legally resident and
diplomatic staff posted in Portugal arriving without the test are sent, before entry, to be tested at their own
expense (rather than refused). -/
def testedOnArrival (originListed hasValidTest nationalResidentOrDiplomat : Bool) : Bool :=
  originListed && !hasValidTest && nationalResidentOrDiplomat

/-- Source: Decreto 11/2020 [decreto] art. 21 n.º 5 (vigor 1900-01-01). Passengers screened at ≥ 38 ºC are sent
at once to repeat the measurement; an RT-PCR test follows if the assessment justifies it. -/
def screeningOutcome (screenedTemp : Nat) (assessmentJustifies : Bool) : Bool × Bool :=
  let remeasure := decide (feverThreshold ≤ screenedTemp)
  (remeasure, remeasure && assessmentJustifies)

/-- Source: Decreto 11/2020 [decreto] art. 21 n.º 7 (vigor 1900-01-01). Passengers of n.º 2, and those at ≥ 38 ºC
who take the test, may leave the airport only if they give contact data and stay in mandatory isolation at their
destination (art. 3) until the result is received. -/
def mayLeaveAirport (testedUnderN2 feverAndTested contactGiven isolationUntilResult : Bool) : Bool :=
  if testedUnderN2 || feverAndTested then contactGiven && isolationUntilResult else true

theorem art21_test_73h_refused : boardingAllowed true (some 73) = false := rfl

/-! ## Art. 26 — cultural events -/

/-- Source: Decreto 11/2020 [decreto] art. 26 n.º 1 b) i), c) i) (vigor 1900-01-01). Minimum distance from the stage
mouth to the first row: 2 m (200 cm). -/
def stageDistanceCm : Nat := 200

/-- Source: Decreto 11/2020 [decreto] art. 26 n.º 1 b) (vigor 1900-01-01). Indoor halls (theatres, cinemas): one
free seat between non-cohabiting spectators, staggered seats in the next row, 2 m from the stage (if any). -/
def indoorSeatingOk (gapBetweenNonCohabitants staggeredRows hasStage : Bool) (stageGapCm : Nat) : Bool :=
  gapBetweenNonCohabitants && staggeredRows && (!hasStage || decide (stageDistanceCm ≤ stageGapCm))

/-- Source: Decreto 11/2020 [decreto] art. 26 n.º 1 c) (vigor 1900-01-01). Outdoor venues: seats identified in
advance, 1.5 m (150 cm) between spectators, 2 m from the stage (if any). -/
def outdoorSeatingOk (seatsIdentified : Bool) (spectatorGapCm : Nat) (hasStage : Bool) (stageGapCm : Nat) : Bool :=
  seatsIdentified && decide (150 ≤ spectatorGapCm) && (!hasStage || decide (stageDistanceCm ≤ stageGapCm))

/-- Source: Decreto 11/2020 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Food and drink may not be consumed inside the
halls; the venue's café/restaurant areas follow DGS guidance for restaurants. -/
def consumptionAllowed (insideHall dgsObserved : Bool) : Bool := !insideHall && dgsObserved

/-! ## Art. 32 — closing times, moderate risk -/

/-- Source: Decreto 11/2020 [decreto] art. 32 n.ºs 1, 2 (vigor 1900-01-01). The closing time must lie within
[20:00, 23:00]; a time other than the one in force at entry into force needs the mayor's despacho with favourable
opinions of the local health authority and the security forces (dispensed if the existing time is in the interval). -/
def moderateClosingValid (closing : Nat) (keptExisting mayorDespacho healthOpinion policeOpinion : Bool) : Bool :=
  decide (1200 ≤ closing) && decide (closing ≤ 1380) &&
    (keptExisting || (mayorDespacho && healthOpinion && policeOpinion))

/-- Establishment categories used by arts. 32, 36 and 43. -/
inductive Kind
  | general            -- retail / services / other establishments
  | restaurantOnSite   -- restaurant, only for meals on the premises
  | delivery           -- home delivery only
  | takeAway           -- take-away at the door, no public access
  | cultural
  | sportsFederated    -- sports installations for federated sport
  | sportsOther
  deriving DecidableEq, Repr

/-- Source: Decreto 11/2020 [decreto] art. 32 n.ºs 1, 3 (vigor 1900-01-01). Latest closing time by category in a
moderate-risk municipality: 23:00 at most for the general rule (n.º 1), 01:00 for on-site restaurants (a) and for
take-away pick-up (c), none for delivery (b), cultural and sports installations (d). -/
def moderateLatestClose : Kind → Option Nat
  | .general => some 1380
  | .restaurantOnSite => some 1500
  | .takeAway => some 1500
  | .delivery => none
  | .cultural => none
  | .sportsFederated => none
  | .sportsOther => none

/-- Source: Decreto 11/2020 [decreto] art. 32 n.º 3 a) (vigor 1900-01-01). On-site restaurants: no new admissions
from 00:00. -/
def moderateRestaurantLastAdmission : Nat := 1440

theorem art16_art32_restaurant_agree :
    moderateLatestClose .restaurantOnSite = some restaurantClosing ∧
    moderateRestaurantLastAdmission = restaurantLastAdmission := ⟨rfl, rfl⟩

/-! ## Art. 33 — events, moderate risk -/

/-- Source: Decreto 11/2020 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Cut-off for scheduling weddings and baptisms
exempt from the 50-person limit: 2020-10-14 (until 23:59). -/
def schedulingCutoff : Law.Date := ⟨2020, 10, 14⟩

/-- Event categories of art. 33. -/
inductive EventKind
  | generic          -- n.º 1
  | religious        -- n.º 2 a)
  | family           -- n.º 2 b), other than weddings / baptisms
  | weddingBaptism   -- n.º 2 b)
  | corporate        -- n.º 2 c)
  | cultural         -- n.º 7, under art. 26
  deriving DecidableEq, Repr

/-- Source: Decreto 11/2020 [decreto] art. 33 n.ºs 1, 2 b), 3, 7 (vigor 1900-01-01). Numerical cap on the gathering:
six (n.º 1, unless one household); 50 for family events (n.º 2 b)), lifted for weddings and baptisms scheduled by
2020-10-14 and proved by the celebrant's declaration (n.º 3); none set here for religious, corporate (DGS guidance)
and cultural events (art. 26). -/
def eventCap (k : EventKind) (scheduled : Law.Date) (declaration : Bool) : Option Nat :=
  match k with
  | .generic => some 6
  | .family => some 50
  | .weddingBaptism => if decide (scheduled ≤ schedulingCutoff) && declaration then none else some 50
  | .religious | .corporate | .cultural => none

/-- Source: Decreto 11/2020 [decreto] art. 33 n.ºs 1, 6 (vigor 1900-01-01). Whether a gathering is allowed: one
household, within the cap, or authorised jointly by the ministers of internal administration and health (n.º 6). -/
def eventAllowed (k : EventKind) (scheduled : Law.Date) (declaration sameHousehold ministerialAuth : Bool)
    (people : Nat) : Bool :=
  ministerialAuth || (k == .generic && sameHousehold) ||
    (match eventCap k scheduled declaration with | some c => decide (people ≤ c) | none => true)

theorem art33_wedding_after_cutoff_capped :
    eventAllowed .weddingBaptism ⟨2020, 10, 15⟩ true false false 51 = false ∧
    eventAllowed .weddingBaptism ⟨2020, 10, 14⟩ true false false 51 = true := by decide

/-! ## Art. 36 — closing times, high risk -/

/-- Source: Decreto 11/2020 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Closing time in a high-risk municipality:
22:00 for retail and services (also in shopping centres); 22:30 for on-site restaurants (a), take-away pick-up (c),
cultural venues (d) and federated sports installations (e); none for delivery (b). The mayor may reduce it (n.º 2). -/
def highRiskClose : Kind → Option Nat
  | .general => some 1320
  | .restaurantOnSite => some 1350
  | .takeAway => some 1350
  | .delivery => none
  | .cultural => some 1350
  | .sportsFederated => some 1350
  | .sportsOther => some 1320

/-- Source: Decreto 11/2020 [decreto] art. 36 n.º 2 (vigor 1900-01-01). A mayor's change is valid only if it reduces
the time and has the favourable opinions of the local health authority and the security forces. -/
def highRiskReductionValid (k : Kind) (newClose : Nat) (healthOpinion policeOpinion : Bool) : Bool :=
  healthOpinion && policeOpinion &&
    (match highRiskClose k with | some c => decide (newClose ≤ c) | none => true)

/-- `b` is no later than `a` (`none` = no closing time). -/
def notLater (b a : Option Nat) : Bool :=
  match a, b with
  | none, _ => true
  | some _, none => false
  | some x, some y => decide (y ≤ x)

/-- High risk is never more permissive than moderate risk. -/
theorem art36_not_later_than_art32 (k : Kind) :
    notLater (highRiskClose k) (moderateLatestClose k) = true := by
  cases k <;> rfl

/-! ## Art. 43 — weekends, very-high and extreme risk -/

/-- Source: Decreto 11/2020 [decreto] art. 43 n.º 1 (vigor 1900-01-01). Weekend window for retail and services:
08:00 to 13:00. -/
def weekendOpen : Nat := 480
/-- Source: Decreto 11/2020 [decreto] art. 43 n.º 1 (vigor 1900-01-01). End of the weekend window: 13:00. -/
def weekendClose : Nat := 780

/-- Source: Decreto 11/2020 [decreto] art. 43 n.º 2 (vigor 1900-01-01). Establishments excepted from the weekend
suspension: food / natural / health / hygiene retail with ≤ 200 m² and autonomous street entrance (a); restaurant
delivery, any area (b); take-away until 22:30 with no public access (c); fuel stations not covered by art. 14, only
for fuel within authorised trips (d). Encoded per minute `t`. -/
def weekendExcepted (k : Kind) (foodHealthHygieneRetail : Bool) (areaM2 : Nat) (autonomousEntrance
    fuelOnlyAuthorised notArt14 : Bool) (t : Nat) : Bool :=
  (k == .general && foodHealthHygieneRetail && decide (areaM2 ≤ 200) && autonomousEntrance) ||
  k == .delivery ||
  (k == .takeAway && decide (t < 1350)) ||
  (fuelOnlyAuthorised && notArt14)

/-- Source: Decreto 11/2020 [decreto] art. 43 n.ºs 1, 3, 4, 5 (vigor 1900-01-01). Start of the weekend window for a
non-excepted establishment: its habitual opening time (as practised until Decreto 8/2020) if earlier than 08:00
(n.ºs 3-4); 08:00 for 24-hour establishments (n.º 5) and otherwise. -/
def weekendStart (habitualOpening : Nat) (open24h : Bool) : Nat :=
  if open24h then weekendOpen else min habitualOpening weekendOpen

/-- Source: Decreto 11/2020 [decreto] art. 43 n.ºs 1-5 (vigor 1900-01-01). Whether a retail / services
establishment may operate at minute `t` of a Saturday or Sunday. -/
def weekendMayOperate (excepted : Bool) (habitualOpening : Nat) (open24h : Bool) (t : Nat) : Bool :=
  excepted || (decide (weekendStart habitualOpening open24h ≤ t) && decide (t < weekendClose))

/-- Nothing that is not excepted may operate at or after 13:00. -/
theorem art43_closed_after_13 (h : Nat) (o : Bool) (t : Nat) (ht : 780 ≤ t) :
    weekendMayOperate false h o t = false := by
  simp [weekendMayOperate, weekendClose]; intro _; omega

/-- Small food retail at 200 m² is excepted; at 201 m² it is not. -/
theorem art43_area_cliff :
    weekendExcepted .general true 200 true false false 900 = true ∧
    weekendExcepted .general true 201 true false false 900 = false := ⟨rfl, rfl⟩

end Law.Acts.Decreto_11_2020.P007
