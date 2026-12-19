import Law.Common

/-!
# DR 23/1995 (Regulamento Geral dos Sistemas Públicos e Prediais de Distribuição de Água e de Drenagem de Águas
# Residuais), decreto art. 2 and anexo arts. 7, 13, 17, 21, 22, 24–26, 35, 37, 40, 46, 49, 53, 68, 70, 71, 95,
# 102, 111, 117, 126, 130

## Articles formalized
* decreto 2: entry into force one year after publication (published 1995-08-23, per the DB header), and the
  municipalities' adaptation deadline equal to that date.
* 7: service pressure window 100–600 kPa at building fixtures; impact assessment when interconnecting.
* 13: minimum per-capita domestic consumption by population band.
* 17: assumed leakage never below 10 % of the volume entering the system.
* 21, 22: hydraulic sizing rules (velocity ceiling V = 0,127 D^0,4, 0,30 m/s floor or flushing devices, 600 kPa
  ceiling, 300 kPa daily swing, H = 100 + 40 n street pressure floor with case-by-case reduction) and the fire
  regime that lifts the velocity limits and the 100 kPa floor.
* 24, 25, 26: pipe layout (0,80 m from property limits, above sewers at ≥ 1 m or special protection), cover depth
  (≥ 0,80 m unless protected; exterior pipes only exceptionally and protected), trench width formulas.
* 35, 37: service-branch minimum diameter (20 mm / 45 mm) and no insertion in mains > 300 mm unless justified.
* 40, 46, 49, 53: valve placement (≤ 500 inhabitants per isolable area, ≤ 1000 m spacing, 3 / 2 valves at main
  crossings / junctions), air valves (D/8, min 20 mm), bottom drains (D/6, min 50 mm), irrigation hydrants.
* 68, 70, 71: reservoir size classes; capacity = regularisation + max(fire, failure), fire reserve by risk
  grade, failure-reserve duration window, 15-minute pressure tower, V ≥ K·Qmd; construction requirements.
* 95, 102, 111: building pipes (hot never below cold, ≥ 0,05 m apart, slight slope), mandatory valves
  (pressure reducer above 600 kPa), tightness test (max(1,5 × service, 900 kPa), ≥ 15 min without drop).
* 117: prohibited discharges into public sewers (temperature > 30 ºC decidable; other items are inputs).
* 126: default infiltration flows (small agglomerations; 0,5 / up to 4 m³/day per cm per km).
* 130: return periods (5 or 10; 1–2 or 20–25 in the stated situations; higher in topographic discontinuity).

## Units
Pressures in kPa, velocities in mm/s, diameters and lengths in mm unless named otherwise, volumes in m³ or litres
as named, slopes in milli-percent (1 % = 1000), temperatures in tenths of ºC, durations in minutes. All `Nat`.

## Modelling choices and readings
* 21 a): `V ≤ 0,127·D^0,4` with V in m/s is, for V in mm/s, `V ≤ 127·D^0,4`, i.e. exactly `V⁵ ≤ 127⁵·D²`.
* "em regra" (21 e), 26 n.º 1) and judgment facts ("casos devidamente justificados", "convenientemente
  protegidas", "condições técnico-económicas") are `Bool` inputs.
* 13 and 70 n.º 10: band boundaries overlap ("até 1000" / "de 1000 a 10000"; "entre 10000 e 100000" /
  "entre 1000 e 10000"). Two readings are encoded (boundary to the lower band / to the higher band); they differ
  exactly at 1000, 10000, 20000 (art. 13, `capita_readings_differ_iff`) and at 10000 (art. 70,
  `k_readings_differ_iff`). Since both are minima, the safe reading (comply with every band that covers you) is
  the higher one.
* 70 n.º 8: the failure reserve is the outflow over the assumed outage (location 1–2 h, + 30 min per km not
  accessible by vehicle, repair 4–6 h); the article does not fix the outflow rate, which is an input.
* 130: n.º 1 says which periods are "mais frequentemente utilizáveis"; encoded as the admissible set in each
  situation. "mais elevados" in n.º 2 is read as above the normal maximum of 10 years.

## Notes (not findings)
* 21 c) vs e): the street-level floor H = 100 + 40 n exceeds the 600 kPa ceiling from 13 floors
  (`street_floor_exceeds_cap_iff`). Not a finding: e) is stated "em regra" and "aproximadamente", and art. 109
  n.º 2 (read in this session) provides booster installations "quando esta for insuficiente".
