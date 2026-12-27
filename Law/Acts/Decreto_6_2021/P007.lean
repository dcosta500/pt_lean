import Law.Common

/-!
# Decreto 6/2021 (regulation of the renewed state of emergency, April 2021):
# arts. 1, 7, 10, 16, 18, 27, 28, 29, 30, 32, 49

## Articles formalized
* art. 1 n.º 2 e), h): the summary of the liftings for small shops (< 200 m² with own street entrance) and for
  restaurant terraces (four persons per group); used to compare with the operative rule of art. 16.
* art. 7: body-temperature checks (lawful measurement, no recording linked to identity without consent, refusal of
  access, the 38 ºC threshold, justified absence of the worker kept out for fever).
* art. 10: exceptional fixed-term hiring (max. one year) of foreign-trained doctors (written exam passed) and nurses
  (3600 h with 1800 h clinical, or more than five years of experience); order registration after the contract.
* art. 16: suspension of retail and services, the ≤ 200 m² / own-entrance exception, essential activities of
  annex II, wholesale, delivery / door / click-and-collect with own entrance, no public access inside.
* art. 18: opening before 10:00, closing times by sector and type of day, 08:00 reopening of 24-hour establishments.
* art. 27: alcohol sale bans (service areas and fuel stations always; retail and delivery / take-away 20:00-06:00)
  and the ban on consumption in public outdoor spaces except licensed terraces.
* art. 28: the 20 % cap on platform fees and commissions and the freeze of n.º 2 a)-d).
* art. 29: the regulated LPG price formula, its monthly application window, the delivery surcharge rule.
* art. 30: private vehicles with more than five seats (two thirds of capacity unless one household; masks).
* art. 32: RT-PCR test within 72 h before boarding, test on arrival for nationals / residents / diplomats, the
  38 ºC airport screening, waiting at the airport for the result.
* art. 49 c): the cap of 500 specialised fire-brigade teams.

## Modelling choices and readings
* Art. 10 n.º 2 b): «mais que cinco anos de experiência» is five years and one day: the input has
  the whole months and the days beyond them, and the caller adds up the periods.
* Times of day are minutes since midnight (`22:30` = 1350). Temperatures are tenths of a degree (38 ºC = 380).
  Areas are whole square metres. Test and boarding times are whole hours on one clock.
* "a partir das 20:00 h e até às 06:00 h" (art. 27) is the half-open window [20:00, 06:00).
* Judgments and outside lists (annex II, art. 24, art. 25, Decreto 3-A/2021, art. 4 n.º 3, art. 13.º-B DL 10-A/2020,
  despacho lists of countries, "avaliação da situação o justificar", "excecionalmente") are Boolean inputs.
* Art. 29: the spread table is "(ver documento original)" in the DB, so the spread is a parameter. A day is
  described by its month and the number of business days of that month up to and including it (`bdIndex`).
* Art. 18: a day is (weekend?, holiday?). "dias úteis" (n.ºs 2, 3) = neither; "dias de semana" (n.ºs 4, 6) read
  literally = not weekend; `lateVenueClose` resolves a weekday holiday by the special rule for "feriados".

## Findings
None.

## Notes (not findings)
* Art. 1 n.º 2 e) describes the lifting for shops "inferior a 200 metros quadrados", while the operative art. 16
  n.º 1 keeps open those with "igual ou inferior a 200 metros quadrados": they differ only at exactly 200 m²
  (`art1_art16_differ_at_200`). Art. 1 is the object clause; art. 16 governs.
* Art. 16 n.º 3 b) (delivery / click-and-collect) requires an own street entrance, so it only adds something for
  shops above 200 m² (`click_collect_only_matters_above_200`).
* Art. 18 n.ºs 4 and 6 use "dias de semana", n.ºs 2-3 "dias úteis": on a weekday holiday both 22:30 and 13:00 literally
  apply (`art18_weekday_holiday_overlap`); the special rule for "feriados" is the natural resolution.
