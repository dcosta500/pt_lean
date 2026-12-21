import Law.Common

/-!
# DR 90/1984 — safety of low-voltage distribution networks (annexed regulation), batch 025

## Articles formalized
* [decreto] art. 6 (entry into force 60 days after publication on 1984-12-26; art. 162 for existing networks at the
  latest 3 years later; annual inspection quotas 1/5 aerial, 1/10 underground).
* [anexo] art. 3 (installation classes; low / high voltage thresholds; "terras distintas" 5 % test; influence zone),
  art. 9 n.º 4 (±8 % voltage variation; comments 2-3 as non-binding guidance), art. 17 (conductor types),
  art. 18 n.º 2-3 (parallel conductors, 240 daN for telecom lines), art. 21 (4 kV insulators),
  art. 27 (burial depth h = H/10 + 0,5, 2 m floor for justified poles over 15 m, 0,80 m from buried cables),
  art. 30 (guys), art. 32 (guy insulation), art. 36 (mechanical safety deviations from RSLEAT),
  art. 42 (tube for torçada: ≥ 32 mm, fill ≤ 20 %), art. 43 (façade cables: clamp spacing, bending radius, tensors),
  art. 44 (connectors), art. 47 (clearance to ground), art. 48 (protection zone round buildings), art. 50, art. 51
  (distances between conductors), art. 54 (sections, parallel cables), art. 55 (underground cable solutions),
  art. 56 (laying), art. 58 (warning devices), art. 67 (lamp columns), art. 69 (lamp placement).

## Modelling choices
* Lengths in millimetres (`Nat`), voltages in volts, forces in daN, wire diameters in tenths of a millimetre.
* Requirements that the statute leaves to judgment ("devidamente justificados", "convenientemente justificada",
  "resistência mecânica suficiente") are `Bool` inputs. Values from RSLEAT or from Portuguese standards (wind pressure,
  minimum temperature in ice zones, neutral section) are parameters.
* Art. 6 n.º 1: "60 dias após a data da sua publicação" read as publication date + 60 calendar days = 1985-02-24
  (`entryIntoForce_eq`). "3 anos" counted as calendar anniversary.
* Art. 6 n.º 3: "abranger anualmente um quinto ... um décimo" read as at least that fraction per year.
* Art. 42 b): cross-sections of circular conductors and tube are proportional to d², so the 20 % fill test is
  `5 · Σ dᵢ² ≤ D²` (π cancels).
* Art. 47 n.º 1: the art. 73 exception is an input (its content is not in this batch and is not modelled).
  Reductions n.º 2-4 apply only to ramais; when several apply the lowest admitted distance is taken.
* Art. 48: the zone is encoded as the list of minimum distances per building element; how the distances combine
  into a geometric zone (figures 2 and 3, "ver documento original") is not modelled.
* Art. 58 n.º 2 "colocado a 0,10 m acima do cabo" read as at least 0,10 m above.

## Findings
* Art. 51 n.º 3: depends on the reading. The distance of the derivations «poderá ser inferior à
  indicada no número anterior, com o mínimo de 0,10 m». The previous number, n.º 2, only increases
  the distance «Nas zonas de neve ou para vãos superiores a 50 m»; the ordinary 0,25 m is in n.º 1.
  - "Número anterior" is n.º 2 only: a derivation needs 0,25 m in ordinary conditions and only
    0,10 m in a snow zone, so the harsher condition gets the laxer rule (`deriv_literal_inversion`).
  - n.º 3 gives relief from the distance that applies, that of n.º 1 or that of n.º 2: the minimum
    is 0,10 m everywhere (`derivMinPurposive`, `deriv_readings_differ`). No defect.

## Notes (not findings)
* DB vigor of [anexo] arts. 3 and 67 is 1985-02-28, while 1984-12-26 + 60 days is 1985-02-24; DB metadata, not law.
* Art. 3 n.º 4 a) (1.ª classe) and n.º 14 / 19 (baixa tensão) use the same thresholds; n.º 18 (alta tensão) is the
  exact complement and equals classes 2 ∪ 3 (`lowVoltage_iff_class1`, `highVoltage_iff_class23`).
* Art. 48 n.º 1 a) (slope "até 45º") literally also covers horizontal roofs, which c) treats separately (3 m above
  the floor vs 2 m vertical); c) is the specific and stricter rule, no conflict.
* Art. 54 n.º 4 (parallel only above 70 mm²) makes the 35 mm² condition of art. 18 n.º 2 b) idle for underground
  cables (`underground_parallel_subsumes_art18b`).
