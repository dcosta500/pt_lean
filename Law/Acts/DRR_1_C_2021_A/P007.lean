import Law.Common

/-!
# DRR 1-C/2021/A — Azores COVID-19 measures (January 2021), batch 007

Text: DB consolidated version (vigor shown by the DB as 1900-01-01 for every article).

## Articles formalized
* art. 4 (non-invasive body-temperature checks: who may measure, no contact, no identity-linked record without
  express consent, access may be refused on refusal or at ≥ 38 ºC);
* art. 6 (travel into the Azores: negative test certificate for passengers from community-transmission zones, its
  five mandatory elements, the day-6 retest for stays of 7 days or more, the eight exceptions a)–h) and which of
  them carry arrival RT-PCR + isolation; exception declarations on paper or digital, never SMS);
* art. 7 (inter-island travel: same scheme, test within 72 hours before departure, exceptions a)–k));
* arts. 10, 11, 12 (risk classes by new active cases per 100 000 inhabitants in 7 days; cumulative measures:
  gathering and table limits, restaurant hours, sports audiences, curfew and its exceptions, commercial closing,
  funerals, telework eligibility; island-wide extension at ≥ 50 % of an island's concelhos);
* art. 14 n.º 1 (Rabo de Peixe sanitary cordon window 2021-01-22 00:00 – 2021-01-30 23:59);
* art. 15 (Ponta Garça: high-risk regime plus delivery-only restaurants, same window).

## Modelling choices and readings
* Temperatures in tenths of ºC (`380` = 38,0 ºC). Hours are whole clock hours `0..23`; restaurant and commercial
  closing rules are modelled for the evening (a service at hour `h` is allowed iff `h` is before the closing hour);
  opening times are not regulated by the text.
* Risk classes (arts. 10–12 n.º 1) compare `cases * 100000` with `50 * pop` / `100 * pop`, so no rounding of the
  incidence is needed. «entre 50 e 100» is read inclusively (`classify`): the three classes then partition all
  inputs (`classify_partition`). Under an exclusive reading (`classifyExclusive`) an incidence of exactly 50 or
  exactly 100 falls in no class (`exclusive_reading_gap`). The inclusive reading is the one adopted.
* Arts. 11 n.º 2 and 12 n.º 2 apply «para além das medidas» of the lower classes: measures are cumulative and the
  most restrictive one binds (e.g. art. 10 d) still closes take-away at 22:00 in medium and high risk).
* Art. 7 «menor risco»: the destination class is strictly lower than the origin class. Art. 7 n.º 4 i), j) say
  «maior risco» where the rest of the article says «alto risco»; both are read as the high class.
* Art. 6 n.º 3 / art. 7 n.º 3 «no 6.º dia, a contar da data de realização do teste»: the test day is not counted
  (art. 279 b) CC style), so the contact day is `testDate + 6`. Stays are counted in days.
* Art. 12 n.º 2 a): «crianças até aos 12 anos» read as age ≤ 12 (as art. 6/7 n.º 4 a) «igual ou inferior a 12»);
  «desde que o requeira» is attached to the parent branch only (it follows that branch).
* Judgment calls («absolutamente imprescindíveis», «equipamento adequado», «urgência devidamente fundamentada»,
  laboratory accreditation, validation by the Autoridade de Saúde Regional, feasibility of telework) are Bool
  inputs.

## Notes (not findings)
* Art. 6 n.º 1 sets no maximum age for the test (unlike art. 7 n.º 1, «nas 72 horas antes da partida»), yet
  art. 6 n.º 4 f) speaks of «as 72 horas de validade do teste feito na origem». Read literally, art. 6 accepts a
  negative test of any age (`art6_no_recency_unlike_art7`); the 72-hour validity is presumably set in another
  instrument not read here, so this is recorded as a note, not a finding.
* Art. 7 n.º 4 f) (delay beyond 72 hours) covers only departures from high-risk islands; a medium-risk
  passenger whose test expires through a delay has no exception and must retest (`art7_delay_exception_high_only`).