* Art. 18 n.º 7 (24-hour establishments reopen from 08:00) is read as a special rule against n.º 1 (10:00).
* Art. 7 n.º 7 justifies the absence only for refusal under n.º 6 b) (fever), not under a) (refusal to be measured).
* Art. 32 n.º 2 ("excecionalmente") is read as a special rule against the refusal of entry in n.º 1 for nationals,
  legal residents and diplomats. Unlike the later Decreto 7/2021, no exemption for young children appears here.
* Art. 7 n.º 6 b) and art. 32 n.º 5 use the same threshold (≥ 38 ºC) (`fever_thresholds_agree`).

## Left out
* Art. 1 n.º 1 and n.º 2 a)-d), f), g), i), j): description of the object, with no condition beyond the operative
  articles. Art. 10 n.ºs 4-5, art. 29 n.ºs 4-6, 8-11, art. 32 n.ºs 3, 4, 6, art. 49 a)-b): competence, procedure
  or guidance with no decidable condition.
-/

namespace Law.Acts.Decreto_6_2021.P007

/-! ## Art. 7 — body temperature -/

/-- Source: Decreto 6/2021 [decreto] art. 7 n.º 6 b) (vigor 1900-01-01). Fever threshold: ≥ 38 ºC, in tenths. -/
def feverThreshold : Nat := 380

/-- Source: Decreto 6/2021 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Access may be refused if the person refuses
the measurement (a) or measures ≥ 38 ºC (b). `temp = none` means no measurement was taken. -/
def accessMayBeRefused (refusesMeasurement : Bool) (temp : Option Nat) : Bool :=
  refusesMeasurement || (match temp with | some t => decide (feverThreshold ≤ t) | none => false)

/-- Source: Decreto 6/2021 [decreto] art. 7 n.º 7 (vigor 1900-01-01). A worker kept out of the workplace under
n.º 6 b) (fever) has a justified absence; refusal of the measurement (a) does not justify it. -/
def absenceJustified (isWorker refusedAccess : Bool) (temp : Option Nat) : Bool :=
  isWorker && refusedAccess &&
    (match temp with | some t => decide (feverThreshold ≤ t) | none => false)

/-- Source: Decreto 6/2021 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Recording the temperature linked to the
person's identity is forbidden unless the person expressly authorises it. -/
def recordingLinkedToIdentityAllowed (expressConsent : Bool) : Bool := expressConsent

/-- Source: Decreto 6/2021 [decreto] art. 7 n.ºs 1, 2, 4 (vigor 1900-01-01). A measurement is lawful when the
activity is kept under the decree at a place of n.º 1 (or the person is one of art. 8, n.º 2), it is non-invasive,
taken by a worker of the responsible entity, with adequate equipment without memory or records, with no contact. -/
def measurementLawful (activityKept placeListed personOfArt8 nonInvasive byEntityWorker equipmentAdequate
    equipmentHasMemory physicalContact : Bool) : Bool :=
  ((activityKept && placeListed) || personOfArt8) && nonInvasive && byEntityWorker && equipmentAdequate &&
    !equipmentHasMemory && !physicalContact

theorem refusal_without_fever_not_justified (w : Bool) :
    absenceJustified w true none = false := by cases w <;> rfl

/-! ## Art. 10 — exceptional hiring of foreign-trained health staff -/

/-- Source: Decreto 6/2021 [decreto] art. 10 n.ºs 1, 2 (vigor 1900-01-01). Maximum term of the contracts: one year
(in months). -/
def maxTermMonths : Nat := 12

/-- Source: Decreto 6/2021 [decreto] art. 10 n.º 1 (vigor 1900-01-01). SNS establishment, foreign medicine degree,
written exam of the specific recognition passed, term up to one year. -/
def doctorHireAllowed (snsEstablishment foreignMedicineDegree writtenExamPassed : Bool) (termMonths : Nat) : Bool :=
  snsEstablishment && foreignMedicineDegree && writtenExamPassed && decide (termMonths ≤ maxTermMonths)