* 126 n.º 4: a small agglomeration whose downstream collectors exceed 300 mm has no default value; n.º 4 is
  permissive ("pode considerar-se"), so this is a gap in a default, not in a rule.
* 95 n.º 1: 0,5 % is only "recomendável ... como valor orientativo"; only a positive slope is required.
* 111: for any service pressure within the 600 kPa ceiling the test pressure is the 900 kPa floor
  (`test_pressure_floor_binds`).

## Left out
Pure design guidance with no decidable condition: 7 n.º 2 (impact assessment is a Bool duty), 24 n.º 1, 70 n.ºs
2–5 (methods for the regularisation volume, an input here), 126 n.ºs 1–3.
-/

namespace Law.Acts.DR_23_1995.P019

open Law

/-! ## Decreto art. 2 — entry into force -/

/-- Source: DR 23/1995 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Publication date (DR n.º 194/1995, I-B). -/
def publication : Date := ⟨1995, 8, 23⟩

/-- Source: DR 23/1995 [decreto] art. 2 n.º 1 (vigor 1900-01-01). In force one year after publication. -/
def entryIntoForce : Date := ⟨publication.y + 1, publication.m, publication.d⟩

/-- Source: DR 23/1995 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Municipal regulations must be adapted by the
entry-into-force date. -/
def adaptationDeadline : Date := entryIntoForce

/-- Source: DR 23/1995 [decreto] art. 2 n.º 2 (vigor 1900-01-01). A municipal adaptation is timely iff made no
later than the deadline. -/
def adaptationTimely (adopted : Date) : Bool := decide (adopted ≤ adaptationDeadline)

theorem entryIntoForce_date : entryIntoForce = ⟨1996, 8, 23⟩ := rfl

/-! ## Art. 7 — design pressures -/

/-- Source: DR 23/1995 [anexo] art. 7 n.º 1 (vigor 1900-01-01). New systems: pressure at building fixtures between
100 kPa and 600 kPa. -/
def designPressureOk (kPa : Nat) : Bool := 100 ≤ kPa && kPa ≤ 600

/-- Source: DR 23/1995 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Interconnecting a new system with an existing one
requires a hydraulic (and possibly structural) impact assessment. -/
def impactAssessmentRequired (interconnects : Bool) : Bool := interconnects

/-! ## Art. 13 — minimum per-capita consumption (l/(hab·dia)) -/

/-- Source: DR 23/1995 [anexo] art. 13 (vigor 1900-01-01). Minimum capitação, boundary populations assigned to the
lower band ("até 1000"). -/
def capitaMinLower (pop : Nat) : Nat :=
  if pop ≤ 1000 then 80 else if pop ≤ 10000 then 100 else if pop ≤ 20000 then 125
  else if pop ≤ 50000 then 150 else 175

/-- Source: DR 23/1995 [anexo] art. 13 (vigor 1900-01-01). Minimum capitação, boundary populations assigned to the
higher band ("de 1000 a 10000"); 50000 belongs only to d) since e) is "acima de 50000". -/
def capitaMinUpper (pop : Nat) : Nat :=
  if pop < 1000 then 80 else if pop < 10000 then 100 else if pop < 20000 then 125
  else if pop ≤ 50000 then 150 else 175

/-- Source: DR 23/1995 [anexo] art. 13 (vigor 1900-01-01). Design capitação is compliant (safe reading: every band
covering the population). -/
def capitaOk (pop litres : Nat) : Bool := capitaMinUpper pop ≤ litres

theorem capita_readings_differ_iff (pop : Nat) :
    capitaMinLower pop ≠ capitaMinUpper pop ↔ pop = 1000 ∨ pop = 10000 ∨ pop = 20000 := by
  unfold capitaMinLower capitaMinUpper
  constructor
  · intro h; repeat' split at h <;> (try omega)
  · intro h; rcases h with h | h | h <;> subst h <;> decide

theorem capitaMinUpper_mono {p q : Nat} (h : p ≤ q) : capitaMinUpper p ≤ capitaMinUpper q := by
  unfold capitaMinUpper; repeat' split <;> (try omega)

/-! ## Art. 17 — leakage -/

