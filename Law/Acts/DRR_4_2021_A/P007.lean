import Law.Common

/-!
# DRR 4/2021/A — Azores incentives for new electric vehicles and charging points, batch 007

Text: DB consolidated version (vigor as cited per definition).

## Articles formalized
* art. 2 (vehicle and charging-point definitions; «veículo elétrico novo»: invoice within 30 working days of the
  first registration);
* art. 3 (the two incentives; eligibility for the scrappage, disability and time-of-use tariff majorations);
* art. 8 (light vehicles: 10 % of PVP capped at 3 000 € / 2 000 € per unit, +1 000 € scrappage, +300 € disability,
  PVP ceiling 62 500 € unless a despacho lifts it);
* arts. 9, 10 (motorcycles / tricycles and quadricycles: 20 % capped at 750 €, +200 € disability);
* art. 11 (e-bikes: 50 % capped at 300 €, +100 € disability, PVP floor 500 €);
* art. 12 (charging points: 50 % capped at 700 €, +250 € time-of-use tariff);
* art. 14 n.º 2 (earlier awards count towards the art. 13 n.º 2 unit limits until four years after publication of
  the nominal list); the unit limits are taken from art. 13 n.º 2, defined locally with their own source line;
* art. 14-A (120-day submission window from the last receipt / leasing contract signature);
* art. 15 (award by despacho; e-mail notification within 15 days of its signature);
* art. 17 (four-year retention, export ban and document keeping; on breach the managing body *may* claim the whole
  incentive back).

## Modelling choices and readings
* Prices in `Cents`. Percentages of the price are kept exact in units of 10⁻⁵ cent (`Exact`, as `Law.scaled`):
  the act does not say how to round. Caps and majorations are converted with `ofCents`.
* «Preço de venda ao público» read as IVA-included everywhere. Only art. 8 n.º 1, n.º 4 and art. 11 n.º 3 say
  «com IVA incluído»; art. 8 n.º 2 and arts. 9, 10, 12 are silent. Noted, not a finding.
* Majorations are added on top of the capped base (art. 8 n.º 3: «Os incentivos ... têm as seguintes majorações»).
  The art. 8 n.º 3 c) scrappage majoration applies to individuals and companies alike («candidatos»); the
  disability majorations (art. 8 n.º 3 d), 9 n.º 2, 10 n.º 2, 11 n.º 2) only to natural persons.
* Art. 8 n.º 5 (despacho lifting the 62 500 € ceiling) and the art. 17 n.º 5 refund decision («pode solicitar»)
  are Bool inputs.
* Art. 2 f): «não ultrapasse 30 dias úteis relativamente à data da primeira matrícula» read as: the invoice is not
  later than 30 working days after the registration (`isNewVehicle`). A symmetric reading (no more than 30 working
  days on either side, `isNewVehicleSymmetric`) is also encoded; `new_vehicle_readings_differ` shows they part
  only for invoices issued more than 30 working days *before* registration. Working days are a parameter
  (`isWorkingDay`), since holidays are outside the text.
* Months (art. 8 n.º 3 c), three months before or after acquisition) and years (four years in arts. 14 and 17) are
  calendar months, clamping the day to the end of the target month (`addMonths`/`subMonths`).
* Art. 14-A and art. 15 n.º 2 count calendar days (the text does not say «úteis»).
* Art. 17: the four-year periods have no stated starting point; the start is an input (`start`).

## Notes (not findings)
* Art. 3 n.º 3 c) («data não superior a três meses relativamente à data do recibo») and art. 8 n.º 3 c) (three
  months before or after acquisition) agree under the symmetric reading of art. 3; art. 8 is the operative one.
* Art. 8 n.º 1/n.º 2 unit limits (1 / 3) coincide with art. 13 n.º 2 a)/b); arts. 9–11 «uma unidade» with
  art. 13 n.º 2 c) (`unit_limits_agree`).
* Cliffs (intended by the text, not findings): a light vehicle at 62 500,00 € gets the full 3 000 €, one cent more
  gets nothing without a despacho (`light_ceiling_cliff`); an e-bike at 499,99 € gets nothing, at 500 € gets
  250 € (`ebike_floor_cliff`). The art. 8 n.º 1 cap binds from 30 000 € (`light_cap_from_30000`), so between
  30 000 € and 62 500 € the amount is flat.
