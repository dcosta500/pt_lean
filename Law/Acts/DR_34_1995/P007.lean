import Law.Common
import Law.Prazos.Counting

/-!
# DR 34/1995 (Regulamento das condições técnicas e de segurança dos recintos de espectáculos e divertimentos
públicos), batch 007

## Articles formalized
* [anexo] 4: occupancy (lotação) of each local by type (A1, A3–A5 seated / benches / standing; A2; A6), rounded up;
  inflatable-structure cap of 1 person/m²; sum over simultaneously usable locals; polyvalent recintos (worst use,
  minimum 1 person/m²).
* [anexo] 15: n.º 4 (steel cables anchored in concrete, or proven equivalent, when an improvised/itinerant recinto
  stays on the same site more than six months); n.os 1–3 as judgment inputs.
* [anexo] 24: screen angle ≤ 30º and minimum first-row distance `D = 1,07 H + 1,30`; n.º 4 applies them also
  outdoors, in tents and inflatables (n.os 3 and 5 revoked).
* [anexo] 55: balconies/galleries ≤ 50 % of the hall area; headroom ≥ 3 m and `a > 0,4 b`.
* [anexo] 65: standing places: ramp 9 %–12 % as a rule; steeper → steps (riser 0,20–0,25 m, tread ≥ 0,35 / 0,85 m);
  barriers (1,7 kN/m) every five rows.
* [anexo] 66: tables ≤ 1/4 of the zone area in m²; table area ≤ half; outdoor chairs ≤ 3 × tables per zone.
* [anexo] 91: n.º 6 b) test overload of 20 %, d) two support systems of different design for equipment suspended
  over the public (the rest is revoked).
* [anexo] 93: two distinct entrances at least, one private to animals; maximum loads displayed; 20 % test overload;
  cage conditions as judgment inputs.
* [anexo] 95: arena diameter ≥ 38 m; trenches ≥ 2 m apart (reducible in redondéis with refuges); false trench
  height 1,30 m; fixed recintos: masonry ≥ 2 m, total ≥ 3 m.
* [anexo] 100: projection cabin ≥ 9 m² + 3 m² per extra projector, height ≥ 2,50 m; annexes ≥ 2 m².
* [anexo] 118: impermeable wall lining to ≥ 1,75 m; bullring communications (n.º 4).
* [anexo] 156: placement of power units of stage-lighting / special-effects systems by nominal power
  (> 100 kVA, ≤ 100 kVA, ≤ 40 kVA) and integration in the apparatus (circuits ≤ 25 kVA).
* [anexo] 261: coima frames 100 000$00–750 000$00 (singular) / 600 000$00–7 500 000$00 (colectiva) for the surviving
  infractions e), p), v).

## Modelling choices and readings
* Lengths in millimetres, areas in dm² (1 m² = 100 dm²), power in kVA, slopes in per-mille, money in escudos
  (the DB text is in escudos; no euro conversion is applied).
* Art. 4 n.º 2: "razão entre a sua área interior e o índice de ocupação ... arredondado para o inteiro superior" is
  read as `⌈area × density⌉`. For standing zones the text allows "3 pessoas por m² de área ou 5 pessoas por metro de
  frente": the basis is an input (`StandBasis`); the two bases give different numbers (`standing_bases_differ`).
* Art. 4 n.º 3 cap "uma pessoa por metro quadrado" is rounded up as in n.º 2. Then, for a polyvalent recinto in an
  inflatable, the n.º 5 floor and the n.º 3 cap coincide and the occupancy is pinned to `⌈area / 1 m²⌉` whatever the
  uses (`polyvalent_inflatable_pinned`). With a floor-rounded cap the two could clash by one person for non-integer
  areas; not a finding, it turns on rounding the text does not specify for n.º 3.
* Art. 4 n.º 5 is read on occupants: max over the classifiable uses, and at least 1 person/m² of the area.
* Art. 15 n.º 4 "períodos superiores a seis meses": end date strictly after `addMonths start 6`.
* Art. 55 b) `a > 0,4 b` is strict, so for `b ≥ 7,5 m` the 3 m floor no longer suffices (`headroom_cliff`).
* Art. 65: "em regra" — a slope outside 9–12 % and not stepped is allowed only with a justified exception input.
  Barriers "de cinco em cinco filas": one barrier per complete group of five rows (`rows / 5`).