/-- Source: DR 23/1995 [anexo] art. 17 (vigor 1900-01-01). Assumed leakage may never be below 10 % of the volume
entering the system. -/
def leakageAssumptionOk (inflow leakage : Nat) : Bool := inflow ≤ 10 * leakage

/-! ## Arts. 21, 22 — hydraulic sizing of the distribution network -/

/-- Source: DR 23/1995 [anexo] art. 21 n.º 1 a) (vigor 1900-01-01). V ≤ 0,127·D^0,4 (V m/s, D mm internal); with V
in mm/s this is exactly V⁵ ≤ 127⁵·D². -/
def velocityBelowCeiling (vMmS dMm : Nat) : Bool := vMmS ^ 5 ≤ 127 ^ 5 * dMm ^ 2

/-- Source: DR 23/1995 [anexo] art. 21 n.º 1 b) (vigor 1900-01-01). Start-year peak velocity ≥ 0,30 m/s, or
periodic flushing devices where that cannot be met. -/
def startVelocityOk (vMmS : Nat) (flushingDevices : Bool) : Bool := 300 ≤ vMmS || flushingDevices

/-- Source: DR 23/1995 [anexo] art. 21 n.º 1 e) (vigor 1900-01-01). Approximate street-level minimum pressure
H = 100 + 40 n (n floors above ground including the ground floor). -/
def streetMinPressure (floors : Nat) : Nat := 100 + 40 * floors

/-- Inputs at one node / service point. -/
structure NodeState where
  peakVelHorizon : Nat        -- mm/s, peak flow, design horizon
  peakVelStart : Nat          -- mm/s, peak flow, first year of operation
  diameter : Nat              -- mm, internal
  flushingDevices : Bool
  maxPressure : Nat           -- kPa, static or service, at ground level
  dailySwing : Nat            -- kPa, max - min over the day
  streetPressure : Nat        -- kPa, at peak flow, street level
  floors : Nat
  specialCaseReduced : Bool   -- "em casos especiais ... a definir, caso a caso"
  reducedMin : Nat            -- kPa, the case-by-case minimum
  deriving Repr

/-- Source: DR 23/1995 [anexo] art. 21 n.º 1 (vigor 1900-01-01). All sizing rules a)–e), normal operation.
Source: DR 23/1995 [anexo] art. 22 (vigor 1900-01-01). In fire situations, no velocity limits and pressures below
100 kPa are admitted (the 600 kPa ceiling and daily swing still apply). -/
def nodeOk (s : NodeState) (fire : Bool) : Bool :=
  let minP := if s.specialCaseReduced then s.reducedMin else streetMinPressure s.floors
  (fire || (velocityBelowCeiling s.peakVelHorizon s.diameter && startVelocityOk s.peakVelStart s.flushingDevices))
  && s.maxPressure ≤ 600
  && s.dailySwing ≤ 300
  && (fire || minP ≤ s.streetPressure)

theorem velocityCeiling_mono {v d d' : Nat} (hd : d ≤ d') (h : velocityBelowCeiling v d = true) :
    velocityBelowCeiling v d' = true := by
  unfold velocityBelowCeiling at *
  simp only [decide_eq_true_eq] at *
  exact Nat.le_trans h (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left hd 2))

/-- For D = 100 mm the ceiling is ≈ 0,801 m/s. -/
theorem velocityCeiling_100mm :
    velocityBelowCeiling 801 100 = true ∧ velocityBelowCeiling 802 100 = false := by decide

/-- The H = 100 + 40 n street floor exceeds the 600 kPa ceiling exactly from 13 floors (see header note). -/
theorem street_floor_exceeds_cap_iff (n : Nat) : 600 < streetMinPressure n ↔ 13 ≤ n := by
  unfold streetMinPressure; omega

/-- Fire mode only relaxes: a node compliant in normal operation is compliant in fire. -/
theorem fire_relaxes (s : NodeState) (h : nodeOk s false = true) : nodeOk s true = true := by
  unfold nodeOk at *
  simp only [Bool.false_or, Bool.true_or, Bool.true_and, Bool.and_true, Bool.and_eq_true] at *
  exact ⟨h.1.1.2, h.1.2⟩

/-! ## Arts. 24, 25, 26 — layout, depth, trenches -/

/-- Pipe layout inputs. -/
structure Layout where
  bothSides : Bool
  techEconOneSide : Bool      -- "quando as condições técnico-económicas o aconselhem"
  distPropertyMm : Nat
  aboveSewer : Bool
  distSewerMm : Nat
  specialProtection : Bool
  deriving Repr