* Medical-incapacity declarations: 5 working days' notice for art. 6, 2 for art. 7 (`medical_notice_art7_laxer`).
* Under the inclusive reading, one high-risk concelho on a two-concelho island extends the high-risk regime to the
  whole island (`two_concelho_island_extends`), by the literal «50 % ou mais».
* In high risk the commercial closing hour equals the curfew start on weekdays and weekends
  (`commercial_closing_matches_curfew`); restaurant dine-in closing gets strictly earlier with each class
  (`dinein_closing_monotone`).
* Ponta Garça (art. 15 n.º 1 c)) excludes take-away, which the high-risk regime allows until 22:00
  (`ponta_garca_stricter_than_high`).
* Arts. 14 and 15 n.º 2 expired at 23:59 on 2021-01-30 by their own terms; art. 14 n.º 2 (measures may be changed at
  any time) has nothing to compute and is not encoded.

## Findings
None.

## Left out
* Art. 4 n.º 4 (professional secrecy, «punível nos termos da lei»): no frame in the text.
* Art. 10 n.º 2 c), f)–i), art. 11 n.º 2 e), art. 12 n.º 2 f), g), j), k): unconditional closures/suspensions,
  recorded as Bool fields of the measure tables only where they interact with a computed rule.
* Art. 12 n.º 3 (DROAP circular): organisational.
-/

namespace Law.Acts.DRR_1_C_2021_A.P007

open Law

/-! ## Art. 4 — temperature checks -/

/-- Source: DRR 1-C/2021/A [corpo] art. 4 n.º 1 (vigor 1900-01-01). Places where non-invasive temperature checks are allowed. -/
inductive CheckPlace
  | workplaceAccess          -- a)
  | healthPrisonCareHome     -- b)
  | publicServiceOrSchool    -- c)
  | commercialCulturalSport  -- d)
  | collectiveTransport      -- e)
  deriving DecidableEq, Repr

/-- A temperature measurement as carried out. -/
structure Measurement where
  nonInvasive : Bool
  byWorkerOfResponsibleEntity : Bool   -- or an authorised agent (n.º 4)
  physicalContact : Bool
  adequateEquipment : Bool              -- judgment input
  deriving Repr

/-- Source: DRR 1-C/2021/A [corpo] art. 4 n.º 1 n.º 3 (vigor 1900-01-01). A measurement is lawful iff non-invasive, by a worker of the responsible entity, without physical contact and with adequate equipment (place is any `CheckPlace`). -/
def measurementLawful (_p : CheckPlace) (m : Measurement) : Bool :=
  m.nonInvasive && m.byWorkerOfResponsibleEntity && !m.physicalContact && m.adequateEquipment

/-- Source: DRR 1-C/2021/A [corpo] art. 4 n.º 2 (vigor 1900-01-01). Recording the temperature linked to the person's identity is allowed only with the person's express authorisation. -/
def identityRecordAllowed (expressConsent : Bool) : Bool := expressConsent

/-- Source: DRR 1-C/2021/A [corpo] art. 4 n.º 5 (vigor 1900-01-01). Fever threshold: 38,0 ºC in tenths of a degree. -/
def feverThresholdTenths : Nat := 380

/-- Source: DRR 1-C/2021/A [corpo] art. 4 n.º 5 a) b) (vigor 1900-01-01). Access may be refused iff the person refuses the measurement or measures ≥ 38 ºC (`temp` in tenths of ºC; `none` = not measured). -/
def accessMayBeRefused (refusesMeasurement : Bool) (temp : Option Nat) : Bool :=
  refusesMeasurement ||
    match temp with
    | some t => decide (feverThresholdTenths ≤ t)
    | none => false

theorem refusal_threshold_sharp :
    accessMayBeRefused false (some 379) = false ∧ accessMayBeRefused false (some 380) = true := by
  decide

/-! ## Arts. 6 and 7 — test certificates -/

