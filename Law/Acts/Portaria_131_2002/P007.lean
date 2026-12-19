import Law.Common

/-!
# Portaria 131/2002 — Regulamento de construção e exploração de postos de abastecimento, batch 007

## Articles formalized (all, [anexo])
2 (definitions: building classes, sensitive area, 2 m × 2 m supply area), 4 (siting of stations),
7 (buried tanks), 8 (surface tanks), 16 (safety zones, gasoline/diesel), 17 (protection zones),
18 (distances of gasoline/diesel units), 19 (distances of gasoline/diesel tanks), 21 (periodic tightness tests),
22 (earthing), 26 (vent pipes), 27 (other piping), 32 (LPG safety zone), 34 (distances of LPG units),
35 (halving of LPG distances by a wall), 36 (LPG tanks), 40 (level gauge, 85 %), 44 (protection of LPG
dispensers), 50 (fire-fighting equipment).

## Modelling choices and readings
* Lengths in centimetres (`Nat`), volumes in litres, masses in grams, pressures in mbar, resistance in mΩ.
* "Distância mínima … deverá ser de X" is read as "at least X". Zone limits "no mínimo" (art. 16 n.º 1, 32 n.º 1)
  are encoded at their minimum, which is the smallest zone the text allows.
* Art. 2 i) «nomeadamente escritórios, armazéns, lojas, restaurantes e cafés com área inferior a 100 m2»:
  main reading — the area limit qualifies only restaurants and cafés (larger ones receive the public, j)).
  The other reading (limit qualifies all uses) is `classifyAreaAll`; `occupied_readings_differ` shows a
  200 m² warehouse is "ocupado" under one and unclassified under the other. Under the second reading such a
  warehouse is owed only the property-limit distance (art. 34 n.º 2: 7 m instead of 10 m). Reading question, noted.
* Art. 2 j) excludes only h) and i); a building that is both inhabited (g) and open to the public is put in g).
* Art. 7 n.º 5 lists solutions "podendo ser utilizada": they are sufficient, not exclusive; another
  "adequada protecção mecânica" is a `Bool` input. Art. 7 n.º 4 ("deverá evitar-se") is a judgment and is left out.
* Art. 8 n.º 6 "deve ser igual a 50 %": read as at least 50 % of the tank capacity.
* Art. 18 n.º 3 / 19 n.º 6 / 34 n.º 3 / 36 n.º 8: the sensitive-area distance is a licensing choice up to a cap
  (25 m / 40 m) after a fire-service opinion; it is an input, and only the cap and its exclusions are decided.
* Art. 21 "de 10 em 10 anos": due on the tenth anniversary of the last test; "ultrapasse 24 meses": stoppage
  longer than the second anniversary of its start (29 February not normalised).
* Art. 50 n.º 3: main reading — grouping up to three LPG units is an exception (3 extinguishers in total);
  the cumulative reading (max of 2 per unit and 3) is `lpgExtinguishersCumulative`. `lpg_ext_readings_differ`
  gives the cases (2 or 3 grouped units). Under the main reading 3 grouped units need 3 and 4 need 8
  (`lpg_ext_cliff`).
* Cross-references to articles outside this batch (art. 5 n.º 4, art. 31 n.os 1-2, art. 43 n.º 2,
  Portaria 460/2001 quadro I) are `Bool`/`Nat` inputs; nothing is stated about their content.

## Notes (not findings)
* Art. 35 n.º 1 halves art. 34 n.º 2 d) (17 m → 8,5 m) but n.º 2 keeps the gasoline distance to public
  buildings (art. 18 n.º 2, 10 m); the n.º 1 proviso «sem prejuízo do disposto no número seguinte» resolves
  this: `wall_public_floor_binds`. With or without a wall an LPG unit is never allowed closer to a building or
  the property limit than a gasoline/diesel unit (`lpg_never_closer_than_gasoline`).
* Art. 19 n.º 8 and art. 36 n.º 5 state the same 6 m (`tank_lpg_tank_consistent`); art. 19 n.º 7 / 36 n.º 6
  delegate to art. 34 / 18, encoded by reuse. Art. 16 n.º 6 and art. 26 n.º 4 both require 4 m vent height
  (`vent_height_consistent`).
* Art. 19 n.º 2 gives no minimum between a buried gasoline/diesel tank and an integrated building (n.º 4 does
  for surface diesel tanks): `buried_tank_integrated_unregulated`.
* Art. 36 n.º 9 reads «a) Para capacidades V = 12 m3 - 5 m.» with no b): probably a lost "≤" and a lost
  paragraph (DB/OCR artefact). Encoded as V ≤ 12 m³ → 5 m, larger tanks undecided (`none`).
  Art. 36 n.º 10 is garbled («da válvula da tubagem de enchimento a distância de um reservatório»); the 5 m is
  encoded for both the filling valve and the tank.
