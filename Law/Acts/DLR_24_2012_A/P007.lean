import Law.Common

/-!
# DLR 24/2012/A (Azores): specific waste streams, batch 007

## Articles formalized
* 4 (definições): the numeric definitions — EEE voltage ceiling (1000 V AC / 1500 V DC), PCB mixture
  (> 0,005 % by weight), reservatório (> 1000 L), pilha-botão (diameter > height), veículo (M1 ≤ 8 seats besides the
  driver, N1 ≤ 3,5 t, three-wheel motor vehicles except motor tricycles), and n.º 2 (which articles reach
  «outros veículos»).
* 11: transfer of producer responsibility to the entidade gestora (licensing, written contract ≥ 5 years with the
  four mandatory clauses).
* 14 n.º 6: update of the prestação financeira (proposal by 30 September of the previous year + despacho).
* 16 n.º 3: end-of-life vehicles — who routes the vehicle, who pays, 30-day deadlines, DL 31/85 exception.
* 24: prohibitions on tyres; landfill exception (protection elements, or Ø > 1400 mm with no valorisation).
* 25: storage of used tyres (no mixing, piles ≤ 3 m × 15 m × 8 m, exception of n.º 4).
* 26: permitted uses of used tyres, authorisation, 3-year renewable term.
* 29: collection of used mineral oils (300 L / 190 L thresholds, 6000-inhabitant cut, 10 days, free point).
* 30 n.º 3 and 32: containment-basin capacities (110 % of largest / 25 % of total / 50 % individual;
  double wall with leak detector), plus 68 n.º 6 (sealing of existing penetrations).
* 33: underground reservoirs (ban on new ones, requirements on existing ones, 3-year test, 15-year phase-out).
* 35 n.º 3: 50 ppm PCB limit and 3-day notification.
* 37 n.os 4 and 9: dismantling information within six months; small-series exemption.
* 39: dismantling deadlines (15 working days / 1 year), compaction ban, energy recovery is not recycling.
* 41: registration cancellation, documents and exemptions, certificate timing, 5-year copy, 5 / 10 working days.
* 49 and 50: mercury/cadmium market bans and heavy-metal marking (5 / 20 / 40 ppm; ¼ symbol area).
* 58: destinations of industrial used cooking oil; certificate validity ≤ 3 years.
* 64: reposição — 20-day voluntary payment, caução first, remainder by execução fiscal.
* 68 n.os 3, 4, 5, 6, 7: transitional rules.
* 70: entry into force 30 working days after publication (2012-06-01).

## Modelling choices and readings
* Volumes in litres, lengths in millimetres, concentrations in ppm by weight (`Nat`). Percent capacity tests are
  cross-multiplied (`basin * 100 ≥ 110 * largest`), so no rounding.
* Judgment facts ("distância adequada", "tecnicamente exequível", "comprovadamente não haja solução de
  valorização adequada", MTDs taken into account) are `Bool` inputs. Working days are counted by the caller, except
  in art. 70 where the holiday list is a parameter (the DB gives no holiday calendar).
* `addYears` keeps month and day (29 February is not normalised); `addMonths` keeps the day number.
* 14 n.º 6 says the value "pode ser atualizado, nomeadamente, através de proposta": only the proposal route is modelled.
* 29 n.º 3/4: "igual ou superior a 300 L" (190 L in municipalities "inferior a 6000 habitantes").
* 68 n.º 3 "após 2020" is read as from year 2021.
* 70: the entry date is the 30th working day after 1 June 2012; with no holiday at all it would be 13 July 2012
  (`entry_no_holidays`); each holiday in the window pushes it later. The real date depends on the holiday calendar.

## Notes (not findings)
* 4 u) and 35 n.º 3 use the same PCB threshold: 0,005 % by weight is exactly 50 ppm (`pcb_thresholds_coincide`).
* 32 b): one reservoir needs a basin of 50 % of its capacity, two or more need max(110 % largest, 25 % total).
  Adding a small second reservoir to the same basin more than doubles the requirement (`basin_cliff_second_tank`);
  a design choice, not an inconsistency. Art. 30 n.º 3 (installations) has no single-container case: a shared basin
  always needs 110 % of the largest, with the 50 % individual basin as the alternative.
* 33 n.º 2 d) makes a leak detector mandatory for existing underground reservoirs, while n.º 3 regulates those
  "caso não exista dispositivo para deteção de fugas" (3-year test). Read literally n.º 3 only reaches tanks already
  in breach of n.º 2 d); modelled as an extra duty, not as an alternative.