/-- The content of a test certificate. -/
structure Certificate where
  identifiesPassenger : Bool
  labNamedWithCertification : Bool
  mentionsRTPCR : Bool
  testDate : Option Date
  resultNegative : Bool
  accreditedLab : Bool
  /-- Hours between the test and the departure. -/
  hoursBeforeDeparture : Nat
  deriving Repr

/-- Source: DRR 1-C/2021/A [corpo] art. 6 n.º 1 n.º 2 (vigor 1900-01-01). Certificate valid for entry into the Azores: accredited lab and the five mandatory elements a)–e); no recency limit in the text. -/
def art6CertificateValid (c : Certificate) : Bool :=
  c.accreditedLab && c.identifiesPassenger && c.labNamedWithCertification && c.mentionsRTPCR &&
    c.testDate.isSome && c.resultNegative

/-- Source: DRR 1-C/2021/A [corpo] art. 7 n.º 1 n.º 2 (vigor 1900-01-01). Certificate valid for inter-island travel: as art. 6 plus a test taken within 72 hours before departure. -/
def art7CertificateValid (c : Certificate) : Bool :=
  c.accreditedLab && c.identifiesPassenger && c.labNamedWithCertification && c.mentionsRTPCR &&
    c.testDate.isSome && c.resultNegative && decide (c.hoursBeforeDeparture ≤ 72)

/-- Art. 6 accepts a certificate that art. 7 rejects only for its age. -/
theorem art6_no_recency_unlike_art7 :
    ∃ c : Certificate, art6CertificateValid c = true ∧ art7CertificateValid c = false :=
  ⟨⟨true, true, true, some ⟨2021, 1, 1⟩, true, true, 1000⟩, by decide, by decide⟩

/-- Source: DRR 1-C/2021/A [corpo] art. 6 n.º 3 (vigor 1900-01-01). For stays of 7 or more days the passenger must contact the local health authority on day 6 counted from the test date (test day excluded); `none` if no obligation. -/
def art6RetestContactDay (stayDays : Nat) (testDate : Date) : Option Date :=
  if 7 ≤ stayDays then some (testDate.addDays 6) else none

/-- Source: DRR 1-C/2021/A [corpo] art. 7 n.º 3 (vigor 1900-01-01). Same day-6 contact rule for inter-island stays of 7 or more days. -/
def art7RetestContactDay (stayDays : Nat) (testDate : Date) : Option Date :=
  art6RetestContactDay stayDays testDate

/-- Format of an exception declaration. -/
inductive DeclFormat | paper | digital | sms
  deriving DecidableEq, Repr

/-- Source: DRR 1-C/2021/A [corpo] art. 6 n.º 5 (vigor 1900-01-01). Exception declarations only on paper or digital, never SMS (art. 7 n.º 5 is identical). -/
def declFormatAccepted : DeclFormat → Bool
  | .sms => false
  | _ => true

/-- Facts about a passenger relevant to the exceptions (arts. 6 n.º 4, 7 n.º 4). -/
structure Passenger where
  age : Nat
  healthProfOnTransferDuty : Bool
  screeningUpToDate : Bool
  hoursOutsideRegion : Nat            -- art. 6 n.º 4 b), h)
  medicalIncapacityDecl : Bool
  medicalDeclWorkingDaysAhead : Nat   -- working days between submission and travel
  medicalDeclValidated : Bool          -- validation by the Autoridade de Saúde Regional
  dischargeDeclAgeDays : Option Nat    -- clinical discharge declaration, age in days
  funeralDecl : Bool                   -- agency with seat in the Region (art. 6) / destination island (art. 7)
  deathWithin72h : Bool                -- art. 7 n.º 4 e)
  testValidityExceededByDelay : Bool   -- delay / cancellation beyond the 72 hours of the origin test
  departureAbroad : Bool               -- art. 6 n.º 4 f)
  flightCancelled : Bool               -- art. 6 n.º 4 f)
  crewNotAirsideToLandside : Bool
  crewStayedInAircraft : Bool
  deriving Repr

