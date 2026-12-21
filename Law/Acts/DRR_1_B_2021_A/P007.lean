import Law.Common

/-!
# DRR 1-B/2021/A — Azores COVID-19 measures (mid-January 2021), batch 007

Text: DB consolidated version (vigor 1900-01-01 for arts. 4–13, 2021-01-16 for art. 18).

## Articles formalized
* art. 4 (non-invasive temperature checks: places, who measures, no contact, no identity-linked record without
  express consent; access may be refused on refusal of the measurement or at ≥ 38 ºC);
* art. 6 (travel into the Azores: negative test certificate for passengers from community-transmission zones, its
  five elements, day-6 retest for stays of 7 days or more, exceptions a)–h) and which carry arrival RT-PCR plus
  isolation; exception declarations on paper or digital, never SMS);
* art. 7 (inter-island travel from high-risk islands: test within 72 hours, same elements, exceptions a)–k));
* arts. 9, 10, 11 (risk classes by new active cases per 100 000 inhabitants in 7 days; the measures of each class:
  gathering and table limits, restaurant hours by service mode, dance venues, fuel stations at night, alcohol sales,
  sports audiences, curfew and its 19 grounds, commercial closing, telework; island-wide extension at ≥ 50 %);
* art. 13 n.º 1 (sanitary cordons from 00:00 on 2021-01-15 to 23:59 on 2021-01-22);
* art. 18 (entry into force at 00:00 on 2021-01-16, in force while the state of emergency lasts, without prejudice
  to art. 13).

## Modelling choices and readings
* Temperatures in tenths of ºC (`380` = 38,0 ºC). Hours are whole evening clock hours `0..23`; a service at hour
  `h` is allowed iff `h` is before the closing hour. Opening times are not regulated.
* Risk classes compare `cases * 100000` with `50 * pop` / `100 * pop`. «entre 50 e 100» is read inclusively, so the
  classes partition all inputs (`classify_partition`); an exclusive reading leaves exactly 50 and exactly 100
  unclassified (`exclusive_reading_gap`).
* Cumulation. Art. 11 n.º 2 applies «Para além das medidas previstas nos artigos 9.º e 10.º», so high risk carries
  the low- and medium-risk measures too, and the most restrictive binds. Art. 10 n.º 2 has no such clause: read
  literally (and *a contrario* from art. 11 n.º 2), medium risk carries only the measures listed in art. 10 n.º 2.
  This literal reading is the one encoded (`Cumulation.literal`); the alternative in which medium also carries
  art. 9 is `Cumulation.implied`.
* High-risk restaurants: dine-in until 15:00 (art. 11 e)), afterwards only take-away/delivery, or meals to hotel
  guests (art. 11 f)); the cumulated art. 10 b) still closes everything but take-away/delivery at 20:00 and
  art. 9 d) closes everything at 22:00.
* Art. 7 «menor risco»: destination class strictly lower than the origin (which art. 7 n.º 1 requires to be high).
  Art. 7 n.º 4 i), j) «maior risco» is read as the high class.
* Art. 6 n.º 3 / art. 7 n.º 3 «no 6.º dia, a contar da data de realização do teste»: test day not counted, so the
  contact day is `testDate + 6`.
* Judgment calls («absolutamente imprescindíveis», «equipamento adequado», feasibility of telework, validation by
  the Autoridade de Saúde Regional, urgency «devidamente fundamentada») are Bool inputs.

## Notes (not findings)
* Art. 6 n.º 1 sets no maximum test age, while art. 6 n.º 4 f) speaks of «as 72 horas de validade do teste feito na
  origem» (`art6_no_recency_unlike_art7`); the validity period is presumably set elsewhere.
* Art. 6 n.º 4 b) (health professionals out ≤ 72 h) is covered for the test obligation by h) (anyone out ≤ 72 h);
  its only effect is to spare them the arrival screening that h) imposes (`art6_b_spares_screening`).
* Medical-incapacity notice: 5 working days for art. 6, 2 for art. 7 (`medical_notice_art7_laxer`).
* Art. 13 starts the cordons on 2021-01-15, a day before art. 18's entry into force on 2021-01-16
  (`cordon_starts_before_entry_into_force`); art. 18 opens with «Sem prejuízo do estatuído no artigo 13.º», which
  resolves it. Art. 13 expired by its own terms at 23:59 on 2021-01-22; art. 13 n.º 2 (measures may be changed at any
  time) has nothing to compute.
