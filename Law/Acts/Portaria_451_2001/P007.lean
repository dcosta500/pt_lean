import Law.Common

/-!
# Portaria 451/2001 (LPG cylinder storage parks regulation), batch 007

## Articles formalized
Portaria 451/2001 anexo arts. 2 (definitions: risk-1/risk-2 buildings, cylinder capacity), 4 (type A parks),
6 (type C parks), 8 (ventilation), 11 (stacking of cylinders), 12 (fences), 14 (safety distances, with Quadro I),
15 (distances to bare power lines and guard cables), 18 (cylinders at fuel stations). Nothing triaged.

## Units and modelling choices
* Lengths in millimetres, volumes (cylinder capacity) in litres = dm³, areas in dm², all `Nat`.
  So 1,560 m³ = 1560, 12 m³ = 12000, 7,5 m = 7500, 0,22 m = 220.
* Quadro I (art. 14 n.º 1) is in the DB as a flattened table with merged cells: row «1,560 < V ≤ 12» carries a single
  value (5,0) and row «12 < V ≤ 40» carries four (7,5 / 15,0 / 6,0 / 7,0). Reading: merged cells appear only in the
  first row they span, so row 2 holds only column A (B–E carried down from row 1), and row 3 lacks one column carried
  down from above. The only choice that keeps every column non-decreasing in V is that column E (8,0) spans rows 1–3;
  every other choice breaks monotonicity (checked by hand: missing A gives B = 7,5 < 10; missing B gives C = 15 > 8;
  missing C or D gives E = 7 < 8). `quadroI_monotone` and `quadroI_voltage_monotone` prove the reconstructed table
  is monotone in capacity and in line voltage. Quadros II and III are «ver quadro no documento original» (data gap):
  the distances they hold are parameters.
* Quadro I columns C (low voltage) and D («tensão igual ou inferior a 30 kV») overlap literally, since a low-voltage
  line is also ≤ 30 kV; read D as the non-low-voltage lines up to 30 kV (most specific column). The low-voltage
  threshold is not in this batch: it enters as a `Bool` input. Note, not a finding (C ≤ D in every row, so the
  literal reading would only make the larger distance apply).
* Art. 14 n.º 4 halves «as distâncias indicadas no quadro I» «quando os edifícios sejam afectos ao parque»: read as
  halving only the building columns (A, B). N.º 4 and n.º 5 are modelled separately; the text does not say whether
  they cumulate, so `distanceA` applies at most one halving (a reading).
* Art. 14 n.º 5 d): the wall must reach the line through the point 1 m above the top of the nearest stack (at the
  stack) and the limit of the Quadro I distance at ground level; with the wall at distance `w` from the cylinders,
  stack height `h` and distance `D`, height `H` must satisfy `H·D ≥ (h + 1000)·(D − w)` (exact, no division).
* Art. 8 n.º 1: «1 m² por cada 10 m de perímetro» is `area_dm² ≥ perimeter_dm`; «metade da área ... ao nível do
  pavimento» read as at least half.
* Judgment terms («materiais incombustíveis», «revestimento eficaz», «devidamente ventilado», «proteção suficiente»,
  authorisation by the licensing entity «em casos devidamente fundamentados») are named `Bool` inputs.

## Findings
* Art. 4 vs art. 12 n.º 3 (depends on the reading): art. 4 says that a type A park (and, by art. 5
  n.º 1, a type B park) is delimited by mesh or a wall «com um mínimo de 2 m de altura»; art. 12
  n.º 3 lets the fence of any park be lower, «podendo ser reduzida a 1,2 m se a implantação do
  parque estiver compreendida numa área vedada» that gives enough protection.
  - If art. 4 is a requirement of its own that art. 12 n.º 3 does not displace, a type A park with a
    1,2 m incombustible wall inside such an area complies with art. 12 and fails art. 4
    (`art4_vs_art12_fence_height`), whatever «2 m» qualifies in art. 4.
  - If art. 12, the article on fences, governs the height and its exception, and art. 4 only
    describes the type A park with the normal height, `art12Fence` alone decides and the defect
    disappears.

