import Law.Common
import Law.Prazos.Suspensos

/-!
# DL 165/2013 (reservas de segurança de petróleo), batch 001

## Articles formalized
* Decreto art. 7 n.ºs 1, 2, 4 (national obligation: 90 days of net imports, biofuels, reference year).
* Art. 9 n.ºs 1 to 3 (operators' minimum: 90 days of the average daily quantity introduced on the market).
* Art. 10 n.ºs 1, 2 (new operators: estimate, 30 days' notice).
* Art. 11 n.ºs 2 to 5 (strategic reserves: one third finished products, 75 % of consumption, nine categories, order of storage).
* Art. 16 n.º 2 (rotation of stocks within 90 days).
* Art. 18 n.ºs 3, 5 to 9 (one third finished, countable and non-countable places, 90 % factor, minimum tank sizes).
* Art. 20 n.ºs 1, 2, 3 (reserves in another Member State).
* Art. 22 n.ºs 2, 7 (update of the intervention plan, State covers the loss on mobilisation).
* Art. 24 n.ºs 1, 2 (monthly information deadlines), art. 25 n.ºs 2 a), 3 (annual summary date, five-year retention).
* Art. 26 (coima frames, negligence, attempt), art. 27 n.º 2 (60 % / 40 % split of coimas).
* Annex V (ENMC statutes): art. 5 n.º 5 c) (1 % of net assets), art. 7 n.º 5 (three-year mandates, at most three renewals),
  art. 15 n.º 2 f) (5 % of net assets), art. 15-A n.º 1 (meetings), art. 20 n.º 4 (25 % provision fund),
  art. 23 n.ºs 2, 4 (30 November / 31 March), art. 26 (monthly payments, interest, 45-day suspension, caução).

## Modelling choices and readings
* Quantities of oil are natural numbers in tonnes (crude-oil equivalent); the equivalence table of annex III is not in
  the DB text, so the caller supplies already-converted quantities.
* "Importações líquidas médias diárias" = annual net imports divided by the number of days of the reference year.
  To stay exact we never divide: "stock >= 90 days of daily average" is `90 * annual <= stock * daysInYear`.
* The reference year is the previous calendar year, except from 1 January to 30 June, when it is the year before that
  (art. 7 n.º 4 and art. 9 n.º 3). "Entre 1 de janeiro e 30 de junho" is read as months 1 to 6.
* Art. 7 n.º 1 and art. 18 n.º 7 combine: only 90 % of the countable stock is considered. We carry it in hundredths
  (`90 * countable`) so no rounding is needed.
* Art. 11 n.º 3 ("devem representar pelo menos 75 % do consumo interno nacional") is read as a coverage requirement on the
  categories of finished products chosen for the strategic reserve: the categories' consumption must be at least 75 %
  of national consumption (annex I is not in the text). Another reading (finished-product stock >= 75 % of consumption)
  is not modelled.
* Art. 10: the "estimativa" is annual; the reserve required is the art. 9 formula applied to the estimate for the year of
  start (a reading: the text only says "com base nessa estimativa"). "Antecedência mínima de 30 dias relativamente ao mês
  previsto" is read as: communicated at least 30 days before the first day of that month.
* Art. 16 n.º 2: replenishment on day 90 counts as in time; the temporary delegation contract is required "se necessário",
  read as: needed iff the stock without the rotated quantity falls below the minimum.
* Art. 18 n.ºs 5, 6: each lot sits in exactly one kind of place; the excluded places of n.º 6 are separate kinds and
  international bunkers are a flag. Judgment facts (licensed, controlled, immediately available) are `Bool` inputs.
* Art. 20: authorisation by the receiving State, contract terms and the despacho limits are `Bool`/`Option` inputs.
  "Até 30 dias antes do termo" is read as inclusive.
* Business days (art. 24, annex V art. 26) need the list of holidays: it is a predicate input. Weekends are Saturday and
  Sunday.
* The fixed dates for an act (art. 24 n.º 2, art. 25 n.º 2 a), annex V art. 23 n.ºs 2, 4 and art. 26
  n.ºs 1, 2) pass from a Sunday or holiday to the next working day (`passaFim`; DL 47344/1966
  [anexo] arts. 279 e) and 296); a Saturday does not move them. The decree has no rule of its own;
  the other reading, that the named day is the last one even then, is not followed. Municipal
  holidays are not in the calendar.
* Art. 26: coimas are in cents. Negligence halves both limits; the special attenuation of the attempt is not defined in
  this decree (it comes from the general regime, DL 433/82), so it is a function input.
* Art. 27 n.º 2: shares use integer division; the cent left over by rounding is exposed (`proceeds_remainder`).
* Annex V art. 26 n.º 3: interest is simple, annual, for the days in arrears; kept exact as
  principal * rate(milli-percent) * days, in units of 10^-5 cent * 365. The fallback rate is EURIBOR 1 month + 3 points.

## Findings
None.

## Left out
Art. 7 n.ºs 3, 5 (method refers to annex II; subjection to the obligation), art. 11 n.º 1 (what the strategic obligation
covers), art. 16 n.º 1 (principles of procurement), art. 18 n.ºs 1, 2, 4 (what may constitute reserves; annex III),
art. 20 n.º 2 (content of the despacho beyond limits), art. 22 n.ºs 1, 3, 4, 5, 6, 8, 9, art. 24 n.ºs 3 to 5, art. 25 n.º 1,
n.º 2 b), c), art. 27 n.º 1, annex V art. 5 n.ºs 1 to 4, art. 7 n.ºs 1 to 4, 6, 7, art. 15 n.ºs 1, 3, 4, art. 15-A n.ºs 2, 3,
art. 20 n.ºs 1 to 3, 5, 6, art. 23 n.ºs 1, 3 (competences, composition, procedure; no decidable condition).
Annex V art. 19-B is triaged.
-/