* Arts. 9–11 n.º 1 count the 7 days from the diploma's entry into force; the case count is an input.
* Under the literal «50 % ou mais», one high-risk concelho on a two-concelho island extends the regime to the whole
  island (`two_concelho_island_extends`).

## Findings
* Art. 10 n.º 2 (depends on the reading) does not say whether its measures add to those of art. 9
  n.º 2, unlike art. 11 n.º 2 («Para além das medidas previstas nos artigos 9.º e 10.º»). If the
  list of art. 10 n.º 2 is exhaustive (`Cumulation.literal`), a medium-risk concelho is less
  restricted than a low-risk one: take-away and delivery may run after 22:00
  (`medium_takeaway_after_22_finding`), the public may attend sports events
  (`medium_sports_audience_finding`), dance venues may open until 20:00
  (`medium_dance_venue_finding`). If art. 10 presupposes the measures of the lower level
  (`Cumulation.implied`), as the growing risk levels suggest, the defect disappears
  (`implied_reading_monotone`).

## Left out
* Art. 4 n.º 4 (secrecy, «punível nos termos da lei»): no frame in the text.
* Art. 9 n.º 2 f)–i), art. 10 n.º 2 e), art. 11 n.º 2 g), j), k): unconditional closures, suspensions and
  recommendations with nothing to compute beyond their class (recorded as Bool flags only where needed).
-/

namespace Law.Acts.DRR_1_B_2021_A.P007

open Law

/-! ## Art. 4 — temperature checks -/

/-- Source: DRR 1-B/2021/A [corpo] art. 4 n.º 1 (vigor 1900-01-01). Places where non-invasive temperature checks are allowed. -/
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
  byWorkerOfResponsibleEntity : Bool
  physicalContact : Bool
  adequateEquipment : Bool   -- judgment input
  deriving Repr

/-- Source: DRR 1-B/2021/A [corpo] art. 4 n.º 1 n.º 3 (vigor 1900-01-01). A measurement at a listed place is lawful iff non-invasive, by a worker of the responsible entity, without physical contact and with adequate equipment. -/
def measurementLawful (_p : CheckPlace) (m : Measurement) : Bool :=
  m.nonInvasive && m.byWorkerOfResponsibleEntity && !m.physicalContact && m.adequateEquipment

/-- Source: DRR 1-B/2021/A [corpo] art. 4 n.º 2 (vigor 1900-01-01). Recording the temperature linked to identity only with the person's express authorisation. -/
def identityRecordAllowed (expressConsent : Bool) : Bool := expressConsent

/-- Source: DRR 1-B/2021/A [corpo] art. 4 n.º 5 b) (vigor 1900-01-01). Fever threshold 38,0 ºC in tenths of a degree. -/
def feverThresholdTenths : Nat := 380

/-- Source: DRR 1-B/2021/A [corpo] art. 4 n.º 5 a) b) (vigor 1900-01-01). Access may be refused iff the person refuses the measurement or measures ≥ 38 ºC (`temp` in tenths; `none` = not measured). -/
def accessMayBeRefused (refusesMeasurement : Bool) (temp : Option Nat) : Bool :=
  refusesMeasurement ||
    match temp with
    | some t => decide (feverThresholdTenths ≤ t)
    | none => false

theorem refusal_threshold_sharp :
    accessMayBeRefused false (some 379) = false ∧ accessMayBeRefused false (some 380) = true := by
  decide

/-! ## Arts. 6 and 7 — test certificates -/

structure Certificate where
  identifiesPassenger : Bool
  labNamedWithCertification : Bool
  mentionsRTPCR : Bool
  testDate : Option Date
  resultNegative : Bool
  accreditedLab : Bool
  hoursBeforeDeparture : Nat
  deriving Repr

/-- Source: DRR 1-B/2021/A [corpo] art. 6 n.º 1 n.º 2 (vigor 1900-01-01). Certificate valid for entry: accredited lab and the five elements a)–e); no recency limit in the text. -/
def art6CertificateValid (c : Certificate) : Bool :=
  c.accreditedLab && c.identifiesPassenger && c.labNamedWithCertification && c.mentionsRTPCR &&
    c.testDate.isSome && c.resultNegative