/-- Which exception applies (for the consequences). -/
inductive Art6Exc | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- Source: DRR 1-C/2021/A [corpo] art. 6 n.º 4 a)–h) (vigor 1900-01-01). Whether the given exception to the test obligation for entering the Azores applies. -/
def art6ExceptionApplies (p : Passenger) : Art6Exc → Bool
  | .a => decide (p.age ≤ 12)
  | .b => p.healthProfOnTransferDuty && p.screeningUpToDate && decide (p.hoursOutsideRegion ≤ 72)
  | .c => p.medicalIncapacityDecl && decide (5 ≤ p.medicalDeclWorkingDaysAhead) && p.medicalDeclValidated
  | .d => match p.dischargeDeclAgeDays with
          | some k => decide (k ≤ 90)
          | none => false
  | .e => p.funeralDecl
  | .f => (p.departureAbroad || p.flightCancelled) && p.testValidityExceededByDelay
  | .g => p.crewNotAirsideToLandside || p.crewStayedInAircraft
  | .h => decide (p.hoursOutsideRegion ≤ 72)

def allArt6Exc : List Art6Exc := [.a, .b, .c, .d, .e, .f, .g, .h]

/-- Source: DRR 1-C/2021/A [corpo] art. 6 n.º 1 n.º 4 (vigor 1900-01-01). A passenger must present a negative test iff coming from a community-transmission zone and no exception applies. -/
def art6TestRequired (fromTransmissionZone : Bool) (p : Passenger) : Bool :=
  fromTransmissionZone && !(allArt6Exc.any (art6ExceptionApplies p))

/-- Source: DRR 1-C/2021/A [corpo] art. 6 n.º 4 e) f) h) (vigor 1900-01-01). Exceptions that carry RT-PCR screening on arrival plus prophylactic isolation until the negative result (within 24 hours). -/
def art6ArrivalScreening : Art6Exc → Bool
  | .e | .f | .h => true
  | _ => false

/-- Risk class of a concelho / island. -/
inductive Risk | low | medium | high
  deriving DecidableEq, Repr

def Risk.rank : Risk → Nat
  | .low => 0 | .medium => 1 | .high => 2

/-- Inter-island exceptions. -/
inductive Art7Exc | a | b | c | d | e | f | g | h | i | j | k
  deriving DecidableEq, Repr

/-- An inter-island trip. -/
structure Trip where
  origin : Risk
  destination : Risk
  fromMainlandOrMadeira : Bool   -- art. 7 n.º 4 i)
  transitViaHigh : Bool          -- g), h), i)
  airsideToLandsideInTransit : Bool
  returnWithin72h : Bool         -- k)
  deriving Repr

/-- Source: DRR 1-C/2021/A [corpo] art. 7 n.º 4 a)–k) (vigor 1900-01-01). Whether the given exception to the inter-island test obligation applies. -/
def art7ExceptionApplies (t : Trip) (p : Passenger) : Art7Exc → Bool
  | .a => decide (p.age ≤ 12)
  | .b => p.healthProfOnTransferDuty && p.screeningUpToDate
  | .c => p.medicalIncapacityDecl && decide (2 ≤ p.medicalDeclWorkingDaysAhead) && p.medicalDeclValidated
  | .d => match p.dischargeDeclAgeDays with
          | some k => decide (k ≤ 90)
          | none => false
  | .e => p.funeralDecl && p.deathWithin72h
  | .f => t.origin == .high && p.testValidityExceededByDelay
  | .g => t.origin == .low && t.transitViaHigh && !t.airsideToLandsideInTransit
  | .h => t.origin == .low && t.transitViaHigh && t.airsideToLandsideInTransit
  | .i => t.fromMainlandOrMadeira && t.transitViaHigh && t.airsideToLandsideInTransit
  | .j => p.crewNotAirsideToLandside || (t.origin == .high && p.crewStayedInAircraft)
  | .k => t.destination == .high && t.returnWithin72h