* Art. 66: (a) is implied by (b) whenever each table occupies at least 2 m² (`tables_count_redundant_for_big_tables`);
  for smaller tables (a) is the binding limit. The DGESP determination (n.º 2) is a parameter.
* Art. 95 n.º 3: the reduced trench distance in redondéis with refuges has no number in the text: modelled as
  allowed below 2 m when the redondel has refuges. n.º 4 "deve ter a altura de 1,30 m" is read as exact.
* Art. 156: placement is an enumeration; the thresholds are nested (`small_systems_also_mid`).
* Art. 261: only e), p), v) survive; e) is defined as the negation of the art. 24 compliance predicate.
  Arts. 102, 119, 157, 180 and DL 315/95 are only referenced; they are not encoded.

## Findings
None.

## Left out
Judgment requirements ("resistência adequada", "condições satisfatórias", "compatíveis com o espectáculo") are
`Bool` inputs; art. 4 type classification (art. 3) is an input.
-/

namespace Law.Acts.DR_34_1995.P007

open Law

/-! ## Art. 4 — occupancy -/

/-- Ceiling division on naturals. -/
def cdiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Local types of art. 3 (classification is an input). -/
inductive LocalType | A1 | A2 | A3 | A4 | A5 | A6
  deriving DecidableEq, Repr

/-- Basis chosen for standing zones in art. 4 n.º 2 a). -/
inductive StandBasis | area | front
  deriving DecidableEq, Repr

/-- A zone of a local. Lengths in mm, areas in dm². -/
inductive Zone
  | seatsIndividual (seats : Nat)
  | benches (lengthMm : Nat)
  | standing (basis : StandBasis) (areaDm2 frontMm : Nat)
  deriving Repr

/-- Source: DR 34/1995 [anexo] art. 4 n.º 2 a) (vigor 1900-01-01). Occupants of a zone of a type A1/A3/A4/A5 local:
seats; 2 per metre of bench; 3 per m² or 5 per metre of front (standing), rounded up. -/
def zoneOccupants : Zone → Nat
  | .seatsIndividual n => n
  | .benches l => cdiv (2 * l) 1000
  | .standing .area a _ => cdiv (3 * a) 100
  | .standing .front _ f => cdiv (5 * f) 1000

/-- Source: DR 34/1995 [anexo] art. 4 n.º 2 b) (vigor 1900-01-01). Type A2: 4 persons per 3 m² of the total area
minus scenic spaces and fixed furniture (tables, benches, chairs and armchairs are not deducted), rounded up. -/
def occupantsA2 (totalDm2 scenicDm2 fixedFurnitureDm2 : Nat) : Nat :=
  cdiv (4 * (totalDm2 - scenicDm2 - fixedFurnitureDm2)) 300

/-- Source: DR 34/1995 [anexo] art. 4 n.º 2 c) (vigor 1900-01-01). Type A6: 4 persons per m² of the area reserved
to the temporary stay of the public, rounded up. -/
def occupantsA6 (stayDm2 : Nat) : Nat := cdiv (4 * stayDm2) 100

/-- Input data of a local, by type family. -/
inductive LocalData
  | zoned (zones : List Zone)                       -- A1, A3, A4, A5
  | a2 (totalDm2 scenicDm2 fixedFurnitureDm2 : Nat)  -- A2
  | a6 (stayDm2 : Nat)                              -- A6

/-- Source: DR 34/1995 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Occupants of a local from its data. -/
def localOccupants : LocalData → Nat
  | .zoned zs => (zs.map zoneOccupants).foldl (· + ·) 0
  | .a2 t s f => occupantsA2 t s f
  | .a6 a => occupantsA6 a

/-- Source: DR 34/1995 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Cap for recintos in inflatable structures:
one person per m² (rounded up as in n.º 2). -/
def inflatableCap (areaDm2 : Nat) : Nat := cdiv areaDm2 100

