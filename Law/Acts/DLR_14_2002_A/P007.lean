import Law.Common

/-!
# DLR 14/2002/A, batch 007: port tariff regulation of the Azores (decreto art. 2; anexo arts. 2, 6, 9-A, 11, 14, 16,
17, 18, 20, 25, 26, 30, 31, 34, 35)

## Articles formalized
* decreto art. 2: 60-day deadline for the port authorities' draft tariff regulation, approval by portaria.
* anexo art. 2: the decidable definitions (curta distância, cabotagem nacional, linha regular, baldeação, transbordo).
* anexo art. 6: fees for fishing and leisure craft; club-member reduction of at least 20 % on marina annual tariffs.
* anexo art. 9-A: Fatura Única Portuária: availability within five working days, notification, 30-day payment term,
  coercive collection after it.
* anexo art. 11: publication of next year's fees by 30 September.
* anexo art. 14: ship component of the taxa de uso do porto (method GT+R or GT+T; avença periods 30/90/180/365 days,
  proportional to √GT or to the occupied area, and to the days).
* anexo art. 16: fees proportional to GT and time; anchorage proportional to GT or √GT; growing surcharges.
* anexo art. 17 and 20: exemptions of ships and of cargo from the taxa de uso do porto.
* anexo art. 18: reductions of the taxa de uso do porto (eligibility, call bands, non-cumulation, GT reduzida).
* anexo art. 25 and 26: pilotage reductions and surcharges (25 % late pilot, 25 % increases, hourly additional).
* anexo art. 30 and 31: towage reduction and package surcharges.
* anexo art. 34 and 35: mooring reduction, delay and overtime surcharges.

## Modelling choices and readings
* Rates in milli-percent (`Rate`, 25 % = `25000`). A fee `f` changed by a percentage is kept exact as
  `f * (100000 ± r)` (units of 10⁻⁵ cent); the statute never says how to round.
* Unit rates the statute leaves to the tariff regulations (art. 14, 16, 18, 25) are parameters; the statute fixes only
  the structure (what the fee is proportional to) and the cases.
* √GT (art. 14 n.º 3, art. 16 n.º 4) is an input `sqrtGT`, since the statute does not say how the root is rounded.
* Decreto art. 2 n.º 1 does not say from when the 60 days run; the start is an input and the days are read as calendar
  days.
* Art. 9-A n.º 4: notification is the access to the Janela Única if it happens by the tenth day after availability,
  and the tenth day otherwise. Working days of n.º 3 are an input count (no holiday calendar).
* Art. 18 e): "de tráfego local com mais de 250 GT" qualifies only the local-traffic ships; the bands "6 a 11, 12 a 17
  ou mais de 17 escalas" are `callBand18`. Art. 18 n.º 4 ("não são cumulativas") is read as: only the single largest
  applicable reduction is granted (`applicableReduction`).
* Art. 18 f) "a partir da sexta escala efectuada nos 365 dias imediatamente anteriores" has two readings: the current
  call is the sixth or later (≥ 5 previous calls), or six calls were already made before it. They differ exactly at five
  previous calls (`short_sea_readings_differ`).
* Art. 26 n.º 2 and art. 31 n.º 4: when several situations apply at once, the text does not say whether the increases
  add up or only one applies. Both readings are given (`sumReading`, `maxReading`) and differ as soon as two apply.
* Art. 35 n.º 3: "por cada hora ou fracção de atraso" after the 60 (30) minutes tolerance. The delay can be counted
  from the confirmed hour (reading A) or from the end of the tolerance (reading B); A charges one more hour-fraction in
  every case of delay beyond the tolerance (`mooring_delay_readings`).
* "Supletivo" percentages (art. 26 n.º 3, 30 n.º 2, 31 n.º 5, 34 n.º 2, 35 n.º 5): the default applies unless the port
  authority set another value with the assent of the regional secretary (`supletivo`).
* Times are minutes; "mais de trinta minutos" is strict (> 30); "até sessenta minutos" means the service is late when
  it starts after minute 60.

## Notes (not findings)
* Art. 14 n.º 6 says the n.º 1 fees "serão sempre devidas" save concession exemptions, while art. 17 exempts listed
  ships from the taxa de uso do porto; art. 17 is read as the special rule (`portUseDue` checks both).
* Art. 25 n.º 1 e) makes the cabotage reduction "não acumulável com a redução prevista para o serviço de curta distância
  ou de linha de navegação regular", but art. 25 has no such pilotage reductions (the clause is copied from art. 18 g).
  It removes nothing.
* Art. 18 g) repeats for two cases the general non-cumulation of art. 18 n.º 4.
* The pilot-late reduction of art. 25 n.º 3 is fixed at 25 % (no "supletivo" clause), unlike towage (art. 30 n.º 2) and
  mooring (art. 34 n.º 2).
