import Law.Common

/-!
# Decreto 7/2021 (regulation of the renewed state of emergency, April 2021):
# arts. 7, 10, 17, 25, 26, 27, 28, 34, 35, 36, 38, 39, 49

## Articles formalized
* art. 7: body-temperature checks at access points (who may measure, the ban on recording linked to identity, the
  equipment and no-contact rules, refusal of access, the 38 ºC threshold, justified absence of the worker).
* art. 10: exceptional fixed-term hiring (max. one year) of foreign-trained doctors (written exam passed) and nurses
  (3600 h with 1800 h clinical, or more than five years of experience); registration in the order after the contract.
* art. 17: opening before 10:00, closing times by sector and type of day, 08:00 reopening of 24-hour establishments.
* art. 25: alcohol sale bans (service areas, retail and take-away/delivery 20:00-06:00) and consumption bans.
* art. 26: the 20 % cap on platform fees and commissions, and the freeze of n.º 2 a)-d).
* art. 27: the regulated LPG price formula, its monthly application window and the delivery surcharge rule.
* art. 28: private vehicles with more than five seats (two thirds of capacity unless one household).
* art. 34: suspension of air traffic and its exceptions (EU/Schengen, list countries, essential travel, the
  150/100 000 incidence rule, repatriation, humanitarian and exempt flights), the 38 ºC airport screening.
* art. 35: the RT-PCR test within 72 h before boarding, the 24-month exemption, test on arrival, refusal of entry,
  the coima exception of n.º 7.
* art. 36: the 14-day isolation, the South Africa / Brazil extension and the exceptions of n.º 3, the 24 h
  passenger-list deadline.
* art. 38: the ban on indoor events, the categories of n.º 2, the 25 % limit for family events.
* art. 39: the conditions for cultural venues (seat gap, 2 m stage distance, 1.5 m outdoor distancing).
* art. 49 c): the cap of 500 specialised fire-brigade teams.

## Modelling choices and readings
* Art. 10 n.º 2 b): «mais que cinco anos de experiência» is five years and one day: the input has
  the whole months and the days beyond them, and the caller adds up the periods.
* Times of day are minutes since midnight (`22:30` = 1350). Temperatures are tenths of a degree (38 ºC = 380).
  Distances are centimetres. Durations of tests and stays are whole hours.
* "a partir das 20:00 h e até às 06:00 h" (art. 25) is the half-open window [20:00, 06:00): 06:00 itself is outside.
* Judgments ("motivos", "situação epidemiológica", "avaliação da situação o justificar", inclusion in a list made by
  despacho, DGS guidance, reciprocity) are Boolean inputs. The spread of art. 27 n.º 2 is a parameter: its table is
  "(ver documento original)" in the DB.
* Art. 27 n.º 3: a day is described by its month and by the number of business days of that month up to and
  including it (`bdIndex`); business-day calendars are not modelled.
* Art. 17: a day is (weekend?, holiday?). "dias úteis" (n.ºs 2, 3) = neither; "dias de semana" (n.ºs 4, 6) read
  literally = not weekend. `restaurantClose` resolves a weekday holiday by the special rule for "feriados".

## Findings
* `art35_infant_refused` (depends on the reading): art. 35 n.º 3 exempts children under 24 months
  from «os números anteriores» (n.ºs 1-2), and n.º 4 orders refusal of entry to third-country
  nationals without legal residence «que embarquem sem o teste a que se refere o n.º 1». If n.º 4
  covers everyone who boards without that test (`entryRefusedLiteral`), an infant of that group,
  lawfully boarded without it, must be refused entry. If n.º 4 covers only those whom n.º 1 obliges
  to take the test (`entryRefusedRestrictive`), the infant may enter and the defect disappears.
* `art36_exceptions_only_n2` (depends on the reading): art. 36 n.º 3 excepts essential short trips
  etc. «do disposto no número anterior». If that is only n.º 2, the South Africa / Brazil extension
  (`isolationOwedSimple`), a passenger caught by n.º 1 (list country) on a 48-hour essential trip
  still owes 14 days of isolation, while the same trip by a passenger caught only by n.º 2 does not.
  N.º 2 only extends the duty of n.º 1 («O disposto no número anterior é ainda aplicável»); if n.º 3
  therefore excepts from the whole duty of isolation, both passengers are excepted and the defect
  disappears. No definition encodes that second reading.