/-- Source: Decreto 6/2021 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Foreign nursing degree of licenciatura level
and either a) ≥ 3600 h of teaching of which ≥ 1800 h clinical, or b) more than five years of
clinical experience (`experienceDays`: days beyond the whole months); term up to one year. -/
def nurseHireAllowed (snsEstablishment foreignNursingDegree licenciaturaLevel : Bool)
    (teachingHours clinicalHours experienceMonths experienceDays termMonths : Nat) : Bool :=
  snsEstablishment && foreignNursingDegree && licenciaturaLevel &&
    ((decide (3600 ≤ teachingHours) && decide (1800 ≤ clinicalHours)) ||
      decide (60 < experienceMonths) || (experienceMonths == 60 && decide (0 < experienceDays))) &&
    decide (termMonths ≤ maxTermMonths)

/-- Source: Decreto 6/2021 [decreto] art. 10 n.º 3 (vigor 1900-01-01). After the contract ends, professional
practice in Portugal requires registration in the competent professional order. -/
def practiceAfterContractAllowed (contractEnded registeredInOrder : Bool) : Bool :=
  !contractEnded || registeredInOrder

/-- Exactly five years of experience is not enough ("mais que cinco anos"). -/
theorem nurse_five_years_exact_insufficient :
    nurseHireAllowed true true true 0 0 60 0 12 = false := rfl

/-- Five years and twenty days of experience are enough. -/
example : nurseHireAllowed true true true 0 0 60 20 12 = true := by decide +kernel

/-! ## Art. 16 and art. 1 n.º 2 e) — suspension of shops -/

/-- A retail or service establishment for art. 16. -/
structure Shop where
  areaM2 : Nat
  ownEntrance : Bool        -- "entrada autónoma e independente pelo exterior"
  annexIIEssential : Bool   -- n.º 2: activity listed in annex II (subject to art. 24)
  wholesale : Bool          -- n.º 3 a)
  deliveryOnly : Bool       -- n.º 3 b): only home delivery, door / postigo, click and collect

/-- Source: Decreto 6/2021 [decreto] art. 16 n.ºs 1-3 (vigor 1900-01-01). The activity is suspended unless the shop
has ≤ 200 m² and its own street entrance (n.º 1), is an essential activity of annex II (n.º 2), is wholesale
(n.º 3 a), or works only by delivery / door / click and collect and has its own street entrance (n.º 3 b). -/
def shopSuspended (s : Shop) : Bool :=
  !((decide (s.areaM2 ≤ 200) && s.ownEntrance) || s.annexIIEssential || s.wholesale ||
    (s.deliveryOnly && s.ownEntrance))

/-- Source: Decreto 6/2021 [decreto] art. 16 n.º 4 (vigor 1900-01-01). A shop open only under n.º 3 b) may not let
the public inside. -/
def publicMayEnter (s : Shop) : Bool :=
  !shopSuspended s && !(s.deliveryOnly && s.ownEntrance &&
    !((decide (s.areaM2 ≤ 200) && s.ownEntrance) || s.annexIIEssential || s.wholesale))

/-- Source: Decreto 6/2021 [decreto] art. 1 n.º 2 e) (vigor 1900-01-01). Object clause: lifting of the suspension
for shops with less than 200 m² and an own street entrance. -/
def art1LiftedSmallShop (areaM2 : Nat) (ownEntrance : Bool) : Bool := decide (areaM2 < 200) && ownEntrance

/-- Source: Decreto 6/2021 [decreto] art. 1 n.º 2 h) (vigor 1900-01-01). Object clause: restaurants open for open
terraces with at most four persons per group. -/
def art1TerraceGroupAllowed (groupSize : Nat) : Bool := decide (groupSize ≤ 4)

/-- Note: art. 1 n.º 2 e) ("inferior") and art. 16 n.º 1 ("igual ou inferior") differ exactly at 200 m². -/
theorem art1_art16_differ_at_200 (a : Nat) :
    (art1LiftedSmallShop a true ≠ !shopSuspended ⟨a, true, false, false, false⟩) ↔ a = 200 := by
  simp only [art1LiftedSmallShop, shopSuspended, Bool.and_true, Bool.or_false, Bool.not_not]
  constructor
  · intro h; by_cases h1 : a < 200
    · simp [h1, show a ≤ 200 by omega] at h
    · by_cases h2 : a ≤ 200
      · omega
      · simp [h1, h2] at h
  · intro h; subst h; decide