* Art. 25 n.º 3 (pilot late, −25 %) and art. 26 n.º 2 b) (ship late after the pilot boarded on time, +25 %) can never
  both apply (`pilot_late_and_ship_late_exclusive`).
* The call bands of art. 18 e) (from 6 calls, 365 days or calendar year) and art. 25 n.º 1 b) (from 8 calls, calendar
  year only) differ; both are contiguous with no gap (`callBand18_total`, `callBand25_total`).
* Art. 17 f) exempts local traffic up to 5 GT; art. 18 i) reductions concern local traffic up to 250 GT, so they matter
  only between 5 and 250 GT; art. 18 e) and i) split local traffic at 250 GT with no gap or overlap
  (`local_traffic_split`).

## Findings
None.

## Left out
The definitions of anexo art. 2 that are purely descriptive (a to p, v to ab) and the publicity means of art. 11 n.º 3
and 4 appear only as notes; the percentage of DWT for baldeação and transbordo (art. 2 q iii, u ii) and the advance
notice for cancellations (art. 26 n.º 1, 31 n.º 1, 35 n.º 1) are fixed by the port authorities and are parameters.
-/

namespace Law.Acts.DLR_14_2002_A.P007

open Law

/-- 100 % in milli-percent. -/
def full : Rate := 100000

/-- Fee `f` reduced by `r`, exact (10⁻⁵ cent). -/
def reduced (f : Cents) (r : Rate) : Int := f * (full - r)

/-- Fee `f` increased by `r`, exact (10⁻⁵ cent). -/
def increased (f : Cents) (r : Rate) : Int := f * (full + r)

/-- Ceiling division on naturals (hours "ou fracção"). -/
def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Source: DLR 14/2002/A [anexo] art. 26 n.º 3 (vigor 1900-01-01). A supletivo percentage: the port authority may set
another one only with the assent of the regional secretary for the port sector (same rule: art. 30 n.º 2, art. 31 n.º 5,
art. 34 n.º 2, art. 35 n.º 5). -/
def supletivo (default : Rate) (authorityValue : Option Rate) (secretaryAssent : Bool) : Rate :=
  match authorityValue with
  | some v => if secretaryAssent then v else default
  | none => default

/-! ## Decreto art. 2: the tariff regulation -/

/-- Source: DLR 14/2002/A [decreto] art. 2 n.º 1 (vigor 1900-01-01). The port authorities submit the draft tariff
regulation to the regional secretary within 60 days of `start` (calendar days; start not stated in the article). -/
def draftOnTime (start submission : Date) : Bool := decide (submission ≤ start.addDays 60)

/-- Who approves a regulation. -/
inductive Approver | regionalSecretaryPortaria | otherEntity
  deriving DecidableEq, Repr

/-- Source: DLR 14/2002/A [decreto] art. 2 n.º 2 (vigor 1900-01-01). Port tariff regulations are approved by portaria of
the regional secretary for the port sector; specific regulations of other entities (maritime, customs) keep their own
regime and are published by those entities (n.º 3). -/
def approver (specificOfOtherEntity : Bool) : Approver :=
  if specificOfOtherEntity then .otherEntity else .regionalSecretaryPortaria

/-! ## Anexo art. 2: definitions with decidable conditions -/

/-- Source: DLR 14/2002/A [anexo] art. 2 r) (vigor 1900-01-01). Serviço de curta distância: same name, GT at most 6000,
operating within Europe, the Mediterranean, the Black Sea, Morocco, the Canaries and Cape Verde. -/
def shortSea (keepsName : Bool) (gt : Nat) (withinArea : Bool) : Bool :=
  keepsName && decide (gt ≤ 6000) && withinArea

/-- Source: DLR 14/2002/A [anexo] art. 2 s) (vigor 1900-01-01). Serviço de cabotagem nacional: same name, serving a
given shipowner, between national ports. -/
def nationalCabotage (keepsName forOneOwner betweenNationalPorts : Bool) : Bool :=
  keepsName && forOneOwner && betweenNationalPorts

/-- Ship types named in the definitions and reductions. -/
inductive ShipType
  | tanker | bulk | combined | container | reefer | roroPassenger | roroCargo | generalCargo | passenger | other
  deriving DecidableEq, Repr

/-- Facts of a ship for the regular-line definition. -/
structure LineFacts where
  type : ShipType
  forOneOwner : Bool
  callsThisCalendarYear : Nat
  publishedAnnualProgramme : Bool
  servesPortEveryRoundTrip : Bool
  publicServiceAtPublishedFreight : Bool

/-- Source: DLR 14/2002/A [anexo] art. 2 t) (vigor 1900-01-01). Serviço de linha de navegação regular: container, reefer,
ro-ro passenger or general cargo ship, for one shipowner, at least six calls per calendar year under a published
programme, calling every round trip, open public service at stated freight rates. -/
def regularLine (l : LineFacts) : Bool :=
  (l.type == .container || l.type == .reefer || l.type == .roroPassenger || l.type == .roroCargo ||
    l.type == .generalCargo) &&
  l.forOneOwner && decide (6 ≤ l.callsThisCalendarYear) && l.publishedAnnualProgramme &&
  l.servesPortEveryRoundTrip && l.publicServiceAtPublishedFreight