* Art. 34 n.º 3 excludes "postos já existentes"; art. 36 n.º 8 excludes them only "enquanto mantiverem a
  licença válida"; art. 18 n.º 4 excludes existing stations; art. 19 n.º 6 has no exclusion.

## Findings
None.

## Left out
Pure definitions with no decidable content (art. 2 a), c), e), f), k)-p), r)-y)); the figures of annexes I and II;
art. 7 n.º 4, art. 8 n.º 3-4 and art. 34 n.º 6 (judgment / qualitative duties, kept only as `Bool` where they sit
in a compliance predicate).
-/

namespace Law.Acts.Portaria_131_2002.P007

/-! ## Art. 2 — definitions -/

/-- Building classes used by the distance tables. -/
inductive Building where
  | integrated | inhabited | occupied | receivesPublic
  deriving DecidableEq, Repr

/-- Facts about a building relevant to art. 2 g)-j). -/
structure BuildingFacts where
  insideStation : Bool
  /-- complementary activities, administration, storage or technical services (h) -/
  stationUse : Bool
  permanentResidence : Bool
  /-- professional, commercial or industrial activity (i) -/
  professionalUse : Bool
  restaurantOrCafe : Bool
  areaM2 : Nat
  /-- activity open to the general public or groups of persons (j) -/
  publicActivity : Bool

/-- Source: Portaria 131/2002 [anexo] art. 2 g) (vigor 1900-01-01). Main reading of g)-j): integrated,
then occupied (the 100 m² limit qualifies only restaurants and cafés), then inhabited, then public. -/
def classify (b : BuildingFacts) : Option Building :=
  if b.insideStation && b.stationUse then some .integrated
  else if !b.insideStation && b.professionalUse && (!b.restaurantOrCafe || b.areaM2 < 100) then some .occupied
  else if b.permanentResidence then some .inhabited
  else if b.publicActivity then some .receivesPublic
  else none

/-- Source: Portaria 131/2002 [anexo] art. 2 i) (vigor 1900-01-01). Alternative reading: the area limit
"inferior a 100 m2" qualifies every listed use. -/
def classifyAreaAll (b : BuildingFacts) : Option Building :=
  if b.insideStation && b.stationUse then some .integrated
  else if !b.insideStation && b.professionalUse && b.areaM2 < 100 then some .occupied
  else if b.permanentResidence then some .inhabited
  else if b.publicActivity then some .receivesPublic
  else none

/-- A 200 m² warehouse outside the station, not open to the public. -/
def bigWarehouse : BuildingFacts :=
  { insideStation := false, stationUse := false, permanentResidence := false, professionalUse := true,
    restaurantOrCafe := false, areaM2 := 200, publicActivity := false }

theorem occupied_readings_differ :
    classify bigWarehouse = some .occupied ∧ classifyAreaAll bigWarehouse = none := by decide

/-- Source: Portaria 131/2002 [anexo] art. 2 b) (vigor 1900-01-01). The LPG supply area is at least 2 m × 2 m. -/
def supplyAreaOk (widthCm lengthCm : Nat) : Bool := widthCm ≥ 200 && lengthCm ≥ 200

/-- Facts for art. 2 d). -/
structure AreaFacts where
  /-- parking inside, contiguous or adjacent to sports, show or cultural venues, shopping centres etc. -/
  venueParking : Bool
  /-- public or private car park (not on the public road) -/
  carPark : Bool
  onPublicRoad : Bool
  vehicles : Nat
  /-- other area that by size or use may hinder or endanger traffic (judgment) -/
  otherHazard : Bool

/-- Source: Portaria 131/2002 [anexo] art. 2 d) (vigor 1900-01-01). Sensitive area: venue parking (and its
exclusive accesses), car parks for more than 50 vehicles excluding on-street parking, or another hazard. -/
def sensitiveArea (a : AreaFacts) : Bool :=
  !a.onPublicRoad && (a.venueParking || (a.carPark && a.vehicles > 50)) || a.otherHazard

theorem fifty_spaces_not_sensitive (a : AreaFacts) (h : a.vehicles ≤ 50) (hv : a.venueParking = false)
    (ho : a.otherHazard = false) : sensitiveArea a = false := by
  have : ¬ a.vehicles > 50 := by omega
  simp [sensitiveArea, hv, ho, this]

/-! ## Art. 4 — siting -/

inductive Cover where
  | openAir
  | simpleShelter (clearHeightCm : Nat)
  | other
  deriving DecidableEq, Repr

inductive Use where
  | publicSale | ownConsumption | cooperative
  deriving DecidableEq, Repr

structure Siting where
  use : Use
  inSensitiveArea : Bool
  underInOrOverBuilding : Bool
  undergroundCarPark : Bool
  inConsumerPremises : Bool
  cover : Cover