* 41 n.º 9 c) asks for the n.º 2 documentation to be sent to the transport department even in the n.º 3/4 cases
  where it was dispensed; n.º 5 already covers the DUA. Harmless.
* 49 n.º 1 opens "Sem prejuízo do disposto nos n.os 2 e 3 do artigo 36.º" (vehicle materials; three-wheelers);
  read from the DB, it does not change the battery thresholds.
* 50 n.º 3 marking also covers batteries that 49 lets onto the market (button cells with Hg ≤ 20 000 ppm, exempt
  or non-portable batteries with Cd > 20 ppm): `lawful_button_cell_must_be_marked`.

## Findings
None.

## Left out
* Art. 4 qualitative definitions (resíduos, valorização, etc.) and the hazard classes of al. vv).
* Art. 25 n.º 1, 30 n.os 1, 2, 4, 32 a), 33 n.º 2 b)–c), 37 n.os 1–3, 5, 6 (technical or informational duties with no
  decidable content beyond a `Bool`).
* Art. 66 is triaged (organisational).
-/

namespace Law.Acts.DLR_24_2012_A.P007

open Law

/-! ## Date helpers -/

/-- Same day and month, `k` years later (29 February not normalised). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Same day number, `k` months later (day overflow not normalised). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.m - 1 + k
  ⟨t.y + total / 12, total % 12 + 1, t.d⟩

/-! ## Art. 4 — definitions -/

/-- Source: DLR 24/2012/A [decreto] art. 4 n.º 1 l) (vigor 2026-04-10). EEE: rated voltage ≤ 1000 V AC and ≤ 1500 V DC. -/
def isEEEVoltage (ratedAC ratedDC : Nat) : Bool := ratedAC ≤ 1000 && ratedDC ≤ 1500

/-- Source: DLR 24/2012/A [decreto] art. 4 n.º 1 u) (vigor 2026-04-10). PCB threshold, 0,005 % by weight, in milli-percent. -/
def pcbDefThresholdMilliPct : Rate := 5

/-- Source: DLR 24/2012/A [decreto] art. 4 n.º 1 u) (vigor 2026-04-10). A mixture is «PCB» if its accumulated content
exceeds 0,005 % by weight; `ppm` is the content in ppm (1 milli-percent = 10 ppm). -/
def isPCBMixture (ppm : Nat) : Prop := (ppm : Int) > pcbDefThresholdMilliPct * 10

instance (p : Nat) : Decidable (isPCBMixture p) := by unfold isPCBMixture; infer_instance

/-- Source: DLR 24/2012/A [decreto] art. 4 n.º 1 ii) (vigor 2026-04-10). A reservatório holds more than 1000 L. -/
def isReservatorio (capacityL : Nat) : Bool := capacityL > 1000

/-- Source: DLR 24/2012/A [decreto] art. 4 n.º 1 x) (vigor 2026-04-10). Pilha-botão: small cylindrical portable cell with
diameter greater than height (`small` = judgment input). -/
def isPilhaBotao (small cylindrical portable : Bool) (diameterMm heightMm : Nat) : Bool :=
  small && cylindrical && portable && diameterMm > heightMm

/-- Vehicle categories relevant to art. 4 zz). -/
inductive VehicleClass
  | M1 (seatsBesidesDriver : Nat)
  | N1 (maxMassKg : Nat)
  | threeWheelMotor (isMotorTricycle : Bool)
  | other
  deriving Repr

/-- Source: DLR 24/2012/A [decreto] art. 4 n.º 1 zz) (vigor 2026-04-10). «Veículo»: M1 with at most 8 seats besides the
driver, N1 with maximum mass ≤ 3,5 t, or three-wheel motor vehicle other than a motor tricycle. -/
def isVeiculo : VehicleClass → Bool
  | .M1 s => s ≤ 8
  | .N1 kg => kg ≤ 3500
  | .threeWheelMotor tri => !tri
  | .other => false

/-- Source: DLR 24/2012/A [decreto] art. 4 n.º 1 t) (vigor 2026-04-10). «Outros veículos»: any vehicle not a «veículo». -/
def isOutroVeiculo (c : VehicleClass) : Bool := !isVeiculo c

/-- Provisions of the vehicle section by (article, paragraph); paragraph 0 = whole article. -/
structure Provision where
  art : Nat
  n : Nat
  deriving DecidableEq, Repr

/-- Source: DLR 24/2012/A [decreto] art. 4 n.º 2 (vigor 2026-04-10). For «outros veículos», only art. 37 n.os 7–8 and
arts. 38–42 of the vehicle rules apply. -/
def appliesToOtherVehicle (p : Provision) : Bool :=
  (p.art == 37 && (p.n == 7 || p.n == 8)) || (38 ≤ p.art && p.art ≤ 42)