def allArt7Exc : List Art7Exc := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k]

/-- Source: DRR 1-C/2021/A [corpo] art. 7 n.º 1 n.º 4 (vigor 1900-01-01). Test required iff boarding on a high- or medium-risk island for a lower-risk island, with no exception. -/
def art7TestRequired (t : Trip) (p : Passenger) : Bool :=
  (t.origin == .high || t.origin == .medium) && decide (t.destination.rank < t.origin.rank) &&
    !(allArt7Exc.any (art7ExceptionApplies t p))

/-- Source: DRR 1-C/2021/A [corpo] art. 7 n.º 4 e) f) h) i) k) (vigor 1900-01-01). Exceptions that carry RT-PCR screening on arrival plus isolation until the negative result. -/
def art7ArrivalScreening : Art7Exc → Bool
  | .e | .f | .h | .i | .k => true
  | _ => false

/-- An adult passenger with no exception facts. -/
def plainAdult : Passenger :=
  ⟨30, false, false, 1000, false, 0, false, none, false, false, false, false, false, false, false⟩

/-- A medium-risk passenger delayed past the test's validity has no exception, a high-risk one does. -/
theorem art7_delay_exception_high_only :
    let p := { plainAdult with testValidityExceededByDelay := true }
    art7TestRequired ⟨.medium, .low, false, false, false, false⟩ p = true ∧
    art7TestRequired ⟨.high, .low, false, false, false, false⟩ p = false := by
  decide

/-- Any medical declaration accepted under art. 6 n.º 4 c) is accepted under art. 7 n.º 4 c), not conversely. -/
theorem medical_notice_art7_laxer (t : Trip) (p : Passenger) :
    art6ExceptionApplies p .c = true → art7ExceptionApplies t p .c = true := by
  simp only [art6ExceptionApplies, art7ExceptionApplies, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨⟨h1, h2⟩, h3⟩
  exact ⟨⟨h1, by omega⟩, h3⟩

theorem medical_notice_strict :
    let p := { plainAdult with medicalIncapacityDecl := true, medicalDeclWorkingDaysAhead := 3,
                               medicalDeclValidated := true }
    art6ExceptionApplies p .c = false ∧
      art7ExceptionApplies ⟨.high, .low, false, false, false, false⟩ p .c = true := by
  decide

/-! ## Arts. 10–12 — risk classes -/

/-- Source: DRR 1-C/2021/A [corpo] art. 10 n.º 1 (vigor 1900-01-01). Low risk: fewer than 50 new active cases per 100 000 inhabitants in 7 days. -/
def isLow (cases pop : Nat) : Bool := decide (cases * 100000 < 50 * pop)

/-- Source: DRR 1-C/2021/A [corpo] art. 11 n.º 1 (vigor 1900-01-01). Medium risk: between 50 and 100 per 100 000 (inclusive reading). -/
def isMedium (cases pop : Nat) : Bool :=
  decide (50 * pop ≤ cases * 100000) && decide (cases * 100000 ≤ 100 * pop)

/-- Source: DRR 1-C/2021/A [corpo] art. 12 n.º 1 (vigor 1900-01-01). High risk: more than 100 per 100 000. -/
def isHigh (cases pop : Nat) : Bool := decide (100 * pop < cases * 100000)

/-- Classification under the inclusive reading. -/
def classify (cases pop : Nat) : Risk :=
  if isLow cases pop then .low else if isHigh cases pop then .high else .medium

/-- Exclusive reading of «entre 50 e 100»: `none` when no article applies. -/
def classifyExclusive (cases pop : Nat) : Option Risk :=
  if isLow cases pop then some .low
  else if isHigh cases pop then some .high
  else if decide (50 * pop < cases * 100000) && decide (cases * 100000 < 100 * pop) then some .medium
  else none

/-- Under the inclusive reading exactly one of the three conditions holds. -/
theorem classify_partition (c p : Nat) :
    (isLow c p = true ∧ isMedium c p = false ∧ isHigh c p = false) ∨
    (isLow c p = false ∧ isMedium c p = true ∧ isHigh c p = false) ∨
    (isLow c p = false ∧ isMedium c p = false ∧ isHigh c p = true) := by
  simp only [isLow, isMedium, isHigh, Bool.and_eq_true, Bool.and_eq_false_iff, decide_eq_true_eq,
    decide_eq_false_iff_not]
  omega

/-- The exclusive reading leaves incidences of exactly 50 and exactly 100 unclassified. -/
theorem exclusive_reading_gap :
    classifyExclusive 50 100000 = none ∧ classifyExclusive 100 100000 = none ∧
    classify 50 100000 = .medium ∧ classify 100 100000 = .medium := by
  decide

/-- Source: DRR 1-C/2021/A [corpo] art. 11 n.º 3 (vigor 1900-01-01). On an island with more than one concelho, the medium-risk measures extend to the whole island when 50 % or more of its concelhos are at medium risk. -/
def islandWideMedium (concelhos atRisk : Nat) : Bool :=
  decide (1 < concelhos) && decide (concelhos ≤ 2 * atRisk)

/-- Source: DRR 1-C/2021/A [corpo] art. 12 n.º 5 (vigor 1900-01-01). Same 50 % rule for the high-risk measures. -/
def islandWideHigh (concelhos atRisk : Nat) : Bool := islandWideMedium concelhos atRisk

theorem two_concelho_island_extends : islandWideHigh 2 1 = true ∧ islandWideHigh 3 1 = false := by
  decide

/-! ## Cumulative measures -/

/-- Source: DRR 1-C/2021/A [corpo] art. 10 n.º 2 a) (vigor 1900-01-01). Also art. 11 n.º 2 a), art. 12 n.º 2 c): maximum public gathering (non-household) 8 / 6 / 4. -/
def gatheringLimit : Risk → Nat
  | .low => 8 | .medium => 6 | .high => 4