/-- Source: DR 23/1995 [anexo] art. 24 n.ºs 2–3 (vigor 1900-01-01). Both sides unless one side is advised; never
closer than 0,80 m to property limits; above sewers at ≥ 1 m, or special protections if impossible. -/
def layoutOk (l : Layout) : Bool :=
  (l.bothSides || l.techEconOneSide) && 800 ≤ l.distPropertyMm
  && ((l.aboveSewer && 1000 ≤ l.distSewerMm) || l.specialProtection)

/-- Source: DR 23/1995 [anexo] art. 25 (vigor 1900-01-01). Cover depth ≥ 0,80 m unless suitably protected;
exterior pipes only in exceptional situations and protected mechanically, thermally and sanitarily. -/
def depthOk (exterior : Bool) (coverMm : Nat) (protectedPipe exceptional : Bool) : Bool :=
  if exterior then exceptional && protectedPipe else 800 ≤ coverMm || protectedPipe

/-- Source: DR 23/1995 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Minimum trench width (mm) for depths up to 3 m:
De + 0,50 m for De ≤ 0,50 m, De + 0,70 m above. -/
def trenchMinWidth (deMm : Nat) : Nat := if deMm ≤ 500 then deMm + 500 else deMm + 700

/-- Source: DR 23/1995 [anexo] art. 26 (vigor 1900-01-01). Up to 3 m the formula applies "em regra" (deviation is a
Bool input); deeper, the width may have to be increased by a judgment-based extra, given as input. -/
def trenchOk (widthMm deMm depthMm : Nat) (justifiedDeviation : Bool) (extraIfDeep : Nat) : Bool :=
  if depthMm ≤ 3000 then justifiedDeviation || trenchMinWidth deMm ≤ widthMm
  else trenchMinWidth deMm + extraIfDeep ≤ widthMm

/-- Cliff: one millimetre more of external diameter past 0,50 m adds 0,201 m to the minimum width. -/
theorem trench_cliff : trenchMinWidth 501 = trenchMinWidth 500 + 201 := by decide

/-! ## Arts. 35, 37 — service branches -/

/-- Source: DR 23/1995 [anexo] art. 35 (vigor 1900-01-01). Minimum nominal diameter of a service branch: 20 mm;
45 mm when it must also serve fire-fighting without a regularisation reservoir. -/
def branchMinDiameter (fireWithoutReservoir : Bool) : Nat := if fireWithoutReservoir then 45 else 20

/-- Source: DR 23/1995 [anexo] art. 37 n.º 2 (vigor 1900-01-01). Insertion of a branch not allowed in mains above
300 mm, except in duly justified cases. -/
def insertionAllowed (mainDiameterMm : Nat) (justified : Bool) : Bool := mainDiameterMm ≤ 300 || justified

/-- Source: DR 23/1995 [anexo] art. 37 n.º 1 (vigor 1900-01-01). The insertion must include a sectioning valve. -/
def insertionOk (mainDiameterMm : Nat) (justified hasValve : Bool) : Bool :=
  insertionAllowed mainDiameterMm justified && hasValve

/-! ## Arts. 40, 46, 49, 53 — valves, air valves, drains, hydrants -/

/-- Source: DR 23/1995 [anexo] art. 40 n.º 2 c)–f) (vigor 1900-01-01). Isolable areas ≤ 500 inhabitants; spacing
≤ 1000 m along mains without service; 3 valves at main crossings, 2 at main junctions. -/
def valvePlacementOk (maxAreaInhabitants maxSpacingNoServiceM : Nat)
    (valvesPerMainCrossing valvesPerMainJunction : Nat) : Bool :=
  maxAreaInhabitants ≤ 500 && maxSpacingNoServiceM ≤ 1000
  && valvesPerMainCrossing == 3 && valvesPerMainJunction == 2

/-- Source: DR 23/1995 [anexo] art. 46 n.º 1 (vigor 1900-01-01). Air valves at high points, and on mains longer
than 1000 m without service along their length. -/
def airValveRequired (highPoint : Bool) (lengthM : Nat) (noServiceAlong : Bool) : Bool :=
  highPoint || (1000 < lengthM && noServiceAlong)