/-- A 1000 L tank is not a reservatório, so arts. 32/33 do not reach it. -/
theorem tank_1000_not_reservoir : isReservatorio 1000 = false := rfl

/-- An M1 with 9 passenger seats besides the driver is an «outro veículo»: only art. 37 n.os 7–8 and 38–42 reach it. -/
theorem m1_nine_seats_other : isOutroVeiculo (.M1 9) = true ∧ appliesToOtherVehicle ⟨41, 1⟩ = true ∧
    appliesToOtherVehicle ⟨37, 4⟩ = false := by decide

/-! ## Art. 11 — integrated system -/

/-- Contract between a producer and the entidade gestora (art. 11 n.º 2). -/
structure TransferContract where
  written : Bool
  durationYears : Nat
  hasQuantities : Bool      -- al. a)
  hasWasteForecast : Bool   -- al. b)
  hasControlActions : Bool  -- al. c)
  hasFinancialTerms : Bool  -- al. d)

/-- Source: DLR 24/2012/A [decreto] art. 11 n.º 2 (vigor 1900-01-01). Written contract, at least five years, with the
four mandatory clauses. -/
def contractValid (c : TransferContract) : Bool :=
  c.written && c.durationYears ≥ 5 && c.hasQuantities && c.hasWasteForecast && c.hasControlActions &&
    c.hasFinancialTerms

/-- Source: DLR 24/2012/A [decreto] art. 11 n.º 1 (vigor 1900-01-01). Producer responsibility passes to the entidade
gestora only on adhesion, if the entity is licensed or authorised, under a valid contract (n.º 2). -/
def responsibilityTransferred (adhered entityLicensed : Bool) (c : TransferContract) : Bool :=
  adhered && entityLicensed && contractValid c

/-! ## Art. 14 n.º 6 — update of the prestação financeira -/

/-- Source: DLR 24/2012/A [decreto] art. 14 n.º 6 (vigor 1900-01-01). An update proposed by the entidade gestora takes
effect for year `y` only if filed by 30 September of `y - 1` and approved by despacho. -/
def updateEffective (y : Nat) (filed : Date) (approvedByDespacho : Bool) : Bool :=
  decide (filed ≤ ⟨y - 1, 9, 30⟩) && approvedByDespacho

/-! ## Art. 16 n.º 3 — end-of-life vehicles -/

/-- Parties in art. 16 n.º 3. -/
inductive Party | owner | authorities | insurer
  deriving DecidableEq, Repr

/-- The three ELV situations of art. 16 n.º 3. -/
inductive ELVCase
  | inutilizado (dl31_85Exception : Bool)  -- al. a); exception: DL 31/85 art. 1 a)/b)
  | abandonado                              -- al. b)
  | salvado                                 -- al. c)

/-- Source: DLR 24/2012/A [decreto] art. 16 n.º 3 (vigor 1900-01-01). Who must route the vehicle to a reception or
dismantling centre (`none` in the DL 31/85 exception). -/
def routingParty : ELVCase → Option Party
  | .inutilizado true => none
  | .inutilizado false => some .owner
  | .abandonado => some .authorities
  | .salvado => some .insurer

/-- Source: DLR 24/2012/A [decreto] art. 16 n.º 3 (vigor 1900-01-01). Who bears the routing costs. -/
def costParty : ELVCase → Option Party
  | .inutilizado true => none
  | .inutilizado false => some .owner
  | .abandonado => some .owner
  | .salvado => some .insurer

/-- Source: DLR 24/2012/A [decreto] art. 16 n.º 3 a), c) (vigor 1900-01-01). Deadline in days from the date the
vehicle became unusable (a) or was declared salvado (c); none is set for abandoned vehicles (b). -/
def routingDeadlineDays : ELVCase → Option Nat
  | .inutilizado false => some 30
  | .salvado => some 30
  | _ => none

/-- Source: DLR 24/2012/A [decreto] art. 16 n.º 3 a), c) (vigor 1900-01-01). Last day to route the vehicle. -/
def routingDeadline (c : ELVCase) (trigger : Date) : Option Date :=
  (routingDeadlineDays c).map trigger.addDays

/-- Abandoned vehicles are the only case where the party that acts is not the party that pays. -/
theorem abandoned_actor_differs_from_payer (c : ELVCase) :
    routingParty c ≠ costParty c ↔ (match c with | .abandonado => True | _ => False) := by
  cases c with
  | inutilizado b => cases b <;> simp [routingParty, costParty]
  | abandonado => simp [routingParty, costParty]
  | salvado => simp [routingParty, costParty]