## Notes (not findings)
* Art. 18 n.º 2 b) (total ≤ 1,560 m³) is implied by a) (`art18_a_implies_b`): one group ≤ 1,040 or two/three groups
  ≤ 0,520 each. Harmless redundancy; consistent with n.º 4 (above 1,560 m³ it is a park): `art18_not_a_park`.
* Art. 2 c)/d): risk-1 (≤ 50 persons) and risk-2 (> 50) buildings partition the buildings in scope
  (`art2_risk_partition`), but the scope is only buildings with utilizações-tipo i, iii, vii, viii, xii inside the
  property limits of a fuel station; other buildings meet Quadro I only through column A «limite de propriedade».
* Art. 15 n.º 1 names only parks of types A and B; type D parks (art. 7, coexistence) are not mentioned.
* Art. 4 and art. 12 n.º 2 exempt the same parks (≤ 1,560 m³) from the fence (`art4_art12_same_exemption`).

## Left out
Art. 2 definitions with no decidable content (a, b, e, g, i, j, l, m, n, o, p) beyond the predicates used here;
art. 6 n.os 4–5 and art. 15 n.º 2 orientation rules beyond the numeric conditions; Quadros II and III (data gap).
-/

namespace Law.Acts.Portaria_451_2001.P007

/-! ## Art. 2 — Definitions -/

/-- Source: Portaria 451/2001 [anexo] art. 2 h) (vigor 2026-02-24). A «garrafa» is a pressure vessel of capacity up
to 150 dm³ (litres) for 3rd-family gases. -/
def isGarrafa (capacityL : Nat) (thirdFamilyGas : Bool) : Bool := capacityL ≤ 150 && thirdFamilyGas

/-- Utilizações-tipo of buildings (art. 2 p), by reference to the SCIE regime); only the numbering is used. -/
abbrev UtilizacaoTipo := Nat

/-- Source: Portaria 451/2001 [anexo] art. 2 c), d) (vigor 2026-02-24). Utilizações-tipo i, iii, vii, viii, xii are
the ones that can make a risk-1/risk-2 building. -/
def riskUse (u : UtilizacaoTipo) : Bool := u == 1 || u == 3 || u == 7 || u == 8 || u == 12

inductive BuildingRisk | risk1 | risk2 | outOfScope
  deriving DecidableEq, Repr

/-- Source: Portaria 451/2001 [anexo] art. 2 c), d), f) (vigor 2026-02-24). Risk 1: in-scope building with an efetivo
(maximum simultaneous occupants) of at most 50; risk 2: more than 50. In scope = one of the listed utilizações-tipo
and inside the property limits of the fuel station. -/
def buildingRisk (u : UtilizacaoTipo) (insideStationProperty : Bool) (efetivo : Nat) : BuildingRisk :=
  if riskUse u && insideStationProperty then
    if efetivo ≤ 50 then .risk1 else .risk2
  else .outOfScope

/-- Risk 1 and risk 2 partition the buildings in scope: no gap and no overlap at 50 persons. -/
theorem art2_risk_partition (u : UtilizacaoTipo) (e : Nat) (h : riskUse u = true) :
    (buildingRisk u true e = .risk1 ↔ e ≤ 50) ∧ (buildingRisk u true e = .risk2 ↔ 50 < e) := by
  unfold buildingRisk; simp only [h, Bool.and_self, if_true]
  by_cases he : e ≤ 50 <;> simp [he] <;> omega

/-! ## Quadro I and the capacity bands -/

/-- Source: Portaria 451/2001 [anexo] art. QUADRO I (vigor 2026-02-24). Capacity band of a park from its total
cylinder capacity V in litres: V ≤ 1,560 m³ / ≤ 12 / ≤ 40 / ≤ 100 / > 100 m³ (upper bounds inclusive). -/
def band (vL : Nat) : Fin 5 :=
  if vL ≤ 1560 then 0 else if vL ≤ 12000 then 1 else if vL ≤ 40000 then 2 else if vL ≤ 100000 then 3 else 4