* An individual can receive at most 4 300 € for a light vehicle (`light_individual_max`).
* An earlier award stops counting for art. 14 n.º 2 exactly four calendar years after the list's publication
  (`award_stops_counting_at_four_years`).

## Findings
None.
-/

namespace Law.Acts.DRR_4_2021_A.P007

open Law

/-- Money in units of 10⁻⁵ cent (exact result of `Cents × Rate`). -/
abbrev Exact := Int

/-- Cents to `Exact` units. -/
def ofCents (c : Cents) : Exact := c * 100000

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar months, clamping the day to the last day of the target month. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Number of working days `d` with `a < d ≤ b` (0 if `b ≤ a`). -/
def workingDaysAfter (isWorkingDay : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter
    (fun i => isWorkingDay (Date.ofDays (a.toDays + i + 1)))).length

/-! ## Art. 2 — definitions -/

/-- Vehicle categories mentioned in art. 2. -/
inductive Category
  | M1 | N1 | L3e | L1eB | L5e | L6eBP | L6eBU | L7eCP | L7eCU | ebike | scooter | other
  deriving DecidableEq, Repr

/-- The typologies of the incentive scheme (arts. 2 and 3). -/
inductive Typology
  | light | moto | triQuad | ebike | chargePoint
  deriving DecidableEq, Repr

/-- Facts about a vehicle relevant to art. 2. -/
structure Vehicle where
  category : Category
  fullyElectric : Bool
  homologated : Bool
  /-- subject to registration (matrícula) -/
  registrable : Bool
  /-- enduro, trial or with sidecar -/
  enduroTrialSidecar : Bool
  /-- pedal-assisted, driven by the rider's own effort -/
  pedalAssisted : Bool
  deriving Repr

/-- Source: DRR 4/2021/A [corpo] art. 2 a)–d) (vigor 2023-11-28). Which typology (if any) a vehicle falls in. -/
def typologyOf (v : Vehicle) : Option Typology :=
  match v.category with
  | .M1 | .N1 => if v.fullyElectric && v.homologated then some .light else none
  | .L3e | .L1eB =>
      if v.fullyElectric && v.homologated && v.registrable && !v.enduroTrialSidecar then some .moto else none
  | .L5e | .L6eBP | .L6eBU | .L7eCP | .L7eCU =>
      if v.fullyElectric && v.homologated && v.registrable then some .triQuad else none
  | .ebike => if v.pedalAssisted then some .ebike else none
  | .scooter | .other => none

/-- Source: DRR 4/2021/A [corpo] art. 2 e) (vigor 2023-11-28). Charging point: dedicated equipment, not a
conventional socket. -/
def isChargePoint (dedicatedToEVCharging conventionalSocket : Bool) : Bool :=
  dedicatedToEVCharging && !conventionalSocket

/-- Source: DRR 4/2021/A [corpo] art. 2 f) (vigor 2023-11-28). New vehicle: unused except for delivery, and the
invoice is not later than 30 working days after the first registration (main reading). -/
def isNewVehicle (isWorkingDay : Date → Bool) (unusedSinceManufacture : Bool) (invoice registration : Date) :
    Bool :=
  unusedSinceManufacture && decide (workingDaysAfter isWorkingDay registration invoice ≤ 30)

/-- Source: DRR 4/2021/A [corpo] art. 2 f) (vigor 2023-11-28). Symmetric reading: at most 30 working days between
invoice and first registration, in either order. -/
def isNewVehicleSymmetric (isWorkingDay : Date → Bool) (unusedSinceManufacture : Bool)
    (invoice registration : Date) : Bool :=
  unusedSinceManufacture && decide (workingDaysAfter isWorkingDay registration invoice ≤ 30)
    && decide (workingDaysAfter isWorkingDay invoice registration ≤ 30)

/-! ## Art. 3 — incentives and majoration eligibility -/

/-- Applicant kind (art. 1: natural persons or private-law legal persons). -/
inductive Applicant
  | individual | company
  deriving DecidableEq, Repr

/-- Source: DRR 4/2021/A [corpo] art. 3 n.º 1 a) (vigor 2024-07-02). Vehicle incentive: a new electric vehicle,
purchased or leased and first registered in the applicant's name, within the deadlines. -/
def vehicleIncentiveEligible (newVehicle inApplicantName registeredToApplicant withinDeadlines : Bool) : Bool :=
  newVehicle && inApplicantName && registeredToApplicant && withinDeadlines