/-- Ship types that can be in baldeação or transbordo. -/
def transhipmentType (t : ShipType) : Bool :=
  t == .tanker || t == .bulk || t == .combined || t == .container || t == .roroPassenger || t == .roroCargo

/-- Source: DLR 14/2002/A [anexo] art. 2 q) (vigor 1900-01-01). Serviço de baldeação: cargo landed for, or loaded from,
other ships, untransformed, with landed plus loaded quantity at least `pctFixed` (milli-percent, fixed by the port
authority) of the DWT or capacity. -/
def baldeacao (t : ShipType) (toFromOtherShips unchanged : Bool) (moved capacity : Nat) (pctFixed : Nat) : Bool :=
  transhipmentType t && toFromOtherShips && unchanged && decide (moved * 100000 ≥ pctFixed * capacity)

/-- Source: DLR 14/2002/A [anexo] art. 2 u) (vigor 1900-01-01). Serviço de transbordo: cargo moved directly ship to ship
during the simultaneous stay, without stopping on the quay, at least `pctFixed` of the DWT or capacity. -/
def transbordo (t : ShipType) (directShipToShip notOnQuay : Bool) (moved capacity : Nat) (pctFixed : Nat) : Bool :=
  transhipmentType t && directShipToShip && notOnQuay && decide (moved * 100000 ≥ pctFixed * capacity)

/-! ## Anexo art. 6: fishing and leisure craft -/

/-- Source: DLR 14/2002/A [anexo] art. 6 n.º 1 (vigor 2025-10-14). Port authorities may charge fishing and leisure craft
in places reserved to them, except places under concession; the payer is the owner or legal representative (n.º 3). -/
def mayChargeCraft (inReservedPlace underConcession : Bool) : Bool := inReservedPlace && !underConcession

/-- Source: DLR 14/2002/A [anexo] art. 6 n.º 4 (vigor 2025-10-14). Owners who are members of the naval club of the
marina's area get a reduction of at least 20 % on the annual tariffs of the Portos dos Açores marinas. -/
def memberReductionLawful (isClubMember : Bool) (reduction : Rate) : Bool :=
  !isClubMember || decide (20000 ≤ reduction)

/-- The annual tariff charged to a club member is at most 80 % of the annual tariff. -/
theorem member_pays_at_most_80 (annual : Cents) (r : Rate) (h0 : 0 ≤ annual)
    (h : memberReductionLawful true r = true) : reduced annual r ≤ annual * 80000 := by
  simp [memberReductionLawful] at h
  unfold reduced full
  simp only [Rate, Cents] at *
  have : (100000 : Int) - r ≤ 80000 := by omega
  exact Int.mul_le_mul_of_nonneg_left this h0

/-! ## Anexo art. 9-A: Fatura Única Portuária -/

/-- Source: DLR 14/2002/A [anexo] art. 9-A n.º 3 (vigor 2021-12-28). The invoice is made available on the Janela Única
within five working days after the ship's departure (`workingDaysAfterDeparture` is counted outside). -/
def availabilityOnTime (workingDaysAfterDeparture : Nat) : Bool := decide (workingDaysAfterDeparture ≤ 5)

/-- Source: DLR 14/2002/A [anexo] art. 9-A n.º 4 (vigor 2021-12-28). Notification date: the shipowner's access to the
system (a), or the tenth day after availability if there was no access by then (b). -/
def notification (available : Date) (access : Option Date) : Date :=
  match access with
  | some a => if a ≤ available.addDays 10 then a else available.addDays 10
  | none => available.addDays 10

/-- Source: DLR 14/2002/A [anexo] art. 9-A n.º 5 (vigor 2021-12-28). Last day of voluntary payment: 30 days after the
notification. -/
def paymentDeadline (available : Date) (access : Option Date) : Date :=
  (notification available access).addDays 30

/-- Collection stage of the invoice. -/
inductive Collection | voluntary | coerciveByEachEntity
  deriving DecidableEq, Repr

/-- Source: DLR 14/2002/A [anexo] art. 9-A n.º 6 (vigor 2021-12-28). Unpaid after the voluntary term, each public entity
collects its own fees coercively. -/
def collectionStage (available : Date) (access : Option Date) (paid : Bool) (today : Date) : Collection :=
  if !paid && paymentDeadline available access < today then .coerciveByEachEntity else .voluntary

/-- Notification never comes later than ten days after availability. -/
theorem notification_by_day_10 (av : Date) (acc : Option Date) :
    (notification av acc).key ≤ (av.addDays 10).key := by
  unfold notification
  cases acc with
  | none => exact Nat.le_refl _
  | some a =>
    simp only
    split
    · assumption
    · exact Nat.le_refl _