* Art. 27 n.º 3: at H = 15 m the formula gives exactly 2 m, so the floor for taller poles is continuous with it
  (`depth_formula_at_15m`). Typos: art. 32 "retensão", art. 27 comment "interior a 0,5 m".
* Art. 18 n.º 1 and art. 51 n.º 2 tables/formula are "ver documento original": the section table and snow-zone
  formula are parameters.

## Left out
Art. 35 (triaged: open-textured). Definitions in art. 3 without a decidable criterion; comments that only recommend
methods; references to RSLEAT, RSIUEE art. 384 and Portuguese standards beyond the values the articles state.
-/

namespace Law.Acts.DR_90_1984.P025

open Law

/-! ## [decreto] art. 6 — entry into force and transition -/

/-- Publication date of DR 90/1984 (DR I série n.º 297, 1984-12-26), as given in the DB header. -/
def publication : Date := ⟨1984, 12, 26⟩

/-- Source: DR 90/1984 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def entryIntoForce : Date := publication.addDays 60

theorem entryIntoForce_eq : entryIntoForce = ⟨1985, 2, 24⟩ := by decide +kernel

/-- Source: DR 90/1984 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Latest date from which art. 162 of the annexed
regulation binds networks existing at entry into force (variable period, maximum 3 years). -/
def art162LatestForExisting : Date := { entryIntoForce with y := entryIntoForce.y + 3 }

/-- Source: DR 90/1984 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Whether art. 162 applies to a network at date `t`:
new networks from entry into force; existing ones from the distributor's date `d`, which may not exceed the maximum. -/
def art162Applies (existing : Bool) (distributorDate t : Date) : Bool :=
  if existing then decide (min distributorDate art162LatestForExisting ≤ t)
  else decide (entryIntoForce ≤ t)
where min (a b : Date) : Date := if a ≤ b then a else b

theorem art162Latest_eq : art162LatestForExisting = ⟨1988, 2, 24⟩ := by decide +kernel

/-- Whatever the distributor's schedule, art. 162 binds every network from 1988-02-24. -/
theorem art162_binds_by_1988 (d : Date) (existing : Bool) :
    art162Applies existing d ⟨1988, 2, 24⟩ = true := by
  unfold art162Applies art162Applies.min
  rw [art162Latest_eq]
  cases existing
  · simp [entryIntoForce_eq]; decide
  · by_cases h : d ≤ (⟨1988, 2, 24⟩ : Date) <;> simp [h]
    decide

/-- Source: DR 90/1984 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The yearly inspection plan for existing networks
covers at least one fifth of aerial and one tenth of underground networks. -/
def inspectionQuotaOK (aerialTotal aerialInspected undergroundTotal undergroundInspected : Nat) : Bool :=
  aerialTotal ≤ 5 * aerialInspected && undergroundTotal ≤ 10 * undergroundInspected

/-- With a fixed yearly quota just meeting art. 6 n.º 3, the full aerial cycle closes in 5 years and the underground
cycle in 10. -/
theorem inspection_cycles (a u qa qu : Nat) (h : inspectionQuotaOK a qa u qu = true) :
    a ≤ 5 * qa ∧ u ≤ 10 * qu := by
  simp [inspectionQuotaOK] at h; omega

/-! ## [anexo] art. 3 — classes and voltage levels -/

inductive Current | ac | dc deriving DecidableEq, Repr

/-- Low-voltage ceiling per current type: 1000 V AC, 1500 V DC. -/
def lvCeiling : Current → Nat
  | .ac => 1000
  | .dc => 1500

/-- Source: DR 90/1984 [anexo] art. 3 n.º 4 (vigor 1985-02-28). Installation class (1, 2 or 3) from nominal voltage. -/
def installClass (c : Current) (v : Nat) : Nat :=
  if v ≤ lvCeiling c then 1 else if v < 40000 then 2 else 3

/-- Source: DR 90/1984 [anexo] art. 3 n.º 14 (vigor 1985-02-28). Low-voltage installation (also n.º 19 for lines). -/
def lowVoltage (c : Current) (v : Nat) : Bool := decide (v ≤ lvCeiling c)

/-- Source: DR 90/1984 [anexo] art. 3 n.º 18 (vigor 1985-02-28). High-voltage line: voltage exceeds the ceiling. -/
def highVoltage (c : Current) (v : Nat) : Bool := decide (lvCeiling c < v)

theorem class_total (c : Current) (v : Nat) : installClass c v ∈ [1, 2, 3] := by
  unfold installClass
  by_cases h1 : v ≤ lvCeiling c <;> by_cases h2 : v < 40000 <;> simp [h1, h2]