/-- Source: DRR 4/2021/A [corpo] art. 8 n.º 3 c) (vigor 2024-07-02). The scrappage certificate (Azores scrapping
centre, own combustion vehicle) is dated within three months before or after the acquisition / leasing date. -/
def scrapWindowOk (azoresCentre ownCombustionVehicle : Bool) (acquisition scrap : Date) : Bool :=
  azoresCentre && ownCombustionVehicle
    && decide (subMonths acquisition 3 ≤ scrap) && decide (scrap ≤ addMonths acquisition 3)

/-- Source: DRR 4/2021/A [corpo] art. 3 n.º 3 c) (vigor 2024-07-02). Scrappage majoration only for light
vehicles, with a valid scrappage certificate. -/
def scrapMajorationApplies (t : Typology) (scrapOk : Bool) : Bool :=
  t == .light && scrapOk

/-- Source: DRR 4/2021/A [corpo] art. 3 n.º 3 d) (vigor 2024-07-02). Disability majoration: certified incapacity
≥ 60 %, for vehicles (not charging points); the amounts in arts. 8–11 limit it to natural persons. -/
def disabilityMajorationApplies (t : Typology) (a : Applicant) (incapacityPct : Nat) (certified : Bool) : Bool :=
  t != .chargePoint && a == .individual && certified && decide (60 ≤ incapacityPct)

/-- Source: DRR 4/2021/A [corpo] art. 3 n.º 5 (vigor 2024-07-02). Charging-point majoration for a time-of-use
electricity tariff. -/
def tariffMajorationApplies (t : Typology) (timeOfUseTariff : Bool) : Bool :=
  t == .chargePoint && timeOfUseTariff

/-! ## Arts. 8–12 — amounts -/

/-- `rate` (milli-percent) of `price`, capped at `cap` cents, exact. -/
def cappedShare (price : Cents) (rate : Rate) (cap : Cents) : Exact :=
  min (scaled price rate) (ofCents cap)

/-- Source: DRR 4/2021/A [corpo] art. 8 n.º 4 (vigor 2024-07-02). PVP ceiling 62 500 € (IVA incl.); n.º 5: a
despacho may lift it. -/
def lightPriceOk (price : Cents) (despacho : Bool) : Bool :=
  decide (price ≤ 6250000) || despacho

/-- Source: DRR 4/2021/A [corpo] art. 8 n.º 1 and n.º 2 (vigor 2024-07-02). Base per unit: 10 % of PVP, capped at
3 000 € (individual) or 2 000 € (company). -/
def lightBase (a : Applicant) (price : Cents) : Exact :=
  match a with
  | .individual => cappedShare price 10000 300000
  | .company => cappedShare price 10000 200000

/-- Source: DRR 4/2021/A [corpo] art. 8 n.º 1 to n.º 5 (vigor 2024-07-02). Light-vehicle incentive per unit:
base + 1 000 € scrappage + 300 € disability (individuals), zero above the ceiling unless a despacho lifts it. -/
def lightIncentive (a : Applicant) (price : Cents) (scrap disability despacho : Bool) : Exact :=
  if lightPriceOk price despacho then
    lightBase a price
      + (if scrap then ofCents 100000 else 0)
      + (if disability && a == .individual then ofCents 30000 else 0)
  else 0

/-- Source: DRR 4/2021/A [corpo] art. 9 n.º 1 and n.º 2 (vigor 2023-11-28). Motorcycles / mopeds: 20 % capped at
750 €, +200 € disability for individuals. -/
def motoIncentive (a : Applicant) (price : Cents) (disability : Bool) : Exact :=
  cappedShare price 20000 75000 + (if disability && a == .individual then ofCents 20000 else 0)

/-- Source: DRR 4/2021/A [corpo] art. 10 n.º 1 and n.º 2 (vigor 2023-11-28). Tricycles / quadricycles: 20 %
capped at 750 €, +200 € disability for individuals. -/
def triQuadIncentive (a : Applicant) (price : Cents) (disability : Bool) : Exact :=
  cappedShare price 20000 75000 + (if disability && a == .individual then ofCents 20000 else 0)

/-- Source: DRR 4/2021/A [corpo] art. 11 n.º 1 to n.º 3 (vigor 2023-11-28). E-bikes: 50 % capped at 300 €,
+100 € disability for individuals; nothing if PVP (IVA incl.) is below 500 €. -/
def ebikeIncentive (a : Applicant) (price : Cents) (disability : Bool) : Exact :=
  if price < 50000 then 0
  else cappedShare price 50000 30000 + (if disability && a == .individual then ofCents 10000 else 0)