namespace Law.Acts.DL_165_2013.P001

open Law

/-! ### Calendar helpers -/

/-- Add `k` months keeping the day of month, or the last day of the target month if it does not exist. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- The day before `t`. -/
def prevDay (t : Date) : Date := Date.ofDays (t.toDays - 1)

/-- Number of days of calendar year `y`. -/
def daysInYear (y : Nat) : Nat := if Date.isLeap y then 366 else 365

/-- A business day: not Saturday or Sunday and not a holiday of the caller's calendar. -/
def isWorkday (hol : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !hol t

/-- Walk back from `t` (at most `fuel` days) to the first business day. -/
def lastWorkdayFrom (hol : Date → Bool) : Date → Nat → Date
  | t, 0 => t
  | t, n + 1 => if isWorkday hol t then t else lastWorkdayFrom hol (prevDay t) n

/-- Last business day of month `m` of year `y` (31 days of look-back are always enough unless every day is a holiday). -/
def lastBusinessDay (hol : Date → Bool) (y m : Nat) : Date :=
  lastWorkdayFrom hol ⟨y, m, Date.daysInMonth y m⟩ 31

/-! ### Art. 7 and art. 18 n.º 7: the national obligation -/

/-- Source: DL 165/2013 [decreto] art. 7 n.º 4 (vigor 2020-01-01). Year whose net imports count on `today`: the previous year, but the year before that from 1 January to 30 June. -/
def importsReferenceYear (today : Date) : Nat :=
  if today.m ≤ 6 then today.y - 2 else today.y - 1

/-- Source: DL 165/2013 [decreto] art. 7 n.º 2 (vigor 2020-01-01). Stock counted for the national obligation: other stock plus biofuels stored in Portugal that are meant to be blended for road transport. -/
def nationalCountableStock (other biofuels : Nat) (biofuelsForRoadBlending : Bool) : Nat :=
  other + (if biofuelsForRoadBlending then biofuels else 0)

/-- Source: DL 165/2013 [decreto] art. 18 n.º 7 (vigor 1900-01-01). Only 90 % of the countable stock is considered for the national obligation; result in hundredths of a tonne-unit. -/
def consideredStockHundredths (countable : Nat) : Nat := 90 * countable

/-- Source: DL 165/2013 [decreto] art. 7 n.º 1 (vigor 2020-01-01). The national obligation holds iff the considered stock (in hundredths) is at least 90 days of average daily net imports of the reference year `refYear`. -/
def nationalObligationMet (refYear annualNetImports consideredHundredths : Nat) : Bool :=
  decide (100 * (90 * annualNetImports) ≤ consideredHundredths * daysInYear refYear)

/-- With the 90 % factor the national obligation is met iff the countable stock covers 100 days of average daily net imports. -/
theorem national_obligation_is_100_days (y imports countable : Nat) :
    nationalObligationMet y imports (consideredStockHundredths countable) = true ↔
      100 * imports ≤ countable * daysInYear y := by
  simp only [nationalObligationMet, consideredStockHundredths, decide_eq_true_eq]
  rw [Nat.mul_assoc]
  omega

/-- On 30 June and 1 July the reference year changes by one (a cliff in the requirement). -/
theorem imports_reference_year_cliff (y : Nat) (hy : 2 ≤ y) :
    importsReferenceYear ⟨y, 6, 30⟩ + 1 = importsReferenceYear ⟨y, 7, 1⟩ := by
  simp [importsReferenceYear]; omega

/-- A leap reference year lowers the daily average, so anything that satisfies the obligation over 365 days does so over 366. -/
theorem leap_year_not_harder (imports considered : Nat)
    (h : 100 * (90 * imports) ≤ considered * 365) : 100 * (90 * imports) ≤ considered * 366 := by
  omega

/-! ### Art. 9: operators' minimum quantities -/

/-- Source: DL 165/2013 [decreto] art. 9 n.º 3 (vigor 2020-01-01). Year whose introductions on the national market count on `today`: the previous year, or the year before that from 1 January to 30 June. -/
def introductionsReferenceYear (today : Date) : Nat :=
  if today.m ≤ 6 then today.y - 2 else today.y - 1

/-- Source: DL 165/2013 [decreto] art. 9 n.ºs 1, 2 (vigor 2020-01-01). An operator's stock in one category covers 90 days of the average daily mass introduced on the national market in the reference year. -/
def operatorCategoryMet (refYear introducedMass stockMass : Nat) : Bool :=
  decide (90 * introducedMass ≤ stockMass * daysInYear refYear)

/-- Source: DL 165/2013 [decreto] art. 9 n.º 2 (vigor 2020-01-01). The operator complies iff every category in the list meets its minimum. -/
def operatorMet {κ : Type} (refYear : Nat) (cats : List κ) (introduced stock : κ → Nat) : Bool :=
  cats.all fun c => operatorCategoryMet refYear (introduced c) (stock c)

/-- The two reference-year rules agree on every date. -/
theorem reference_years_agree (t : Date) :
    importsReferenceYear t = introductionsReferenceYear t := rfl

/-- An operator that has introduced nothing in a category needs no stock in it. -/
theorem no_introductions_no_obligation (y stock : Nat) : operatorCategoryMet y 0 stock = true := by
  simp [operatorCategoryMet]

/-! ### Art. 10: new operators -/

/-- Source: DL 165/2013 [decreto] art. 10 n.º 1 (vigor 2020-01-01). An operator is new iff it introduced nothing in any category in the preceding year. -/
def isNewOperator (priorYearIntroductions : List Nat) : Bool := priorYearIntroductions.all (· == 0)

/-- Source: DL 165/2013 [decreto] art. 10 n.º 2 (vigor 2020-01-01). Last day to communicate the estimate: 30 days before the first day of the month in which introductions are expected to start. -/
def estimateDeadline (firstMonthStart : Date) : Date := Date.ofDays (firstMonthStart.toDays - 30)

/-- Source: DL 165/2013 [decreto] art. 10 n.º 2 (vigor 2020-01-01). The estimate is in time iff communicated by the deadline and it states the amount expected up to the end of the quarter. -/
def estimateValid (firstMonthStart communicated : Date) (statesQuarterAmount : Bool) : Bool :=
  decide (communicated ≤ estimateDeadline firstMonthStart) && statesQuarterAmount

/-- Source: DL 165/2013 [decreto] art. 10 n.º 1 (vigor 2020-01-01). The new operator's reserve, based on its annual estimate of introductions, is the art. 9 formula applied to the estimate for the year of start. -/
def newOperatorReserveMet (startYear estimatedMass stockMass : Nat) : Bool :=
  decide (90 * estimatedMass ≤ stockMass * daysInYear startYear)

/-! ### Art. 11: strategic reserves -/

/-- Source: DL 165/2013 [decreto] art. 11 n.º 4 (vigor 1900-01-01). The nine categories of finished products for the strategic reserve. -/
inductive StrategicCategory where
  | gpl | motorGasoline | aviationGasoline | gasolineTypeJetFuel | keroseneTypeJetFuel
  | otherKerosene | gasoilDiesel | fuelOil | biofuels
  deriving DecidableEq, Repr

/-- Source: DL 165/2013 [decreto] art. 11 n.º 4 (vigor 1900-01-01). The list of the categories. -/
def StrategicCategory.all : List StrategicCategory :=
  [.gpl, .motorGasoline, .aviationGasoline, .gasolineTypeJetFuel, .keroseneTypeJetFuel,
   .otherKerosene, .gasoilDiesel, .fuelOil, .biofuels]

/-- Source: DL 165/2013 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The national security reserves must be at least one third finished products. -/
def nationalFinishedShareMet (finishedStock totalNationalStock : Nat) : Bool :=
  decide (totalNationalStock ≤ 3 * finishedStock)

/-- Source: DL 165/2013 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Reading: the categories of finished products chosen cover at least 75 % of national internal consumption. -/
def categoriesCoverConsumption (coveredConsumption totalConsumption : Nat) : Bool :=
  decide (3 * totalConsumption ≤ 4 * coveredConsumption)

/-- Source: DL 165/2013 [decreto] art. 11 n.º 5 (vigor 1900-01-01). The three places of storage, in order of priority. -/
inductive StorageSite where
  | ownInstallation | nationalContracted | otherMemberState
  deriving DecidableEq, Repr

/-- Source: DL 165/2013 [decreto] art. 11 n.º 5 (vigor 1900-01-01). Priority rank (lower is preferred). -/
def StorageSite.rank : StorageSite → Nat
  | .ownInstallation => 0
  | .nationalContracted => 1
  | .otherMemberState => 2

/-- Source: DL 165/2013 [decreto] art. 11 n.º 5 (vigor 1900-01-01). A site may be used only if no site of higher priority is available (economic efficiency is a judgment already reflected in the availability inputs). -/
def siteAllowed (ownAvailable nationalAvailable : Bool) : StorageSite → Bool
  | .ownInstallation => true
  | .nationalContracted => !ownAvailable
  | .otherMemberState => !ownAvailable && !nationalAvailable

/-- Another Member State is allowed only when neither of the national options is available. -/
theorem abroad_last_resort (o n : Bool) :
    siteAllowed o n .otherMemberState = true ↔ o = false ∧ n = false := by
  cases o <;> cases n <;> simp [siteAllowed]

/-- Whenever a site is allowed, every site of strictly better rank is unavailable (the order is respected). -/
theorem allowed_means_better_unavailable (o n : Bool) (s : StorageSite)
    (h : siteAllowed o n s = true) :
    (StorageSite.rank s > 0 → o = false) ∧ (StorageSite.rank s > 1 → n = false) := by
  cases o <;> cases n <;> cases s <;> simp_all [siteAllowed, StorageSite.rank]

/-! ### Art. 16: rotation -/

/-- Source: DL 165/2013 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Rotation: the quantity withdrawn must be replaced within 90 days of the withdrawal. -/
def rotationInTime (withdrawn replenished : Date) : Bool :=
  decide (replenished ≤ withdrawn.addDays 90)

/-- Source: DL 165/2013 [decreto] art. 16 n.º 2 (vigor 1900-01-01). A temporary delegation contract is needed iff, without the rotated quantity, the stock is below the minimum reserve. -/
def delegationContractNeeded (stockWithoutRotated minimumReserve : Nat) : Bool :=
  decide (stockWithoutRotated < minimumReserve)

/-! ### Art. 18: counting the reserves -/

/-- Source: DL 165/2013 [decreto] art. 18 n.ºs 5, 6 (vigor 1900-01-01). Where a lot of oil is held: places that may count (n.º 5) and places that may not (n.º 6 a) to e)). -/
inductive HoldingPlace where
  | tankerInNationalPort | licensedStorage | coastalVessel | otherMemberStateStorage
  | retailTank | nonObligedConsumerTank | transportTank | pipeline | armedForces
  deriving DecidableEq, Repr