theorem lowVoltage_iff_class1 (c : Current) (v : Nat) : lowVoltage c v = true ↔ installClass c v = 1 := by
  unfold lowVoltage installClass
  by_cases h1 : v ≤ lvCeiling c <;> by_cases h2 : v < 40000 <;> simp [h1, h2]

theorem highVoltage_iff_class23 (c : Current) (v : Nat) :
    highVoltage c v = true ↔ (installClass c v = 2 ∨ installClass c v = 3) := by
  unfold highVoltage installClass
  by_cases h1 : v ≤ lvCeiling c <;> by_cases h2 : v < 40000 <;> simp [h1, h2] <;> omega

theorem low_high_partition (c : Current) (v : Nat) : lowVoltage c v = !highVoltage c v := by
  unfold lowVoltage highVoltage; by_cases h : v ≤ lvCeiling c <;> simp [h] <;> omega

/-- Source: DR 90/1984 [anexo] art. 3 n.º 31 (vigor 1985-02-28). Two earth circuits are distinct when
U_YB ≤ 0,05 · U_XB (comment 1 test, any voltage unit). -/
def distinctEarths (uXB uYB : Nat) : Bool := decide (20 * uYB ≤ uXB)

/-- Source: DR 90/1984 [anexo] art. 3 n.º 36 (vigor 1985-02-28). A point lies in the influence zone of an earth when
its potential variation exceeds 5 % of the electrode's. -/
def inInfluenceZone (electrodeVariation pointVariation : Nat) : Bool := decide (electrodeVariation < 20 * pointVariation)

/-- A point outside the influence zone of X is at exactly the 5 % boundary or below: the two definitions are
complementary at the same threshold. -/
theorem distinct_iff_not_influence (x y : Nat) : distinctEarths x y = !inInfluenceZone x y := by
  unfold distinctEarths inInfluenceZone; by_cases h : 20 * y ≤ x <;> simp [h] <;> omega

/-! ## [anexo] art. 9 — voltage variation -/

/-- Source: DR 90/1984 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Voltage at any point within ±8 % of nominal. -/
def voltageVariationOK (nominal actual : Nat) : Bool :=
  decide (100 * actual ≤ 108 * nominal ∧ 92 * nominal ≤ 100 * actual)

/-- Source: DR 90/1984 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Comment 3 (non-binding): ±5 % recommended in urban
centres. -/
def urbanRecommendationMet (nominal actual : Nat) : Bool :=
  decide (100 * actual ≤ 105 * nominal ∧ 95 * nominal ≤ 100 * actual)

theorem urban_recommendation_within_rule (n a : Nat) (h : urbanRecommendationMet n a = true) :
    voltageVariationOK n a = true := by
  simp [urbanRecommendationMet, voltageVariationOK] at *; omega

/-- Source: DR 90/1984 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Comment 2 (guidance): rural design power, 250-500 W
per dwelling with simultaneity 1, plus industrial/agricultural loads; `None` if the per-dwelling value is outside the
range. -/
def ruralDesignPower (dwellings wattsPerDwelling otherLoads : Nat) : Option Nat :=
  if 250 ≤ wattsPerDwelling ∧ wattsPerDwelling ≤ 500 then some (dwellings * wattsPerDwelling + otherLoads) else none

/-! ## [anexo] art. 17 — conductor types -/

inductive Part | mainLine | ramal deriving DecidableEq, Repr
inductive ConductorKind | bare | insulated | cable deriving DecidableEq, Repr
inductive Metal | copper | aluminium deriving DecidableEq, Repr

/-- Source: DR 90/1984 [anexo] art. 17 (vigor 1900-01-01). Allowed conductor: no bare conductors in ramais; bare
copper above 16 mm² and bare aluminium (or alloys) must be stranded. -/
def conductorAllowed (p : Part) (k : ConductorKind) (m : Metal) (sectionMm2 : Nat) (stranded : Bool) : Bool :=
  match p, k with
  | .ramal, .bare => false
  | _, .bare => match m with
    | .copper => !(16 < sectionMm2) || stranded
    | .aluminium => stranded
  | _, _ => true

/-! ## [anexo] art. 18 — parallel conductors, telecom lines -/

/-- Source: DR 90/1984 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Parallel association only in justified special cases,
with identical characteristics, section above 35 mm² and common protection and switching. -/
def parallelAllowed18 (justified sameCharacteristics commonProtection : Bool) (sectionMm2 : Nat) : Bool :=
  justified && sameCharacteristics && decide (35 < sectionMm2) && commonProtection