/-! ## Anexo art. 11: publication of fees -/

/-- Source: DLR 14/2002/A [anexo] art. 11 n.º 1 (vigor 2025-10-14). Fees for calendar year `year` are published by the
port authorities by 30 September of the previous year. -/
def publishedOnTime (year : Nat) (published : Date) : Bool := decide (published ≤ ⟨year - 1, 9, 30⟩)

/-- Source: DLR 14/2002/A [anexo] art. 11 n.º 2 (vigor 2025-10-14). A package fee must list its services, and the
individual fees stay published. -/
def packagePublicationOk (isPackage servicesListed individualFeesPublished : Bool) : Bool :=
  !isPackage || (servicesListed && individualFeesPublished)

/-! ## Anexo art. 14 and 16: taxa de uso do porto, ship component -/

/-- Calculation method of art. 14 n.º 1, fixed yearly per ship type. -/
inductive Method | gtAndCargoRatio | gtAndTime
  deriving DecidableEq, Repr

/-- Source: DLR 14/2002/A [anexo] art. 14 n.º 2 (vigor 1900-01-01). Avença periods for local-traffic craft: 30, 90, 180
or 365 days. -/
def avencaPeriod (days : Nat) : Bool := days == 30 || days == 90 || days == 180 || days == 365

/-- Local-traffic craft kinds of art. 14 n.º 3 and 4. -/
inductive LocalCraft | cargo | passenger | fishing | tug | leisure | other
  deriving DecidableEq, Repr

/-- Source: DLR 14/2002/A [anexo] art. 14 n.º 3 (vigor 1900-01-01). Avença of cargo, passenger, fishing craft and tugs:
proportional to √GT and to the days; n.º 4: leisure craft (outside their own places) and other craft, proportional to
the area (length overall × maximum beam, cm²) and to the days. `none` if the period is not one of n.º 2. -/
def avenca (kind : LocalCraft) (k : Cents) (sqrtGT lengthCm beamCm days : Nat) : Option Int :=
  if avencaPeriod days then
    match kind with
    | .cargo | .passenger | .fishing | .tug => some (k * sqrtGT * days)
    | .leisure | .other => some (k * (lengthCm * beamCm) * days)
  else none

/-- Source: DLR 14/2002/A [anexo] art. 14 n.º 6 (vigor 1900-01-01). The ship component is always due, unless a concession
contract or licence exempts it; art. 17 exemptions read as the special rule. -/
def portUseDue (concessionExempts art17Exempt : Bool) : Bool := !concessionExempts && !art17Exempt

/-- Source: DLR 14/2002/A [anexo] art. 16 n.º 1 (vigor 1900-01-01). Fee of a non-avençado ship over `n` successive
24-hour periods (n.º 2): unit rate × GT per period, with the percentage surcharge `surcharge i` of period `i` (n.º 5;
`surcharge 0 = 0` for the initial period). -/
def stayFee (unit : Cents) (gt : Nat) (surcharge : Nat → Rate) : Nat → Int
  | 0 => 0
  | n + 1 => stayFee unit gt surcharge n + increased (unit * gt) (surcharge n)

/-- Source: DLR 14/2002/A [anexo] art. 16 n.º 5 (vigor 1900-01-01). The surcharges after the initial period are
"agravamentos percentuais crescentes": zero at the start, non-decreasing. -/
def surchargesGrowing (surcharge : Nat → Rate) (n : Nat) : Prop :=
  surcharge 0 = 0 ∧ ∀ i, i < n → 0 ≤ surcharge i ∧ surcharge i ≤ surcharge (i + 1)

/-- A longer stay never costs less when unit rate and surcharges are non-negative. -/
theorem stayFee_mono (unit : Cents) (gt : Nat) (s : Nat → Rate) (n : Nat) (hu : 0 ≤ unit) (hs : 0 ≤ s n) :
    stayFee unit gt s n ≤ stayFee unit gt s (n + 1) := by
  show stayFee unit gt s n ≤ stayFee unit gt s n + increased (unit * gt) (s n)
  have h1 : 0 ≤ unit * (gt : Int) := Int.mul_nonneg hu (Int.natCast_nonneg gt)
  have h2 : 0 ≤ full + s n := by unfold full; simp only [Rate] at *; omega
  have : 0 ≤ increased (unit * gt) (s n) := Int.mul_nonneg h1 h2
  omega

/-- Source: DLR 14/2002/A [anexo] art. 16 n.º 3 (vigor 1900-01-01). Anchorage fee per period: proportional to GT for ships
armed for voyage, to √GT for ships not armed for voyage (n.º 4). -/
def anchorageFee (unit : Cents) (armedForVoyage : Bool) (gt sqrtGT periods : Nat) : Int :=
  if armedForVoyage then unit * gt * periods else unit * sqrtGT * periods