/-- Source: Portaria 131/2002 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Siting conditions (n.º 1, 3, 4): not in
sensitive areas, buildings or underground car parks; own-use/cooperative stations inside the consumer's
premises; open air or simple shelter with clear height ≥ 5 m. (n.º 2, land tenure, imposes nothing.) -/
def sitingOk (s : Siting) : Bool :=
  !s.inSensitiveArea && !s.underInOrOverBuilding && !s.undergroundCarPark &&
  (s.use == .publicSale || s.inConsumerPremises) &&
  (match s.cover with
   | .openAir => true
   | .simpleShelter h => h ≥ 500
   | .other => false)

/-! ## Art. 7 — buried tanks -/

structure BuriedTank where
  isLPG : Bool
  securelyAnchored : Bool
  inTunnelCaveExcavation : Bool
  onOtherTank : Bool
  unstableGround : Bool
  underRoad : Bool
  /-- soil cover (cm) -/
  soilCm : Nat
  /-- reinforced-concrete slab thickness (cm), 0 if none -/
  slabCm : Nat
  /-- other adequate mechanical protection (judgment) -/
  otherAdequateProtection : Bool
  sandCm : Nat
  lpgFenced : Bool

/-- Source: Portaria 131/2002 [anexo] art. 7 n.º 5 (vigor 1900-01-01). Accepted protection under a road:
≥ 0,90 m compacted soil, or a 0,15 m slab plus ≥ 0,45 m soil, or another adequate solution. -/
def roadProtectionOk (t : BuriedTank) : Bool :=
  t.soilCm ≥ 90 || (t.slabCm ≥ 15 && t.soilCm ≥ 45) || t.otherAdequateProtection

/-- Source: Portaria 131/2002 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Compliance of a buried tank with n.º 1-3,
5-8: anchored; not in tunnels, cellars, excavations or on another tank; not on unstable ground; protected under
roads; LPG never under traffic lanes; 0,30 m sand surround; LPG area fenced. -/
def buriedTankOk (t : BuriedTank) : Bool :=
  t.securelyAnchored && !t.inTunnelCaveExcavation && !t.onOtherTank && !t.unstableGround &&
  (!t.underRoad || roadProtectionOk t) && !(t.isLPG && t.underRoad) && t.sandCm ≥ 30 &&
  (!t.isLPG || t.lpgFenced)

theorem lpg_under_road_never_ok (t : BuriedTank) (h1 : t.isLPG = true) (h2 : t.underRoad = true) :
    buriedTankOk t = false := by
  simp [buriedTankOk, h1, h2]

/-! ## Art. 8 — surface tanks -/

inductive Fuel where
  | gasoline | diesel | lpg
  deriving DecidableEq, Repr

structure SurfaceTank where
  fuel : Fuel
  outsideBuildings : Bool
  /-- under buildings, bare power lines, bridges, viaducts, tunnels, cellars, excavations or on another tank -/
  forbiddenPlacement : Bool
  solidFoundations : Bool
  fireBrigadeAccess : Bool
  capacityL : Nat
  /-- impermeable retention basin capacity (litres), diesel -/
  basinL : Nat
  fenceHeightCm : Nat
  /-- metal doors opening outward with self-locking latch -/
  conformingDoors : Nat
  noCombustibles : Bool

/-- Source: Portaria 131/2002 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Surface-tank rules: no gasoline;
placement; foundations; fire-brigade access; diesel retention basin ≥ 50 % of capacity (n.º 6);
LPG fence ≥ 1 m with two conforming doors (n.º 7); no combustibles (n.º 8). -/
def surfaceTankOk (t : SurfaceTank) : Bool :=
  t.fuel != .gasoline && t.outsideBuildings && !t.forbiddenPlacement && t.solidFoundations &&
  t.fireBrigadeAccess &&
  (t.fuel != .diesel || 2 * t.basinL ≥ t.capacityL) &&
  (t.fuel != .lpg || (t.fenceHeightCm ≥ 100 && t.conformingDoors ≥ 2)) &&
  t.noCombustibles

theorem no_surface_gasoline (t : SurfaceTank) (h : t.fuel = .gasoline) : surfaceTankOk t = false := by
  simp [surfaceTankOk, h]

/-! ## Art. 16, 17, 32 — zones (points by horizontal distance and height above the equipment base, cm) -/

/-- Source: Portaria 131/2002 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Minimum safety zone of a gasoline/diesel
dispenser: within 0,50 m horizontally, up to 1,20 m high; `none` for the equipment of art. 5 n.º 4. -/
def fuelSafetyZone (art5n4Equipment : Bool) (dCm hCm : Nat) : Option Bool :=
  if art5n4Equipment then none else some (dCm ≤ 50 && hCm ≤ 120)

/-- Source: Portaria 131/2002 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Protection zone: outside the safety zone,
within 2 m horizontally and up to 0,50 m high; `none` for the equipment of art. 5 n.º 4. -/
def fuelProtectionZone (art5n4Equipment : Bool) (dCm hCm : Nat) : Option Bool :=
  if art5n4Equipment then none else some (!(dCm ≤ 50 && hCm ≤ 120) && dCm ≤ 200 && hCm ≤ 50)