/-- Source: DRR 1-C/2021/A [corpo] art. 10 n.º 2 b) (vigor 1900-01-01). Also art. 11 n.º 2 c), art. 12 n.º 2 d): a group may sit at one restaurant table; household groups are exempt except in high risk, where they are capped at 6. -/
def tableAllowed (r : Risk) (size : Nat) (sameHousehold : Bool) : Bool :=
  match r with
  | .low => sameHousehold || decide (size ≤ 8)
  | .medium => sameHousehold || decide (size ≤ 6)
  | .high => decide (size ≤ 4) || (sameHousehold && decide (size ≤ 6))

/-- Source: DRR 1-C/2021/A [corpo] art. 10 n.º 2 a) (vigor 1900-01-01). Also arts. 11 n.º 2 a), 12 n.º 2 c): a public gathering is allowed iff a single household or within the limit. -/
def gatheringAllowed (r : Risk) (size : Nat) (sameHousehold : Bool) : Bool :=
  sameHousehold || decide (size ≤ gatheringLimit r)

/-- Restaurant service modes. -/
inductive Service | dineIn | takeAway | delivery | hotelGuests
  deriving DecidableEq, Repr

/-- Source: DRR 1-C/2021/A [corpo] art. 10 n.º 2 d) (vigor 1900-01-01). With art. 11 n.º 2 b), art. 12 n.º 2 d) e): may a restaurant serve in mode `s` at evening hour `h`? Low: all closed from 22:00. Medium: dine-in closed from 20:00, take-away/delivery until 22:00. High: dine-in until 15:00, then only delivery/take-away (and hotel guests) until 22:00. -/
def restaurantMayServe (r : Risk) (s : Service) (h : Nat) : Bool :=
  decide (h < 22) &&
    match r, s with
    | .low, _ => true
    | .medium, .dineIn => decide (h < 20)
    | .medium, _ => true
    | .high, .dineIn => decide (h < 15)
    | .high, _ => true