/-- Source: DR 90/1984 [anexo] art. 18 n.º 3 (vigor 1900-01-01). Telecom-line conductors: breaking force ≥ 240 daN. -/
def telecomConductorOK (breakingDaN : Nat) : Bool := decide (240 ≤ breakingDaN)

/-- Source: DR 90/1984 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Phase-conductor minimum section: table missing from the
DB ("ver documento original"), so the minimum is a parameter. -/
def phaseSectionOK (tableMinimum sectionMm2 : Nat) : Bool := decide (tableMinimum ≤ sectionMm2)

/-! ## [anexo] art. 21 — insulators -/

/-- Source: DR 90/1984 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Short-duration wet power-frequency withstand ≥ 4 kV. -/
def insulatorOK (withstandV : Nat) : Bool := decide (4000 ≤ withstandV)

/-! ## [anexo] art. 27 — pole foundations -/

inductive PoleMaterial | metal | concrete | wood deriving DecidableEq, Repr

/-- Source: DR 90/1984 [anexo] art. 27 n.º 1 (vigor 1900-01-01). Metal poles must be set in concrete blocks; concrete and
wood poles may be buried directly. -/
def directBurialAllowed : PoleMaterial → Bool
  | .metal => false
  | _ => true

/-- Source: DR 90/1984 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Burial depth h (mm) meets h ≥ H/10 + 0,5 m. -/
def meetsDepthFormula (heightMm depthMm : Nat) : Bool := decide (heightMm + 5000 ≤ 10 * depthMm)

/-- Source: DR 90/1984 [anexo] art. 27 n.º 3 (vigor 1900-01-01). Depth compliance for directly buried poles: formula, or
for poles over 15 m with justified stability any depth ≥ 2 m. -/
def depthOK (heightMm depthMm : Nat) (stabilityJustified : Bool) : Bool :=
  meetsDepthFormula heightMm depthMm || (decide (15000 < heightMm) && stabilityJustified && decide (2000 ≤ depthMm))

theorem depth_formula_at_15m : meetsDepthFormula 15000 2000 = true ∧ meetsDepthFormula 15000 1999 = false := by
  decide

/-- The relief is real: above 15 m, a justified pole at 2 m complies although the formula demands more. -/
theorem relief_effective (H : Nat) (hH : 15000 < H) :
    meetsDepthFormula H 2000 = false ∧ depthOK H 2000 true = true := by
  simp [meetsDepthFormula, depthOK]; omega

/-- No pole over 15 m may ever be buried less than 2 m. -/
theorem tall_pole_floor (H h : Nat) (j : Bool) (hH : 15000 < H) (ok : depthOK H h j = true) : 2000 ≤ h := by
  simp [depthOK, meetsDepthFormula] at ok; omega

/-- Source: DR 90/1984 [anexo] art. 27 n.º 5 (vigor 1900-01-01). Supports/foundations at least 0,80 m from buried
power or telecom cables. -/
def supportToBuriedCableOK (distMm : Nat) : Bool := decide (800 ≤ distMm)

/-! ## [anexo] art. 30 — guys -/

/-- Source: DR 90/1984 [anexo] art. 30 (vigor 1900-01-01). Galvanised-steel guy: breaking force ≥ 600 daN, wires ≥ 3 mm
(tenths of mm), buried part and 0,50 m above ground in steel rod ≥ 12 mm. -/
def guyOK (breakingDaN wireTenthMm rodMm rodAboveGroundMm : Nat) : Bool :=
  decide (600 ≤ breakingDaN ∧ 30 ≤ wireTenthMm ∧ 12 ≤ rodMm ∧ 500 ≤ rodAboveGroundMm)

/-! ## [anexo] art. 48 — protection zone round buildings (bare conductors) -/

/-- Source: DR 90/1984 [anexo] art. 48 n.º 1 (vigor 1900-01-01). Minimum distances (mm) of the protection zone. -/
inductive ZoneDistance
  | roofUpTo45Vertical | roofOver45Perpendicular | flatRoofAboveFloor | wall
  | chimneyHorizontal | chimneyAboveTop
  | eaveAboveRoofOrigin | eaveHorizontal | eaveBelow
  | windowAboveLintel | windowLateral | windowFromWallTo80Below | windowNextTo2mBelow
  | balconyAboveFloor | balconyHorizontalTo80Below | balconyNextTo2mBelow
  deriving DecidableEq, Repr