/-! ## Art. 24 — tyre prohibitions -/

/-- Uses of tyres listed in art. 24 n.º 1. -/
inductive TyreUse
  | openAirBurning | combustionNoEnergyRecovery | inWaterSupplyLagoon | roofFixing | other
  deriving DecidableEq, Repr

/-- Source: DLR 24/2012/A [decreto] art. 24 n.º 1 (vigor 1900-01-01). The four prohibited uses of tyres and used tyres. -/
def tyreUseProhibited : TyreUse → Bool
  | .other => false
  | _ => true

/-- Source: DLR 24/2012/A [decreto] art. 24 n.º 2 (vigor 1900-01-01). Landfilling a used tyre is allowed only as a
protection element in the landfill, or if its outer diameter exceeds 1400 mm and no adequate valorisation exists. -/
def landfillAllowed (protectionElement : Bool) (outerDiameterMm : Nat) (noValorisationProven : Bool) : Bool :=
  protectionElement || (outerDiameterMm > 1400 && noValorisationProven)

/-- A 1400 mm tyre without protection use can never be landfilled. -/
theorem tyre_1400_never_landfilled (b : Bool) : landfillAllowed false 1400 b = false := by
  simp [landfillAllowed]

/-! ## Art. 25 — tyre storage -/

/-- A stack of used tyres (dimensions in mm). -/
structure TyrePile where
  heightMm : Nat
  lengthMm : Nat
  widthMm : Nat

/-- Source: DLR 24/2012/A [decreto] art. 25 n.º 3 (vigor 1900-01-01). Piles at most 3 m high, 15 m long, 8 m wide. -/
def pileOk (p : TyrePile) : Bool := p.heightMm ≤ 3000 && p.lengthMm ≤ 15000 && p.widthMm ≤ 8000

/-- Source: DLR 24/2012/A [decreto] art. 25 (vigor 1900-01-01). Storage compliance: the site conditions of n.º 1
(judgment inputs) always apply; no mixing (n.º 2) and pile limits (n.º 3) are waived under n.º 4 (storage
immediately before burning in an energy-recovery plant, with MTDs taken into account). -/
def tyreStorageOk (siteConditions mixed : Bool) (piles : List TyrePile)
    (beforeEnergyRecoveryBurning mtdApplied : Bool) : Bool :=
  siteConditions &&
    ((beforeEnergyRecoveryBurning && mtdApplied) || (!mixed && piles.all pileOk))

/-! ## Art. 26 — reuse and valorisation of tyres -/

/-- Uses of used tyres listed in art. 26 n.º 3. -/
inductive PermittedTyreUse
  | roadSeparators | raceTracks | construction | silosAgriculture | boatFenders
  deriving DecidableEq, Repr

/-- An authorisation issued under art. 26 n.os 4–5. -/
structure TyreAuthorisation where
  granted : Date
  renewals : Nat       -- successive renewals requested and granted
  maxTyres : Nat

/-- Source: DLR 24/2012/A [decreto] art. 26 n.º 5 (vigor 1900-01-01). End of validity: three years per period,
renewable for equal periods. -/
def authorisationEnd (a : TyreAuthorisation) : Date := addYears a.granted (3 * (a.renewals + 1))

/-- Source: DLR 24/2012/A [decreto] art. 26 n.os 3–5 (vigor 1900-01-01). A use in art. 26 n.º 3 is lawful on date `d`
for `n` tyres only under an authorisation in force covering that number. -/
def tyreUseLawful (_u : PermittedTyreUse) (auth : Option TyreAuthorisation) (d : Date) (n : Nat) : Bool :=
  match auth with
  | none => false
  | some a => decide (a.granted ≤ d) && decide (d < authorisationEnd a) && n ≤ a.maxTyres

/-! ## Art. 29 — collection of used mineral oils -/

/-- Source: DLR 24/2012/A [decreto] art. 29 n.os 3–4 (vigor 1900-01-01). Quantity triggering on-site collection:
300 L, or 190 L in municipalities with fewer than 6000 inhabitants. -/
def collectionThresholdL (municipalityPopulation : Nat) : Nat :=
  if municipalityPopulation < 6000 then 190 else 300

/-- Source: DLR 24/2012/A [decreto] art. 29 n.os 3–5 (vigor 1900-01-01). Collection route for a producer's used oil. -/
inductive OilRoute
  | onSiteCollection (deadline : Date)  -- n.º 3: free, within 10 consecutive days of the request
  | municipalPoint                      -- n.º 5: free delivery at the municipal point
  deriving Repr