/-- Source: DR 23/1995 [anexo] art. 46 n.º 3 (vigor 1900-01-01). Air-valve diameter ≥ 1/8 of the main, minimum
20 mm. -/
def airValveDiameterOk (d mainD : Nat) : Bool := mainD ≤ 8 * d && 20 ≤ d

/-- Source: DR 23/1995 [anexo] art. 49 (vigor 1900-01-01). Bottom-drain diameter ≥ 1/6 of the main, minimum 50 mm. -/
def drainDiameterOk (d mainD : Nat) : Bool := mainD ≤ 6 * d && 50 ≤ d

/-- The 20 mm air-valve floor is the binding one exactly for mains up to 160 mm. -/
theorem airValve_floor_binds (mainD : Nat) : airValveDiameterOk 20 mainD = true ↔ mainD ≤ 160 := by
  unfold airValveDiameterOk; simp

/-- The 50 mm drain floor is the binding one exactly for mains up to 300 mm. -/
theorem drain_floor_binds (mainD : Nat) : drainDiameterOk 50 mainD = true ↔ mainD ≤ 300 := by
  unfold drainDiameterOk; simp

/-- Source: DR 23/1995 [anexo] art. 53 n.ºs 2–3 (vigor 1900-01-01). Irrigation/washing hydrants, when needed, at
most 50 m apart; nominal diameter (and feeder) ≥ 20 mm. -/
def hydrantsOk (spacingM diameterMm : Nat) : Bool := spacingM ≤ 50 && 20 ≤ diameterMm

/-! ## Arts. 68, 70, 71 — reservoirs -/

inductive ReservoirSize | small | medium | large
  deriving DecidableEq, Repr

/-- Source: DR 23/1995 [anexo] art. 68 c) (vigor 1900-01-01). Small < 500 m³, medium 500–5000 m³, large > 5000 m³. -/
def reservoirSize (m3 : Nat) : ReservoirSize :=
  if m3 < 500 then .small else if m3 ≤ 5000 then .medium else .large

/-- Source: DR 23/1995 [anexo] art. 70 n.º 7 (vigor 1900-01-01). Minimum fire reserve (m³) by risk grade; grade 5
is defined case by case (`none`). -/
def fireReserveMin : Nat → Option Nat
  | 1 => some 75
  | 2 => some 125
  | 3 => some 200
  | 4 => some 300
  | _ => none

/-- Source: DR 23/1995 [anexo] art. 70 n.º 8 (vigor 1900-01-01). Outage window in minutes: location 60–120 min
(+30 min per km not accessible by motor vehicle) plus repair 240–360 min. Returns (min, max). -/
def failureOutageMinutes (kmInaccessible : Nat) : Nat × Nat :=
  (60 + 30 * kmInaccessible + 240, 120 + 30 * kmInaccessible + 360)

/-- Source: DR 23/1995 [anexo] art. 70 n.º 8 (vigor 1900-01-01). Failure reserve (litres) = outflow (l/min) in the
most unfavourable period over the assumed outage (`upper` picks the 2 h + 6 h end). -/
def failureReserve (outflowLMin kmInaccessible : Nat) (upper : Bool) : Nat :=
  let w := failureOutageMinutes kmInaccessible
  outflowLMin * (if upper then w.2 else w.1)

/-- Source: DR 23/1995 [anexo] art. 70 n.ºs 1, 6 (vigor 1900-01-01). Capacity = regularisation + emergency, emergency
being the larger of the fire and failure needs (same unit). -/
def requiredCapacity (regularisation fire failure : Nat) : Nat := regularisation + max fire failure

/-- Source: DR 23/1995 [anexo] art. 70 n.º 9 (vigor 1900-01-01). Pressure tower: at least the volume consumed in 15
minutes at peak flow (litres, peak in l/s). -/
def towerCapacityOk (litres peakLS : Nat) : Bool := 15 * 60 * peakLS ≤ litres

/-- Source: DR 23/1995 [anexo] art. 70 n.º 10 (vigor 1900-01-01). Coefficient K (hundredths), boundary 10000 to the
lower band ("entre 10000 e 100000"). -/
def kLower (pop : Nat) (riskZone : Bool) : Nat :=
  if riskZone || pop < 1000 then 200 else if pop < 10000 then 150 else if pop ≤ 100000 then 125 else 100