/-- Source: DR 90/1984 [anexo] art. 48 n.º 1 (vigor 1900-01-01). Value of each protection-zone distance in mm. -/
def zoneMin : ZoneDistance → Nat
  | .roofUpTo45Vertical => 2000 | .roofOver45Perpendicular => 1000 | .flatRoofAboveFloor => 3000
  | .wall => 200 | .chimneyHorizontal => 1200 | .chimneyAboveTop => 2500
  | .eaveAboveRoofOrigin => 2000 | .eaveHorizontal => 800 | .eaveBelow => 150
  | .windowAboveLintel => 200 | .windowLateral => 1000 | .windowFromWallTo80Below => 1200
  | .windowNextTo2mBelow => 800
  | .balconyAboveFloor => 2500 | .balconyHorizontalTo80Below => 1200 | .balconyNextTo2mBelow => 800

/-- Source: DR 90/1984 [anexo] art. 48 n.º 1 (vigor 1900-01-01). The zone binds bare conductors near buildings other
than those of electrical services; for torçada (n.º 2) the distances come from the type projects (not modelled). -/
def zoneApplies (bare electricalServiceBuilding : Bool) : Bool := bare && !electricalServiceBuilding

/-- Source: DR 90/1984 [anexo] art. 48 n.º 1 (vigor 1900-01-01). A conductor respects the zone when every relevant
measured distance reaches its minimum. -/
def outsideZone (measured : List (ZoneDistance × Nat)) : Bool :=
  measured.all fun (z, d) => decide (zoneMin z ≤ d)

/-! ## [anexo] art. 32 — guy insulation -/

/-- Source: DR 90/1984 [anexo] art. 32 (vigor 1900-01-01). In bare-conductor networks, guys reachable without special
means need a strain insulator ≥ 0,50 m from the nearest conductor, the support side outside the art. 48 zone and more
than 2,50 m above ground; dispensed under "terra pelo neutro" if the guy is bonded to the neutral (n.º 2). -/
def guyInsulationOK (bareNetwork reachable earthViaNeutral bondedToNeutral hasInsulator : Bool)
    (insulatorToConductorMm supportSideHeightMm : Nat) (supportSideMeasured : List (ZoneDistance × Nat)) : Bool :=
  if bareNetwork && reachable then
    (earthViaNeutral && bondedToNeutral) ||
    (hasInsulator && decide (500 ≤ insulatorToConductorMm) && outsideZone supportSideMeasured &&
      decide (2500 < supportSideHeightMm))
  else true

/-! ## [anexo] art. 36 — mechanical safety -/

/-- Source: DR 90/1984 [anexo] art. 36 n.º 1 a) (vigor 1900-01-01). Wind dynamic pressure is 75 % of the RSLEAT value;
returned ×100 to stay exact (same unit as the input, times 100). -/
def windPressureX100 (rsleatPressure : Nat) : Nat := 75 * rsleatPressure

/-- Source: DR 90/1984 [anexo] art. 36 n.º 1 b) (vigor 1900-01-01). Minimum temperature (°C): 0 °C outside ice zones
(instead of -5 °C); inside ice zones the RSLEAT value applies (parameter). -/
def minTemperature (iceZone : Bool) (rsleatIceZoneValue : Int) : Int := if iceZone then rsleatIceZoneValue else 0

inductive SelfSupporting | torcada | cable8 deriving DecidableEq, Repr

/-- Source: DR 90/1984 [anexo] art. 36 n.º 2 (vigor 1900-01-01). Shape coefficient in tenths: torçada 1,3, VVS/LVVS/LSVVS
("cabo 8") 1,8. -/
def shapeCoeffTenths : SelfSupporting → Nat
  | .torcada => 13
  | .cable8 => 18

/-- Source: DR 90/1984 [anexo] art. 36 n.º 3 (vigor 1900-01-01). Breaking force of bare conductors, torçada bundle or
self-supporting tensors ≥ 240 daN; galvanised-steel tensor wires ≥ 2 mm. -/
def tensileOK (breakingDaN : Nat) (galvanisedSteelTensor : Bool) (wireTenthMm : Nat) : Bool :=
  decide (240 ≤ breakingDaN) && (!galvanisedSteelTensor || decide (20 ≤ wireTenthMm))

/-- A guy meeting art. 30 also meets the art. 36 n.º 3 floor for tensors. -/
theorem guy_meets_tensor_floor (b w r a : Nat) (h : guyOK b w r a = true) : tensileOK b true w = true := by
  simp [guyOK, tensileOK] at *; omega

/-! ## [anexo] art. 42 — torçada in tubes -/