/-- Source: DL 165/2013 [decreto] art. 18 n.ºs 5, 6 (vigor 1900-01-01). A lot with its quantity and the facts that make its place eligible. -/
structure Lot where
  place : HoldingPlace
  qty : Nat
  /-- tanker in a national port under the port authority -/
  underPortAuthority : Bool := false
  /-- storage installation duly licensed (customs regime irrelevant) -/
  licensed : Bool := false
  /-- vessel moving inside national borders under control of the authorities and with immediately available cargo -/
  insideBordersControlledAvailable : Bool := false
  /-- storage in another Member State under the conditions of art. 20 -/
  art20Satisfied : Bool := false
  /-- destined to be sold as international marine bunkers -/
  internationalBunkers : Bool := false

/-- Source: DL 165/2013 [decreto] art. 18 n.º 5 (vigor 1900-01-01). The place of the lot is one that may be counted, with its condition fulfilled; the n.º 6 places never are. -/
def Lot.placeEligible (l : Lot) : Bool :=
  match l.place with
  | .tankerInNationalPort => l.underPortAuthority
  | .licensedStorage => l.licensed
  | .coastalVessel => l.insideBordersControlledAvailable
  | .otherMemberStateStorage => l.art20Satisfied
  | _ => false

/-- Source: DL 165/2013 [decreto] art. 18 n.º 6 (vigor 1900-01-01). Quantity of the lot that counts: zero for international bunkers and for the excluded places. -/
def Lot.counted (l : Lot) : Nat :=
  if l.internationalBunkers then 0 else if l.placeEligible then l.qty else 0