/-- Source: DLR 24/2012/A [decreto] art. 29 n.os 3–5 (vigor 1900-01-01). Producers at or above the threshold get free
collection within 10 consecutive days of their request; the others deliver free of charge at the municipal point. -/
def oilRoute (quantityL population : Nat) (request : Date) : OilRoute :=
  if quantityL ≥ collectionThresholdL population then .onSiteCollection (request.addDays 10) else .municipalPoint

/-- The lower threshold for small municipalities: 190–299 L gets on-site collection only there. -/
theorem small_municipality_gap (q p : Nat) (h1 : 190 ≤ q) (h2 : q < 300) :
    (q ≥ collectionThresholdL p) ↔ p < 6000 := by
  unfold collectionThresholdL; split <;> omega

/-! ## Art. 30 n.º 3 and 32 — containment basins -/

/-- Source: DLR 24/2012/A [decreto] art. 30 n.º 3 (vigor 1900-01-01). Shared basin: capacity ≥ max(110 % of the
largest container, 25 % of the total); alternative: each container in an individual basin of ≥ 50 % of its capacity. -/
def installationBasinOk (containersL : List Nat) (sharedBasinL : Option Nat) (individualBasinsL : List Nat) : Bool :=
  let largest := containersL.foldl max 0
  let total := containersL.foldl (· + ·) 0
  match sharedBasinL with
  | some b => b * 100 ≥ 110 * largest && b * 100 ≥ 25 * total
  | none => containersL.length == individualBasinsL.length &&
      (containersL.zip individualBasinsL).all (fun (c, b) => b * 100 ≥ 50 * c)

/-- A surface reservoir set-up (art. 32). -/
structure SurfaceTanks where
  capacitiesL : List Nat
  basinL : Nat
  covered : Bool
  doubleWallWithLeakDetector : Bool   -- al. c), for every tank
  penetrations : Bool                 -- drainage devices through base/walls (al. d)
  existingAtEntry : Bool
  penetrationsSealed : Bool           -- art. 68 n.º 6

/-- Source: DLR 24/2012/A [decreto] art. 32 b) (vigor 1900-01-01). Basin capacity: one reservoir ≥ 50 % of its
capacity; more than one ≥ max(110 % of the largest, 25 % of the total); the basin must be covered. -/
def surfaceBasinOk (caps : List Nat) (basin : Nat) (covered : Bool) : Bool :=
  covered &&
    match caps with
    | [] => true
    | [c] => basin * 100 ≥ 50 * c
    | _ => basin * 100 ≥ 110 * caps.foldl max 0 && basin * 100 ≥ 25 * caps.foldl (· + ·) 0

/-- Source: DLR 24/2012/A [decreto] art. 32 b)–d) (vigor 1900-01-01); DLR 24/2012/A [decreto] art. 68 n.º 6 (vigor 1900-01-01).
Basin per al. b) or double wall with leak detector (al. c); no drainage penetrations (al. d), except that existing
reservoirs may keep them if the joints are sealed (art. 68 n.º 6). -/
def surfaceTanksOk (s : SurfaceTanks) : Bool :=
  (surfaceBasinOk s.capacitiesL s.basinL s.covered || s.doubleWallWithLeakDetector) &&
    (!s.penetrations || (s.existingAtEntry && s.penetrationsSealed))

/-- Cliff in art. 32 b): a 10 000 L reservoir with a 5 000 L basin complies; adding a 1 001 L reservoir to the same
basin requires 11 000 L. -/
theorem basin_cliff_second_tank :
    surfaceBasinOk [10000] 5000 true = true ∧ surfaceBasinOk [10000, 1001] 5000 true = false ∧
    surfaceBasinOk [10000, 1001] 11000 true = true := by decide

/-! ## Art. 33 — underground reservoirs -/

/-- An existing underground reservoir (art. 33 n.º 2). -/
structure UndergroundTank where
  doubleWall : Bool
  basinPct : Nat              -- basin capacity as % of the tank (single wall)
  jointsOnlyAtAccess : Bool
  encasedNonCombustible : Bool
  corrosionProtected : Bool
  leakDetector : Bool
  overfillPrevention : Bool    -- needed only if filling cannot be observed
  fillingObservable : Bool
  yearsSinceLastTest : Nat

/-- Source: DLR 24/2012/A [decreto] art. 33 n.º 1 (vigor 1900-01-01). New underground reservoirs are prohibited. -/
def newUndergroundAllowed : Bool := false