inductive Col | A | B | C | D | E
  deriving DecidableEq, Repr

/-- Source: Portaria 451/2001 [anexo] art. QUADRO I (vigor 2026-02-24). Safety distances in mm, reconstructed from the
merged cells (see header). A: risk-1 buildings, property limit, naked flames, wells, openings to cellars, depressions;
B: risk-2 buildings; C: low-voltage lines; D: lines ≤ 30 kV; E: lines > 30 kV. -/
def quadroI : Fin 5 → Col → Nat
  | 0, .A => 0     | 0, .B => 10000 | 0, .C => 4000  | 0, .D => 6000  | 0, .E => 8000
  | 1, .A => 5000  | 1, .B => 10000 | 1, .C => 4000  | 1, .D => 6000  | 1, .E => 8000
  | 2, .A => 7500  | 2, .B => 15000 | 2, .C => 6000  | 2, .D => 7000  | 2, .E => 8000
  | 3, .A => 10000 | 3, .B => 25000 | 3, .C => 8000  | 3, .D => 9000  | 3, .E => 10000
  | 4, .A => 15000 | 4, .B => 75000 | 4, .C => 10000 | 4, .D => 11000 | 4, .E => 15000

/-- Every column of the reconstructed Quadro I is non-decreasing in the capacity band. -/
theorem quadroI_monotone : ∀ (i j : Fin 5) (c : Col), i ≤ j → quadroI i c ≤ quadroI j c := by
  intro i j c; cases c <;> revert i j <;> decide

/-- Line distances grow with voltage (C ≤ D ≤ E) in every band; risk-2 buildings always need more than risk-1. -/
theorem quadroI_voltage_monotone : ∀ i : Fin 5,
    quadroI i .C ≤ quadroI i .D ∧ quadroI i .D ≤ quadroI i .E ∧ quadroI i .A < quadroI i .B := by decide

theorem band_monotone (v w : Nat) (h : v ≤ w) : band v ≤ band w := by
  unfold band
  repeat' split
  all_goals first | decide | omega

/-! ## Art. 4 — Type A parks -/

/-- How the perimeter of a type A park is delimited. -/
structure Delimitation where
  isWall : Bool                 -- wall of incombustible materials (otherwise metal mesh)
  incombustibleWall : Bool
  meshMm : Nat                  -- mesh opening (mesh only)
  wireMm : Nat                  -- wire diameter (mesh only)
  meshProperlyFixed : Bool      -- welded to tubular posts or fixed to concrete pillars
  heightMm : Nat

/-- Source: Portaria 451/2001 [anexo] art. 4 (vigor 2026-02-24). A type A park is in the open and, unless its
capacity is ≤ 1,560 m³, delimited by metal mesh (opening ≤ 50 mm, wire ≥ 2 mm, welded/fixed) or an incombustible
wall, at least 2 m high (the height is read as applying to both). -/
def art4TypeA (openAir : Bool) (capacityL : Nat) (d : Option Delimitation) : Bool :=
  openAir &&
  (capacityL ≤ 1560 ||
    match d with
    | none => false
    | some d =>
      (if d.isWall then d.incombustibleWall
       else d.meshMm ≤ 50 && d.wireMm ≥ 2 && d.meshProperlyFixed) && d.heightMm ≥ 2000)

/-! ## Art. 6 — Type C parks -/