/-- Dine-in closing hour per class. -/
def dineInClosing : Risk → Nat
  | .low => 22 | .medium => 20 | .high => 15

theorem dinein_closing_correct (r : Risk) (h : Nat) :
    restaurantMayServe r .dineIn h = decide (h < dineInClosing r) := by
  cases r <;> simp [restaurantMayServe, dineInClosing] <;> omega

/-- Higher risk never allows dine-in when a lower class forbids it. -/
theorem dinein_closing_monotone (r s : Risk) (h : Nat) (hr : r.rank ≤ s.rank) :
    restaurantMayServe s .dineIn h = true → restaurantMayServe r .dineIn h = true := by
  cases r <;> cases s <;> simp [restaurantMayServe, Risk.rank] at * <;> omega

/-- Source: DRR 1-C/2021/A [corpo] art. 10 n.º 2 e) (vigor 1900-01-01). Fuel stations may operate 22:00–06:00 only for selling fuel and refuelling. -/
def fuelStationNightSaleAllowed (h : Nat) (fuelOnly : Bool) : Bool :=
  if 22 ≤ h || h < 6 then fuelOnly else true

/-- Source: DRR 1-C/2021/A [corpo] art. 10 n.º 2 j) (vigor 1900-01-01). With art. 11 n.º 2 f): sports audience at most 1/4 of capacity in low risk; no audience in medium or high risk. -/
def sportsAudienceAllowed (r : Risk) (audience capacity : Nat) : Bool :=
  match r with
  | .low => decide (4 * audience ≤ capacity)
  | _ => decide (audience = 0)

/-- Source: DRR 1-C/2021/A [corpo] art. 11 n.º 2 d) (vigor 1900-01-01). Alcohol sales after 20:00 forbidden in medium/high risk unless served in a restaurant. -/
def alcoholSaleAllowed (r : Risk) (h : Nat) (restaurantService : Bool) : Bool :=
  match r with
  | .low => true
  | _ => decide (h < 20) || restaurantService

/-- Source: DRR 1-C/2021/A [corpo] art. 12 n.º 2 h) (vigor 1900-01-01). High-risk curfew: 20:00–05:00 on weekdays, 15:00–05:00 at weekends. -/
def curfewStart (weekend : Bool) : Nat := if weekend then 15 else 20

/-- Source: DRR 1-C/2021/A [corpo] art. 12 n.º 2 h) (vigor 1900-01-01). Whether hour `h` is inside the curfew. -/
def inCurfew (weekend : Bool) (h : Nat) : Bool := decide (curfewStart weekend ≤ h) || decide (h < 5)

/-- Source: DRR 1-C/2021/A [corpo] art. 12 n.º 4 a)–u) (vigor 1900-01-01). The 21 grounds that exempt a movement from the curfew. -/
inductive CurfewGround
  | health | care | emergencyShelter | essentialProfessional | vetEmergency | work | supplyTransport
  | atmSupply | infrastructureRepair | agriculture | fishingNoOtherPort | construction | shortWalk
  | petWalkNearHome | politicalOffice | airportsPorts | worship | justifiedUrgency | returnHome
  | funeralVehicle | voting
  deriving DecidableEq, Repr

/-- Source: DRR 1-C/2021/A [corpo] art. 12 n.º 2 h) n.º 4 (vigor 1900-01-01). Movement on the public road in a high-risk concelho is allowed iff outside the curfew or covered by a ground of n.º 4 (with its documentary condition met). -/
def movementAllowed (weekend : Bool) (h : Nat) (ground : Option CurfewGround) (conditionMet : Bool) : Bool :=
  !inCurfew weekend h || (ground.isSome && conditionMet)

/-- Source: DRR 1-C/2021/A [corpo] art. 12 n.º 2 i) (vigor 1900-01-01). High-risk commercial activity closes at 20:00 on weekdays and 15:00 at weekends, except pharmacies, clinics, fuel stations selling at the hatch, convenience stores, airport airside shops. -/
def commerceOpen (weekend : Bool) (h : Nat) (exemptCategory : Bool) : Bool :=
  exemptCategory || decide (h < (if weekend then 15 else 20))