## Notes (not findings)
* Art. 17 n.ºs 4 and 6 use "dias de semana" while n.ºs 2-3 use "dias úteis": on a weekday holiday both 22:30 and
  13:00 literally apply (`art17_weekday_holiday_overlap`); the special rule for "feriados" is the natural resolution.
* Art. 17 n.º 7 (24-hour establishments reopen from 08:00) overlaps n.º 1 (only listed establishments open before
  10:00); n.º 7 is read as a special rule (`earliestOpening`).
* Art. 7 n.º 7 justifies the absence only for refusal under n.º 6 b) (fever), not under a) (refusal to be measured).
* Art. 34 n.º 2 restricts only flights "com origem em" high-incidence EU countries; departures to them stay under a).
* Art. 7 n.º 6 b) and art. 34 n.º 9 / art. 35 n.º 6 use the same threshold (≥ 38 ºC) (`fever_thresholds_agree`).

## Left out
* Art. 10 n.ºs 3-5 (order registration, credit of training without the limits of art. 45 DL 74/2006, other hiring
  rules), art. 27 n.ºs 4-6, 8-11, art. 34 n.º 10, art. 35 n.º 5, art. 36 n.ºs 4, 6, art. 38 n.ºs 3-6, art. 39 n.º 1
  d)-h) and n.º 2, art. 49 a)-b): competence, procedure or guidance with no decidable condition.
-/

namespace Law.Acts.Decreto_7_2021.P007

/-! ## Art. 7 — body temperature -/

/-- Source: Decreto 7/2021 [decreto] art. 7 n.º 6 b) (vigor 1900-01-01). Fever threshold: ≥ 38 ºC, in tenths. -/
def feverThreshold : Nat := 380

/-- Source: Decreto 7/2021 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Access may be refused if the person refuses
the measurement (a) or measures ≥ 38 ºC (b). `temp = none` means no measurement was taken. -/
def accessMayBeRefused (refusesMeasurement : Bool) (temp : Option Nat) : Bool :=
  refusesMeasurement || (match temp with | some t => decide (feverThreshold ≤ t) | none => false)

/-- Source: Decreto 7/2021 [decreto] art. 7 n.º 7 (vigor 1900-01-01). A worker kept out under n.º 6 b) (fever) has
a justified absence; refusal of the measurement (a) does not justify it. -/
def absenceJustified (isWorker refusedAccess : Bool) (temp : Option Nat) : Bool :=
  isWorker && refusedAccess &&
    (match temp with | some t => decide (feverThreshold ≤ t) | none => false)

/-- Source: Decreto 7/2021 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Recording the temperature linked to the
person's identity is forbidden unless the person expressly authorises it. -/
def recordingLinkedToIdentityAllowed (expressConsent : Bool) : Bool := expressConsent

/-- Source: Decreto 7/2021 [decreto] art. 7 n.ºs 1, 2, 4 (vigor 1900-01-01). A measurement is lawful when the
activity is kept under the decree at a place of n.º 1 (or the person is one of art. 8, n.º 2), it is non-invasive,
taken by a worker of the responsible entity, with adequate equipment without memory or records, with no contact. -/
def measurementLawful (activityKept placeListed personOfArt8 nonInvasive byEntityWorker equipmentAdequate
    equipmentHasMemory physicalContact : Bool) : Bool :=
  ((activityKept && placeListed) || personOfArt8) && nonInvasive && byEntityWorker && equipmentAdequate &&
    !equipmentHasMemory && !physicalContact

theorem refusal_without_fever_not_justified (w : Bool) :
    absenceJustified w true none = false := by cases w <;> rfl

/-! ## Art. 10 — exceptional hiring of foreign-trained health staff -/

/-- Source: Decreto 7/2021 [decreto] art. 10 n.ºs 1, 2 (vigor 1900-01-01). Maximum term of the contracts: one year
(in months). -/
def maxTermMonths : Nat := 12

/-- Source: Decreto 7/2021 [decreto] art. 10 n.º 1 (vigor 1900-01-01). SNS establishment, foreign medicine degree,
written exam of the specific recognition passed, term up to one year. -/
def doctorHireAllowed (snsEstablishment foreignMedicineDegree writtenExamPassed : Bool) (termMonths : Nat) : Bool :=
  snsEstablishment && foreignMedicineDegree && writtenExamPassed && decide (termMonths ≤ maxTermMonths)