/-- Source: DR 23/1995 [anexo] art. 70 n.º 10 (vigor 1900-01-01). Coefficient K (hundredths), boundary 10000 to the
higher band ("entre 1000 e 10000"). -/
def kUpper (pop : Nat) (riskZone : Bool) : Nat :=
  if riskZone || pop < 1000 then 200 else if pop ≤ 10000 then 150 else if pop ≤ 100000 then 125 else 100

/-- Source: DR 23/1995 [anexo] art. 70 n.º 10 (vigor 1900-01-01). V ≥ K·Qmd (m³), safe reading. -/
def storageOk (vM3 qmdM3 pop : Nat) (riskZone : Bool) : Bool := kUpper pop riskZone * qmdM3 ≤ 100 * vM3

theorem k_readings_differ_iff (pop : Nat) (r : Bool) :
    kLower pop r ≠ kUpper pop r ↔ (r = false ∧ pop = 10000) := by
  unfold kLower kUpper
  cases r
  · constructor
    · intro h; exact ⟨by simp, by repeat' split at h <;> (try omega)⟩
    · rintro ⟨-, rfl⟩; decide
  · simp

/-- Emergency reserve is never below the fire reserve. -/
theorem capacity_covers_fire (reg fire fail : Nat) : reg + fire ≤ requiredCapacity reg fire fail := by
  unfold requiredCapacity; omega

/-- Reservoir construction inputs. -/
structure Reservoir where
  floorSlope : Nat            -- milli-percent
  cells : Nat
  buriedOrSemi : Bool
  bypass : Bool
  cellsFullyEquipped : Bool   -- 71 n.º 4 a)–f) for every cell
  deriving Repr

/-- Source: DR 23/1995 [anexo] art. 71 (vigor 1900-01-01). Floor slope ≥ 1 %; by-pass unless more than one cell;
buried / semi-buried ones with at least two cells; each cell with the n.º 4 minimum equipment. -/
def reservoirOk (r : Reservoir) : Bool :=
  1000 ≤ r.floorSlope && (1 < r.cells || r.bypass)
  && (!r.buriedOrSemi || 2 ≤ r.cells) && r.cellsFullyEquipped

/-- A buried or semi-buried reservoir that meets n.º 3 never needs a by-pass. -/
theorem buried_no_bypass (r : Reservoir) (hb : r.buriedOrSemi = true) (hc : 2 ≤ r.cells)
    (hs : 1000 ≤ r.floorSlope) (he : r.cellsFullyEquipped = true) :
    reservoirOk { r with bypass := false } = true := by
  simp [reservoirOk, hb, he]; omega

/-! ## Arts. 95, 102, 111 — building installations -/

/-- Source: DR 23/1995 [anexo] art. 95 n.ºs 1, 3, 4 (vigor 1900-01-01). Horizontal runs with a slight (positive)
slope; hot-water pipes never below cold; at least 0,05 m between them. -/
def buildingPipesOk (horizontalSlope : Nat) (hotBelowCold : Bool) (distMm : Nat) : Bool :=
  0 < horizontalSlope && !hotBelowCold && 50 ≤ distMm

/-- Source: DR 23/1995 [anexo] art. 95 n.º 1 (vigor 1900-01-01). Recommended orientative slope 0,5 % (milli-percent). -/
def recommendedSlope : Nat := 500

/-- Source: DR 23/1995 [anexo] art. 102 d) (vigor 1900-01-01). Pressure reducer mandatory on the inlet branch when
pressure exceeds 600 kPa and/or the equipment requires it. -/
def pressureReducerRequired (kPa : Nat) (equipmentNeeds : Bool) : Bool := 600 < kPa || equipmentNeeds

/-- Source: DR 23/1995 [anexo] art. 102 a)–c) (vigor 1900-01-01). Sectioning valve at the listed points; check valve
upstream of hot-water storage heaters and at the start of non-food/non-sanitary networks; safety valve on
storage-heater feeds. Returns (sectioning, check, safety). -/
def otherValvesRequired (listedPoint storageHeater nonPotableNetworkStart : Bool) : Bool × Bool × Bool :=
  (listedPoint, storageHeater || nonPotableNetworkStart, storageHeater)

/-- Source: DR 23/1995 [anexo] art. 111 n.º 2 b) (vigor 1900-01-01). Test pressure, in half-kPa: 1,5 × the maximum
service pressure, minimum 900 kPa. -/
def testPressureHalfKPa (maxServiceKPa : Nat) : Nat := max (3 * maxServiceKPa) 1800