/-- Source: Portaria 451/2001 [anexo] art. 6 n.os 1–5 (vigor 1900-01-01). Type C park: a building used only for the
park, of incombustible materials (n.º 1) or, when an existing building is adapted, with combustible materials
protected by an effective, adhesive, fire-retardant coating that is not lime mortar or similar (n.º 2); doors
metallic or of metal mesh with opening ≤ 50 mm and wire ≥ 2 mm, openings to public ways meshed (n.º 3); vents all
round, meshed (n.º 4); roof on incombustible structure allowing vertical blast relief (n.º 5). -/
def art6TypeC (exclusiveBuilding incombustible adaptedExisting effectiveCoating limeMortar : Bool)
    (metalDoors : Bool) (doorMeshMm doorWireMm : Nat) (windowsMeshed ventsAllRound roofOk : Bool) : Bool :=
  exclusiveBuilding &&
  (incombustible || (adaptedExisting && effectiveCoating && !limeMortar)) &&
  (metalDoors || (doorMeshMm ≤ 50 && doorWireMm ≥ 2)) &&
  windowsMeshed && ventsAllRound && roofOk

/-- Lime mortar can never be the coating that saves an adapted building with combustible materials. -/
theorem art6_lime_mortar_excluded (e a c md wi v r : Bool) (dm dw : Nat) :
    art6TypeC e false a c true md dm dw wi v r = false := by
  cases e <;> cases a <;> cases c <;> simp [art6TypeC]

/-! ## Art. 8 — Ventilation -/

/-- Source: Portaria 451/2001 [anexo] art. 8 n.os 1–2 (vigor 1900-01-01). Type C park, or C component of a type D
park: natural ventilation through wall openings of total area ≥ 1 m² per 10 m of perimeter (in dm²/dm:
area ≥ perimeter), at least half of it at floor level; mechanical ventilation is never allowed (n.º 2, any park). -/
def art8Ventilation (isTypeCOrDComponentC : Bool) (openingAreaDm2 floorLevelAreaDm2 perimeterDm : Nat)
    (mechanical : Bool) : Bool :=
  !mechanical &&
  (!isTypeCOrDComponentC || (openingAreaDm2 ≥ perimeterDm && 2 * floorLevelAreaDm2 ≥ openingAreaDm2))

/-- A 40 m perimeter (400 dm) needs at least 4 m² (400 dm²), 2 m² of it at floor level. -/
theorem art8_example : art8Ventilation true 400 200 400 false = true ∧
    art8Ventilation true 399 200 400 false = false := by decide

/-! ## Art. 11 — Stacking -/

inductive Arrangement | piles | crates
  deriving DecidableEq, Repr

/-- Source: Portaria 451/2001 [anexo] art. 11 n.os 1–3 (vigor 1900-01-01). Cylinders, full or empty, upright, in piles
or in crates/containers, allowing inspection and removal of leaking ones, at the Quadro II distances (parameter
check, data gap); piles at most 2,2 m high, stacked crates at most 4 m. -/
def art11Stacking (upright inspectable quadroIIDistancesMet : Bool) (arr : Arrangement) (heightMm : Nat) : Bool :=
  upright && inspectable && quadroIIDistancesMet &&
  match arr with
  | .piles => heightMm ≤ 2200
  | .crates => heightMm ≤ 4000

/-! ## Art. 12 — Fences -/

structure Fence where
  incombustible : Bool
  heightMm : Nat
  insideProtectingArea : Bool   -- n.º 3: inside a fenced area giving sufficient protection against intruders
  doors : Nat
  doubleLeafOutward : Bool      -- n.º 4
  nonSelfLocking : Bool
  sliding : Bool                -- n.º 5
  wicketOutwardNoSillMm : Option Nat   -- wicket door in a sliding door: width, if present
  leafWidthMm : Nat             -- n.º 6
  oppositeSides : Bool
  otherSolutionAuthorised : Bool
  accessesClear : Bool          -- n.º 7

/-- Source: Portaria 451/2001 [anexo] art. 12 n.os 1–7 (vigor 2026-02-24). Parks above 1,560 m³ need an incombustible
fence at least 2 m high (1,2 m inside a protecting fenced area), with two metal double-leaf outward-opening doors with
non-self-locking latches (or sliding doors, one with an outward sill-less wicket ≥ 0,9 m), leaves ≥ 0,9 m, on
opposite sides unless the licensing entity authorises otherwise, accesses kept clear. Doors open during loading is an
operating duty, not checked here. -/
def art12Fence (capacityL : Nat) (f : Option Fence) : Bool :=
  capacityL ≤ 1560 ||
  match f with
  | none => false
  | some f =>
    f.incombustible &&
    f.heightMm ≥ (if f.insideProtectingArea then 1200 else 2000) &&
    f.doors ≥ 2 && f.nonSelfLocking &&
    (if f.sliding then (match f.wicketOutwardNoSillMm with | some w => w ≥ 900 | none => false)
     else f.doubleLeafOutward) &&
    f.leafWidthMm ≥ 900 &&
    (f.oppositeSides || f.otherSolutionAuthorised) &&
    f.accessesClear