/-- Source: Decreto 7/2021 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Foreign nursing degree of licenciatura level
and either a) ≥ 3600 h of teaching of which ≥ 1800 h clinical, or b) more than five years of
clinical experience (`experienceDays`: days beyond the whole months); term up to one year. -/
def nurseHireAllowed (snsEstablishment foreignNursingDegree licenciaturaLevel : Bool)
    (teachingHours clinicalHours experienceMonths experienceDays termMonths : Nat) : Bool :=
  snsEstablishment && foreignNursingDegree && licenciaturaLevel &&
    ((decide (3600 ≤ teachingHours) && decide (1800 ≤ clinicalHours)) ||
      decide (60 < experienceMonths) || (experienceMonths == 60 && decide (0 < experienceDays))) &&
    decide (termMonths ≤ maxTermMonths)

/-- Exactly five years of experience is not enough ("mais que cinco anos"). -/
theorem nurse_five_years_exact_insufficient :
    nurseHireAllowed true true true 0 0 60 0 12 = false := rfl

/-- Five years and twenty days of experience are enough. -/
example : nurseHireAllowed true true true 0 0 60 20 12 = true := by decide +kernel

/-! ## Art. 17 — opening hours -/

/-- A day for art. 17: weekend (Saturday or Sunday) and holiday flags. -/
structure Day where
  weekend : Bool
  holiday : Bool

/-- "dias úteis": neither weekend nor holiday. -/
def Day.util (d : Day) : Bool := !d.weekend && !d.holiday
/-- "dias de semana", literal: not a weekend day (a weekday holiday counts). -/
def Day.semana (d : Day) : Bool := !d.weekend

/-- Source: Decreto 7/2021 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Non-food retail and services close at 21:00
on business days and 13:00 on Saturdays, Sundays and holidays (minutes since midnight). -/
def nonFoodRetailClose (d : Day) : Nat := if d.util then 1260 else 780

/-- Source: Decreto 7/2021 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Food retail closes at 21:00 on business days
and 19:00 on Saturdays, Sundays and holidays. -/
def foodRetailClose (d : Day) : Nat := if d.util then 1260 else 1140

/-- Source: Decreto 7/2021 [decreto] art. 17 n.ºs 4, 5, 6 (vigor 1900-01-01). Restaurants (also inside tourist or
local-lodging establishments, n.º 5) and admitted cultural venues (n.º 6) close at 22:30 on weekdays and 13:00 on
Saturdays, Sundays and holidays; a weekday holiday is resolved by the holiday rule. -/
def restaurantClose (d : Day) : Nat := if d.weekend || d.holiday then 780 else 1350

/-- Source: Decreto 7/2021 [decreto] art. 17 n.º 5 (vigor 1900-01-01). Outside the hours, a restaurant of a tourist
or local-lodging establishment may still serve room service, home delivery or take-away. -/
def restaurantMayServe (d : Day) (minute : Nat) (roomServiceDeliveryOrTakeAway : Bool) : Bool :=
  decide (minute < restaurantClose d) || roomServiceDeliveryOrTakeAway

/-- The two closing times that literally apply to restaurants under n.º 4 ("dias de semana" / "feriados"). -/
def restaurantCloseLiteral (d : Day) : List Nat :=
  (if d.semana then [1350] else []) ++ (if d.weekend || d.holiday then [780] else [])

theorem art17_weekday_holiday_overlap :
    restaurantCloseLiteral ⟨false, true⟩ = [1350, 780] := rfl

/-- Source: Decreto 7/2021 [decreto] art. 17 n.ºs 1, 7 (vigor 1900-01-01). Earliest opening to the public: any time
for establishments not closed under Decreto 3-A/2021 or of the listed kinds (hairdressers, barbers, beauty
institutes, restaurants, cafés, tea houses, sports facilities); 08:00 for 24-hour establishments (n.º 7); otherwise
10:00. -/
def earliestOpening (notClosedUnder3A listedKind open24h : Bool) : Nat :=
  if notClosedUnder3A || listedKind then 0 else if open24h then 480 else 600

theorem food_retail_never_earlier_than_nonfood (d : Day) :
    nonFoodRetailClose d ≤ foodRetailClose d := by
  unfold nonFoodRetailClose foodRetailClose; split <;> decide