/-- Source: DLR 24/2012/A [decreto] art. 33 n.os 2–3 (vigor 1900-01-01). Requirements for an existing underground
reservoir; without a leak detector it must also be tested at least every three years. -/
def undergroundOk (t : UndergroundTank) : Bool :=
  (t.doubleWall || t.basinPct ≥ 50) && t.jointsOnlyAtAccess && t.encasedNonCombustible && t.corrosionProtected &&
    t.leakDetector && (t.fillingObservable || t.overfillPrevention) &&
    (t.leakDetector || t.yearsSinceLastTest ≤ 3)

/-- Source: DLR 24/2012/A [decreto] art. 33 n.º 4 (vigor 1900-01-01). All underground reservoirs must be deactivated
within 15 years of the act's entry into force. -/
def undergroundPhaseOut (entry : Date) : Date := addYears entry 15

/-! ## Art. 35 — PCB control -/

/-- Source: DLR 24/2012/A [decreto] art. 35 n.º 3 (vigor 1900-01-01). PCB ceiling for recycling/valorisation (ppm). -/
def pcbLimitPpm : Nat := 50

/-- Source: DLR 24/2012/A [decreto] art. 35 n.º 3 (vigor 1900-01-01). If the oil is incompatible with the planned
treatment (e.g. PCB above 50 ppm), the operator must notify the environmental authority within three days. -/
def pcbNotificationDeadline (ppm : Nat) (otherIncompatibility : Bool) (detected : Date) : Option Date :=
  if ppm > pcbLimitPpm || otherIncompatibility then some (detected.addDays 3) else none

/-- 4 u) and 35 n.º 3 draw the line at the same point: 0,005 % = 50 ppm. -/
theorem pcb_thresholds_coincide (p : Nat) : isPCBMixture p ↔ p > pcbLimitPpm := by
  simp only [isPCBMixture, pcbDefThresholdMilliPct, pcbLimitPpm]; omega

/-! ## Art. 37 — dismantling information -/

/-- Source: DLR 24/2012/A [decreto] art. 37 n.º 9 (vigor 1900-01-01). Art. 37 does not apply to makers/importers dealing
exclusively in small-series vehicles. -/
def art37Applies (exclusivelySmallSeries : Bool) : Bool := !exclusivelySmallSeries

/-- Source: DLR 24/2012/A [decreto] art. 37 n.º 4 (vigor 1900-01-01). Dismantling information for each new vehicle type
is due within six months of the start of its commercialisation. -/
def dismantlingInfoDue (exclusivelySmallSeries : Bool) (commercialisationStart : Date) : Option Date :=
  if art37Applies exclusivelySmallSeries then some (addMonths commercialisationStart 6) else none

/-! ## Art. 39 — dismantling centres -/

/-- State of an ELV at a dismantling centre. -/
structure DismantlingState where
  workingDaysSinceReception : Nat
  received : Date
  ops22Done : Bool      -- anexo III n.º 2.2 (depollution)
  ops23Done : Bool      -- anexo III n.º 2.3

/-- Source: DLR 24/2012/A [decreto] art. 39 n.os 2–3 (vigor 1900-01-01). The centre is in breach if 2.2 operations are not
done within 15 working days, or 2.3 operations within one year of reception. -/
def dismantlingInBreach (s : DismantlingState) (today : Date) : Bool :=
  (!s.ops22Done && s.workingDaysSinceReception > 15) ||
    (!s.ops23Done && decide (addYears s.received 1 < today))

/-- Source: DLR 24/2012/A [decreto] art. 39 n.º 4 (vigor 1900-01-01). Compaction or fragmentation only after both 2.2 and
2.3 operations. -/
def compactionAllowed (s : DismantlingState) : Bool := s.ops22Done && s.ops23Done

/-- Treatment operations on ELV waste. -/
inductive ELVOp | materialRecycling | energyRecovery | reuse | disposal
  deriving DecidableEq, Repr

/-- Source: DLR 24/2012/A [decreto] art. 39 n.º 5 (vigor 1900-01-01). Energy recovery of ELV waste is not recycling. -/
def countsAsRecycling : ELVOp → Bool
  | .materialRecycling => true
  | _ => false

/-! ## Art. 41 — cancellation of registration and certificate of destruction -/

/-- Who delivers the ELV (art. 41 n.os 2–4). -/
inductive Deliverer | ownerOrPossessor | authoritiesAbandoned | insurerSalvadoOrTotalLoss
  deriving DecidableEq, Repr