/-- Source: DR 23/1995 [anexo] art. 111 n.º 2 b)–c) (vigor 1900-01-01). The test passes if run at the required
pressure and the gauge shows no drop for at least 15 minutes. -/
def tightnessTestOk (testKPa maxServiceKPa minutesNoDrop : Nat) : Bool :=
  2 * testKPa == testPressureHalfKPa maxServiceKPa && 15 ≤ minutesNoDrop

/-- Within the 600 kPa ceiling (arts. 21 c), 102 d)) the 900 kPa floor always binds. -/
theorem test_pressure_floor_binds (s : Nat) (h : s ≤ 600) : testPressureHalfKPa s = 1800 := by
  unfold testPressureHalfKPa; omega

/-! ## Art. 117 — prohibited discharges -/

/-- Discharge characteristics; items left to judgment or to the competent entities are inputs. -/
structure Discharge where
  explosiveOrFlammable : Bool
  radioactiveUnacceptable : Bool
  labHospitalHighRisk : Bool
  rubbleSandAsh : Bool
  tempTenthsC : Nat
  septicSludgeOrTrapGrease : Bool
  obstructingSubstances : Bool
  industrialListedSubstances : Bool   -- h), any of its five indents
  deriving Repr

/-- Source: DR 23/1995 [anexo] art. 117 (vigor 1900-01-01). Discharge into public sewers is prohibited (without
prejudice to special legislation) if any item a)–h) holds; e) is effluent above 30 ºC. -/
def dischargeProhibited (d : Discharge) : Bool :=
  d.explosiveOrFlammable || d.radioactiveUnacceptable || d.labHospitalHighRisk || d.rubbleSandAsh
  || 300 < d.tempTenthsC || d.septicSludgeOrTrapGrease || d.obstructingSubstances
  || d.industrialListedSubstances

/-! ## Art. 126 — infiltration -/

/-- Source: DR 23/1995 [anexo] art. 126 n.º 4 b) (vigor 1900-01-01). Default infiltration (ml/day) for medium and
large agglomerations: 0,5 m³/day per cm of diameter per km for recent/new collectors (= 500 ml/day per cm·m), up
to 4 m³/day per cm·km for poorly built/kept ones. Returns (new-collector value, poor-collector ceiling). -/
def infiltrationProportional (diamCm lengthM : Nat) : Nat × Nat :=
  (500 * diamCm * lengthM, 4000 * diamCm * lengthM)

/-- Source: DR 23/1995 [anexo] art. 126 n.º 4 a) (vigor 1900-01-01). Small agglomerations with downstream collectors
up to 300 mm: infiltration equal to the mean annual flow. `none` where n.º 4 a) gives no default. -/
def infiltrationSmall (meanAnnualFlow downstreamMm : Nat) : Option Nat :=
  if downstreamMm ≤ 300 then some meanAnnualFlow else none

/-- Source: DR 23/1995 [anexo] art. 126 n.º 4 c) (vigor 1900-01-01). Lower values allowed when better tightness is
assured; otherwise the default applies (no local data). -/
def infiltrationValueOk (value default_ : Nat) (betterTightness : Bool) : Bool :=
  value == default_ || (betterTightness && value < default_)

theorem infiltration_poor_is_8x (c m : Nat) :
    (infiltrationProportional c m).2 = 8 * (infiltrationProportional c m).1 := by
  show 4000 * c * m = 8 * (500 * c * m)
  rw [Nat.mul_assoc, Nat.mul_assoc 500, ← Nat.mul_assoc 8]

/-! ## Art. 130 — return periods -/

/-- Source: DR 23/1995 [anexo] art. 130 (vigor 1900-01-01). Admissible return period (years): 5 or 10; also 1 or 2
for studied very flat, highly permeable basins; also 20 or 25 for large, dense, steep basins; above 10 in
topographic discontinuity with difficult surface runoff. -/
def returnPeriodOk (years : Nat) (flatPermeableStudied largeDenseSteep topoDiscontinuity : Bool) : Bool :=
  years == 5 || years == 10
  || (flatPermeableStudied && (years == 1 || years == 2))
  || (largeDenseSteep && (years == 20 || years == 25))
  || (topoDiscontinuity && 10 < years)

end Law.Acts.DR_23_1995.P019