/-! ## Art. 25 — alcohol -/

/-- The window [20:00, 06:00). -/
def nightWindow (minute : Nat) : Bool := decide (1200 ≤ minute) || decide (minute < 360)

/-- Source: Decreto 7/2021 [decreto] art. 25 n.ºs 1, 2 (vigor 1900-01-01). Sale of alcohol is forbidden at any time
in service areas and fuel stations, and in [20:00, 06:00) in retail shops and in delivery / take-away. -/
inductive SaleChannel | serviceArea | retail | deliveryOrTakeAway | other
  deriving DecidableEq

/-- Source: Decreto 7/2021 [decreto] art. 25 n.ºs 1, 2 (vigor 1900-01-01). Whether a sale of alcohol is allowed. -/
def alcoholSaleAllowed : SaleChannel → Nat → Bool
  | .serviceArea, _ => false
  | .retail, t => !nightWindow t
  | .deliveryOrTakeAway, t => !nightWindow t
  | .other, _ => true

/-- Places for consumption under art. 25 n.ºs 3, 4. -/
inductive ConsumptionPlace | publicOutdoor | licensedTerrace | restaurantInside | otherPrivate
  deriving DecidableEq

/-- Source: Decreto 7/2021 [decreto] art. 25 n.ºs 3, 4 (vigor 1900-01-01). Consumption is forbidden in public
outdoor spaces except licensed restaurant terraces; after 20:00 it is only allowed in restaurants (inside or terrace)
with meal service. -/
def alcoholConsumptionAllowed (p : ConsumptionPlace) (minute : Nat) (mealService : Bool) : Bool :=
  let baseOk := p != .publicOutdoor
  if 1200 ≤ minute then baseOk && (p == .licensedTerrace || p == .restaurantInside) && mealService
  else baseOk

/-! ## Art. 26 — platform fees -/

/-- Source: Decreto 7/2021 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Fees and commissions charged per transaction,
taken together, may not exceed 20 % of the retail price (cents). -/
def platformFeesAllowed (totalFees retailPrice : Cents) : Bool := decide (totalFees * 100 ≤ 20 * retailPrice)

/-- Source: Decreto 7/2021 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Against the values before approval of the
decree: other fees not raised (a), consumer delivery fees not raised (b), courier pay not lowered (c), courier rights
not reduced (d, a judgment input). -/
def platformFreezeRespected (otherFeesBefore otherFeesNow deliveryBefore deliveryNow payBefore payNow : Cents)
    (fewerRights : Bool) : Bool :=
  decide (otherFeesNow ≤ otherFeesBefore) && decide (deliveryNow ≤ deliveryBefore) &&
    decide (payBefore ≤ payNow) && !fewerRights

theorem platform_fee_cap_monotone (f f' p : Cents) (h : f' ≤ f) (hf : platformFeesAllowed f p = true) :
    platformFeesAllowed f' p = true := by
  unfold platformFeesAllowed at *; unfold Cents at *; simp only [decide_eq_true_eq] at *; omega

/-! ## Art. 27 — regulated LPG price -/

/-- Components of the art. 27 n.º 2 formula, each in 10⁻⁶ €/kg (already converted to €/kg). -/
structure LpgTerms where
  commodity : Int    -- Pr(C)
  freight : Int      -- Pr(F)
  logistics : Int    -- Pr(D+A)
  reserves : Int     -- Pr(Res.)
  filling : Int      -- Pr(E)
  spread : Int       -- table "(ver documento original)": parameter
  isp : Int          -- ISP

/-- Source: Decreto 7/2021 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Regulated price
(C + F + D+A + Res. + E + spread + ISP) × (1 + IVA), with IVA in milli-percent; result in 10⁻⁶ €/kg × 10⁻⁵ (exact). -/
def lpgRegulatedPrice (t : LpgTerms) (iva : Rate) : Int :=
  (t.commodity + t.freight + t.logistics + t.reserves + t.filling + t.spread + t.isp) * (100000 + iva)

/-- Source: Decreto 7/2021 [decreto] art. 27 n.º 3 (vigor 1900-01-01). The price of month `m` applies from the third
business day of `m` to the second business day of `m + 1`. A day is (month, business days of that month up to and
including it). -/
def lpgPriceMonthFor (month bdIndex : Nat) : Nat :=
  if 3 ≤ bdIndex then month else month - 1