/-- Source: DLR 24/2012/A [decreto] art. 41 n.os 2–4 (vigor 1900-01-01). The DUA and the cancellation request are required
on delivery, except for authorities (abandoned vehicles) and insurers (salvados / total loss). -/
def documentsRequired : Deliverer → Bool
  | .ownerOrPossessor => true
  | _ => false

/-- A certificate of destruction. -/
structure Certificate where
  issuedByDismantlingCentre : Bool
  euMemberStateWithAllAnnexIVInfo : Bool
  issuedAfterDismantling : Bool

/-- Source: DLR 24/2012/A [decreto] art. 41 n.os 1, 8, 12 (vigor 1900-01-01). A certificate is valid for cancellation if
issued by a dismantling centre after dismantling, or by another EU member state with all anexo IV information. -/
def certificateValid (c : Certificate) : Bool :=
  (c.issuedByDismantlingCentre && c.issuedAfterDismantling) || c.euMemberStateWithAllAnnexIVInfo

/-- Source: DLR 24/2012/A [decreto] art. 41 n.os 1–2 (vigor 1900-01-01). Cancellation of the registration requires a valid
certificate and, for an ordinary owner, the documents of n.º 2. -/
def cancellationAllowed (cert : Option Certificate) (d : Deliverer) (documentsDelivered : Bool) : Bool :=
  match cert with
  | none => false
  | some c => certificateValid c && (!documentsRequired d || documentsDelivered)

/-- Source: DLR 24/2012/A [decreto] art. 41 n.os 9–10 (vigor 1900-01-01). Deadlines after dismantling: copy kept ≥ 5 years,
copies sent within 5 working days; the department cancels within 10 working days. Inputs in working days. -/
def certificateProcessInBreach (yearsCopyKept workingDaysToSend workingDaysToCancel : Nat) (copyDiscarded : Bool) :
    Bool :=
  (copyDiscarded && yearsCopyKept < 5) || workingDaysToSend > 5 || workingDaysToCancel > 10

/-! ## Art. 49 and 50 — batteries -/

/-- A battery or accumulator (concentrations in ppm by weight). -/
structure Battery where
  hgPpm : Nat
  cdPpm : Nat
  pbPpm : Nat
  isButton : Bool
  isPortable : Bool
  alarmEmergencyMedicalOrCordlessTool : Bool   -- art. 49 n.º 3 uses

/-- Source: DLR 24/2012/A [decreto] art. 49 (vigor 1900-01-01). Market ban: Hg > 5 ppm (button cells exempt below
20 000 ppm); portable with Cd > 20 ppm (exempt for alarm/emergency, medical devices, cordless tools). -/
def batteryBanned (b : Battery) : Bool :=
  (b.hgPpm > 5 && !(b.isButton && b.hgPpm < 20000)) ||
    (b.isPortable && b.cdPpm > 20 && !b.alarmEmergencyMedicalOrCordlessTool)

/-- Source: DLR 24/2012/A [decreto] art. 50 n.º 3 (vigor 1900-01-01). Chemical-symbol marking when Hg > 5, Cd > 20 or
Pb > 40 ppm. -/
def chemicalMarkingRequired (b : Battery) : Bool := b.hgPpm > 5 || b.cdPpm > 20 || b.pbPpm > 40

/-- Source: DLR 24/2012/A [decreto] art. 50 n.º 3 (vigor 1900-01-01). The chemical symbol must cover at least a quarter of
the area of the anexo VIII symbol. -/
def markingSizeOk (markArea symbolArea : Nat) : Bool := markArea * 4 ≥ symbolArea

/-- Every battery 49 lets onto the market with more than 5 ppm Hg (only button cells below 20 000 ppm) must be marked. -/
theorem lawful_button_cell_must_be_marked (b : Battery) (h : batteryBanned b = false) (hg : b.hgPpm > 5) :
    b.isButton = true ∧ b.hgPpm < 20000 ∧ chemicalMarkingRequired b = true := by
  have hd : decide (b.hgPpm > 5) = true := decide_eq_true hg
  cases hB : b.isButton <;> cases hL : decide (b.hgPpm < 20000) <;>
    simp_all [batteryBanned, chemicalMarkingRequired]

/-! ## Art. 58 — industrial used cooking oil -/

/-- Destinations in art. 58 n.º 1. -/
inductive CookingOilDestination
  | licensedOperator              -- al. a), at no cost to the producer
  | municipality (agreement : Bool)  -- al. b), only under a voluntary agreement
  | other

/-- Source: DLR 24/2012/A [decreto] art. 58 n.º 1 (vigor 1900-01-01). Lawful destinations: a licensed operator, or the
municipality under a voluntary agreement. -/
def cookingOilDestinationOk : CookingOilDestination → Bool
  | .licensedOperator => true
  | .municipality agr => agr
  | .other => false