/-- Note: the click-and-collect exception of n.º 3 b) changes nothing for shops of ≤ 200 m². -/
theorem click_collect_only_matters_above_200 (s : Shop) (h : s.areaM2 ≤ 200) :
    shopSuspended s = shopSuspended { s with deliveryOnly := false } := by
  unfold shopSuspended
  cases s.ownEntrance <;> cases s.deliveryOnly <;> simp [h]

/-! ## Art. 18 — opening hours -/

/-- A day for art. 18: weekend (Saturday or Sunday) and holiday flags. -/
structure Day where
  weekend : Bool
  holiday : Bool

/-- "dias úteis": neither weekend nor holiday. -/
def Day.util (d : Day) : Bool := !d.weekend && !d.holiday
/-- "dias de semana", literal: not a weekend day (a weekday holiday counts). -/
def Day.semana (d : Day) : Bool := !d.weekend

/-- Source: Decreto 6/2021 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Non-food retail and services close at 21:00
on business days and 13:00 on Saturdays, Sundays and holidays (minutes since midnight). -/
def nonFoodRetailClose (d : Day) : Nat := if d.util then 1260 else 780

/-- Source: Decreto 6/2021 [decreto] art. 18 n.º 3 (vigor 1900-01-01). Food retail closes at 21:00 on business days
and 19:00 on Saturdays, Sundays and holidays. -/
def foodRetailClose (d : Day) : Nat := if d.util then 1260 else 1140

/-- Source: Decreto 6/2021 [decreto] art. 18 n.ºs 4, 5, 6 (vigor 1900-01-01). Restaurant terraces (also those inside
tourist or local-lodging establishments, n.º 5) and admitted cultural venues (n.º 6) close at 22:30 on weekdays and
13:00 on Saturdays, Sundays and holidays; a weekday holiday is resolved by the holiday rule. -/
def lateVenueClose (d : Day) : Nat := if d.weekend || d.holiday then 780 else 1350

/-- Source: Decreto 6/2021 [decreto] art. 18 n.º 5 (vigor 1900-01-01). Outside those hours, a restaurant of a tourist
or local-lodging establishment may still do room service, home delivery or take-away. -/
def lodgingRestaurantMayServe (d : Day) (minute : Nat) (roomServiceDeliveryOrTakeAway : Bool) : Bool :=
  decide (minute < lateVenueClose d) || roomServiceDeliveryOrTakeAway

/-- The closing times that literally apply under n.º 4 ("dias de semana" / "sábados, domingos e feriados"). -/
def lateVenueCloseLiteral (d : Day) : List Nat :=
  (if d.semana then [1350] else []) ++ (if d.weekend || d.holiday then [780] else [])

theorem art18_weekday_holiday_overlap :
    lateVenueCloseLiteral ⟨false, true⟩ = [1350, 780] := rfl

/-- Source: Decreto 6/2021 [decreto] art. 18 n.ºs 1, 7 (vigor 1900-01-01). Earliest opening to the public: any time
for establishments not closed under Decreto 3-A/2021 or of the listed kinds (hairdressers, barbers, beauty
institutes, restaurants, cafés, tea houses, sports facilities); 08:00 for 24-hour establishments (n.º 7); otherwise
10:00. -/
def earliestOpening (notClosedUnder3A listedKind open24h : Bool) : Nat :=
  if notClosedUnder3A || listedKind then 0 else if open24h then 480 else 600

theorem food_retail_never_earlier_than_nonfood (d : Day) :
    nonFoodRetailClose d ≤ foodRetailClose d := by
  unfold nonFoodRetailClose foodRetailClose; split <;> decide

/-! ## Art. 27 — alcohol -/

/-- The window [20:00, 06:00). -/
def nightWindow (minute : Nat) : Bool := decide (1200 ≤ minute) || decide (minute < 360)

/-- Sale channels for art. 27 n.ºs 1, 2. -/
inductive SaleChannel | serviceAreaOrFuelStation | retail | deliveryOrTakeAway | other
  deriving DecidableEq