/-- Arts. 4 and 12 n.º 2 exempt exactly the same parks from the fence. -/
theorem art4_art12_same_exemption (v : Nat) :
    (art12Fence v none = true ↔ v ≤ 1560) ∧ (art4TypeA true v none = true ↔ v ≤ 1560) := by
  simp [art12Fence, art4TypeA]

/-- Finding (depends on the reading): a 1,2 m incombustible wall around a type A park of 2 m³ inside
a protecting fenced area satisfies art. 12 but not art. 4. If art. 12 n.º 3 governs the height of
every fence, the defect disappears. -/
theorem art4_vs_art12_fence_height :
    let f : Fence := ⟨true, 1200, true, 2, true, true, false, none, 900, true, false, true⟩
    let d : Delimitation := ⟨true, true, 0, 0, false, 1200⟩
    art12Fence 2000 (some f) = true ∧ art4TypeA true 2000 (some d) = false := by decide

/-! ## Art. 14 — Safety distances -/

/-- Source: Portaria 451/2001 [anexo] art. 14 n.os 2–3 (vigor 2026-02-24). Reference for measuring: horizontal plane,
from the fence for Quadros I and III, from the outer surface of the cylinders for Quadro II, and also for Quadro I
when the park is ≤ 1,560 m³ and unfenced. `true` = measured from the cylinders. -/
def measuredFromCylinders (quadro : Nat) (capacityL : Nat) (fenced : Bool) : Bool :=
  quadro == 2 || (quadro == 1 && capacityL ≤ 1560 && !fenced)

/-- Source: Portaria 451/2001 [anexo] art. 14 n.º 5 a)–g) (vigor 2026-02-24). Conditions of the wall that halves the
column-A distances: non-combustible (M0) material, thickness ≥ 0,22 m masonry or ≥ 0,1 m reinforced concrete, ≥ 1 m
from the nearest cylinders, height reaching the line from 1 m above the top of the nearest stack to the limit of the
Quadro I distance at ground level (`H·D ≥ (h+1000)·(D−w)`), no openings, on at most two contiguous sides, extending
far enough that the real vapour path meets Quadro I. -/
def art14Wall (nonCombustible : Bool) (reinforcedConcrete : Bool) (thicknessMm wallDistMm wallHeightMm
    stackHeightMm distA : Nat) (noOpenings : Bool) (sides : Nat) (contiguous vapourPathOk : Bool) : Bool :=
  nonCombustible &&
  thicknessMm ≥ (if reinforcedConcrete then 100 else 220) &&
  wallDistMm ≥ 1000 &&
  wallHeightMm * distA ≥ (stackHeightMm + 1000) * (distA - wallDistMm) &&
  noOpenings && sides ≤ 2 && (sides ≤ 1 || contiguous) && vapourPathOk