/-- Source: DRR 1-B/2021/A [corpo] art. 7 n.º 1 n.º 2 (vigor 1900-01-01). Inter-island certificate: as art. 6 plus an RT-PCR test within 72 hours before departure. -/
def art7CertificateValid (c : Certificate) : Bool :=
  c.accreditedLab && c.identifiesPassenger && c.labNamedWithCertification && c.mentionsRTPCR &&
    c.testDate.isSome && c.resultNegative && decide (c.hoursBeforeDeparture ≤ 72)

theorem art6_no_recency_unlike_art7 :
    ∃ c : Certificate, art6CertificateValid c = true ∧ art7CertificateValid c = false :=
  ⟨⟨true, true, true, some ⟨2021, 1, 1⟩, true, true, 1000⟩, by decide, by decide⟩

/-- Source: DRR 1-B/2021/A [corpo] art. 6 n.º 3 (vigor 1900-01-01). Art. 7 n.º 3 is identical. Stays of 7 or more days: contact the local health authority on day 6 from the test date (test day excluded); `none` if no obligation. -/
def retestContactDay (stayDays : Nat) (testDate : Date) : Option Date :=
  if 7 ≤ stayDays then some (testDate.addDays 6) else none

/-- Source: DRR 1-B/2021/A [corpo] art. 7 n.º 3 (vigor 1900-01-01). Same day-6 contact rule for inter-island stays. -/
def art7RetestContactDay (stayDays : Nat) (testDate : Date) : Option Date :=
  retestContactDay stayDays testDate

inductive DeclFormat | paper | digital | sms
  deriving DecidableEq, Repr

/-- Source: DRR 1-B/2021/A [corpo] art. 6 n.º 5 (vigor 1900-01-01). Art. 7 n.º 5 is identical. Exception declarations on paper or digital only, never SMS. -/
def declFormatAccepted : DeclFormat → Bool
  | .sms => false
  | _ => true

/-- Source: DRR 1-B/2021/A [corpo] art. 7 n.º 5 (vigor 1900-01-01). Inter-island exception declarations: same formats. -/
def art7DeclFormatAccepted (f : DeclFormat) : Bool := declFormatAccepted f

structure Passenger where
  age : Nat
  healthProfOnTransferDuty : Bool
  screeningUpToDate : Bool
  hoursOutsideRegion : Nat
  medicalIncapacityDecl : Bool
  medicalDeclWorkingDaysAhead : Nat
  medicalDeclValidated : Bool
  dischargeDeclAgeDays : Option Nat
  funeralDecl : Bool
  deathWithin72h : Bool
  testValidityExceededByDelay : Bool
  departureAbroad : Bool
  flightCancelled : Bool
  crewNotAirsideToLandside : Bool
  crewStayedInAircraft : Bool
  deriving Repr

inductive Art6Exc | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- Source: DRR 1-B/2021/A [corpo] art. 6 n.º 4 a)–h) (vigor 1900-01-01). Whether each exception to the entry-test obligation applies. -/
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

/-- Source: DRR 1-B/2021/A [corpo] art. 6 n.º 1 n.º 4 (vigor 1900-01-01). A negative test is required iff coming from a community-transmission zone and no exception applies. -/
def art6TestRequired (fromTransmissionZone : Bool) (p : Passenger) : Bool :=
  fromTransmissionZone && !(allArt6Exc.any (art6ExceptionApplies p))

/-- Source: DRR 1-B/2021/A [corpo] art. 6 n.º 4 e) f) h) (vigor 1900-01-01). Exceptions carrying RT-PCR screening on arrival and isolation until the negative result (max. 24 hours). -/
def art6ArrivalScreening : Art6Exc → Bool
  | .e | .f | .h => true
  | _ => false

def plainAdult : Passenger :=
  ⟨30, false, false, 1000, false, 0, false, none, false, false, false, false, false, false, false⟩