/-- Source: Decreto 6/2021 [decreto] art. 27 n.ºs 1, 2 (vigor 1900-01-01). Sale of alcohol is forbidden at any time
in service areas and fuel stations, and in [20:00, 06:00) in retail shops (incl. super- and hypermarkets) and in
delivery / take-away. -/
def alcoholSaleAllowed : SaleChannel → Nat → Bool
  | .serviceAreaOrFuelStation, _ => false
  | .retail, t => !nightWindow t
  | .deliveryOrTakeAway, t => !nightWindow t
  | .other, _ => true

/-- Source: Decreto 6/2021 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Consumption is forbidden in outdoor spaces
open to the public and public roads, except open terraces of duly licensed restaurants. -/
def alcoholConsumptionAllowed (publicOutdoor licensedRestaurantTerrace : Bool) : Bool :=
  !publicOutdoor || licensedRestaurantTerrace

theorem retail_sale_window (t : Nat) (h : t < 1440) :
    alcoholSaleAllowed .retail t = true ↔ 360 ≤ t ∧ t < 1200 := by
  simp [alcoholSaleAllowed, nightWindow]; omega

/-! ## Art. 28 — platform fees -/

/-- Source: Decreto 6/2021 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Fees and commissions charged per transaction,
taken together, may not exceed 20 % of the retail price (cents). -/
def platformFeesAllowed (totalFees retailPrice : Cents) : Bool := decide (totalFees * 100 ≤ 20 * retailPrice)

/-- Source: Decreto 6/2021 [decreto] art. 28 n.º 2 (vigor 1900-01-01). Against the values before approval of the
decree: other fees not raised (a), consumer delivery fees not raised (b), courier pay not lowered (c), courier rights
not reduced (d, a judgment input). -/
def platformFreezeRespected (otherFeesBefore otherFeesNow deliveryBefore deliveryNow payBefore payNow : Cents)
    (fewerRights : Bool) : Bool :=
  decide (otherFeesNow ≤ otherFeesBefore) && decide (deliveryNow ≤ deliveryBefore) &&
    decide (payBefore ≤ payNow) && !fewerRights

theorem platform_fee_cap_monotone (f f' p : Cents) (h : f' ≤ f) (hf : platformFeesAllowed f p = true) :
    platformFeesAllowed f' p = true := by
  unfold platformFeesAllowed at *; unfold Cents at *; simp only [decide_eq_true_eq] at *; omega

/-! ## Art. 29 — regulated LPG price -/

/-- Components of the art. 29 n.º 2 formula, each in 10⁻⁶ €/kg (already converted to €/kg). -/
structure LpgTerms where
  commodity : Int    -- Pr(C)
  freight : Int      -- Pr(F)
  logistics : Int    -- Pr(D+A)
  reserves : Int     -- Pr(Res.)
  filling : Int      -- Pr(E)
  spread : Int       -- table "(ver documento original)": parameter
  isp : Int          -- ISP

/-- Source: Decreto 6/2021 [decreto] art. 29 n.ºs 1, 2 (vigor 1900-01-01). Regulated price of T3 / T5 steel bottles
(C + F + D+A + Res. + E + spread + ISP) × (1 + IVA), IVA in milli-percent; result in 10⁻⁶ €/kg × 10⁻⁵ (exact). -/
def lpgRegulatedPrice (t : LpgTerms) (iva : Rate) : Int :=
  (t.commodity + t.freight + t.logistics + t.reserves + t.filling + t.spread + t.isp) * (100000 + iva)

/-- Source: Decreto 6/2021 [decreto] art. 29 n.º 3 (vigor 1900-01-01). The price of month `m` applies from the third
business day of `m` to the second business day of `m + 1`. A day is (month, business days of that month up to and
including it). -/
def lpgPriceMonthFor (month bdIndex : Nat) : Nat :=
  if 3 ≤ bdIndex then month else month - 1

theorem lpg_window (m b : Nat) (hm : 1 ≤ m) :
    (lpgPriceMonthFor m b = m ↔ 3 ≤ b) ∧ (lpgPriceMonthFor (m + 1) b = m ↔ b ≤ 2) := by
  unfold lpgPriceMonthFor
  constructor
  · split <;> omega
  · split <;> omega