theorem zones_disjoint (d h : Nat) :
    ¬ (fuelSafetyZone false d h = some true ∧ fuelProtectionZone false d h = some true) := by
  simp only [fuelSafetyZone, fuelProtectionZone, Bool.false_eq_true, if_false, Option.some.injEq]
  intro ⟨h1, h2⟩; rw [h1] at h2; simp at h2

/-- The protection zone is a ring: it starts exactly where the safety zone ends horizontally. -/
theorem protection_ring (d h : Nat) (hh : h ≤ 50) :
    fuelProtectionZone false d h = some true ↔ 50 < d ∧ d ≤ 200 := by
  simp [fuelProtectionZone]; omega

/-- Source: Portaria 131/2002 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Safety-zone radius of a tank filling
nozzle: 1,50 m, or 0,20 m in a sealed basin (n.º 3); zero outside filling operations (n.º 4). -/
def nozzleSafetyRadiusCm (sealedBasin filling : Bool) : Nat :=
  if !filling then 0 else if sealedBasin then 20 else 150

/-- Source: Portaria 131/2002 [anexo] art. 16 n.º 5 (vigor 1900-01-01). Vent safety zone: within 1,50 m of the
vent top in all directions (dx horizontal, dz vertical offset). -/
def ventSafetyZone (dxCm dzCm : Nat) : Bool := dxCm * dxCm + dzCm * dzCm ≤ 150 * 150

/-- Source: Portaria 131/2002 [anexo] art. 16 n.º 6 (vigor 1900-01-01). Vent height at least 4 m. -/
def ventHeightOk (hCm : Nat) : Bool := hCm ≥ 400

/-- Source: Portaria 131/2002 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Vent protection zone: the vertical
cylinder below the vent safety zone (radius 1,50 m) down to the ground, outside the safety zone; against a wall
at least the half-cylinder away from the wall (`awaySide`). -/
def ventProtectionZone (againstWall awaySide : Bool) (dxCm belowTopCm : Nat) : Bool :=
  dxCm ≤ 150 && !ventSafetyZone dxCm belowTopCm && (!againstWall || awaySide)

/-- Source: Portaria 131/2002 [anexo] art. 32 n.º 1 (vigor 1900-01-01). Minimum LPG dispenser safety zone:
within 1,50 m, up to 3 m high. -/
def lpgSafetyZone (dCm hCm : Nat) : Bool := dCm ≤ 150 && hCm ≤ 300

/-- Source: Portaria 131/2002 [anexo] art. 32 n.º 2 (vigor 1900-01-01). LPG filling-valve safety radius 1,50 m. -/
def lpgValveSafetyRadiusCm : Nat := 150

theorem lpg_zone_contains_fuel_zone (d h : Nat) (hs : fuelSafetyZone false d h = some true) :
    lpgSafetyZone d h = true := by
  simp [fuelSafetyZone, lpgSafetyZone] at *; omega

/-! ## Art. 18, 19 — distances for gasoline/diesel (cm) -/

/-- Targets of the distance tables. -/
inductive Target where
  | propertyLimit | building (b : Building)
  deriving DecidableEq, Repr

/-- Source: Portaria 131/2002 [anexo] art. 18 n.º 1 (vigor 2005-04-09). Gasoline/diesel unit: 2 m to the property
limit and inhabited, occupied or integrated buildings; 10 m to buildings receiving the public (n.º 2). -/
def fuelUnitMinCm : Target → Nat
  | .building .receivesPublic => 1000
  | _ => 200

/-- Source: Portaria 131/2002 [anexo] art. 18 n.º 5 (vigor 2005-04-09). Gasoline/diesel unit to an LPG tank: 6 m
to a surface tank's walls; halved (3 m) to the filling valve if the LPG tank is buried (n.º 6). -/
def fuelUnitToLpgTankCm (lpgBuried : Bool) : Nat := if lpgBuried then 600 / 2 else 600

/-- Source: Portaria 131/2002 [anexo] art. 18 n.º 3 (vigor 2005-04-09). Sensitive-area distance for a unit: a
licensing choice up to 25 m after the fire-service opinion, for new constructions only (n.º 4). -/
def fuelUnitSensitiveCm (existing opinion : Bool) (chosenCm : Nat) : Option Nat :=
  if existing || !opinion then none else some (min chosenCm 2500)

inductive FuelTank where
  | buried | surfaceDiesel
  deriving DecidableEq, Repr

/-- Source: Portaria 131/2002 [anexo] art. 19 n.º 2 (vigor 2005-04-09). Gasoline/diesel tank walls to: property
limit / inhabited / occupied 2 m (buried) or 3 m (surface diesel, n.º 4); integrated building only for surface
tanks (3 m); public buildings 10 m buried / 15 m surface (n.º 5). `none` = no minimum stated. -/
def fuelTankMinCm : FuelTank → Target → Option Nat
  | .buried, .building .integrated => none
  | .buried, .building .receivesPublic => some 1000
  | .buried, _ => some 200
  | .surfaceDiesel, .building .receivesPublic => some 1500
  | .surfaceDiesel, _ => some 300