/-- Exception b) adds nothing to h) for the test, but spares the arrival screening. -/
theorem art6_b_spares_screening (p : Passenger) :
    art6ExceptionApplies p .b = true → art6ExceptionApplies p .h = true := by
  simp only [art6ExceptionApplies, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨_, h⟩; exact h

inductive Risk | low | medium | high
  deriving DecidableEq, Repr

def Risk.rank : Risk → Nat
  | .low => 0 | .medium => 1 | .high => 2

inductive Art7Exc | a | b | c | d | e | f | g | h | i | j | k
  deriving DecidableEq, Repr

structure Trip where
  origin : Risk
  destination : Risk
  fromMainlandOrMadeira : Bool
  transitViaHigh : Bool
  airsideToLandsideInTransit : Bool
  returnWithin72h : Bool
  deriving Repr

/-- Source: DRR 1-B/2021/A [corpo] art. 7 n.º 4 a)–k) (vigor 1900-01-01). Whether each exception to the inter-island test obligation applies. -/
def art7ExceptionApplies (t : Trip) (p : Passenger) : Art7Exc → Bool
  | .a => decide (p.age ≤ 12)
  | .b => p.healthProfOnTransferDuty && p.screeningUpToDate
  | .c => p.medicalIncapacityDecl && decide (2 ≤ p.medicalDeclWorkingDaysAhead) && p.medicalDeclValidated
  | .d => match p.dischargeDeclAgeDays with
          | some k => decide (k ≤ 90)
          | none => false
  | .e => p.funeralDecl && p.deathWithin72h
  | .f => t.origin == .high && p.testValidityExceededByDelay
  | .g => t.origin != .high && t.transitViaHigh && !t.airsideToLandsideInTransit
  | .h => t.origin != .high && t.transitViaHigh && t.airsideToLandsideInTransit
  | .i => t.fromMainlandOrMadeira && t.transitViaHigh && t.airsideToLandsideInTransit
  | .j => p.crewNotAirsideToLandside || (t.origin == .high && p.crewStayedInAircraft)
  | .k => t.destination == .high && t.returnWithin72h

def allArt7Exc : List Art7Exc := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k]

/-- Source: DRR 1-B/2021/A [corpo] art. 7 n.º 1 n.º 4 (vigor 1900-01-01). Test required iff boarding on a high-risk island for a lower-risk island and no exception applies. -/
def art7TestRequired (t : Trip) (p : Passenger) : Bool :=
  t.origin == .high && decide (t.destination.rank < t.origin.rank) &&
    !(allArt7Exc.any (art7ExceptionApplies t p))

/-- Source: DRR 1-B/2021/A [corpo] art. 7 n.º 4 e) f) h) i) k) (vigor 1900-01-01). Exceptions carrying RT-PCR screening on arrival and isolation until the negative result. -/
def art7ArrivalScreening : Art7Exc → Bool
  | .e | .f | .h | .i | .k => true
  | _ => false

/-- A medium-risk origin never triggers the art. 7 obligation (only high-risk islands do). -/
theorem art7_only_high_origin (t : Trip) (p : Passenger) (h : t.origin ≠ .high) :
    art7TestRequired t p = false := by
  cases t with
  | mk o d a b c e => cases o <;> simp_all [art7TestRequired]