/-- Every day falls under exactly one monthly price, and the price of month `m` covers the third business day of `m`
onwards and the days of `m + 1` up to its second business day. -/
theorem lpg_window (m b : Nat) (hm : 1 ≤ m) :
    (lpgPriceMonthFor m b = m ↔ 3 ≤ b) ∧ (lpgPriceMonthFor (m + 1) b = m ↔ b ≤ 2) := by
  unfold lpgPriceMonthFor
  constructor
  · split <;> omega
  · split <;> omega

/-- Source: Decreto 7/2021 [decreto] art. 27 n.º 7 (vigor 1900-01-01). The bottle price may exceed the regulated
maximum only by delivery costs, and only when bought by phone or online and supplied elsewhere than the point of
sale. -/
def lpgBottlePriceAllowed (charged regulatedMax deliveryCost : Int) (remoteOrderDeliveredElsewhere : Bool) : Bool :=
  decide (charged ≤ regulatedMax + (if remoteOrderDeliveredElsewhere then deliveryCost else 0))

/-! ## Art. 28 — vehicles with more than five seats -/

/-- Source: Decreto 7/2021 [decreto] art. 28 (vigor 1900-01-01). A private vehicle with more than five seats may
carry at most two thirds of its capacity, unless all occupants are one household; vehicles of five or fewer seats
are outside this article. -/
def vehicleOccupancyAllowed (seats occupants : Nat) (sameHousehold : Bool) : Bool :=
  !decide (5 < seats) || sameHousehold || decide (3 * occupants ≤ 2 * seats)

theorem seven_seater_max_four : vehicleOccupancyAllowed 7 4 false = true ∧
    vehicleOccupancyAllowed 7 5 false = false := ⟨rfl, rfl⟩

/-! ## Art. 34 — air traffic -/

/-- Origin / destination classes of art. 34 n.º 1. -/
inductive Country | euSchengen | listedSafe | otherThird
  deriving DecidableEq

/-- Source: Decreto 7/2021 [decreto] art. 34 n.º 2 (vigor 1900-01-01). High incidence: ≥ 150 cases per 100 000
inhabitants in the last 14 days (`incidence` given per 100 000). -/
def highIncidence (incidence : Nat) : Bool := decide (150 ≤ incidence)

/-- Flight descriptors for art. 34. -/
structure Flight where
  country : Country
  fromCountry : Bool         -- origin in that country (vs destination)
  incidence : Nat            -- per 100 000, last 14 days (only used for EU/Schengen)
  reciprocity : Bool         -- n.º 1 b) reciprocity confirmed
  essential : Bool           -- n.º 3: professional, study, family, health or humanitarian reasons
  repatriationOfForeigners : Bool  -- n.º 1 d), promoted by their authorities with prior agreement and reciprocity
  humanitarian : Bool        -- n.º 4 recognised humanitarian repatriation
  excludedByDespacho : Bool  -- n.º 6 excludes the country from a)-c)
  exemptAircraft : Bool      -- n.º 7: State, armed forces, DECIR, cargo/mail, medical, technical stops

/-- Source: Decreto 7/2021 [decreto] art. 34 n.ºs 1-4, 6, 7 (vigor 1900-01-01). Whether the flight may operate. -/
def flightAllowed (f : Flight) : Bool :=
  let abc : Bool :=
    match f.country with
    | .euSchengen => if f.fromCountry && highIncidence f.incidence then f.essential else true
    | .listedSafe => f.reciprocity
    | .otherThird => f.essential
  f.exemptAircraft || f.humanitarian || f.repatriationOfForeigners || (!f.excludedByDespacho && abc)

/-- An exclusion by despacho (n.º 6) never stops repatriation flights of n.º 1 d), which it cannot reach. -/
theorem despacho_cannot_stop_repatriation (f : Flight) (h : f.repatriationOfForeigners = true) :
    flightAllowed f = true := by
  simp [flightAllowed, h]

/-- Source: Decreto 7/2021 [decreto] art. 34 n.º 9 (vigor 1900-01-01). Passengers screened at ≥ 38 ºC are sent for a
repeat measurement. -/
def airportRemeasure (screenedTemp : Nat) : Bool := decide (380 ≤ screenedTemp)