/-- Source: DRR 4/2021/A [corpo] art. 12 n.º 1 and n.º 3 (vigor 2023-11-28). Charging points: 50 % capped at
700 €, +250 € for a time-of-use tariff. -/
def chargePointIncentive (price : Cents) (timeOfUseTariff : Bool) : Exact :=
  cappedShare price 50000 70000 + (if timeOfUseTariff then ofCents 25000 else 0)

/-! ## Arts. 13 n.º 2 and 14 n.º 2 — unit limits and the four-year look-back -/

/-- Source: DRR 4/2021/A [corpo] art. 13 n.º 2 a)–c), e), f) (vigor 2024-07-02). Units per applicant: light
vehicles 1 / 3, other vehicle typologies 1 each, charging points 1 / 3. -/
def unitLimit : Typology → Applicant → Nat
  | .light, .individual => 1
  | .light, .company => 3
  | .chargePoint, .individual => 1
  | .chargePoint, .company => 3
  | _, _ => 1

/-- Source: DRR 4/2021/A [corpo] art. 8 n.º 1 and n.º 2 (vigor 2024-07-02); art. 9 n.º 1, art. 10 n.º 1, art. 11
n.º 1 (vigor 2023-11-28). Units per applicant as stated in the amount articles. -/
def unitLimitAmountArticles : Typology → Applicant → Option Nat
  | .light, .individual => some 1
  | .light, .company => some 3
  | .moto, _ => some 1
  | .triQuad, _ => some 1
  | .ebike, _ => some 1
  | .chargePoint, _ => none

/-- Source: DRR 4/2021/A [corpo] art. 14 n.º 2 (vigor 2023-11-28). An earlier award still counts if the
submission is before four years from publication of the nominal list in the Jornal Oficial. -/
def awardStillCounts (listPublication submission : Date) : Bool :=
  decide (submission < addMonths listPublication 48)

/-- Source: DRR 4/2021/A [corpo] art. 14 n.º 2 (vigor 2023-11-28). A new application for typology `t` respects the
art. 13 n.º 2 limits, counting only earlier awards that still count. -/
def applicationWithinLimits (t : Typology) (a : Applicant) (earlier : List (Typology × Date))
    (submission : Date) : Bool :=
  decide ((earlier.filter (fun e => e.1 == t && awardStillCounts e.2 submission)).length < unitLimit t a)

/-! ## Art. 14-A — submission window -/

/-- Source: DRR 4/2021/A [corpo] art. 14-A (vigor 2023-11-28). Submission within 120 days of the last receipt
(purchase) or of the leasing contract signature. -/
def submissionInTime (leasing : Bool) (lastReceipt contractSigned submission : Date) : Bool :=
  let start := if leasing then contractSigned else lastReceipt
  decide (start ≤ submission) && decide (submission.toDays ≤ start.toDays + 120)

/-! ## Art. 15 — award and notification -/

/-- Source: DRR 4/2021/A [corpo] art. 15 n.º 1 and n.º 2 (vigor 1900-01-01). The award needs a despacho of the
regional member for energy; the e-mail notification must follow within 15 days of its signature. -/
def notificationInTime (despachoSigned notified : Date) : Bool :=
  decide (despachoSigned ≤ notified) && decide (notified.toDays ≤ despachoSigned.toDays + 15)

/-! ## Art. 17 — obligations and refund -/

/-- Facts about the beneficiary's conduct. -/
structure Conduct where
  /-- date the vehicle / charging point left the beneficiary's possession, if ever -/
  disposal : Option Date
  /-- date the vehicle was exported, if ever -/
  exported : Option Date
  /-- original documents kept organised until this date -/
  documentsKeptUntil : Date
  honourDeclaration : Bool
  reportedChanges : Bool
  deriving Repr

/-- `d` is before the end of a four-year period starting at `start`. -/
def withinFourYears (start d : Date) : Bool := decide (d < addMonths start 48)

/-- Source: DRR 4/2021/A [corpo] art. 17 n.º 1 to n.º 4 (vigor 2023-11-28). Breach of any obligation: disposal or
export within four years, documents not kept four years, no honour declaration, unreported changes. -/
def breach (isVehicle : Bool) (start : Date) (c : Conduct) : Bool :=
  (match c.disposal with | some d => withinFourYears start d | none => false)
    || (isVehicle && match c.exported with | some d => withinFourYears start d | none => false)
    || decide (c.documentsKeptUntil < addMonths start 48)
    || !c.honourDeclaration
    || !c.reportedChanges