/-- The farther the wall is from the cylinders, the lower it may be (art. 14 n.º 5 d)). -/
theorem art14_wall_height_antitone (H h D w w' : Nat) (hw : w ≤ w')
    (hok : H * D ≥ (h + 1000) * (D - w)) : H * D ≥ (h + 1000) * (D - w') :=
  Nat.le_trans (Nat.mul_le_mul_left _ (by omega)) hok

/-- Source: Portaria 451/2001 [anexo] art. 14 n.os 1, 4, 5 (vigor 2026-02-24). Column-A distance (mm) for a park of
capacity V: Quadro I value, halved when the building is assigned to the park and not to be inhabited (n.º 4), or
when the park is ≤ 12 m³ and a wall meeting n.º 5 is interposed. At most one halving (reading). -/
def distanceA (vL : Nat) (buildingOfParkUninhabited wallOk : Bool) : Nat :=
  let d := quadroI (band vL) .A
  if buildingOfParkUninhabited || (vL ≤ 12000 && wallOk) then d / 2 else d

/-- Source: Portaria 451/2001 [anexo] art. 14 n.os 1, 4 (vigor 2026-02-24). Column-B distance (risk-2 buildings),
halved for buildings assigned to the park and not inhabited. -/
def distanceB (vL : Nat) (buildingOfParkUninhabited : Bool) : Nat :=
  let d := quadroI (band vL) .B
  if buildingOfParkUninhabited then d / 2 else d

/-- The wall of n.º 5 can at most take the column-A distance of a ≤ 12 m³ park from 5 m to 2,5 m. -/
theorem art14_wall_effect (v : Nat) (hv : v ≤ 12000) : distanceA v false true ≤ 2500 := by
  unfold distanceA band; repeat' split <;> simp_all [quadroI] <;> omega

/-! ## Art. 15 — Bare power lines -/

inductive ParkType | A | B | C | D
  deriving DecidableEq, Repr

/-- Source: Portaria 451/2001 [anexo] art. 15 n.º 1 with QUADRO I C–E (vigor 1900-01-01). Column for a bare line:
low voltage → C; otherwise ≤ 30 kV → D; > 30 kV → E (D read as non-low-voltage lines up to 30 kV). -/
def lineColumn (lowVoltage : Bool) (voltsV : Nat) : Col :=
  if lowVoltage then .C else if voltsV ≤ 30000 then .D else .E

structure GuardCables where
  heightAboveFloorMm : Nat     -- type A
  onRoof : Bool                -- type B
  minAngleDeg : Nat            -- smallest angle with the line's horizontal projection
  spacingMm : Nat
  equipotentialWithMesh : Bool
  earthed : Bool
  sectionMm2 : Nat             -- n.º 3, cables and down conductors
  electrodeOhm : Nat

/-- Source: Portaria 451/2001 [anexo] art. 15 n.os 2–3 (vigor 1900-01-01). Guard cables that dispense the line
distance: earthed; type A horizontal ≥ 3 m above the floor, angle ≥ 60°, spacing ≥ 5 m, equipotential with a mesh
fence; type B on the roof, spacing ≥ 5 m, angle ≥ 60°; section ≥ 35 mm², electrode resistance ≤ 25 Ω. -/
def art15GuardOk (t : ParkType) (meshFence : Bool) (g : GuardCables) : Bool :=
  g.earthed && g.sectionMm2 ≥ 35 && g.electrodeOhm ≤ 25 && g.minAngleDeg ≥ 60 && g.spacingMm ≥ 5000 &&
  match t with
  | .A => g.heightAboveFloorMm ≥ 3000 && (!meshFence || g.equipotentialWithMesh)
  | .B => g.onRoof
  | _ => false

/-- Source: Portaria 451/2001 [anexo] art. 15 n.os 1–2 (vigor 1900-01-01). Horizontal distance from a bare line's
projection to the fence of a type A or B park complies: at least the Quadro I value, or guard cables meeting n.º 2–3.
Other types are outside n.º 1 (always compliant here). -/
def art15Complies (t : ParkType) (vL : Nat) (lowVoltage : Bool) (voltsV distMm : Nat) (meshFence : Bool)
    (g : Option GuardCables) : Bool :=
  match t with
  | .A | .B =>
    distMm ≥ quadroI (band vL) (lineColumn lowVoltage voltsV) ||
    (match g with | some g => art15GuardOk t meshFence g | none => false)
  | _ => true

/-- A line above 30 kV always needs at least as much clearance as a ≤ 30 kV non-LV line. -/
theorem art15_voltage_monotone (vL : Nat) (u : Nat) (hu : 30000 < u) :
    quadroI (band vL) (lineColumn false 30000) ≤ quadroI (band vL) (lineColumn false u) := by
  have : ¬ u ≤ 30000 := by omega
  simp only [lineColumn, this, if_false, Bool.false_eq_true]
  exact (quadroI_voltage_monotone (band vL)).2.1

/-! ## Art. 18 — Cylinders at fuel stations -/

/-- Source: Portaria 451/2001 [anexo] art. 18 n.º 2 a) (vigor 2026-02-24). Grouping: one group ≤ 1,040 m³, or two or
three groups ≤ 0,520 m³ each separated by ≥ 7,5 m (capacities in litres, separation in mm). -/
def art18Groups : List Nat → Nat → Bool
  | [g], _ => g ≤ 1040
  | [g1, g2], s => g1 ≤ 520 && g2 ≤ 520 && s ≥ 7500
  | [g1, g2, g3], s => g1 ≤ 520 && g2 ≤ 520 && g3 ≤ 520 && s ≥ 7500
  | _, _ => false