/-- Source: DL 165/2013 [decreto] art. 18 n.ºs 5, 6 (vigor 1900-01-01). Total countable stock of a list of lots. -/
def countableStock (lots : List Lot) : Nat := (lots.map Lot.counted).sum

/-- Nothing held in a retail tank, a non-obliged consumer's tank, a tank truck, a pipeline or by the armed forces counts, whatever the flags. -/
theorem excluded_places_never_count (l : Lot)
    (h : l.place = .retailTank ∨ l.place = .nonObligedConsumerTank ∨ l.place = .transportTank ∨
         l.place = .pipeline ∨ l.place = .armedForces) :
    l.counted = 0 := by
  rcases l with ⟨p, q, a, b, c, d, e⟩
  simp only [Lot.counted, Lot.placeEligible] at *
  rcases h with h | h | h | h | h <;> subst h <;> simp

/-- Bunkers never count, even in an eligible place. -/
theorem bunkers_never_count (l : Lot) (h : l.internationalBunkers = true) : l.counted = 0 := by
  simp [Lot.counted, h]

/-- Source: DL 165/2013 [decreto] art. 18 n.º 3 (vigor 1900-01-01). Each obliged operator must hold at least one third of its obligation in finished products (products being made or mixed count as finished). -/
def operatorFinishedShareMet (obligation finished inProcessOrMixing : Nat) : Bool :=
  decide (obligation ≤ 3 * (finished + inProcessOrMixing))

/-- If every operator holds a third of its obligation in finished products, so do all together (aggregate one-third rule of art. 11 n.º 2 is implied). -/
theorem finished_share_aggregates (ops : List (Nat × Nat))
    (h : ∀ p ∈ ops, p.1 ≤ 3 * p.2) : (ops.map Prod.fst).sum ≤ 3 * (ops.map Prod.snd).sum := by
  induction ops with
  | nil => simp
  | cons p t ih =>
    simp only [List.map_cons, List.sum_cons]
    have h1 := h p (by simp)
    have h2 := ih (fun q hq => h q (by simp [hq]))
    omega

/-- Source: DL 165/2013 [decreto] art. 18 n.º 8 (vigor 1900-01-01). Kinds of product with different minimum tank sizes. -/
inductive TankClass where
  | finishedOrRefineryFeed | lpg | crudeOil
  deriving DecidableEq, Repr

/-- Source: DL 165/2013 [decreto] art. 18 n.º 8 (vigor 1900-01-01). Minimum tank capacity in m3: 100 (finished products, biofuels, additives, refinery hydrocarbons), 50 (GPL), 1 000 (crude). -/
def TankClass.minM3 : TankClass → Nat
  | .finishedOrRefineryFeed => 100
  | .lpg => 50
  | .crudeOil => 1000

/-- Source: DL 165/2013 [decreto] art. 18 n.º 9 (vigor 1900-01-01). Capacity that counts: the tank's own, plus the neighbouring tank's if the interconnection is authorised on a reasoned request and safety rules are observed. -/
def effectiveCapacity (own neighbour : Nat) (interconnected authorisedOnRequest safe : Bool) : Nat :=
  if interconnected && authorisedOnRequest && safe then own + neighbour else own