theorem buried_tank_integrated_unregulated :
    fuelTankMinCm .buried (.building .integrated) = none := rfl

/-- Source: Portaria 131/2002 [anexo] art. 19 n.º 1 (vigor 2005-04-09). Buried tanks must be reinforced-safety:
double wall with leak detection accepted by the DGE, or glass-fibre reinforced plastic. -/
def buriedTankConstructionOk (doubleWallWithDetection dgeAccepted grp : Bool) : Bool :=
  (doubleWallWithDetection && dgeAccepted) || grp

/-- Source: Portaria 131/2002 [anexo] art. 19 n.º 3 (vigor 2005-04-09). Walls of adjacent buried tanks ≥ 0,20 m apart. -/
def buriedTanksSpacingOk (gapCm : Nat) : Bool := gapCm ≥ 20

/-- Source: Portaria 131/2002 [anexo] art. 19 n.º 6 (vigor 2005-04-09). Sensitive-area distance for a tank: up to
25 m after the fire-service opinion (no exclusion for existing stations). -/
def fuelTankSensitiveCm (opinion : Bool) (chosenCm : Nat) : Option Nat :=
  if opinion then some (min chosenCm 2500) else none

/-- Source: Portaria 131/2002 [anexo] art. 19 n.º 8 (vigor 2005-04-09). Gasoline/diesel tank walls to LPG tank
walls: 6 m. -/
def fuelTankToLpgTankCm : Nat := 600

/-! ## Art. 34, 35, 36 — LPG distances (cm) -/

/-- Fuel-tank features listed in art. 34 n.º 2 e)-h). -/
inductive FuelTankPart where
  | surfaceDieselWall | buriedWall | surfaceDieselNozzle | buriedNozzle
  deriving DecidableEq, Repr

/-- Source: Portaria 131/2002 [anexo] art. 34 n.º 2 (vigor 2005-04-09). LPG unit to: integrated building 5 m,
property limit 7 m, occupied/inhabited 10 m, building receiving the public 17 m (a)-d)). -/
def lpgUnitMinCm : Target → Nat
  | .building .integrated => 500
  | .propertyLimit => 700
  | .building .receivesPublic => 1700
  | .building _ => 1000

/-- Source: Portaria 131/2002 [anexo] art. 34 n.º 2 e) (vigor 2005-04-09). LPG unit to fuel tanks: surface diesel
wall 4 m, buried wall 3 m, surface diesel nozzle 5 m, buried nozzle 4 m (e)-h)); also art. 19 n.º 7. -/
def lpgUnitToFuelTankCm : FuelTankPart → Nat
  | .surfaceDieselWall => 400
  | .buriedWall => 300
  | .surfaceDieselNozzle => 500
  | .buriedNozzle => 400

/-- Source: Portaria 131/2002 [anexo] art. 19 n.º 7 (vigor 2005-04-09). Fuel tank to LPG units: as art. 34. -/
def fuelTankToLpgUnitCm (p : FuelTankPart) : Nat := lpgUnitToFuelTankCm p

/-- Source: Portaria 131/2002 [anexo] art. 34 n.º 3 (vigor 2005-04-09). Sensitive-area distance for an LPG unit:
up to 40 m after the fire-service opinion, not for existing stations. -/
def lpgUnitSensitiveCm (existing opinion : Bool) (chosenCm : Nat) : Option Nat :=
  if existing || !opinion then none else some (min chosenCm 4000)

/-- Source: Portaria 131/2002 [anexo] art. 34 n.º 4 (vigor 2005-04-09). LPG unit to the walls of a surface LPG tank
of capacity V: 4 m if V ≤ 12 m³, else 6 m. -/
def lpgUnitToSurfaceLpgTankCm (capacityL : Nat) : Nat := if capacityL ≤ 12000 then 400 else 600

/-- Source: Portaria 131/2002 [anexo] art. 34 n.º 5 (vigor 2005-04-09). LPG unit to the valves of a buried LPG tank:
2 m if V ≤ 12 m³, else 3 m. -/
def lpgUnitToBuriedLpgValveCm (capacityL : Nat) : Nat := if capacityL ≤ 12000 then 200 else 300

theorem lpg_tank_distance_monotone (v w : Nat) (h : v ≤ w) :
    lpgUnitToSurfaceLpgTankCm v ≤ lpgUnitToSurfaceLpgTankCm w ∧
    lpgUnitToBuriedLpgValveCm v ≤ lpgUnitToBuriedLpgValveCm w := by
  unfold lpgUnitToSurfaceLpgTankCm lpgUnitToBuriedLpgValveCm
  constructor <;> split <;> split <;> omega

/-- Facts on a separating wall, art. 35 n.º 1 a)-e). -/
structure Wall where
  incombustibleTwoHourFire : Bool
  masonry : Bool
  thicknessCm : Nat
  hasOpenings : Bool
  extendsSoVapourPathMeetsTable : Bool
  /-- height above the hose connection point (cm) -/
  excessOverHoseCm : Nat