/-- Source: DR 34/1995 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Occupancy after the inflatable cap. -/
def capped (inflatable : Bool) (areaDm2 occ : Nat) : Nat :=
  if inflatable then min occ (inflatableCap areaDm2) else occ

/-- A local and whether it can be occupied simultaneously with the others. -/
structure Local where
  occupants : Nat
  simultaneous : Bool

/-- Source: DR 34/1995 [anexo] art. 4 n.º 4 (vigor 1900-01-01). Occupancy of the recinto: sum over the type-A locals
that can be occupied simultaneously. -/
def recintoOccupancy (ls : List Local) : Nat :=
  ((ls.filter (·.simultaneous)).map (·.occupants)).foldl (· + ·) 0

/-- Source: DR 34/1995 [anexo] art. 4 n.º 5 (vigor 1900-01-01). Polyvalent recinto: the worst classifiable use,
with a minimum of one person per m². -/
def polyvalentOccupancy (areaDm2 : Nat) (uses : List Nat) : Nat :=
  max (uses.foldl max 0) (cdiv areaDm2 100)

/-- The two standing bases of n.º 2 a) give different results (1 m² with 1 m of front: 3 vs 5). -/
theorem standing_bases_differ :
    zoneOccupants (.standing .area 100 1000) = 3 ∧ zoneOccupants (.standing .front 100 1000) = 5 := by decide

/-- In an inflatable, the cap never exceeds the n.º 5 polyvalent floor, so a polyvalent inflatable recinto is pinned
to exactly one person per m² (rounded up), whatever its uses. -/
theorem polyvalent_inflatable_pinned (a : Nat) (uses : List Nat) :
    capped true a (polyvalentOccupancy a uses) = inflatableCap a := by
  simp only [capped, polyvalentOccupancy, inflatableCap, if_true]
  omega

/-- Type A6 at 4/m² is always cut by the inflatable cap once the area is at least 1 m². -/
theorem a6_inflatable_binds (a : Nat) (h : 100 ≤ a) :
    capped true a (occupantsA6 a) = inflatableCap a := by
  simp only [capped, occupantsA6, inflatableCap, cdiv, if_true]
  omega

/-! ## Art. 15 — structural resistance -/

/-- Source: DR 34/1995 [anexo] art. 15 n.º 4 (vigor 1900-01-01). Stay on the same site for more than six months. -/
def longStay (start finish : Date) : Bool := decide (Law.Prazos.addMonths start 6 < finish)

/-- Source: DR 34/1995 [anexo] art. 15 n.os 1–4 (vigor 1900-01-01). Structural compliance: stability, weather actions
for improvised/itinerant recintos, evacuation volume of tents (judgment inputs), and steel cables anchored in concrete
(or proven equivalent) for improvised/itinerant recintos staying more than six months. -/
def structuralOk (stable improvisedOrItinerant weatherConsidered tent evacVolumeKept : Bool)
    (start finish : Date) (steelCables anchoredConcreteOrEquivalent : Bool) : Bool :=
  stable && (!improvisedOrItinerant || weatherConsidered) && (!tent || evacVolumeKept) &&
  (!(improvisedOrItinerant && longStay start finish) || (steelCables && anchoredConcreteOrEquivalent))

/-- Exactly six months is not "superior a seis meses". -/
example : longStay ⟨2024, 1, 15⟩ ⟨2024, 7, 15⟩ = false ∧ longStay ⟨2024, 1, 15⟩ ⟨2024, 7, 16⟩ = true := by decide

/-! ## Art. 24 — projection screens -/

/-- Source: DR 34/1995 [anexo] art. 24 n.º 2 (vigor 2009-01-01). `D ≥ 1,07 H + 1,30` (mm), as `100 D ≥ 107 H + 130000`. -/
def screenDistanceOk (dMm hMm : Nat) : Bool := 107 * hMm + 130000 ≤ 100 * dMm