/-- Source: DLR 14/2002/A [anexo] art. 16 n.º 6 (vigor 1900-01-01). Fees for environmental, careening, repair or
outfitting operations already include the berthing fee at the specialised quay. -/
def separateBerthingFee (environmentalOrYardOperation atSpecialisedQuay : Bool) : Bool :=
  !(environmentalOrYardOperation && atSpecialisedQuay)

/-! ## Anexo art. 17 and 20: exemptions -/

/-- Grounds of ship exemption, art. 17 n.º 1. -/
structure ShipExemptFacts where
  hospitalShip : Bool
  portugueseNavy : Bool
  foreignNavyOfficialOrReciprocal : Bool
  scientificCulturalCharitable : Bool
  requested : Bool
  stateResearchVessel : Bool
  onlyLandingSickOrDead : Bool
  withinStrictlyNecessaryTime : Bool
  tugOrFloatingEquipmentOfPort : Bool
  localTrafficOrCoastalFishing : Bool
  gt : Nat

/-- Source: DLR 14/2002/A [anexo] art. 17 n.º 1 (vigor 1900-01-01). Exempt from the taxa de uso do porto: hospital
ships, navy ships (foreign ones on official visit or with reciprocity), mission craft when requested (State research
vessels need no request, n.º 2), ships only landing sick or dead within the time needed, port tugs, local-traffic and
coastal fishing craft of at most 5 GT. -/
def shipExempt (f : ShipExemptFacts) : Bool :=
  f.hospitalShip || f.portugueseNavy || f.foreignNavyOfficialOrReciprocal ||
  (f.scientificCulturalCharitable && (f.requested || f.stateResearchVessel)) ||
  (f.onlyLandingSickOrDead && f.withinStrictlyNecessaryTime) || f.tugOrFloatingEquipmentOfPort ||
  (f.localTrafficOrCoastalFishing && decide (f.gt ≤ 5))

/-- Cargo kinds of art. 20. -/
inductive CargoKind
  | handLuggage (grams : Nat) | accompanyingCarOrLeisureBoat | mail | fishingGearOfLocalCraft | shipsOwnSupplies
  | wasteHandling | roroTrailer | relandedSameShip | scientificOrOfficialSignalling | charityOrFuneral
  | fishForIndustry | other
  deriving DecidableEq, Repr

/-- Source: DLR 14/2002/A [anexo] art. 20 (vigor 1900-01-01). Cargo exempt from the taxa de uso do porto: hand luggage
under 30 kg, accompanying cars and leisure boats, mail, local fishing gear, own supplies and waste, ro-ro trailers and
re-shipped cargo, scientific and signalling material, charity cargo and coffins, fresh or frozen fish for industry. -/
def cargoExempt : CargoKind → Bool
  | .handLuggage g => decide (g < 30000)
  | .other => false
  | _ => true

/-! ## Anexo art. 18: reductions of the taxa de uso do porto -/

/-- Source: DLR 14/2002/A [anexo] art. 18 n.º 1 e) (vigor 1900-01-01). Call band in the previous 365 days or calendar
year: 1 for 6 to 11, 2 for 12 to 17, 3 for more than 17, 0 below 6. -/
def callBand18 (calls : Nat) : Nat :=
  if calls < 6 then 0 else if calls ≤ 11 then 1 else if calls ≤ 17 then 2 else 3

/-- The bands of art. 18 e) cover every count from 6 with no gap. -/
theorem callBand18_total (c : Nat) : 6 ≤ c → callBand18 c ≠ 0 := by
  intro h; unfold callBand18; split <;> (try split) <;> (try split) <;> omega

/-- Grounds of reduction, art. 18 n.º 1 a) to l). -/
inductive Reduction18 | a | b | c | d | e | f | g | h | i | j | k | l
  deriving DecidableEq, Repr

/-- Facts for art. 18. -/
structure ReductionFacts where
  type : ShipType
  requested : Bool
  onlyYardOrCleaningOps : Bool
  onlySupplies : Bool
  oilTankerWithGreenAward : Bool
  regularLineLast365OrLastYear : Bool
  oceanTransport : Bool
  localTraffic : Bool
  keepsName : Bool
  callsLast365OrLastYear : Nat
  shortSea : Bool
  /-- previous calls in the 365 days (for f) -/
  previousShortSeaCalls : Nat
  nationalCabotage : Bool
  baldeacaoOrTransbordo : Bool
  interIslandAzores : Bool
  exceptionalPublicService : Bool
  gt : Nat

/-- Source: DLR 14/2002/A [anexo] art. 18 n.º 1 f) (vigor 1900-01-01). "A partir da sexta escala": reading 1, the present
call is the sixth or later. -/
def fromSixthCall_present (previous : Nat) : Bool := decide (5 ≤ previous)