/-- Source: Portaria 131/2002 [anexo] art. 35 n.º 1 (vigor 1900-01-01). Wall qualifies: incombustible, 2 h fire,
≥ 0,22 m masonry or ≥ 0,10 m reinforced concrete, no openings, extended, ≥ 0,50 m above the hose connection. -/
def wallOk (w : Wall) : Bool :=
  w.incombustibleTwoHourFire && (if w.masonry then w.thicknessCm ≥ 22 else w.thicknessCm ≥ 10) &&
  !w.hasOpenings && w.extendsSoVapourPathMeetsTable && w.excessOverHoseCm ≥ 50

/-- Source: Portaria 131/2002 [anexo] art. 35 n.º 2 (vigor 1900-01-01). Effective LPG-unit distance to art. 34 n.º 2
a)-d) targets: halved by a qualifying wall (n.º 1), but never below the gasoline/diesel distance to a building
receiving the public (art. 18 n.º 2). -/
def lpgUnitEffectiveCm (wall : Option Wall) (t : Target) : Nat :=
  match wall with
  | some w =>
    if wallOk w then
      match t with
      | .building .receivesPublic => max (lpgUnitMinCm t / 2) (fuelUnitMinCm t)
      | _ => lpgUnitMinCm t / 2
    else lpgUnitMinCm t
  | none => lpgUnitMinCm t

/-- The n.º 2 floor is what decides the public-building distance with a wall (10 m, not 8,5 m). -/
theorem wall_public_floor_binds (w : Wall) (h : wallOk w = true) :
    lpgUnitEffectiveCm (some w) (.building .receivesPublic) = 1000 ∧
    lpgUnitMinCm (.building .receivesPublic) / 2 = 850 := by
  simp [lpgUnitEffectiveCm, h, lpgUnitMinCm, fuelUnitMinCm]

theorem lpg_never_closer_than_gasoline (wall : Option Wall) (t : Target) :
    fuelUnitMinCm t ≤ lpgUnitEffectiveCm wall t := by
  cases wall with
  | none => cases t with
    | propertyLimit => decide
    | building b => cases b <;> decide
  | some w =>
    by_cases h : wallOk w = true <;> rcases t with _ | ⟨_ | _ | _ | _⟩ <;>
      simp [lpgUnitEffectiveCm, h, lpgUnitMinCm, fuelUnitMinCm]

/-- LPG tank placement facts, art. 36 n.º 1-2. -/
structure LpgTankSite where
  buried : Bool
  underBuilding : Bool
  unstableOrFloodable : Bool
  overTunnelOrUndergroundParking : Bool

/-- Source: Portaria 131/2002 [anexo] art. 36 n.º 1 (vigor 2005-04-09). No LPG tank under buildings; no buried LPG
tank on unstable or floodable ground or over tunnels, underground car parks and similar (n.º 2). -/
def lpgTankSiteOk (s : LpgTankSite) : Bool :=
  !s.underBuilding && !(s.buried && (s.unstableOrFloodable || s.overTunnelOrUndergroundParking))

/-- Source: Portaria 131/2002 [anexo] art. 36 n.º 4 (vigor 2005-04-09). Between LPG tank walls: 0,50 m buried,
1 m surface. Measured from the nearest generatrix (surface) or filling valves (buried), n.º 3. -/
def lpgTankSpacingCm (buried : Bool) : Nat := if buried then 50 else 100

/-- Source: Portaria 131/2002 [anexo] art. 36 n.º 5 (vigor 2005-04-09). LPG tank walls to gasoline/diesel tank
walls: 6 m. -/
def lpgTankToFuelTankCm : Nat := 600

theorem tank_lpg_tank_consistent : fuelTankToLpgTankCm = lpgTankToFuelTankCm := rfl

/-- Source: Portaria 131/2002 [anexo] art. 36 n.º 6 (vigor 2005-04-09). LPG tank to a gasoline/diesel unit: as
art. 18 n.º 5-6. -/
def lpgTankToFuelUnitCm (lpgBuried : Bool) : Nat := fuelUnitToLpgTankCm lpgBuried

/-- Source: Portaria 131/2002 [anexo] art. 36 n.º 7 (vigor 2005-04-09). LPG tank to inhabited/occupied buildings
and naked flames: the value of Portaria 460/2001 quadro I (parameter). -/
def lpgTankToBuildingOk (quadroICm actualCm : Nat) : Bool := actualCm ≥ quadroICm

/-- Source: Portaria 131/2002 [anexo] art. 36 n.º 8 (vigor 2005-04-09). Sensitive-area distance for an LPG tank: up
to 40 m after the fire-service opinion, not for stations existing at publication while their licence is valid. -/
def lpgTankSensitiveCm (existingAtPublication licenceValid opinion : Bool) (chosenCm : Nat) : Option Nat :=
  if (existingAtPublication && licenceValid) || !opinion then none else some (min chosenCm 4000)