/-- Source: DR 34/1995 [anexo] art. 24 n.os 1, 2, 4 (vigor 2009-01-01). Screen perpendicular to the mid longitudinal
plane, angle normal/beam ≤ 30º, minimum distance; applies indoors and (n.º 4) outdoors, in tents and inflatables. -/
def screenOk (perpendicular : Bool) (angleDeg dMm hMm : Nat) : Bool :=
  perpendicular && decide (angleDeg ≤ 30) && screenDistanceOk dMm hMm

/-- The minimum distance is increasing in the image height. -/
theorem screen_distance_mono (d h h' : Nat) (hh : h' ≤ h) :
    screenDistanceOk d h = true → screenDistanceOk d h' = true := by
  simp only [screenDistanceOk, decide_eq_true_eq]; omega

/-! ## Art. 55 — balconies and galleries -/

/-- Source: DR 34/1995 [anexo] art. 55 a), b) (vigor 1900-01-01). Balconies ≤ 50 % of the hall area; headroom
`a ≥ 3 m` and `a > 0,4 b` (mm). -/
def balconyOk (balconyDm2 hallDm2 aMm bMm : Nat) : Bool :=
  decide (2 * balconyDm2 ≤ hallDm2) && decide (3000 ≤ aMm) && decide (4 * bMm < 10 * aMm)

/-- Cliff: the 3 m minimum headroom satisfies `a > 0,4 b` exactly when the overhang is below 7,5 m. -/
theorem headroom_cliff (b : Nat) : balconyOk 0 0 3000 b = true ↔ b < 7500 := by
  simp only [balconyOk, Bool.and_eq_true, decide_eq_true_eq]; omega

/-! ## Art. 65 — standing places -/

/-- Source: DR 34/1995 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Step dimensions: riser 200–250 mm, tread ≥ 350 mm
(one row) or ≥ 850 mm (two rows). -/
def stepOk (twoRows : Bool) (riserMm treadMm : Nat) : Bool :=
  decide (200 ≤ riserMm) && decide (riserMm ≤ 250) && decide ((if twoRows then 850 else 350) ≤ treadMm)

/-- Source: DR 34/1995 [anexo] art. 65 n.º 3 (vigor 1900-01-01). Barriers (1,7 kN/m) required for stepped places:
one every five rows. -/
def barriersRequired (rows : Nat) : Nat := rows / 5

/-- Source: DR 34/1995 [anexo] art. 65 n.º 3 (vigor 1900-01-01). Barrier design load, N/m. -/
def barrierLoadNPerM : Nat := 1700

/-- Source: DR 34/1995 [anexo] art. 65 n.os 1–3 (vigor 1900-01-01). Standing places: ramp at 9–12 % as a rule
(other gentle slopes only by justified exception); steeper → steps with conforming dimensions and the required
barriers resisting 1,7 kN/m. -/
def standingOk (slopePermille : Nat) (exception twoRows : Bool) (riserMm treadMm rows barriers barrierNPerM : Nat) :
    Bool :=
  if 120 < slopePermille then
    stepOk twoRows riserMm treadMm && decide (barriersRequired rows ≤ barriers) &&
      decide (barrierLoadNPerM ≤ barrierNPerM)
  else decide (90 ≤ slopePermille) || exception

/-! ## Art. 66 — places served by tables -/

/-- Source: DR 34/1995 [anexo] art. 66 n.º 1 a), b) (vigor 1900-01-01). Number of tables ≤ area (m²) / 4; total table
area ≤ half the available area (dm²). -/
def tablesOk (tables zoneDm2 tableAreaDm2 availableDm2 : Nat) : Bool :=
  decide (400 * tables ≤ zoneDm2) && decide (2 * tableAreaDm2 ≤ availableDm2)

/-- Source: DR 34/1995 [anexo] art. 66 n.º 2 (vigor 1900-01-01). Outdoor theatres/cinemas: chairs per zone ≤ 3 × tables
(numbers and layout otherwise set by the DGESP). -/
def outdoorChairsOk (dgespApproved : Bool) (chairs tables : Nat) : Bool :=
  dgespApproved && decide (chairs ≤ 3 * tables)