theorem medical_notice_art7_laxer (t : Trip) (p : Passenger) :
    art6ExceptionApplies p .c = true → art7ExceptionApplies t p .c = true := by
  simp only [art6ExceptionApplies, art7ExceptionApplies, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨⟨h1, h2⟩, h3⟩
  exact ⟨⟨h1, by omega⟩, h3⟩

/-! ## Arts. 9–11 — risk classes -/

/-- Source: DRR 1-B/2021/A [corpo] art. 9 n.º 1 (vigor 1900-01-01). Low risk: fewer than 50 new active cases per 100 000 inhabitants in 7 days. -/
def isLow (cases pop : Nat) : Bool := decide (cases * 100000 < 50 * pop)

/-- Source: DRR 1-B/2021/A [corpo] art. 10 n.º 1 (vigor 1900-01-01). Medium risk: between 50 and 100 per 100 000 (inclusive reading). -/
def isMedium (cases pop : Nat) : Bool :=
  decide (50 * pop ≤ cases * 100000) && decide (cases * 100000 ≤ 100 * pop)

/-- Source: DRR 1-B/2021/A [corpo] art. 11 n.º 1 (vigor 1900-01-01). High risk: more than 100 per 100 000. -/
def isHigh (cases pop : Nat) : Bool := decide (100 * pop < cases * 100000)

def classify (cases pop : Nat) : Risk :=
  if isLow cases pop then .low else if isHigh cases pop then .high else .medium

def classifyExclusive (cases pop : Nat) : Option Risk :=
  if isLow cases pop then some .low
  else if isHigh cases pop then some .high
  else if decide (50 * pop < cases * 100000) && decide (cases * 100000 < 100 * pop) then some .medium
  else none

theorem classify_partition (c p : Nat) :
    (isLow c p = true ∧ isMedium c p = false ∧ isHigh c p = false) ∨
    (isLow c p = false ∧ isMedium c p = true ∧ isHigh c p = false) ∨
    (isLow c p = false ∧ isMedium c p = false ∧ isHigh c p = true) := by
  simp only [isLow, isMedium, isHigh, Bool.and_eq_true, Bool.and_eq_false_iff, decide_eq_true_eq,
    decide_eq_false_iff_not]
  omega

theorem exclusive_reading_gap :
    classifyExclusive 50 100000 = none ∧ classifyExclusive 100 100000 = none ∧
    classify 50 100000 = .medium ∧ classify 100 100000 = .medium := by
  decide

/-- Source: DRR 1-B/2021/A [corpo] art. 11 n.º 4 (vigor 1900-01-01). On an island with more than one concelho, the high-risk restrictions apply to the whole island when 50 % or more of its concelhos are high-risk. -/
def islandWideHigh (concelhos atRisk : Nat) : Bool :=
  decide (1 < concelhos) && decide (concelhos ≤ 2 * atRisk)

theorem two_concelho_island_extends : islandWideHigh 2 1 = true ∧ islandWideHigh 3 1 = false := by
  decide

/-! ## Measures and their cumulation -/

/-- How the medium class relates to art. 9: `literal` = only art. 10 n.º 2 (the text); `implied` = art. 9 too. -/
inductive Cumulation | literal | implied
  deriving DecidableEq, Repr

/-- Source: DRR 1-B/2021/A [corpo] art. 11 n.º 2 (vigor 1900-01-01). Which articles' measures apply to a class: art. 9 to low and high (and medium only under `implied`); art. 10 to medium and high; art. 11 to high. -/
def art9Applies (c : Cumulation) : Risk → Bool
  | .low => true
  | .medium => c == .implied
  | .high => true

def art10Applies : Risk → Bool
  | .low => false
  | _ => true

/-- Source: DRR 1-B/2021/A [corpo] art. 9 n.º 2 a) (vigor 1900-01-01). With art. 10 n.º 2 a) and art. 11 n.º 2 d): public gathering allowed iff single household or within 8 / 6 / 4 (the strictest applicable limit). -/
def gatheringAllowed (c : Cumulation) (r : Risk) (size : Nat) (sameHousehold : Bool) : Bool :=
  sameHousehold ||
    ((!art9Applies c r || decide (size ≤ 8)) && (!art10Applies r || decide (size ≤ 6)) &&
     (r != .high || decide (size ≤ 4)))

/-- Source: DRR 1-B/2021/A [corpo] art. 9 n.º 2 b) (vigor 1900-01-01). With art. 10 n.º 2 c) and art. 11 n.º 2 e): table of 8 / 6 (households exempt); in high risk 4, or up to 6 if one household. -/
def tableAllowed (c : Cumulation) (r : Risk) (size : Nat) (sameHousehold : Bool) : Bool :=
  (!art9Applies c r || sameHousehold || decide (size ≤ 8)) &&
  (!art10Applies r || sameHousehold || decide (size ≤ 6)) &&
  (r != .high || decide (size ≤ 4) || (sameHousehold && decide (size ≤ 6)))

inductive Service | dineIn | takeAway | delivery | hotelGuests
  deriving DecidableEq, Repr

def Service.remote : Service → Bool
  | .takeAway | .delivery => true
  | _ => false

/-- Source: DRR 1-B/2021/A [corpo] art. 9 n.º 2 d) (vigor 1900-01-01). With art. 10 n.º 2 b) and art. 11 n.º 2 e) f): art. 9 closes every mode from 22:00; art. 10 closes all but take-away/delivery from 20:00; art. 11 allows after 15:00 only take-away/delivery and hotel-guest meals. -/
def restaurantMayServe (c : Cumulation) (r : Risk) (s : Service) (h : Nat) : Bool :=
  (!art9Applies c r || decide (h < 22)) &&
  (!art10Applies r || s.remote || decide (h < 20)) &&
  (r != .high || s.remote || s == .hotelGuests || decide (h < 15))