/-- Source: Portaria 131/2002 [anexo] art. 36 n.º 9 (vigor 2005-04-09). LPG tank wall/valve to the supplying tanker:
5 m for V ≤ 12 m³ (DB text "V = 12"; larger tanks not stated). -/
def lpgTankToTankerCm (capacityL : Nat) : Option Nat := if capacityL ≤ 12000 then some 500 else none

/-- Source: Portaria 131/2002 [anexo] art. 36 n.º 10 (vigor 2005-04-09). Filling valve / LPG tank to building
openings and ground cavities (drains, manholes): 5 m. -/
def lpgValveToOpeningCm : Nat := 500

/-! ## Art. 21 — periodic tests -/

inductive TankBuild where
  | surface | singleWallExisting | grp | doubleWall
  deriving DecidableEq, Repr

/-- Source: Portaria 131/2002 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Surface, existing single-wall and GRP tanks
are subject to tightness tests every 10 years. -/
def periodicTestRequired : TankBuild → Bool
  | .doubleWall => false
  | _ => true

/-- Source: Portaria 131/2002 [anexo] art. 21 n.º 1 (vigor 1900-01-01). The next test is due on the tenth
anniversary of the last; overdue strictly after that day. -/
def periodicTestOverdue (k : TankBuild) (lastTest today : Date) : Bool :=
  periodicTestRequired k && decide ((⟨lastTest.y + 10, lastTest.m, lastTest.d⟩ : Date) < today)

/-- Source: Portaria 131/2002 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Existing single-wall tanks stay in service
only while the periodic tests are satisfactory (vitrification or another approved treatment allowed). -/
def mayStayInService (k : TankBuild) (testsSatisfactory : Bool) : Bool :=
  k != .singleWallExisting || testsSatisfactory

/-- Source: Portaria 131/2002 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Test to be renewed after a repair involving
the tank, or after an out-of-service period exceeding 24 months. -/
def retestRequired (repaired : Bool) (stoppage : Option (Date × Date)) : Bool :=
  repaired || match stoppage with
    | some (s, e) => decide ((⟨s.y + 2, s.m, s.d⟩ : Date) < e)
    | none => false

inductive TestMethod where
  | pressureVariation | other
  deriving DecidableEq, Repr

/-- Source: Portaria 131/2002 [anexo] art. 21 n.º 4 (vigor 1900-01-01). Pressure-variation tightness tests are not
permitted. -/
def testMethodAllowed (m : TestMethod) : Bool := m != .pressureVariation

theorem stoppage_exactly_24_months_no_retest :
    retestRequired false (some (⟨2020, 3, 1⟩, ⟨2022, 3, 1⟩)) = false ∧
    retestRequired false (some (⟨2020, 3, 1⟩, ⟨2022, 3, 2⟩)) = true := by decide

/-! ## Art. 22, 26, 27 -/

/-- Source: Portaria 131/2002 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Earthing: electrode contact resistance below
10 Ω; equipotential bonding of all conductive parts (n.º 2); tanker-tank bonding before refilling (n.º 3). -/
def earthingOk (resistanceMilliOhm : Nat) (equipotential tankerBondedFirst : Bool) : Bool :=
  resistanceMilliOhm < 10000 && equipotential && tankerBondedFirst

structure Vent where
  fuel : Fuel
  sectionMm2 : Nat
  fillPipeSectionMm2 : Nat
  /-- overpressure at which the vacuum/pressure valve opens (gasoline) -/
  openOverpressureMbar : Nat
  /-- vacuum at which pressure balance is restored (gasoline) -/
  openVacuumMbar : Nat
  hasPvValve : Bool
  ascendingTopConnected : Bool
  flameArresterRainProtected : Bool
  heightCm : Nat
  /-- horizontal distance to chimneys, naked flames, doors or windows of integrated, inhabited or occupied buildings -/
  clearanceCm : Nat

/-- Source: Portaria 131/2002 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Vent pipes: section ≥ ¼ of the filling
pipe; gasoline vents with a P/V valve opening at ≤ 35 mbar overpressure and restoring at 2 mbar vacuum (read as
≤ 2 mbar); ascending, connected at the top (n.º 3); flame arrester, rain protection, ≥ 4 m high, ≥ 3 m
horizontally from chimneys, naked flames, doors and windows (n.º 4). Applies to gasoline and diesel (n.º 2). -/
def ventOk (v : Vent) : Bool :=
  4 * v.sectionMm2 ≥ v.fillPipeSectionMm2 &&
  (v.fuel != .gasoline || (v.hasPvValve && v.openOverpressureMbar ≤ 35 && v.openVacuumMbar ≤ 2)) &&
  v.ascendingTopConnected && v.flameArresterRainProtected && v.heightCm ≥ 400 && v.clearanceCm ≥ 300

theorem vent_height_consistent (v : Vent) (h : ventOk v = true) : ventHeightOk v.heightCm = true := by
  simp [ventOk, ventHeightOk] at *; omega