/-- Source: DR 90/1984 [anexo] art. 42 b) (vigor 1900-01-01). Tube for embedded ramais / wall crossings: nominal diameter
≥ 32 mm and Σ conductor sections ≤ 20 % of tube section (areas ∝ d²). -/
def tubeOK (tubeMm : Nat) (conductorDiamsMm : List Nat) : Bool :=
  decide (32 ≤ tubeMm ∧ 5 * (conductorDiamsMm.map (fun d => d * d)).sum ≤ tubeMm * tubeMm)

/-- In the minimum 32 mm tube, a single conductor may have at most 14 mm outside diameter. -/
theorem min_tube_single_conductor : tubeOK 32 [14] = true ∧ tubeOK 32 [15] = false := by decide

/-! ## [anexo] art. 43 — cables on façades -/

/-- Source: DR 90/1984 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Maximum clamp spacing (mm): ≤ 18 mm cables 0,30 m
horizontal / 0,40 m vertical; larger cables 0,50 / 0,60. -/
def maxClampSpacing (cableDiamMm : Nat) (vertical : Bool) : Nat :=
  if cableDiamMm ≤ 18 then (if vertical then 400 else 300) else (if vertical then 600 else 500)

/-- Source: DR 90/1984 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Clamps no further than 0,10 m from inserted devices. -/
def clampNearDeviceOK (distMm : Nat) : Bool := decide (distMm ≤ 100)

theorem clamp_spacing_monotone (d₁ d₂ : Nat) (v : Bool) (h : d₁ ≤ d₂) :
    maxClampSpacing d₁ v ≤ maxClampSpacing d₂ v := by
  unfold maxClampSpacing
  by_cases a : d₁ ≤ 18 <;> by_cases b : d₂ ≤ 18 <;> cases v <;> simp [a, b] <;> omega

theorem clamp_vertical_looser (d : Nat) : maxClampSpacing d false < maxClampSpacing d true := by
  unfold maxClampSpacing; split <;> simp

/-- Source: DR 90/1984 [anexo] art. 43 n.º 3 (vigor 1900-01-01). Bending radius ≥ 10 × max mean outside diameter, ≥ 15 ×
for liquid-impregnated, lead-sheathed cables. -/
def bendingRadiusOK (impregnatedLeadSheath : Bool) (diamMm radiusMm : Nat) : Bool :=
  decide ((if impregnatedLeadSheath then 15 else 10) * diamMm ≤ radiusMm)

/-- Source: DR 90/1984 [anexo] art. 43 n.º 4 (vigor 1900-01-01). Tensors of self-supporting façade cables meet the
art. 36 n.º 3 minima (robustness, tensioning and corrosion resistance are judgment inputs). -/
def facadeTensorOK (breakingDaN : Nat) (galvanisedSteel : Bool) (wireTenthMm : Nat) (robustTensionedResistant : Bool) :
    Bool :=
  tensileOK breakingDaN galvanisedSteel wireTenthMm && robustTensionedResistant

/-! ## [anexo] art. 44 — connectors -/

inductive JointMethod | connector | directTwist | solder deriving DecidableEq, Repr

/-- Source: DR 90/1984 [anexo] art. 44 (vigor 1900-01-01). Connection by connectors only (no twisting or soldering);
a union keeps ≥ 90 % of the conductor's tensile strength. -/
def jointOK (m : JointMethod) (isUnion : Bool) (unionStrength conductorStrength : Nat) : Bool :=
  m == .connector && (!isUnion || decide (9 * conductorStrength ≤ 10 * unionStrength))

/-! ## [anexo] art. 47 — clearance to ground -/

/-- Source: DR 90/1984 [anexo] art. 47 (vigor 1900-01-01). Minimum clearance to ground (mm), outside the art. 73
exception (`none`): 5 m; ramal over the supplied plot 3 m; torçada ramal on façade 2,25 m; cable ramal on façade 2 m. -/
def groundClearanceMin (art73 isRamal overOwnPlot facadeTorcada facadeCable : Bool) : Option Nat :=
  if art73 then none else
  let base := 5000
  let a := if isRamal && overOwnPlot then min base 3000 else base
  let b := if isRamal && facadeTorcada then min a 2250 else a
  some (if isRamal && facadeCable then min b 2000 else b)

theorem groundClearance_bounds (r o t c : Bool) (m : Nat) (h : groundClearanceMin false r o t c = some m) :
    2000 ≤ m ∧ m ≤ 5000 := by
  revert h; cases r <;> cases o <;> cases t <;> cases c <;> simp [groundClearanceMin] <;> intro h <;> subst h <;> decide