/-- Source: DLR 24/2012/A [decreto] art. 58 n.º 3 (vigor 1900-01-01). The certificate may be valid for at most three
years (36 months). -/
def cookingOilCertValidityOk (validityMonths : Nat) : Bool := validityMonths ≤ 36

/-! ## Art. 64 — reposição -/

/-- Source: DLR 24/2012/A [decreto] art. 64 n.º 2 (vigor 1900-01-01). Voluntary payment deadline: 20 days from notification. -/
def voluntaryPaymentDeadline (notified : Date) : Date := notified.addDays 20

/-- Source: DLR 24/2012/A [decreto] art. 64 n.os 2–3 (vigor 1900-01-01). If unpaid by the deadline, the caução is drawn
first and only the remainder goes to execução fiscal. Returns (drawn from caução, collected coercively). -/
def reposicaoCollection (expenses caucao : Nat) (paidOnTime : Bool) : Nat × Nat :=
  if paidOnTime then (0, 0) else (min caucao expenses, expenses - min caucao expenses)

/-- When unpaid, caução and execução fiscal together cover exactly the expenses. -/
theorem reposicao_covers (e c : Nat) :
    (reposicaoCollection e c false).1 + (reposicaoCollection e c false).2 = e := by
  simp [reposicaoCollection]; omega

/-! ## Art. 68 — transitional rules -/

/-- Producer categories for art. 68 n.º 3. -/
inductive ProducerKind | eee | batteries | other
  deriving DecidableEq, Repr

/-- Source: DLR 24/2012/A [decreto] art. 68 n.º 3 (vigor 1900-01-01). Art. 21 n.º 1 applies initially only to EEE and
battery producers, and to all producers after 2020 (read: from 2021). -/
def art21n1Applies (k : ProducerKind) (year : Nat) : Bool :=
  k != .other || year > 2020

/-- Source: DLR 24/2012/A [decreto] art. 68 n.º 4 (vigor 1900-01-01). Tyres used in water lagoons or roof fixing
(art. 24 n.º 1 c), d)) must be removed within one year of entry into force. -/
def tyreRemovalDeadline (u : TyreUse) (entry : Date) : Option Date :=
  match u with
  | .inWaterSupplyLagoon | .roofFixing => some (addYears entry 1)
  | _ => none

/-- Source: DLR 24/2012/A [decreto] art. 68 n.º 5 (vigor 1900-01-01). WEEE used as animal drinking troughs must be
removed within two years of entry into force. -/
def weeeDrinkerRemovalDeadline (entry : Date) : Date := addYears entry 2

/-- Source: DLR 24/2012/A [decreto] art. 68 n.º 7 (vigor 1900-01-01). Art. 45 n.º 1 does not apply to reuse of EEE placed
on the market before 1 July 2006, or to spare parts for them. -/
def art45n1AppliesToReuse (placedOnMarket : Date) : Bool := !decide (placedOnMarket < ⟨2006, 7, 1⟩)

/-! ## Art. 70 — entry into force -/

/-- Publication date of DLR 24/2012/A (Diário da República n.º 107/2012, 2012-06-01). -/
def publication : Date := ⟨2012, 6, 1⟩

/-- Day number of the `left`-th working day (Mon–Fri, not in `hol`) after day number `day`. -/
def workingDayAux (hol : List Date) : (fuel day left : Nat) → Nat
  | 0, day, _ => day
  | fuel + 1, day, left =>
    let next := day + 1
    let t := Date.ofDays next
    if t.weekday < 5 && !(hol.contains t) then
      (if left ≤ 1 then next else workingDayAux hol fuel next (left - 1))
    else workingDayAux hol fuel next left

/-- The `n`-th working day after `start`, given a holiday list. -/
def nthWorkingDayAfter (start : Date) (hol : List Date) (n : Nat) : Date :=
  Date.ofDays (workingDayAux hol (3 * n + hol.length + 7) start.toDays n)

/-- Source: DLR 24/2012/A [decreto] art. 70 (vigor 1900-01-01). Entry into force 30 working days after publication;
the holiday calendar is a parameter. -/
def entryIntoForce (holidays : List Date) : Date := nthWorkingDayAfter publication holidays 30

/-- With weekends only (no holidays), the 30th working day after 1 June 2012 is 13 July 2012. -/
theorem entry_no_holidays : entryIntoForce [] = ⟨2012, 7, 13⟩ := by decide +kernel

end Law.Acts.DLR_24_2012_A.P007