/-- Source: DL 165/2013 [decreto] art. 18 n.ºs 8, 9 (vigor 1900-01-01). A reserve tank is acceptable iff the installation is licensed and the effective capacity reaches the minimum for the class. -/
def reserveTankOk (c : TankClass) (licensed : Bool) (effective : Nat) : Bool :=
  licensed && decide (c.minM3 ≤ effective)

/-- Interconnection never makes a tank less acceptable, and without authorisation it changes nothing. -/
theorem interconnection_only_helps (own nb : Nat) (i a s : Bool) :
    own ≤ effectiveCapacity own nb i a s ∧ (a = false → effectiveCapacity own nb i a s = own) := by
  cases i <;> cases a <;> cases s <;> simp [effectiveCapacity]

/-- LPG may be stored in the smallest tanks and crude oil needs the largest. -/
theorem tank_minimum_order : TankClass.lpg.minM3 < TankClass.finishedOrRefineryFeed.minM3 ∧
    TankClass.finishedOrRefineryFeed.minM3 < TankClass.crudeOil.minM3 := by decide

/-! ### Art. 20: reserves in another Member State -/

/-- Source: DL 165/2013 [decreto] art. 20 n.º 1 a) (vigor 1900-01-01). Guarantees the host Member State must give. -/
structure HostGuarantees where
  priorAuthorisation : Bool
  noObjectionToTransportHome : Bool
  verifiedAndNotCountedByHost : Bool
  notifiedToCommission : Bool

/-- Source: DL 165/2013 [decreto] art. 20 n.º 1 b) (vigor 1900-01-01). Terms of the contract when the stock belongs to a third party. -/
structure ThirdPartyContract where
  rightToBuyInCrisis : Bool
  durationDays : Nat
  specifiesPlaceHolderQtyCategory : Bool
  beneficiaryAccess : Bool
  holderUnderHostJurisdiction : Bool

/-- Source: DL 165/2013 [decreto] art. 20 n.º 1 b) (vigor 1900-01-01). All five contract conditions, including a minimum duration of 90 days. -/
def ThirdPartyContract.ok (c : ThirdPartyContract) : Bool :=
  c.rightToBuyInCrisis && decide (90 ≤ c.durationDays) && c.specifiesPlaceHolderQtyCategory &&
    c.beneficiaryAccess && c.holderUnderHostJurisdiction

/-- Source: DL 165/2013 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Stock abroad may count only if it is crude or finished products of the right category, the host gives all guarantees, and either the stock is owned by ENMC or the operator, or the contract is sound. -/
def foreignStorageAllowed (crudeOrSameCategoryFinished : Bool) (g : HostGuarantees)
    (ownedByEnmcOrOperator : Bool) (c : ThirdPartyContract) : Bool :=
  crudeOrSameCategoryFinished && g.priorAuthorisation && g.noObjectionToTransportHome &&
    g.verifiedAndNotCountedByHost && g.notifiedToCommission && (ownedByEnmcOrOperator || c.ok)

/-- Source: DL 165/2013 [decreto] art. 20 n.º 3 a) (vigor 1900-01-01). The period requested is between 90 and 365 days, unless a longer period results from the contracts. -/
def foreignPeriodOk (requestedDays longestContractDays : Nat) : Bool :=
  decide (90 ≤ requestedDays) && decide (requestedDays ≤ max 365 longestContractDays)

/-- Source: DL 165/2013 [decreto] art. 20 n.º 3 a) (vigor 1900-01-01). Renewal must be requested from ENMC at least 30 days before the end of the period. -/
def renewalRequestInTime (periodEnd requested : Date) : Bool :=
  decide (requested ≤ Date.ofDays (periodEnd.toDays - 30))

/-- Source: DL 165/2013 [decreto] art. 20 n.º 2 a), c) (vigor 1900-01-01). The optional limits the despacho may set: a national ceiling for stock abroad and a percentage (0 to 100) of each operator's obligation. -/
def withinDespachoLimits (nationalCeiling : Option Nat) (nationalAbroadAfter : Nat)
    (percentCap : Option Nat) (operatorObligation operatorAbroadAfter : Nat) : Bool :=
  (match nationalCeiling with | none => true | some c => decide (nationalAbroadAfter ≤ c)) &&
  (match percentCap with | none => true | some p => decide (100 * operatorAbroadAfter ≤ p * operatorObligation))

/-- The 90-day minimum of a third-party contract and the 90-day minimum of the authorised period coincide, so a period at the
minimum is always covered by a contract of at least that length. -/
theorem minimum_period_matches_minimum_contract (d : Nat) (c : ThirdPartyContract)
    (hc : c.ok = true) (hd : foreignPeriodOk d 0 = true) : 90 ≤ c.durationDays ∧ 90 ≤ d := by
  simp only [ThirdPartyContract.ok, Bool.and_eq_true, decide_eq_true_eq] at hc
  obtain ⟨⟨⟨⟨_, h90⟩, _⟩, _⟩, _⟩ := hc
  simp only [foreignPeriodOk, Bool.and_eq_true, decide_eq_true_eq] at hd
  exact ⟨h90, hd.1⟩

/-! ### Art. 22: intervention plan -/

/-- Source: DL 165/2013 [decreto] art. 22 n.º 2 (vigor 1900-01-01). The plan is updated every two years, or sooner if circumstances require. -/
def planUpdateDue (lastUpdate today : Date) (circumstancesRequireSooner : Bool) : Bool :=
  circumstancesRequireSooner || decide (addMonths lastUpdate 24 ≤ today)