/-- If every table occupies at least 2 m² and the zone equals the available area, (b) implies (a). -/
theorem tables_count_redundant_for_big_tables (n zone tArea : Nat) (hbig : 200 * n ≤ tArea)
    (hb : 2 * tArea ≤ zone) : 400 * n ≤ zone := by omega

/-- With small tables (0,5 m² each) (b) holds but (a) fails: (a) is the binding limit. -/
example : tablesOk 10 2000 500 2000 = false ∧ 2 * 500 ≤ 2000 := by decide

/-! ## Art. 91 — stage equipment -/

/-- Source: DR 34/1995 [anexo] art. 91 n.º 6 b) (vigor 2009-01-01). Test load: rated load plus 20 %. -/
def stageTestLoad (rated : Nat) : Nat := rated * 120 / 100

/-- Source: DR 34/1995 [anexo] art. 91 n.º 6 b), d) (vigor 2009-01-01). Equipment not easily overturned and tested
with 20 % overload; equipment suspended over the public held by two systems of different design whose movement does
not compromise evacuation or access to intervention means. -/
def stageEquipmentOk (stable : Bool) (rated tested : Nat) (suspendedOverPublic : Bool) (systems : Nat)
    (differentDesigns evacuationUnaffected : Bool) : Bool :=
  stable && decide (stageTestLoad rated ≤ tested) &&
  (!suspendedOverPublic || (decide (2 ≤ systems) && differentDesigns && evacuationUnaffected))

/-! ## Art. 93 — circus rings -/

/-- Source: DR 34/1995 [anexo] art. 93 n.os 2–5 (vigor 1900-01-01). At least two distinct entrances, one private to
animals; maximum loads displayed; supports tested at +20 %; cage conditions (judgment inputs). -/
def circusOk (entrances : Nat) (animalPrivate loadsDisplayed : Bool) (rated tested : Nat)
    (cageMaterials cageAntechamber cageRoof : Bool) : Bool :=
  decide (2 ≤ entrances) && animalPrivate && loadsDisplayed && decide (stageTestLoad rated ≤ tested) &&
  cageMaterials && cageAntechamber && cageRoof

/-! ## Art. 95 — arenas -/

/-- Source: DR 34/1995 [anexo] art. 95 n.os 1, 3, 4, 5 (vigor 1900-01-01). Circular arena of diameter ≥ 38 m
(also redondéis for horseback); trenches ≥ 2 m apart unless a redondel with refuges; false trench 1,30 m high; fixed
recintos: masonry ≥ 2 m and total barrier ≥ 3 m. -/
def arenaOk (circular : Bool) (diameterMm trenchGapMm : Nat) (redondelWithRefuges : Bool)
    (falseTrenchMm : Nat) (fixed : Bool) (masonryMm totalMm : Nat) : Bool :=
  circular && decide (38000 ≤ diameterMm) && (decide (2000 ≤ trenchGapMm) || redondelWithRefuges) &&
  decide (falseTrenchMm = 1300) && (!fixed || (decide (2000 ≤ masonryMm) && decide (3000 ≤ totalMm)))

/-! ## Art. 100 — projection cabins -/

/-- Source: DR 34/1995 [anexo] art. 100 n.os 1, 2 (vigor 1900-01-01). Minimum cabin area: 9 m² + 3 m² per projector
beyond the first (dm²). -/
def cabinMinArea (projectors : Nat) : Nat := 900 + 300 * (projectors - 1)

/-- Source: DR 34/1995 [anexo] art. 100 n.os 1–3 (vigor 1900-01-01). Cabin area and height ≥ 2,50 m; annexes ≥ 2 m². -/
def cabinOk (projectors areaDm2 heightMm annexDm2 : Nat) : Bool :=
  decide (cabinMinArea projectors ≤ areaDm2) && decide (2500 ≤ heightMm) && decide (200 ≤ annexDm2)

theorem cabin_area_mono (p q : Nat) (h : p ≤ q) : cabinMinArea p ≤ cabinMinArea q := by
  simp only [cabinMinArea]; omega

/-! ## Art. 118 — animal quarters -/