/-- Source: DRR 1-C/2021/A [corpo] art. 12 n.º 2 l) (vigor 1900-01-01). High-risk funerals only until 20:00 on weekdays and 15:00 at weekends; the attendance cap set by the municipality may not exclude the close family. -/
def funeralAllowed (weekend : Bool) (h : Nat) (cap closeFamily : Nat) : Bool :=
  decide (h < (if weekend then 15 else 20)) && decide (closeFamily ≤ cap)

theorem commercial_closing_matches_curfew (w : Bool) (h : Nat) (hh : 5 ≤ h) :
    commerceOpen w h false = !inCurfew w h := by
  have h5 : ¬ h < 5 := by omega
  cases w
  · show (false || decide (h < 20)) = !(decide (20 ≤ h) || decide (h < 5))
    by_cases a : h < 20
    · have b : ¬ 20 ≤ h := by omega
      simp [a, b, h5]
    · have b : 20 ≤ h := by omega
      simp [a, b]
  · show (false || decide (h < 15)) = !(decide (15 ≤ h) || decide (h < 5))
    by_cases a : h < 15
    · have b : ¬ 15 ≤ h := by omega
      simp [a, b, h5]
    · have b : 15 ≤ h := by omega
      simp [a, b]

/-- Source: DRR 1-C/2021/A [corpo] art. 12 n.º 2 a) (vigor 1900-01-01). High-risk telework right: feasible activity and either a certified comorbidity (occupational medicine, or failing it the attending doctor) or one parent of a child aged ≤ 12 in remote schooling / closed childcare who requests it. -/
def teleworkRequired (feasible : Bool) (comorbidity occMedCert gpDecl occMedAvailable : Bool)
    (isParent : Bool) (childAge : Nat) (childAtHomeSchooling requested : Bool) : Bool :=
  feasible &&
    ((comorbidity && (occMedCert || (!occMedAvailable && gpDecl))) ||
     (isParent && decide (childAge ≤ 12) && childAtHomeSchooling && requested))

/-! ## Arts. 14 and 15 — time-limited local measures -/

/-- Source: DRR 1-C/2021/A [corpo] art. 14 n.º 1 (vigor 1900-01-01). The Rabo de Peixe cordon is in force from 00:00 on 2021-01-22 to 23:59 on 2021-01-30 (both days included). -/
def cordonInForce (d : Date) : Bool := decide ((⟨2021, 1, 22⟩ : Date) ≤ d) && decide (d ≤ (⟨2021, 1, 30⟩ : Date))

/-- Source: DRR 1-C/2021/A [corpo] art. 15 n.º 2 (vigor 1900-01-01). The Ponta Garça regime runs over the same window. -/
def pontaGarcaInForce (d : Date) : Bool := cordonInForce d

/-- Source: DRR 1-C/2021/A [corpo] art. 15 n.º 1 a) c) (vigor 1900-01-01). In Ponta Garça (while in force) the high-risk regime applies and restaurants may only deliver. -/
def pontaGarcaRestaurantMayServe (d : Date) (s : Service) (h : Nat) : Bool :=
  if pontaGarcaInForce d then s == .delivery && restaurantMayServe .high s h
  else true  -- outside the window art. 15 imposes nothing

theorem ponta_garca_stricter_than_high :
    pontaGarcaRestaurantMayServe ⟨2021, 1, 25⟩ .takeAway 16 = false ∧
      restaurantMayServe .high .takeAway 16 = true := by
  decide

theorem window_bounds :
    cordonInForce ⟨2021, 1, 21⟩ = false ∧ cordonInForce ⟨2021, 1, 22⟩ = true ∧
    cordonInForce ⟨2021, 1, 30⟩ = true ∧ cordonInForce ⟨2021, 1, 31⟩ = false := by
  decide

end Law.Acts.DRR_1_C_2021_A.P007