theorem mainLine_always_5m (o t c : Bool) : groundClearanceMin false false o t c = some 5000 := by
  cases o <;> cases t <;> cases c <;> rfl

/-! ## [anexo] art. 50 -/

/-- Source: DR 90/1984 [anexo] art. 50 (vigor 1900-01-01). Conductors to insulator supports / supports: ≥ 0,05 m in the
most unfavourable conditions. -/
def toSupportOK (distMm : Nat) : Bool := decide (50 ≤ distMm)

/-! ## [anexo] art. 51 — distances between conductors -/

inductive Pair
  | bareBare | bareDerivation | torcadaDistinct | fiadorDistinct | bareVsInsulated
  deriving DecidableEq, Repr

/-- Source: DR 90/1984 [anexo] art. 51 n.º 2 (vigor 1900-01-01). The increased distance applies in snow zones or spans
over 50 m; its formula is missing from the DB, so `formulaMm` is a parameter. -/
def bareBareMin (snowZone : Bool) (spanMm formulaMm : Nat) : Nat :=
  if snowZone || decide (50000 < spanMm) then max 250 formulaMm else 250

/-- Source: DR 90/1984 [anexo] art. 51 n.º 3 (vigor 1900-01-01). Literal reading: derivations may go below the n.º 2
value (down to 0,10 m) only where n.º 2 applies; otherwise n.º 1's 0,25 m stands. -/
def derivMinLiteral (snowZone : Bool) (spanMm formulaMm : Nat) : Nat :=
  if snowZone || decide (50000 < spanMm) then 100 else bareBareMin snowZone spanMm formulaMm

/-- Source: DR 90/1984 [anexo] art. 51 n.º 3 (vigor 1900-01-01). Purposive reading: relief to 0,10 m from whichever of
n.º 1 / n.º 2 applies. -/
def derivMinPurposive : Nat := 100

/-- Source: DR 90/1984 [anexo] art. 51 n.º 1 (vigor 1900-01-01). Minimum distance per pair (mm), literal reading of n.º 3;
n.º 4 torçada of distinct lines 0,05 m, cables on fiadores 0,10 m; n.º 5 bare vs torçada/cables 0,10 m. -/
def pairMin (p : Pair) (snowZone : Bool) (spanMm formulaMm : Nat) : Nat :=
  match p with
  | .bareBare => bareBareMin snowZone spanMm formulaMm
  | .bareDerivation => derivMinLiteral snowZone spanMm formulaMm
  | .torcadaDistinct => 50
  | .fiadorDistinct => 100
  | .bareVsInsulated => 100

/-- Finding that depends on the reading: if «número anterior» is n.º 2 only, a derivation in
ordinary conditions needs 0,25 m but in a snow zone only 0,10 m. If n.º 3 also gives relief from the
0,25 m of n.º 1, the minimum is 0,10 m in both cases and there is no defect. -/
theorem deriv_literal_inversion (f : Nat) :
    derivMinLiteral false 30000 f = 250 ∧ derivMinLiteral true 30000 f = 100 := by
  simp [derivMinLiteral, bareBareMin]

theorem deriv_readings_differ (span f : Nat) (h : span ≤ 50000) :
    derivMinLiteral false span f = 250 ∧ derivMinPurposive = 100 := by
  have : ¬ 50000 < span := by omega
  simp [derivMinLiteral, bareBareMin, derivMinPurposive, this]

/-! ## [anexo] art. 54 — underground sections -/

/-- Source: DR 90/1984 [anexo] art. 54 n.º 3 (vigor 1900-01-01). Unipolar cables: neutral section ≥ that of the
multipolar cable with the same phase section (standard value, parameter). -/
def unipolarNeutralOK (multipolarNeutralMm2 neutralMm2 : Nat) : Bool := decide (multipolarNeutralMm2 ≤ neutralMm2)

/-- Source: DR 90/1984 [anexo] art. 54 n.º 4 (vigor 1900-01-01). Underground parallel cables: art. 18 n.º 2 conditions and
section above 70 mm². -/
def parallelAllowedUnderground (justified same common : Bool) (sectionMm2 : Nat) : Bool :=
  parallelAllowed18 justified same common sectionMm2 && decide (70 < sectionMm2)

theorem underground_parallel_subsumes_art18b (j s c : Bool) (x : Nat) :
    parallelAllowedUnderground j s c x = (j && s && c && decide (70 < x)) := by
  unfold parallelAllowedUnderground parallelAllowed18
  by_cases h : 70 < x
  · have : 35 < x := by omega
    simp [h, this]
  · simp [h]