/-- Source: Decreto 7/2021 [decreto] art. 35 n.º 6 (vigor 1900-01-01). Passengers tested on arrival, or tested
because of ≥ 38 ºC, wait at the airport until the result. -/
def waitAtAirport (testedOnArrival : Bool) (temp : Nat) (pcrForFever : Bool) : Bool :=
  testedOnArrival || (decide (380 ≤ temp) && pcrForFever)

theorem fever_thresholds_agree (t : Nat) :
    airportRemeasure t = accessMayBeRefused false (some t) := by
  simp [airportRemeasure, accessMayBeRefused, feverThreshold]

/-! ## Art. 35 — testing -/

/-- Source: Decreto 7/2021 [decreto] art. 35 n.º 1 (vigor 1900-01-01). A negative RT-PCR test made within the 72 hours
before boarding (times in hours on one clock). -/
def testValid (negative : Bool) (testHour boardingHour : Nat) : Bool :=
  negative && decide (testHour ≤ boardingHour) && decide (boardingHour ≤ testHour + 72)

/-- Traveller status for art. 35. -/
inductive Status | nationalOrResident | diplomat | thirdNoResidence
  deriving DecidableEq

/-- Source: Decreto 7/2021 [decreto] art. 35 n.ºs 1, 3 (vigor 1900-01-01). The test is required to board unless the
child has not completed 24 months. -/
def testRequired (ageMonths : Nat) : Bool := decide (24 ≤ ageMonths)

/-- Source: Decreto 7/2021 [decreto] art. 35 n.ºs 2, 3 (vigor 1900-01-01). Nationals, legal residents and
diplomats without a valid test are tested on arrival at their own expense (not children under 24 months). -/
def testOnArrival (s : Status) (ageMonths : Nat) (hasValidTest : Bool) : Bool :=
  testRequired ageMonths && !hasValidTest && s != .thirdNoResidence

/-- Source: Decreto 7/2021 [decreto] art. 35 n.º 4 (vigor 1900-01-01). First reading: entry is
refused to every third-country national without legal residence who boarded without the test of
n.º 1, infants included (n.º 3 covers only n.ºs 1-2). -/
def entryRefusedLiteral (s : Status) (_ageMonths : Nat) (hasValidTest : Bool) : Bool :=
  s == .thirdNoResidence && !hasValidTest

/-- Restrictive reading of n.º 4: only those bound by n.º 1 (24 months or older). -/
def entryRefusedRestrictive (s : Status) (ageMonths : Nat) (hasValidTest : Bool) : Bool :=
  entryRefusedLiteral s ageMonths hasValidTest && testRequired ageMonths

/-- Finding (depends on the reading): an infant (under 24 months) of the n.º 4 group may board
without a test, but is refused entry if n.º 4 covers everyone who boards without it. If n.º 4 covers
only those bound by n.º 1, the infant may enter. -/
theorem art35_infant_refused (age : Nat) (h : age < 24) :
    testRequired age = false ∧ entryRefusedLiteral .thirdNoResidence age false = true ∧
    entryRefusedRestrictive .thirdNoResidence age false = false := by
  have : testRequired age = false := by simp [testRequired]; omega
  simp [entryRefusedRestrictive, entryRefusedLiteral, this]

/-- Source: Decreto 7/2021 [decreto] art. 35 n.º 7 (vigor 1900-01-01). The coima for boarding without the test is
not applied to nationals, legal residents and their family members and diplomats on flights from Portuguese-speaking
African countries, or on repatriation / return / humanitarian flights. -/
def coimaExcepted (s : Status) (familyMember palopFlight returnOrHumanitarianFlight : Bool) : Bool :=
  (s != .thirdNoResidence || familyMember) && (palopFlight || returnOrHumanitarianFlight)

/-! ## Art. 36 — isolation -/

/-- Source: Decreto 7/2021 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Isolation period in days. -/
def isolationDays : Nat := 14

/-- Source: Decreto 7/2021 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Exceptions: a) essential trip with a stay of
at most 48 h attested by a return ticket; b) essential trip for events of the Portuguese EU Presidency; c) listed
professional international sports competitions with the risk measures guaranteed. -/
def isolationException (essential returnTicket : Bool) (stayHours : Nat) (presidencyEvent listedSport
    riskMeasures : Bool) : Bool :=
  (essential && returnTicket && decide (stayHours ≤ 48)) || (essential && presidencyEvent) ||
    (listedSport && riskMeasures)