/-- Source: DRR 1-B/2021/A [corpo] art. 9 n.º 2 c) (vigor 1900-01-01). Bars with dance floors closed wherever art. 9 applies; otherwise they follow the general restaurant/bar hours. -/
def danceVenueMayOpen (c : Cumulation) (r : Risk) (h : Nat) : Bool :=
  !art9Applies c r && restaurantMayServe c r .dineIn h

/-- Source: DRR 1-B/2021/A [corpo] art. 9 n.º 2 e) (vigor 1900-01-01). Where art. 9 applies, fuel stations may operate 22:00–06:00 only for fuel sales and refuelling. -/
def fuelStationNightSaleAllowed (c : Cumulation) (r : Risk) (h : Nat) (fuelOnly : Bool) : Bool :=
  !art9Applies c r || !(decide (22 ≤ h) || decide (h < 6)) || fuelOnly

/-- Source: DRR 1-B/2021/A [corpo] art. 9 n.º 2 j) (vigor 1900-01-01). Sports events and competitions closed to the public wherever art. 9 applies. -/
def sportsAudienceAllowed (c : Cumulation) (r : Risk) (audience : Nat) : Bool :=
  !art9Applies c r || decide (audience = 0)

/-- Source: DRR 1-B/2021/A [corpo] art. 10 n.º 2 d) (vigor 1900-01-01). Alcohol sales after 20:00 forbidden (medium, and high by cumulation) unless in restaurant service. -/
def alcoholSaleAllowed (r : Risk) (h : Nat) (restaurantService : Bool) : Bool :=
  !art10Applies r || decide (h < 20) || restaurantService

/-- Source: DRR 1-B/2021/A [corpo] art. 11 n.º 2 h) (vigor 1900-01-01). High-risk curfew: 20:00–05:00 weekdays, 15:00–05:00 weekends. -/
def inCurfew (weekend : Bool) (h : Nat) : Bool :=
  decide ((if weekend then 15 else 20) ≤ h) || decide (h < 5)

/-- Source: DRR 1-B/2021/A [corpo] art. 11 n.º 3 a)–s) (vigor 1900-01-01). The 19 grounds exempting a movement from the curfew. -/
inductive CurfewGround
  | health | care | emergencyShelter | essentialProfessional | vetEmergency | work | supplyTransport
  | atmSupply | infrastructureRepair | agriculture | fishingNoOtherPort | construction | shortWalk
  | petWalkNearHome | politicalOffice | airportsPorts | worship | justifiedUrgency | returnHome
  deriving DecidableEq, Repr

/-- Source: DRR 1-B/2021/A [corpo] art. 11 n.º 2 h) n.º 3 (vigor 1900-01-01). Movement in a high-risk concelho allowed iff outside the curfew or under a ground of n.º 3 with its documentary condition met. -/
def movementAllowed (weekend : Bool) (h : Nat) (ground : Option CurfewGround) (conditionMet : Bool) : Bool :=
  !inCurfew weekend h || (ground.isSome && conditionMet)

/-- Source: DRR 1-B/2021/A [corpo] art. 11 n.º 2 i) (vigor 1900-01-01). High-risk commerce closes at 20:00 weekdays, 15:00 weekends, except pharmacies, clinics, fuel stations and airside airport shops. -/
def commerceOpen (weekend : Bool) (h : Nat) (exemptCategory : Bool) : Bool :=
  exemptCategory || decide (h < (if weekend then 15 else 20))

/-- Source: DRR 1-B/2021/A [corpo] art. 11 n.º 2 a) (vigor 1900-01-01). Mandatory telework in high risk: feasible activity and a risk comorbidity assessed by occupational medicine, or failing it by the attending doctor. -/
def teleworkRequired (feasible comorbidity occMedAssessed occMedAvailable gpAssessed : Bool) : Bool :=
  feasible && comorbidity && (occMedAssessed || (!occMedAvailable && gpAssessed))

/-- Source: DRR 1-B/2021/A [corpo] art. 11 n.º 2 b) (vigor 1900-01-01). Telework recommended (not mandatory) for workers over 60 where feasible. -/
def teleworkRecommended (feasible : Bool) (age : Nat) : Bool := feasible && decide (60 < age)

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