/-- Source: DL 165/2013 [decreto] art. 22 n.º 7 (vigor 1900-01-01). Loss assumed by the State: the part of the average acquisition cost not covered by the sale or loan revenue plus the proportional use of the provision fund (never negative). -/
def stateLoss (acquisitionCost revenue provisionFundUse : Cents) : Cents :=
  max 0 (acquisitionCost - provisionFundUse - revenue)

/-- The State covers nothing when revenue plus fund use reaches the cost, and the loss never exceeds the uncovered cost. -/
theorem state_loss_bounds (cost rev fund : Int) (hf : 0 ≤ fund) (hr : 0 ≤ rev) :
    0 ≤ stateLoss cost rev fund ∧ stateLoss cost rev fund ≤ max 0 cost ∧
    (cost ≤ rev + fund → stateLoss cost rev fund = 0) := by
  unfold stateLoss
  simp only [Cents, Int.max_def]
  refine ⟨?_, ?_, ?_⟩ <;> split <;> omega

/-! ### Art. 24, 25: information and records -/

/-- Source: DL 165/2013 [decreto] art. 24 n.º 1 (vigor 2020-01-01). Deadline, in month `m` of `y`, to report the reserves to be held in the following month: the last business day of the month. -/
def reserveInfoDeadline (hol : Date → Bool) (y m : Nat) : Date := lastBusinessDay hol y m

/-- Source: DL 165/2013 [decreto] art. 24 n.º 2 (vigor 2020-01-01). Deadline, in month `m` of `y`, to report the quantities introduced on the market in the previous month: day 15. -/
def introductionsReportDeadline (y m : Nat) : Date := Law.Prazos.passaFim ⟨y, m, 15⟩

/-- Source: DL 165/2013 [decreto] art. 24 n.ºs 1, 2 (vigor 2020-01-01). A submission is in time iff made on or before its deadline. -/
def submissionInTime (deadline sent : Date) : Bool := decide (sent ≤ deadline)

/-- Source: DL 165/2013 [decreto] art. 25 n.º 2 a) (vigor 2020-01-01). Date by which DGEG sends the Commission the summary of the register for the last day of the preceding year: 25 February. -/
def annualSummaryDeadline (year : Nat) : Date := Law.Prazos.passaFim ⟨year, 2, 25⟩

/-- Source: DL 165/2013 [decreto] art. 25 n.º 3 (vigor 2020-01-01). A record must be kept five years: it may be discarded only on or after the fifth anniversary of its creation. -/
def mayDiscardRecord (created today : Date) : Bool := decide (addMonths created 60 ≤ today)

/-- Without holidays the reserve information deadline is a weekday within three days of the end of the month (checked for 2026). -/
theorem reserve_deadline_2026 :
    (List.range 12).all (fun i =>
      let d := reserveInfoDeadline (fun _ => false) 2026 (i + 1)
      decide (d.weekday < 5) && decide (Date.daysInMonth 2026 (i + 1) - 3 ≤ d.d) &&
      decide (d.m = i + 1)) = true := by decide

/-- The report on introductions (day 15) always falls before the reserve report (last business day) of the same month in 2026. -/
theorem introductions_before_reserves_2026 :
    (List.range 12).all (fun i =>
      decide (introductionsReportDeadline 2026 (i + 1) ≤
        reserveInfoDeadline (fun _ => false) 2026 (i + 1))) = true := by
  decide +kernel

/-! ### Art. 26: coimas -/

/-- A closed interval of coima amounts in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: DL 165/2013 [decreto] art. 26 n.º 1 (vigor 2020-01-01). The two offences. -/
inductive Offence where
  | reserveQuantities  -- alínea a): not holding the quantities of art. 9
  | communicationOrInformation  -- alínea b): arts. 10 and 24
  deriving DecidableEq, Repr

/-- Source: DL 165/2013 [decreto] art. 26 n.º 1 (vigor 2020-01-01). Legal or natural person. -/
inductive Person where
  | legal | natural
  deriving DecidableEq, Repr

/-- Source: DL 165/2013 [decreto] art. 26 n.º 1 (vigor 2020-01-01). Coima frame for wilful breach: a) 20 000 to 44 891 EUR (legal), 1 500 to 3 740 EUR (natural); b) 2 500 to 35 000 EUR (legal), 250 to 3 740 EUR (natural). -/
def baseFrame : Offence → Person → Frame
  | .reserveQuantities, .legal => ⟨2000000, 4489100⟩
  | .reserveQuantities, .natural => ⟨150000, 374000⟩
  | .communicationOrInformation, .legal => ⟨250000, 3500000⟩
  | .communicationOrInformation, .natural => ⟨25000, 374000⟩

/-- Source: DL 165/2013 [decreto] art. 26 n.º 2 (vigor 2020-01-01). Negligence is punishable and both limits are halved. -/
def halve (f : Frame) : Frame := ⟨f.lo / 2, f.hi / 2⟩

/-- Source: DL 165/2013 [decreto] art. 26 n.º 2 (vigor 2020-01-01). Frame for the consummated offence, wilful or negligent. -/
def frameFor (o : Offence) (p : Person) (negligent : Bool) : Frame :=
  if negligent then halve (baseFrame o p) else baseFrame o p