/-- Source: DR 34/1995 [anexo] art. 118 n.os 1–4 (vigor 1900-01-01). Clean and sanitary, impermeable sloped floors,
impermeable wall lining up to ≥ 1,75 m; in bullrings, stables and touris open onto the arena, currais onto the touris,
single-file exit devices. -/
def animalQuartersOk (sanitary floorOk : Bool) (liningMm : Nat) (bullring stablesToArena corralsToTouris
    singleExit : Bool) : Bool :=
  sanitary && floorOk && decide (1750 ≤ liningMm) &&
  (!bullring || (stablesToArena && corralsToTouris && singleExit))

/-! ## Art. 156 — special-effects equipment -/

/-- Where the power units are placed. -/
inductive Placement
  | separateArt119            -- separated from the consoles, in the art. 119 rooms
  | cabinetStage              -- integrated with console in an M0 cabinet in the stage box, ≥ 1 m from combustibles
  | projectionCabin           -- in the projection cabin under art. 102
  | inApparatus               -- integrated in the apparatus (n.º 3)
  deriving DecidableEq, Repr

/-- Source: DR 34/1995 [anexo] art. 156 n.os 1–3 (vigor 1900-01-01). Allowed placement by nominal power (kVA):
> 100 kVA requires separation in the art. 119 rooms; ≤ 100 kVA allows an M0 cabinet in the stage box ≥ 1 m from
combustibles; ≤ 40 kVA also the projection cabin; integration in the apparatus if every circuit is protected,
≤ 25 kVA, and heat dissipation is ensured. -/
def placementAllowed (powerKva : Nat) (p : Placement) (m0 : Bool) (clearanceMm : Nat)
    (circuitsProtected : Bool) (maxCircuitKva : Nat) (heatOk : Bool) : Bool :=
  match p with
  | .separateArt119 => true
  | .cabinetStage => decide (powerKva ≤ 100) && m0 && decide (1000 ≤ clearanceMm)
  | .projectionCabin => decide (powerKva ≤ 40)
  | .inApparatus => circuitsProtected && decide (maxCircuitKva ≤ 25) && heatOk

/-- Systems allowed in the projection cabin are also below the cabinet threshold. -/
theorem small_systems_also_mid (k : Nat) (h : placementAllowed k .projectionCabin false 0 false 0 false = true) :
    k ≤ 100 := by
  simp only [placementAllowed, decide_eq_true_eq] at h; omega

/-! ## Art. 261 — contra-ordenações -/

/-- Surviving infractions of art. 261. -/
inductive Infraction
  | e_screens       -- telas de projecção contra o art. 24
  | p_nitrate       -- filmes em nitrato de celulose contra o art. 157
  | v_ducts         -- produtos injectados nas condutas contra o art. 180
  deriving DecidableEq, Repr

/-- Source: DR 34/1995 [anexo] art. 261 (vigor 2009-01-01). Coima frame in escudos: 100 000–750 000 (singular),
600 000–7 500 000 (colectiva); the same for every surviving infraction. -/
def coimaFrame (_i : Infraction) (colectiva : Bool) : Nat × Nat :=
  if colectiva then (600000, 7500000) else (100000, 750000)

/-- Source: DR 34/1995 [anexo] art. 261 e) (vigor 2009-01-01). Screen infraction: use of screens not complying
with art. 24. -/
def screenInfraction (perpendicular : Bool) (angleDeg dMm hMm : Nat) : Bool :=
  !screenOk perpendicular angleDeg dMm hMm

/-- The two frames overlap: 600 000$00–750 000$00 is within both. -/
theorem frames_overlap (i : Infraction) :
    (coimaFrame i true).1 ≤ (coimaFrame i false).2 ∧ (coimaFrame i false).1 < (coimaFrame i true).1 := by
  cases i <;> decide

/-- A screen at 31º is an infraction whatever the distance. -/
theorem steep_screen_infraction (d h : Nat) : screenInfraction true 31 d h = true := by
  simp [screenInfraction, screenOk]

end Law.Acts.DR_34_1995.P007