/-! ### Finding: medium risk is laxer than low risk on the literal reading -/

/-- Finding (depends on the reading): if the list of art. 10 n.º 2 is exhaustive, take-away and
delivery close at 22:00 in low and high risk and are unrestricted in medium risk. -/
theorem medium_takeaway_after_22_finding :
    restaurantMayServe .literal .low .takeAway 23 = false ∧
    restaurantMayServe .literal .medium .takeAway 23 = true ∧
    restaurantMayServe .literal .high .takeAway 23 = false := by
  decide

/-- Finding (depends on the reading, as above): sports audiences are forbidden in low and high risk
and allowed in medium risk. -/
theorem medium_sports_audience_finding :
    sportsAudienceAllowed .literal .low 100 = false ∧
    sportsAudienceAllowed .literal .medium 100 = true ∧
    sportsAudienceAllowed .literal .high 100 = false := by
  decide

/-- Finding (depends on the reading, as above): dance venues are closed in low and high risk and
open until 20:00 in medium risk. -/
theorem medium_dance_venue_finding :
    danceVenueMayOpen .literal .low 18 = false ∧
    danceVenueMayOpen .literal .medium 18 = true ∧
    danceVenueMayOpen .literal .high 18 = false := by
  decide

/-- If medium risk also carries the art. 9 measures, every restaurant/dance/sports permission is
monotone in the risk class and the defect disappears. -/
theorem implied_reading_monotone (r s : Risk) (hr : r.rank ≤ s.rank) (sv : Service) (h a : Nat) :
    (restaurantMayServe .implied s sv h = true → restaurantMayServe .implied r sv h = true) ∧
    (danceVenueMayOpen .implied s h = true → danceVenueMayOpen .implied r h = true) ∧
    (sportsAudienceAllowed .implied s a = true → sportsAudienceAllowed .implied r a = true) := by
  cases r <;> cases s <;> cases sv <;>
    simp [restaurantMayServe, danceVenueMayOpen, sportsAudienceAllowed, art9Applies, art10Applies,
      Service.remote, Risk.rank] at * <;> omega

/-- Gathering limits are monotone on both readings (the art. 10 limit is stricter than art. 9's anyway). -/
theorem gathering_monotone (c : Cumulation) (r s : Risk) (hr : r.rank ≤ s.rank) (n : Nat) (hh : Bool) :
    gatheringAllowed c s n hh = true → gatheringAllowed c r n hh = true := by
  cases c <;> cases r <;> cases s <;> cases hh <;>
    simp [gatheringAllowed, art9Applies, art10Applies, Risk.rank] at * <;> omega

/-! ## Arts. 13 and 18 — time limits -/

/-- Source: DRR 1-B/2021/A [corpo] art. 13 n.º 1 (vigor 1900-01-01). The sanitary cordons are in force from 00:00 on 2021-01-15 to 23:59 on 2021-01-22 (both days included). -/
def cordonInForce (d : Date) : Bool :=
  decide ((⟨2021, 1, 15⟩ : Date) ≤ d) && decide (d ≤ (⟨2021, 1, 22⟩ : Date))

/-- Source: DRR 1-B/2021/A [corpo] art. 18 (vigor 2021-01-16). The diploma is in force from 00:00 on 2021-01-16 while the state of emergency (with any renewal) lasts, without prejudice to art. 13. -/
def diplomaInForce (d : Date) (stateOfEmergency : Bool) : Bool :=
  decide ((⟨2021, 1, 16⟩ : Date) ≤ d) && stateOfEmergency

theorem cordon_window_bounds :
    cordonInForce ⟨2021, 1, 14⟩ = false ∧ cordonInForce ⟨2021, 1, 15⟩ = true ∧
    cordonInForce ⟨2021, 1, 22⟩ = true ∧ cordonInForce ⟨2021, 1, 23⟩ = false := by
  decide

/-- On 2021-01-15 the cordons run although the diploma itself is not yet in force (art. 18 «Sem prejuízo do estatuído no artigo 13.º»). -/
theorem cordon_starts_before_entry_into_force :
    cordonInForce ⟨2021, 1, 15⟩ = true ∧ diplomaInForce ⟨2021, 1, 15⟩ true = false := by
  decide

end Law.Acts.DRR_1_B_2021_A.P007