structure StationCylinders where
  groups : List Nat
  separationMm : Nat
  allInCrates : Bool
  maxBottlesHigh : Nat
  outsideStationSafetyZones : Bool
  openOrSimpleVentilatedRoof : Bool
  minClearanceMm : Nat        -- smallest distance to the eight items of n.º 2 f)
  extinguisher6kgABC : Bool
  extinguisherDistMm : Nat
  noSmokingAtexSign : Bool
  inSupplyUnitAreaOrVents : Bool   -- n.º 1

/-- Source: Portaria 451/2001 [anexo] art. 18 n.os 1–2 (vigor 2026-02-24). Cylinders next to buildings at a fuel
station are allowed only if never in supply-unit areas, their accesses or near tank vents (n.º 1) and all of a)–h):
grouping, total ≤ 1,560 m³, all in crates at most 2 high, outside the safety zones, open air or simple ventilated
non-combustible roof, ≥ 1 m from the listed items, a 6 kg ABC extinguisher within 5 m, the sign. -/
def art18Allowed (c : StationCylinders) : Bool :=
  !c.inSupplyUnitAreaOrVents &&
  art18Groups c.groups c.separationMm &&
  c.groups.sum ≤ 1560 &&
  c.allInCrates && c.maxBottlesHigh ≤ 2 &&
  c.outsideStationSafetyZones && c.openOrSimpleVentilatedRoof &&
  c.minClearanceMm ≥ 1000 &&
  c.extinguisher6kgABC && c.extinguisherDistMm ≤ 5000 &&
  c.noSmokingAtexSign

/-- Source: Portaria 451/2001 [anexo] art. 18 n.º 4 (vigor 2026-02-24). Above 1,560 m³ in total the installation is
a cylinder park, subject to the whole regulation. -/
def art18IsPark (totalL : Nat) : Bool := totalL > 1560

/-- Source: Portaria 451/2001 [anexo] art. 18 n.º 3 (vigor 2026-02-24). Cylinder transport vehicles may stop or park
in the station areas only while restocking cylinders. -/
def art18VehicleStopAllowed (restocking : Bool) : Bool := restocking

/-- N.º 2 a) already caps the total at 1,560 m³, so b) adds nothing. -/
theorem art18_a_implies_b (gs : List Nat) (s : Nat) (h : art18Groups gs s = true) : gs.sum ≤ 1560 := by
  match gs, h with
  | [g], h => simp [art18Groups] at h; simp; omega
  | [g1, g2], h => simp [art18Groups] at h; simp; omega
  | [g1, g2, g3], h => simp [art18Groups] at h; simp; omega

/-- Cylinders allowed under n.º 2 never make the installation a park under n.º 4. -/
theorem art18_not_a_park (c : StationCylinders) (h : art18Allowed c = true) : art18IsPark c.groups.sum = false := by
  simp [art18Allowed] at h
  simp [art18IsPark]; omega

end Law.Acts.Portaria_451_2001.P007