/-! ## [anexo] art. 55 — underground cables -/

inductive BuriedSolution | armoured | metallicSheathBonded | doubleSheathPlusM7 deriving DecidableEq, Repr

/-- Source: DR 90/1984 [anexo] art. 55 (vigor 1900-01-01). Buried cables need corrosion-resistant sheath and either
sufficient strength (judgment) or one of the n.º 2 solutions; solution b) also needs fast, effective protection (n.º 3).
Utilisation installations shaped like networks may use RSIUEE cables except when crossing public roads (n.º 4). -/
def buriedCableOK (corrosionSheath sufficientStrength : Bool) (sol : Option BuriedSolution) (fastProtection : Bool)
    (utilisationInstallation rsiueeCable crossesPublicRoad : Bool) : Bool :=
  let solOK : Bool := match sol with
    | some .metallicSheathBonded => fastProtection
    | some _ => true
    | none => false
  if utilisationInstallation && rsiueeCable && !crossesPublicRoad then true
  else if utilisationInstallation && crossesPublicRoad then solOK
  else corrosionSheath && (sufficientStrength || solOK)

/-! ## [anexo] art. 56 — laying -/

/-- Source: DR 90/1984 [anexo] art. 56 n.º 3 (vigor 1900-01-01). Buried cables follow the art. 43 n.º 3 bending radius. -/
def buriedBendingOK (impregnatedLeadSheath : Bool) (diamMm radiusMm : Nat) : Bool :=
  bendingRadiusOK impregnatedLeadSheath diamMm radiusMm

/-- Source: DR 90/1984 [anexo] art. 56 n.º 6 (vigor 1900-01-01). Underground-to-aerial transition: mechanical protection
up to ≥ 2 m above ground and ≥ 0,5 m deep. -/
def transitionProtectionOK (aboveMm belowMm : Nat) : Bool := decide (2000 ≤ aboveMm ∧ 500 ≤ belowMm)

/-! ## [anexo] art. 58 — warning devices -/

inductive WarningDevice | rigid | plasticMesh deriving DecidableEq, Repr

/-- Source: DR 90/1984 [anexo] art. 58 (vigor 1900-01-01). Warning device above directly buried cables: ≥ 0,10 m for
bricks/concrete/slate, ≥ 0,20 m for red plastic or plasticised mesh; an art. 55 n.º 2 c) protection device ≥ 0,10 m above
the cable counts as warning device (n.º 2). -/
def warningOK (dev : Option WarningDevice) (heightMm : Nat) (m7ProtectionHeightMm : Option Nat) : Bool :=
  (match dev with
    | some .rigid => decide (100 ≤ heightMm)
    | some .plasticMesh => decide (200 ≤ heightMm)
    | none => false) ||
  (match m7ProtectionHeightMm with
    | some h => decide (100 ≤ h)
    | none => false)

/-! ## [anexo] art. 67 — lamp columns -/

/-- Source: DR 90/1984 [anexo] art. 67 (vigor 1985-02-28). Column access opening ≥ 0,50 m above ground with a water-jet
proof cover (IPx5, second digit ≥ 5); a board outside the lamp needs a locked door unless above 2,5 m (n.º 6). -/
def columnOpeningOK (openingHeightMm ipWaterDigit : Nat) (specialToolsOnly : Bool) : Bool :=
  decide (500 ≤ openingHeightMm ∧ 5 ≤ ipWaterDigit) && specialToolsOnly

/-- Source: DR 90/1984 [anexo] art. 67 n.º 6 (vigor 1985-02-28). Lock required on an external board's enclosure. -/
def externalBoardNeedsLock (boardHeightMm : Nat) : Bool := !decide (2500 < boardHeightMm)

/-! ## [anexo] art. 69 — lamps on aerial supports -/

/-- Source: DR 90/1984 [anexo] art. 69 n.º 2 (vigor 1900-01-01). Lamps on supports of bare-conductor lines: ≥ 1 m from
the conductors. -/
def lampToBareConductorOK (distMm : Nat) : Bool := decide (1000 ≤ distMm)

/-- Art. 69's 1 m exceeds every art. 51 conductor-to-conductor minimum when the snow formula is not decisive. -/
theorem lamp_gap_exceeds_conductor_gaps (p : Pair) (s : Bool) (span f : Nat) (hf : f ≤ 1000) :
    pairMin p s span f ≤ 1000 := by
  cases p <;> simp [pairMin, derivMinLiteral, bareBareMin] <;> split <;> omega

end Law.Acts.DR_90_1984.P025