/-- Source: Portaria 131/2002 [anexo] art. 27 (vigor 1900-01-01). Unrelated piping at least 0,60 m from any tank
(horizontal projection for buried tanks). -/
def otherPipingOk (distanceCm : Nat) : Bool := distanceCm ≥ 60

/-! ## Art. 40, 44 — LPG equipment -/

/-- Source: Portaria 131/2002 [anexo] art. 40 (vigor 1900-01-01). Each tank has a continuous contents gauge and a
maximum-level indicator at 85 %; `withinMaxLevel` checks a fill against it. -/
def levelGaugeOk (continuousGauge maxIndicator : Bool) (indicatorPct : Nat) : Bool :=
  continuousGauge && maxIndicator && indicatorPct == 85

/-- Source: Portaria 131/2002 [anexo] art. 40 (vigor 1900-01-01). A fill is within the 85 % maximum level. -/
def withinMaxLevel (contentsL capacityL : Nat) : Bool := 100 * contentsL ≤ 85 * capacityL

structure LpgDispenser where
  anchoredOnIsland : Bool       -- per art. 31 n.os 1-2 (input)
  breakawayDevices : Bool       -- n.º 2-3: excess-flow on liquid line, check valve on vapour return
  vapourLineLimiter : Bool      -- n.º 4 (with the device of art. 43 n.º 2, input)
  hoseLengthCm : Nat
  weakPointNearUnit : Bool
  automaticShutoffBothSides : Bool
  nozzleAutoShutoff : Bool

/-- Source: Portaria 131/2002 [anexo] art. 44 n.º 1 (vigor 1900-01-01). LPG dispenser protection: island anchoring,
breakaway devices, vapour-line limiter, hose ≤ 6 m (n.º 5), weak point and automatic shut-offs (n.º 6-7). -/
def lpgDispenserOk (d : LpgDispenser) : Bool :=
  d.anchoredOnIsland && d.breakawayDevices && d.vapourLineLimiter && d.hoseLengthCm ≤ 600 &&
  d.weakPointNearUnit && d.automaticShutoffBothSides && d.nozzleAutoShutoff

/-! ## Art. 50 — fire-fighting equipment -/

/-- An ABC dry-powder extinguisher of mass `g` grams counts if ≥ 6 kg. -/
def qualifying (massesG : List Nat) : Nat := (massesG.filter (· ≥ 6000)).length

/-- Source: Portaria 131/2002 [anexo] art. 50 n.º 1 (vigor 1900-01-01). Each island: ≥ 2 ABC extinguishers of 6 kg. -/
def islandOk (massesG : List Nat) : Bool := qualifying massesG ≥ 2

/-- Source: Portaria 131/2002 [anexo] art. 50 n.º 2 (vigor 1900-01-01). Dry sand: at least one bucket per supply
unit (and enough to cover spills, judgment). -/
def sandOk (buckets units : Nat) (sufficient : Bool) : Bool := buckets ≥ units && sufficient

/-- Source: Portaria 131/2002 [anexo] art. 50 n.º 3 (vigor 1900-01-01). LPG units: 2 extinguishers each; when 2-3
units are grouped, at least 3 in total within 15 m of every unit (main reading: exception). -/
def lpgExtinguishersMin (units : Nat) (grouped : Bool) : Nat :=
  if grouped && 2 ≤ units && units ≤ 3 then 3 else 2 * units

/-- Source: Portaria 131/2002 [anexo] art. 50 n.º 3 (vigor 1900-01-01). Cumulative reading: the grouped minimum of 3
adds to, rather than replaces, 2 per unit. -/
def lpgExtinguishersCumulative (units : Nat) (grouped : Bool) : Nat :=
  if grouped && 2 ≤ units && units ≤ 3 then max 3 (2 * units) else 2 * units

theorem lpg_ext_readings_differ (n : Nat) :
    lpgExtinguishersMin n true ≠ lpgExtinguishersCumulative n true ↔ n = 2 ∨ n = 3 := by
  unfold lpgExtinguishersMin lpgExtinguishersCumulative
  by_cases h : 2 ≤ n ∧ n ≤ 3
  · simp [h.1, h.2]; omega
  · have : ¬ (2 ≤ n ∧ n ≤ 3) := h
    simp only [Bool.true_and, Bool.and_eq_true, decide_eq_true_eq]
    rw [if_neg this]; simp; omega

theorem lpg_ext_cliff : lpgExtinguishersMin 3 true = 3 ∧ lpgExtinguishersMin 4 true = 8 := by decide

/-- Source: Portaria 131/2002 [anexo] art. 50 n.º 4 (vigor 1900-01-01). Near the filling valve and valve sets of an
LPG tank: ≥ 2 ABC extinguishers of 6 kg. -/
def lpgTankValvesOk (massesG : List Nat) : Bool := qualifying massesG ≥ 2

end Law.Acts.Portaria_131_2002.P007