/-- Source: Decreto 7/2021 [decreto] art. 36 n.ºs 1, 2, 3 (vigor 1900-01-01). 14-day isolation is owed by a
passenger caught by n.º 1 (`n1`: flight from a list country) or by n.º 2 (`n2`: origin/transit in South Africa or
Brazil, or passport exit from them in the last 14 days) unless excepted under n.º 3. Reading used:
n.º 3 («do disposto no número anterior») excepts only from n.º 2. -/
def isolationOwedSimple (n1 n2 excepted : Bool) : Bool := n1 || (n2 && !excepted)

/-- Source: Decreto 7/2021 [decreto] art. 36 n.º 2 (vigor 1900-01-01). Passport exit from South Africa or Brazil in
the 14 days before arrival. -/
def passportExitCatches (daysSinceExit : Nat) : Bool := decide (daysSinceExit ≤ isolationDays)

/-- Finding (depends on the reading): if n.º 3 excepts only from n.º 2, the 48-hour essential-trip
exception helps a passenger caught only by n.º 2 but not one caught by n.º 1. If it excepts from the
whole duty of isolation, it helps both. -/
theorem art36_exceptions_only_n2 :
    let exc := isolationException true true 48 false false false
    exc = true ∧ isolationOwedSimple false true exc = false ∧ isolationOwedSimple true false exc = true :=
  ⟨rfl, rfl, rfl⟩

/-- Source: Decreto 7/2021 [decreto] art. 36 n.º 5 (vigor 1900-01-01). Airlines send the passenger list to the
health authorities within 24 hours of arrival. -/
def passengerListOnTime (arrivalHour sentHour : Nat) : Bool := decide (sentHour ≤ arrivalHour + 24)

/-! ## Art. 38 — events -/

/-- Categories of art. 38 n.º 2. -/
inductive EventKind | religious | family | outdoor | corporate | other
  deriving DecidableEq

/-- Source: Decreto 7/2021 [decreto] art. 38 n.ºs 1, 2, 5 (vigor 1900-01-01). Indoor events are forbidden except the
categories of n.º 2 (family events at most 25 % of the space's capacity) or a joint ministerial authorisation. -/
def eventAllowed (k : EventKind) (indoor : Bool) (attendance capacity : Nat) (ministerialAuthorisation : Bool) :
    Bool :=
  ministerialAuthorisation ||
    match k with
    | .family => decide (attendance * 100 ≤ 25 * capacity)
    | .other => !indoor
    | _ => true

/-! ## Art. 39 — cultural venues -/

/-- Source: Decreto 7/2021 [decreto] art. 39 n.º 1 b), c) (vigor 1900-01-01). Indoor halls: one empty seat between
non-cohabiting spectators and staggered rows; with a stage, at least 2 m (200 cm) to the first row. Outdoor venues:
pre-identified seats 1.5 m (150 cm) apart; the same 2 m from the stage. -/
def culturalVenueLayoutOk (outdoor : Bool) (seatGapBetweenNonCohabitants staggeredRows : Bool)
    (seatsIdentified : Bool) (spectatorDistanceCm : Nat) (hasStage : Bool) (stageDistanceCm : Nat) : Bool :=
  (if outdoor then seatsIdentified && decide (150 ≤ spectatorDistanceCm)
   else seatGapBetweenNonCohabitants && staggeredRows) &&
    (!hasStage || decide (200 ≤ stageDistanceCm))

/-- Source: Decreto 7/2021 [decreto] art. 39 n.º 1 a), h) (vigor 1900-01-01). Operation is allowed when the layout
rules hold and the rules of art. 16 n.ºs 1-5 and of the DGS are observed (inputs). -/
def culturalVenueAllowed (layoutOk art16Rules dgsRules : Bool) : Bool := layoutOk && art16Rules && dgsRules

/-! ## Art. 49 — civil protection -/

/-- Source: Decreto 7/2021 [decreto] art. 49 c) (vigor 1900-01-01). At most 500 specialised fire-brigade teams. -/
def fireTeamsWithinCap (teams : Nat) : Bool := decide (teams ≤ 500)

end Law.Acts.Decreto_7_2021.P007