/-- Source: DRR 4/2021/A [corpo] art. 17 n.º 5 (vigor 2023-11-28). On breach the managing body may claim back the
whole incentive (discretionary: `bodyRequests`); never a partial refund. -/
def refund (isVehicle : Bool) (start : Date) (c : Conduct) (bodyRequests : Bool) (award : Exact) : Exact :=
  if breach isVehicle start c && bodyRequests then award else 0

/-! ## Theorems -/

/-- Art. 8 n.º 1: the 3 000 € cap binds from a PVP of 30 000 €. -/
theorem light_cap_from_30000 (p : Int) :
    lightBase .individual p = ofCents 300000 ↔ 3000000 ≤ p := by
  simp only [lightBase, cappedShare, scaled, ofCents, Int.min_def]
  unfold Exact Cents Rate at *
  split <;> omega

/-- Art. 8 n.º 4: full 3 000 € at 62 500,00 €, nothing one cent above (without despacho). -/
theorem light_ceiling_cliff :
    lightIncentive .individual 6250000 false false false = ofCents 300000 ∧
    lightIncentive .individual 6250001 false false false = 0 := by decide

/-- Art. 8: an individual gets at most 4 300 € per light vehicle. -/
theorem light_individual_max (p : Int) (s d x : Bool) :
    lightIncentive .individual p s d x ≤ ofCents 430000 := by
  unfold lightIncentive lightBase cappedShare scaled ofCents
  simp only [Int.min_def]
  unfold Exact Cents Rate at *
  cases s <;> cases d <;> simp <;> repeat (first | omega | split)

/-- Art. 8 n.º 1/2: up to the ceiling, the base never falls when the price rises. -/
theorem light_base_monotone (a : Applicant) (p q : Int) (h : p ≤ q) :
    lightBase a p ≤ lightBase a q := by
  cases a <;> simp only [lightBase, cappedShare, scaled, ofCents, Int.min_def] <;>
    unfold Exact Cents Rate at * <;> repeat (first | omega | split)

/-- Art. 11 n.º 3: an e-bike at 499,99 € gets nothing, at 500,00 € it gets 250 €. -/
theorem ebike_floor_cliff :
    ebikeIncentive .individual 49999 false = 0 ∧
    ebikeIncentive .individual 50000 false = ofCents 25000 := by decide

/-- Art. 2 f): the two readings agree except when the invoice precedes the registration by more than 30 working
days. -/
theorem new_vehicle_readings_differ (w : Date → Bool) (u : Bool) (inv reg : Date) :
    isNewVehicle w u inv reg ≠ isNewVehicleSymmetric w u inv reg ↔
      (u = true ∧ workingDaysAfter w reg inv ≤ 30 ∧ 30 < workingDaysAfter w inv reg) := by
  unfold isNewVehicle isNewVehicleSymmetric
  cases u <;> by_cases h1 : workingDaysAfter w reg inv ≤ 30 <;>
    by_cases h2 : workingDaysAfter w inv reg ≤ 30 <;> simp [h1, h2] <;> omega

/-- Arts. 8–11 and art. 13 n.º 2: the unit limits stated in both places agree. -/
theorem unit_limits_agree (t : Typology) (a : Applicant) (n : Nat)
    (h : unitLimitAmountArticles t a = some n) : unitLimit t a = n := by
  cases t <;> cases a <;> simp [unitLimitAmountArticles, unitLimit] at h ⊢ <;> omega

/-- Art. 14 n.º 2: an award published on 2022-03-15 still counts on 2026-03-14 and no longer on 2026-03-15. -/
theorem award_stops_counting_at_four_years :
    awardStillCounts ⟨2022, 3, 15⟩ ⟨2026, 3, 14⟩ = true ∧
    awardStillCounts ⟨2022, 3, 15⟩ ⟨2026, 3, 15⟩ = false := by decide

/-- Art. 17 n.º 5: the refund is all or nothing. -/
theorem refund_all_or_nothing (v : Bool) (s : Date) (c : Conduct) (b : Bool) (award : Exact) :
    refund v s c b award = award ∨ refund v s c b award = 0 := by
  unfold refund; split <;> simp

end Law.Acts.DRR_4_2021_A.P007