/-- Source: DL 165/2013 [decreto] art. 26 n.º 3 (vigor 2020-01-01). The attempt is punished with the frame of the consummated offence, specially attenuated (the attenuation, from the general regime, is an input). -/
def attemptFrame (attenuate : Frame → Frame) (o : Offence) (p : Person) (negligent : Bool) : Frame :=
  attenuate (frameFor o p negligent)

/-- Source: DL 165/2013 [decreto] art. 26 n.º 1 (vigor 2020-01-01). An amount is within a frame iff between its limits. -/
def Frame.admits (f : Frame) (x : Cents) : Bool := decide (f.lo ≤ x ∧ x ≤ f.hi)

/-- All limits are even numbers of cents, so halving for negligence is exact. -/
theorem negligence_halving_exact :
    ∀ o p, (baseFrame o p).lo % 2 = 0 ∧ (baseFrame o p).hi % 2 = 0 := by
  intro o p; cases o <;> cases p <;> decide

/-- Every frame is well formed and the negligent frame lies within the wilful one. -/
theorem negligent_frame_inside_wilful :
    ∀ o p, (frameFor o p false).lo ≤ (frameFor o p false).hi ∧
      (frameFor o p false).lo ≥ (frameFor o p true).lo ∧
      (frameFor o p false).hi ≥ (frameFor o p true).hi := by
  intro o p; cases o <;> cases p <;> decide

/-- A legal person's minimum for failing to hold the reserves (20 000 EUR) lies below the maximum for a mere information breach
(35 000 EUR): the frames of the two offences overlap, so a lighter information breach can be fined more than the heaviest
minimum of the reserve offence. -/
theorem legal_person_frames_overlap :
    (baseFrame .reserveQuantities .legal).lo < (baseFrame .communicationOrInformation .legal).hi := by decide

/-- For a natural person the maximum is the same (3 740 EUR) for both offences. -/
theorem natural_person_same_maximum :
    (baseFrame .reserveQuantities .natural).hi = (baseFrame .communicationOrInformation .natural).hi := by decide

/-! ### Art. 27 n.º 2: proceeds -/

/-- Source: DL 165/2013 [decreto] art. 27 n.º 2 (vigor 1900-01-01). The State's 60 % of the proceeds of a coima. -/
def stateShare (proceeds : Cents) : Cents := proceeds * 60 / 100

/-- Source: DL 165/2013 [decreto] art. 27 n.º 2 (vigor 1900-01-01). The ENMC's 40 % of the proceeds of a coima. -/
def enmcShare (proceeds : Cents) : Cents := proceeds * 40 / 100

/-- Rounding each share down can leave at most one cent unassigned; nothing is paid out twice. -/
theorem proceeds_remainder (p : Int) :
    stateShare p + enmcShare p ≤ p ∧ p - 1 ≤ stateShare p + enmcShare p := by
  unfold stateShare enmcShare; simp only [Cents]; omega

/-! ### Annex V (statutes of the ENMC) -/

/-- Source: DL 165/2013 [anexo5] art. 5 n.º 5 c) (vigor 1900-01-01). The vogal proposed by the Finance minister must expressly approve any matter whose financial impact exceeds 1 % of net assets. -/
def vogalApprovalRequired (impact netAssets : Cents) : Bool := decide (netAssets < 100 * impact)

/-- Source: DL 165/2013 [anexo5] art. 7 n.º 5 (vigor 1900-01-01). A mandate lasts three years. -/
def mandateEnd (start : Date) : Date := addMonths start 36

/-- Source: DL 165/2013 [anexo5] art. 7 n.º 5 (vigor 1900-01-01). A mandate may be renewed only if it has been renewed fewer than three consecutive times. -/
def mayRenew (renewalsSoFar : Nat) : Bool := decide (renewalsSoFar < 3)

/-- Source: DL 165/2013 [anexo5] art. 7 n.º 5 (vigor 1900-01-01). The holder stays in office after the end of the mandate until effectively replaced. -/
def holdsOffice (start today : Date) (successorInstalled : Bool) : Bool :=
  decide (today ≤ mandateEnd start) || !successorInstalled

/-- At most four consecutive mandates, hence at most twelve years (144 months) of continuous office by mandate length. -/
theorem max_consecutive_mandates (k : Nat) (h : mayRenew k = true) : 36 * (k + 2) ≤ 144 := by
  simp [mayRenew] at h; omega

/-- Source: DL 165/2013 [anexo5] art. 15 n.º 2 f) (vigor 1900-01-01). The fiscal council's prior opinion is required for financing or contracts creating obligations above 5 % of net assets, unless approved in the activity plan and budget. -/
def fiscalPriorOpinionRequired (obligation netAssets : Cents) (approvedInPlan : Bool) : Bool :=
  !approvedInPlan && decide (5 * netAssets < 100 * obligation)

/-- Source: DL 165/2013 [anexo5] art. 15-A n.º 1 (vigor 1900-01-01). The CNC meets ordinarily once per semester. -/
def cncOrdinaryMeetingsOk (meetingsInSemester : Nat) : Bool := decide (1 ≤ meetingsInSemester)

/-- Source: DL 165/2013 [anexo5] art. 15-A n.º 1 (vigor 1900-01-01). An extraordinary meeting is held when called by the chair on its own initiative, requested by the chair of the board, or requested by at least one third of the members. -/
def cncExtraordinaryMeetingHeld (chairCalls boardChairRequests : Bool) (requesters members : Nat) : Bool :=
  chairCalls || boardChairRequests || (decide (0 < members) && decide (members ≤ 3 * requesters))