/-- Source: Decreto 6/2021 [decreto] art. 29 n.º 7 (vigor 1900-01-01). The bottle price may exceed the regulated
maximum only by delivery costs, and only when bought by phone or online and supplied elsewhere than the point of
sale. -/
def lpgBottlePriceAllowed (charged regulatedMax deliveryCost : Int) (remoteOrderDeliveredElsewhere : Bool) : Bool :=
  decide (charged ≤ regulatedMax + (if remoteOrderDeliveredElsewhere then deliveryCost else 0))

/-! ## Art. 30 — vehicles with more than five seats -/

/-- Source: Decreto 6/2021 [decreto] art. 30 (vigor 1900-01-01). A private vehicle with more than five seats, on a
trip authorised under art. 4 n.º 3, may carry at most two thirds of its capacity unless all occupants are one
household, and occupants wear a mask or visor (save the exceptions of art. 13.º-B DL 10-A/2020); vehicles of five or
fewer seats are outside this article. -/
def vehicleTripAllowed (seats occupants : Nat) (tripAuthorised sameHousehold masksOrExempt : Bool) : Bool :=
  !decide (5 < seats) ||
    (tripAuthorised && (sameHousehold || decide (3 * occupants ≤ 2 * seats)) && masksOrExempt)

theorem seven_seater_max_four : vehicleTripAllowed 7 4 true false true = true ∧
    vehicleTripAllowed 7 5 true false true = false := ⟨rfl, rfl⟩

/-! ## Art. 32 — air traffic -/

/-- Source: Decreto 6/2021 [decreto] art. 32 n.º 1 (vigor 1900-01-01). A negative RT-PCR test made within the 72 hours
before boarding (times in hours on one clock). -/
def testValid (negative : Bool) (testHour boardingHour : Nat) : Bool :=
  negative && decide (testHour ≤ boardingHour) && decide (boardingHour ≤ testHour + 72)

/-- Source: Decreto 6/2021 [decreto] art. 32 n.ºs 1, 2 (vigor 1900-01-01). Outcome for a passenger of a flight from a
country listed by despacho: without a valid test, nationals, legal residents and diplomats ("excecionalmente") are
tested on arrival at their own expense; others are refused boarding and entry. -/
inductive Outcome | admitted | testOnArrival | refused
  deriving DecidableEq

/-- Source: Decreto 6/2021 [decreto] art. 32 n.ºs 1, 2 (vigor 1900-01-01). See `Outcome`. -/
def arrivalOutcome (fromListedCountry hasValidTest nationalResidentOrDiplomat : Bool) : Outcome :=
  if !fromListedCountry || hasValidTest then .admitted
  else if nationalResidentOrDiplomat then .testOnArrival else .refused

/-- Source: Decreto 6/2021 [decreto] art. 32 n.º 5 (vigor 1900-01-01). Passengers screened at ≥ 38 ºC are sent for a
repeat measurement. -/
def airportRemeasure (screenedTemp : Nat) : Bool := decide (380 ≤ screenedTemp)

/-- Source: Decreto 6/2021 [decreto] art. 32 n.º 7 (vigor 1900-01-01). Passengers tested on arrival (n.º 2), or tested
because of ≥ 38 ºC (n.º 5), wait at the airport until notified of the result. -/
def waitAtAirport (testedOnArrival : Bool) (temp : Nat) (pcrForFever : Bool) : Bool :=
  testedOnArrival || (decide (380 ≤ temp) && pcrForFever)

theorem fever_thresholds_agree (t : Nat) :
    airportRemeasure t = accessMayBeRefused false (some t) := by
  simp [airportRemeasure, accessMayBeRefused, feverThreshold]

theorem test_72h_boundary : testValid true 0 72 = true ∧ testValid true 0 73 = false := ⟨rfl, rfl⟩

/-! ## Art. 49 — civil protection -/

/-- Source: Decreto 6/2021 [decreto] art. 49 c) (vigor 1900-01-01). At most 500 specialised fire-brigade teams. -/
def fireTeamsWithinCap (teams : Nat) : Bool := decide (teams ≤ 500)

end Law.Acts.Decreto_6_2021.P007