/-- Source: DLR 14/2002/A [anexo] art. 18 n.º 1 f) (vigor 1900-01-01). Reading 2: six calls already made in the 365 days
before. -/
def fromSixthCall_previous (previous : Nat) : Bool := decide (6 ≤ previous)

/-- The two readings of art. 18 f) differ exactly at five previous calls. -/
theorem short_sea_readings_differ (p : Nat) :
    fromSixthCall_present p ≠ fromSixthCall_previous p ↔ p = 5 := by
  unfold fromSixthCall_present fromSixthCall_previous
  by_cases h1 : 5 ≤ p <;> by_cases h2 : 6 ≤ p <;> simp [h1, h2] <;> omega

/-- Ship types of art. 18 e). -/
def type18e (t : ShipType) : Bool :=
  t == .bulk || t == .tanker || t == .container || t == .reefer || t == .roroPassenger || t == .roroCargo ||
  t == .generalCargo

/-- Source: DLR 14/2002/A [anexo] art. 18 n.º 1 (vigor 1900-01-01). Eligibility for each reduction (reading 1 for f). -/
def eligible18 (x : ReductionFacts) : Reduction18 → Bool
  | .a => x.onlyYardOrCleaningOps && x.requested
  | .b => x.onlySupplies && x.requested
  | .c => x.type == .tanker && x.oilTankerWithGreenAward && x.requested
  | .d => x.regularLineLast365OrLastYear
  | .e => type18e x.type && (x.oceanTransport || (x.localTraffic && decide (250 < x.gt))) && x.keepsName &&
          decide (callBand18 x.callsLast365OrLastYear ≠ 0)
  | .f => x.shortSea && fromSixthCall_present x.previousShortSeaCalls && x.requested
  | .g => x.nationalCabotage && x.requested
  | .h => x.baldeacaoOrTransbordo && x.requested
  | .i => x.localTraffic && decide (x.gt ≤ 250) && x.interIslandAzores && x.requested
  | .j => x.type == .passenger && x.interIslandAzores && x.requested
  | .k => x.type == .passenger
  | .l => x.exceptionalPublicService

/-- Local traffic splits at 250 GT between e) (above) and i) (up to): never both, always one side. -/
theorem local_traffic_split (gt : Nat) : (decide (250 < gt) || decide (gt ≤ 250)) = true ∧
    (decide (250 < gt) && decide (gt ≤ 250)) = false := by
  by_cases h : 250 < gt <;> simp [h] <;> omega

def allReductions : List Reduction18 := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l]

/-- Source: DLR 14/2002/A [anexo] art. 18 n.º 4 (vigor 1900-01-01). Reductions are not cumulative: the largest single
applicable rate (rates fixed in the tariff regulation, `rate`). -/
def applicableReduction (x : ReductionFacts) (rate : Reduction18 → Rate) : Rate :=
  (allReductions.filter (eligible18 x)).foldl (fun m r => max m (rate r)) 0

/-- Source: DLR 14/2002/A [anexo] art. 18 n.º 3 (vigor 1900-01-01). Tankers for crude and oil products with segregated
ballast are charged on the reduced GT (the same rule for pilotage: art. 25 n.º 2). -/
def chargeableGT (oilTankerSegregatedBallast : Bool) (gt reducedGT : Nat) : Nat :=
  if oilTankerSegregatedBallast then reducedGT else gt

/-- Source: DLR 14/2002/A [anexo] art. 18 n.º 2 (vigor 1900-01-01). Ships of n.º 1 a) berthing at a non-specialised quay
also pay the berthing (estacionamento) fees. -/
def paysBerthingToo (ground : Reduction18) (atSpecialisedQuay : Bool) : Bool :=
  ground == .a && !atSpecialisedQuay

/-! ## Anexo art. 25 and 26: pilotage -/

/-- Source: DLR 14/2002/A [anexo] art. 25 n.º 1 b) (vigor 1900-01-01). Pilotage call band in the previous calendar year:
1 for 8 to 10, 2 for 11 to 30, 3 for more than 30, 0 below 8. -/
def callBand25 (calls : Nat) : Nat :=
  if calls < 8 then 0 else if calls ≤ 10 then 1 else if calls ≤ 30 then 2 else 3

/-- The bands of art. 25 b) cover every count from 8 with no gap. -/
theorem callBand25_total (c : Nat) : 8 ≤ c → callBand25 c ≠ 0 := by
  intro h; unfold callBand25; split <;> (try split) <;> (try split) <;> omega

/-- Source: DLR 14/2002/A [anexo] art. 25 n.º 1 (vigor 1900-01-01). Eligibility for a pilotage reduction (rates set by the
regional secretary): green-award oil tankers of 20000 DWT or more on request (a), call bands (b), public-interest craft
(c), passenger and cruise ships (d), national cabotage on request (e). -/
def pilotageReductionEligible (oilTankerGreenAward : Bool) (dwt callsLastYear : Nat)
    (publicInterest passenger cabotage requested : Bool) : Bool :=
  (oilTankerGreenAward && decide (20000 ≤ dwt) && requested) || decide (callBand25 callsLastYear ≠ 0) ||
  publicInterest || passenger || (cabotage && requested)