/-- Source: DL 165/2013 [anexo5] art. 20 n.º 4 (vigor 1900-01-01). The provision fund must reach at least 25 % of the acquisition cost of the reserves held. -/
def provisionFundMet (fund acquisitionCost : Cents) : Bool := decide (25 * acquisitionCost ≤ 100 * fund)

/-- Source: DL 165/2013 [anexo5] art. 23 n.º 2 (vigor 1900-01-01). The activity plan and budget for year `y` are due on 30 November of the previous year. -/
def activityPlanDeadline (y : Nat) : Date := Law.Prazos.passaFim ⟨y - 1, 11, 30⟩

/-- Source: DL 165/2013 [anexo5] art. 23 n.º 4 (vigor 1900-01-01). The report and accounts for year `y`, with the fiscal council's opinions, are due on 31 March of the following year. -/
def accountsDeadline (y : Nat) : Date := Law.Prazos.passaFim ⟨y + 1, 3, 31⟩

/-- Source: DL 165/2013 [anexo5] art. 26 n.º 1 (vigor 1900-01-01). Operators give the previous month's introductions by day 15. -/
def paymentInfoDeadline (y m : Nat) : Date := Law.Prazos.passaFim ⟨y, m, 15⟩

/-- Source: DL 165/2013 [anexo5] art. 26 n.º 2 (vigor 1900-01-01). ENMC issues the invoice by day 20 of the month. -/
def invoiceDeadline (y m : Nat) : Date := Law.Prazos.passaFim ⟨y, m, 20⟩

/-- Source: DL 165/2013 [anexo5] art. 26 n.º 2 (vigor 1900-01-01). The invoice is to be paid by the last business day of the same month. -/
def paymentDeadline (hol : Date → Bool) (y m : Nat) : Date := lastBusinessDay hol y m

/-- Source: DL 165/2013 [anexo5] art. 26 n.º 3 (vigor 1900-01-01). Annual rate on late payments: the legal rate if there is one, otherwise EURIBOR 1 month plus 3 percentage points (milli-percent). -/
def lateRate (legalRate : Option Rate) (euribor1m : Rate) : Rate :=
  match legalRate with
  | some r => r
  | none => euribor1m + 3000

/-- Source: DL 165/2013 [anexo5] art. 26 n.º 3 (vigor 1900-01-01). Simple interest for `days` of delay on `principal` cents, exact, in units of 10^-5 cent times 365. -/
def lateInterest (principal : Cents) (rate : Rate) (days : Nat) : Int := principal * rate * days

/-- Source: DL 165/2013 [anexo5] art. 26 n.º 4 (vigor 1900-01-01). ENMC may propose suspending the operator's introductions when the default exceeds 45 days. -/
def maySuggestSuspension (daysInDefault : Nat) : Bool := decide (45 < daysInDefault)

/-- Source: DL 165/2013 [anexo5] art. 26 n.ºs 5, 6 (vigor 1900-01-01). What happens to the caução. -/
inductive CautionOutcome where
  | held | returned | forfeitable
  deriving DecidableEq, Repr

/-- Source: DL 165/2013 [anexo5] art. 26 n.º 6 (vigor 1900-01-01). The caução is lost (at ENMC's request) on repeated default of more than 45 days, and returned after a year of regular compliance. -/
def cautionOutcome (repeatDefaultDays : Nat) (regularForOneYear : Bool) : CautionOutcome :=
  if 45 < repeatDefaultDays then .forfeitable else if regularForOneYear then .returned else .held

/-- Interest is simple: the interest for two periods is the sum of the interests (no compounding). -/
theorem interest_additive (p : Cents) (r : Rate) (a b : Nat) :
    lateInterest p r (a + b) = lateInterest p r a + lateInterest p r b := by
  unfold lateInterest; push_cast; rw [Int.mul_add]

/-- A default of exactly 45 days allows neither suspension nor forfeiture of the caução. -/
theorem forty_five_days_boundary :
    maySuggestSuspension 45 = false ∧ cautionOutcome 45 true = .returned := by decide

/-- Whenever the caução is forfeitable it is not returned, even if the year was otherwise regular. -/
theorem forfeit_overrides_return (d : Nat) (h : 45 < d) : cautionOutcome d true = .forfeitable := by
  simp [cautionOutcome, h]

/-- In 2026, with no holidays before the payment date, the invoice deadline precedes the payment
deadline in every month. -/
theorem invoice_before_payment_2026 :
    (List.range 12).all (fun i =>
      decide (invoiceDeadline 2026 (i + 1) ≤
        paymentDeadline (fun _ => false) 2026 (i + 1))) = true := by
  decide +kernel

/-- 15 November 2026, 25 February 2024 and 20 September 2026 are Sundays; 30 November 2025 and 31
March 2024 are too, the first before a holiday. -/
example : introductionsReportDeadline 2026 11 = ⟨2026, 11, 16⟩ ∧
    paymentInfoDeadline 2026 11 = ⟨2026, 11, 16⟩ ∧
    annualSummaryDeadline 2024 = ⟨2024, 2, 26⟩ ∧
    invoiceDeadline 2026 9 = ⟨2026, 9, 21⟩ ∧
    activityPlanDeadline 2026 = ⟨2025, 12, 2⟩ ∧
    accountsDeadline 2023 = ⟨2024, 4, 1⟩ := by
  decide +kernel

end Law.Acts.DL_165_2013.P001