/-- Source: DLR 14/2002/A [anexo] art. 25 n.º 3 (vigor 1900-01-01). Pilotage reduced by 25 % when the pilot boards more
than 30 minutes after the confirmed hour (not supletivo). -/
def pilotLateReduction (pilotDelayMin : Nat) : Rate := if 30 < pilotDelayMin then 25000 else 0

/-- Situations of art. 26 n.º 2. -/
structure PilotSurchargeFacts where
  compassAdjustment : Bool
  pilotBoardedOnTime : Bool
  shipDepartureDelayMin : Nat
  onlyTugTraction : Bool

/-- Source: DLR 14/2002/A [anexo] art. 26 n.º 2 (vigor 1900-01-01). List of the situations that apply: a) compass
adjustment, b) pilot on board on time and ship leaves more than 30 minutes late, c) manoeuvre only by tugs. -/
def pilotSurcharges (f : PilotSurchargeFacts) : List Bool :=
  [f.compassAdjustment, f.pilotBoardedOnTime && decide (30 < f.shipDepartureDelayMin), f.onlyTugTraction]

/-- Reading "each situation adds its percentage". -/
def sumReading (pcts : List (Bool × Rate)) : Rate :=
  pcts.foldl (fun s p => if p.1 then s + p.2 else s) 0

/-- Reading "one increase only, the largest". -/
def maxReading (pcts : List (Bool × Rate)) : Rate :=
  pcts.foldl (fun s p => if p.1 then max s p.2 else s) 0

/-- Source: DLR 14/2002/A [anexo] art. 26 n.º 2 (vigor 1900-01-01). The pilotage increase (25 % supletivo, n.º 3) per
situation, under either reading. -/
def pilotIncrease (f : PilotSurchargeFacts) (pct : Rate) (cumulative : Bool) : Rate :=
  let l := (pilotSurcharges f).map (fun b => (b, pct))
  if cumulative then sumReading l else maxReading l

/-- With two situations, the cumulative reading gives 50 %, the other 25 %. -/
theorem pilot_increase_readings :
    pilotIncrease ⟨true, false, 0, true⟩ 25000 true = 50000 ∧
    pilotIncrease ⟨true, false, 0, true⟩ 25000 false = 25000 := by decide

/-- A late pilot (art. 25 n.º 3) and a late ship after a timely pilot (art. 26 n.º 2 b) never coincide. -/
theorem pilot_late_and_ship_late_exclusive (pilotDelay : Nat) (f : PilotSurchargeFacts)
    (honest : f.pilotBoardedOnTime = true → pilotDelay ≤ 30) :
    ¬ (pilotLateReduction pilotDelay = 25000 ∧ (f.pilotBoardedOnTime && decide (30 < f.shipDepartureDelayMin)) = true) := by
  intro ⟨h1, h2⟩
  simp at h2
  have := honest h2.1
  unfold pilotLateReduction at h1
  simp only [Rate] at *
  split at h1 <;> omega

/-- Source: DLR 14/2002/A [anexo] art. 26 n.º 1 (vigor 1900-01-01). Cancelling or changing a requested pilotage without
the minimum notice gives fixed fees cumulative with later services. -/
def cancellationFeeDue (cancelledOrChanged : Bool) (noticeMin minimumNoticeMin : Nat) : Bool :=
  cancelledOrChanged && decide (noticeMin < minimumNoticeMin)

/-- Source: DLR 14/2002/A [anexo] art. 26 n.º 4 (vigor 1900-01-01). Additional per indivisible hour beyond the period of
art. 23 n.º 3 (`periodMin`, a parameter here). -/
def pilotOvertimeHours (durationMin periodMin : Nat) : Nat := ceilDiv (durationMin - periodMin) 60

/-! ## Anexo art. 30 and 31: towage -/

/-- Source: DLR 14/2002/A [anexo] art. 30 n.º 1 (vigor 1900-01-01). Towage reduced by 25 % (supletivo, n.º 2) when the
tugs are more than 30 minutes late. -/
def towageReduction (tugDelayMin : Nat) (authorityValue : Option Rate) (assent : Bool) : Rate :=
  if 30 < tugDelayMin then supletivo 25000 authorityValue assent else 0

/-- Facts for the package surcharges of art. 31 n.º 4. -/
structure TowFacts where
  compassOrHoldingCurrent : Bool
  tugsPresent : Bool
  departureAssistance : Bool
  startDelayMin : Nat
  onlyTugTraction : Bool
  draggedOrBrokeMoorings : Bool

/-- Source: DLR 14/2002/A [anexo] art. 31 n.º 4 (vigor 1900-01-01). Package surcharges (supletivo, n.º 5): a) 25 %
compass or holding against current; b) 25 % tugs present and start after 60 minutes (30 for departure); c) 50 % only tug
traction; d) 100 % after dragging or breaking moorings. -/
def towSurcharges (f : TowFacts) : List (Bool × Rate) :=
  [ (f.compassOrHoldingCurrent, 25000),
    (f.tugsPresent && decide ((if f.departureAssistance then 30 else 60) < f.startDelayMin), 25000),
    (f.onlyTugTraction, 50000),
    (f.draggedOrBrokeMoorings, 100000) ]

/-- Source: DLR 14/2002/A [anexo] art. 31 n.º 2 (vigor 1900-01-01). Cancellation without the minimum notice fixed by the
port authority (n.º 1) gives supplementary cumulative fees. -/
def towCancellationFeeDue (cancelledOrChanged : Bool) (noticeMin minimumNoticeMin : Nat) : Bool :=
  cancelledOrChanged && decide (noticeMin < minimumNoticeMin)

/-- Both readings for dragging plus only tug traction: 150 % or 100 %. -/
theorem tow_surcharge_readings :
    sumReading (towSurcharges ⟨false, false, false, 0, true, true⟩) = 150000 ∧
    maxReading (towSurcharges ⟨false, false, false, 0, true, true⟩) = 100000 := by decide

/-! ## Anexo art. 34 and 35: mooring -/

/-- Source: DLR 14/2002/A [anexo] art. 34 n.º 1 (vigor 1900-01-01). Mooring fee reduced by 25 % (supletivo, n.º 2) when
a delay of more than 30 minutes is attributable to the sujeito activo. -/
def mooringReduction (delayMin : Nat) (attributableToProvider : Bool) (authorityValue : Option Rate)
    (assent : Bool) : Rate :=
  if attributableToProvider && decide (30 < delayMin) then supletivo 25000 authorityValue assent else 0

/-- Mooring operations of art. 35. -/
inductive MooringOp | mooring | unmooring | warpingAlongQuay | shifting
  deriving DecidableEq, Repr

/-- Source: DLR 14/2002/A [anexo] art. 35 n.º 3 (vigor 1900-01-01). Tolerance: 60 minutes for mooring, 30 for the others. -/
def tolerance : MooringOp → Nat
  | .mooring => 60
  | _ => 30

/-- Source: DLR 14/2002/A [anexo] art. 35 n.º 3 (vigor 1900-01-01). Hours or fractions of delay charged at 25 % each
(supletivo, n.º 5), staff present; reading A counts the delay from the confirmed hour. -/
def delayHoursA (op : MooringOp) (staffPresent : Bool) (delayMin : Nat) : Nat :=
  if staffPresent && decide (tolerance op < delayMin) then ceilDiv delayMin 60 else 0

/-- Source: DLR 14/2002/A [anexo] art. 35 n.º 3 (vigor 1900-01-01). Reading B counts only the delay after the tolerance. -/
def delayHoursB (op : MooringOp) (staffPresent : Bool) (delayMin : Nat) : Nat :=
  if staffPresent && decide (tolerance op < delayMin) then ceilDiv (delayMin - tolerance op) 60 else 0

/-- Mooring started 61 minutes late: reading A charges two hour-fractions (50 %), reading B one (25 %). -/
theorem mooring_delay_readings :
    delayHoursA .mooring true 61 = 2 ∧ delayHoursB .mooring true 61 = 1 := by decide

/-- Source: DLR 14/2002/A [anexo] art. 35 n.º 3 (vigor 1900-01-01). Additional fee: 25 % (or the authority's value) of the
fee of the GT class per hour or fraction (reading A). -/
def delayAdditional (classFee : Cents) (op : MooringOp) (staffPresent : Bool) (delayMin : Nat)
    (authorityValue : Option Rate) (assent : Bool) : Int :=
  classFee * supletivo 25000 authorityValue assent * delayHoursA op staffPresent delayMin

/-- Source: DLR 14/2002/A [anexo] art. 35 n.º 4 (vigor 1900-01-01). Staff kept more than two hours after the actual start:
25 % of the service fee per hour or fraction beyond the two hours. -/
def overtimeHours (durationMin : Nat) : Nat := if 120 < durationMin then ceilDiv (durationMin - 120) 60 else 0

/-- Source: DLR 14/2002/A [anexo] art. 35 n.º 2 (vigor 1900-01-01). Cancellation without the minimum notice of n.º 1
gives supplementary cumulative fees. -/
def mooringCancellationFeeDue (cancelledOrChanged : Bool) (noticeMin minimumNoticeMin : Nat) : Bool :=
  cancelledOrChanged && decide (noticeMin < minimumNoticeMin)

end Law.Acts.DLR_14_2002_A.P007
