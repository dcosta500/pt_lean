import Law.Common

/-!
# DL 38382/1951 (RGEU) — batch 014: attics, sanitary installations, drainage, wells, chimneys, stables, coimas

## Articles formalized ([anexo])
79 (attics used as dwellings: half-area relaxation of the ceiling height, 2 m floor beyond 30 cm of the perimeter),
84 n.º 2 (kitchen sink, 50 mm drain rated to 70 ºC), 87 (sanitary rooms: 0,54 m² glazing, 0,36 m² opening part,
exception with ventilation per art. 17, absolute ban on combustion appliances), 93 (soil-stack venting heights,
general vent pipe), 98 (refuse chutes: 30 cm diameter, 45º branches), 100 (building connections: 2–4 cm/m slope
"em regra"), 105 (wells: 0,50 m parapet, 1,50 m protected strip), 111 (flues 0,20 m from combustibles),
112 (flues: ≤ 30º from vertical, ≥ 4 dm², aspect ratio ≤ 3), 113 (flue outlets 0,50 m above roofs within 10 m,
1,50 m from openings), 118 (stables: 1,50 m impermeable lining, § único rural tanks),
162 (coima frames, in escudos as in the DB text).

## Modelling choices and readings
* Lengths in millimetres, areas in cm² (art. 87, 112), angles in whole degrees, temperatures in ºC (all `Nat`).
* Judgment terms ("condições de salubridade", "devidamente asseguradas", "adequadas", "espessura conveniente",
  "casos especiais", "em regra") are named `Bool` inputs, never decided.
* Art. 79: the "pé-direito mínimo regulamentar" is fixed by another article; it is a parameter `pdMin`.
  A room is summarised by its area, the area where the ceiling height reaches `pdMin`, and the least ceiling
  height found at points farther than 30 cm from the perimeter (an input computed from the geometry).
* Art. 93 § 1: the 1 m-above-openings condition applies only to openings at horizontal distance < 4 m; it is
  read as applying to both the pitched-roof and the terrace case (the comma placement allows also the
  terrace-only reading; for the terrace case the 2 m requirement is measured on the terrace level).
* Art. 112: the section is taken as rectangular (the text speaks of "maior dimensão" and "menor").
* Art. 162: amounts stay in escudos as printed; the subsidiarity to DL 445/91 ("que não seja já objecto de
  sanção") is a `Bool` input. § 2 is per apparatus and per day; the total is the product.

## Notes (not findings)
* Art. 162 n.º 3 (residual violations) repeats the frame of the body (5 000$00–500 000$00); redundant, harmless.
* Art. 162 § 2: the lift frame per apparatus-day (2 000$00–5 000$00) stays below the body's frame only for a
  single apparatus-day; from 100 apparatus-days the maximum reaches the body's maximum (`lift_total_reaches_general_max`).
* Art. 87 n.º 2 cannot relax n.º 3: no exception admits combustion appliances (`no_combustion_ever`).
* Art. 112: with the 4 dm² floor and ratio ≤ 3, the smaller side is at least 12 cm (`flue_min_side`).
* Art. 105 and 87 n.º 2 cross-refer to art. 103 § único and art. 17; those conditions are `Bool` inputs.
* "vizinhoB" in art. 118 § único is a DB/OCR artefact.

## Findings
None.

## Left out
Art. 84 n.º 1 (revoked); art. 98 § 1–2, art. 111 (separation panels, smooth surfaces, dampers), art. 93 § 2
(vent section) beyond the 1 m insertion height, which turn on judgment and appear only as `Bool` inputs.
-/

namespace Law.Acts.DL_38382_1951.P014

/-! ### Art. 79 — attics -/

/-- An attic compartment, summarised. Lengths in mm, areas in any common unit. -/
structure Attic where
  area : Nat
  areaAtMinHeight : Nat        -- area where the ceiling height is ≥ the regulatory minimum
  minHeightBeyond30cm : Nat    -- least ceiling height at points > 300 mm from the perimeter (mm)
  salubrityAsDwelling : Bool   -- meets all salubrity conditions for dwelling storeys
  thermalInsulationOk : Bool   -- "boas condições de isolamento térmico"

/-- Source: DL 38382/1951 [anexo] art. 79 (vigor 1900-01-01). Attic usable as dwelling: salubrity, regulatory
ceiling height on at least half the area, ≥ 2 m beyond 30 cm of the perimeter, thermal insulation. -/
def atticHabitable (a : Attic) : Bool :=
  a.salubrityAsDwelling && a.thermalInsulationOk &&
  decide (a.area ≤ 2 * a.areaAtMinHeight) && decide (2000 ≤ a.minHeightBeyond30cm)

/-- The relaxation is real: half the area below the regulatory minimum is accepted, as long as the
2 m floor holds beyond 30 cm. -/
theorem attic_half_area_enough (pdMin : Nat) (h : 2000 < pdMin) :
    ∃ a : Attic, atticHabitable a = true ∧ a.areaAtMinHeight < a.area ∧ a.minHeightBeyond30cm < pdMin :=
  ⟨⟨10, 5, 2000, true, true⟩, by decide, by decide, by simpa using h⟩

/-- Less than half the area at the regulatory height is never enough. -/
theorem attic_needs_half (a : Attic) (h : 2 * a.areaAtMinHeight < a.area) : atticHabitable a = false := by
  simp [atticHabitable]; intro _ _ h2; omega

/-! ### Art. 84 n.º 2 — kitchen sink -/

/-- Source: DL 38382/1951 [anexo] art. 84 n.º 2 (vigor 2024-03-04). Each kitchen has a sink and a drain branch
of 50 mm diameter, materials rated for drainage up to 70 ºC without degradation over time. -/
def kitchenDrainOk (hasSink : Bool) (branchDiameterMm ratedTempC : Nat) (stableOverTime : Bool) : Bool :=
  hasSink && branchDiameterMm == 50 && decide (70 ≤ ratedTempC) && stableOverTime

/-! ### Art. 87 — sanitary installations -/

structure Sanitary where
  glazedAreaCm2 : Nat          -- total glazed area of openings to the exterior, "no tosco"
  openablePartCm2 : Nat
  specialCase : Bool           -- n.º 2: justified by the building as a whole
  ventilationEffective : Bool  -- n.º 2: constant, sufficient renewal, natural or forced
  art17Ok : Bool               -- n.º 2: system complies with art. 17
  combustionAppliance : Bool   -- n.º 3: e.g. gas water heater

/-- Source: DL 38382/1951 [anexo] art. 87 n.º 1 (vigor 1975-12-01). Direct exterior light and air:
glazing ≥ 0,54 m² (5400 cm²), openable part ≥ 0,36 m² (3600 cm²). -/
def sanitaryWindowOk (s : Sanitary) : Bool :=
  decide (5400 ≤ s.glazedAreaCm2) && decide (3600 ≤ s.openablePartCm2)

/-- Source: DL 38382/1951 [anexo] art. 87 n.º 2-3 (vigor 1975-12-01). Compliance: n.º 1, or the special-case
exception with effective ventilation meeting art. 17; never a combustion appliance (n.º 3). -/
def sanitaryOk (s : Sanitary) : Bool :=
  !s.combustionAppliance &&
  (sanitaryWindowOk s || (s.specialCase && s.ventilationEffective && s.art17Ok))

theorem no_combustion_ever (s : Sanitary) (h : s.combustionAppliance = true) : sanitaryOk s = false := by
  simp [sanitaryOk, h]

/-! ### Art. 93 — venting of soil stacks -/

/-- Source: DL 38382/1951 [anexo] art. 93 § 1 (vigor 1900-01-01). Required height (mm) of the stack outlet
above the roof (500) or above a terrace (2000). -/
def stackAboveCover (terrace : Bool) : Nat := if terrace then 2000 else 500

/-- Source: DL 38382/1951 [anexo] art. 93 § 1 (vigor 1900-01-01). Stack outlet compliant: open, not reduced in
section, above the cover by the required height, and ≥ 1 m above every dwelling opening within 4 m horizontally.
`openings` lists (horizontal distance mm, outlet height above the opening mm). -/
def stackOutletOk (openFree noSectionReduction terrace : Bool) (heightAboveCover : Nat)
    (openings : List (Nat × Nat)) : Bool :=
  openFree && noSectionReduction && decide (stackAboveCover terrace ≤ heightAboveCover) &&
  openings.all (fun o => decide (4000 ≤ o.1) || decide (1000 ≤ o.2))

/-- Source: DL 38382/1951 [anexo] art. 93 § 2 (vigor 1900-01-01). General vent pipe obligatory when sanitary
installations span more than one storey; its top either joins the stack ≥ 1 m above the last branch or opens
like a stack; its foot joins downstream of the first discharge branch. -/
def generalVentOk (sanitaryStoreys : Nat) (present sectionAdequate : Bool)
    (joinsStackTop : Bool) (heightAboveLastBranchMm : Nat) (topOpensLikeStack footDownstream : Bool) : Bool :=
  if sanitaryStoreys ≤ 1 then true
  else present && sectionAdequate && footDownstream &&
    ((joinsStackTop && decide (1000 ≤ heightAboveLastBranchMm)) || topOpensLikeStack)

/-- Openings at 4 m or more never constrain the outlet. -/
theorem far_openings_irrelevant (a b c : Bool) (h : Nat) (os : List (Nat × Nat))
    (hfar : ∀ o ∈ os, 4000 ≤ o.1) :
    stackOutletOk a b c h os = (a && b && decide (stackAboveCover c ≤ h)) := by
  have : os.all (fun o => decide (4000 ≤ o.1) || decide (1000 ≤ o.2)) = true := by
    rw [List.all_eq_true]; intro o ho; simp [hfar o ho]
  simp [stackOutletOk, this]

/-! ### Art. 98 — refuse chutes -/

/-- Source: DL 38382/1951 [anexo] art. 98 (vigor 1900-01-01). Refuse chute (if provided): vertical, adequate
section, diameter ≥ 300 mm, an accessible inlet on every storey, branches ≥ 45º to the horizontal;
§ 1-2 material/ventilation/inlet hygiene as inputs. -/
def refuseChuteOk (provided vertical sectionAdequate : Bool) (diameterMm : Nat)
    (inletEveryStorey : Bool) (branchAnglesDeg : List Nat) (materialOk inletsOk : Bool) : Bool :=
  !provided || (vertical && sectionAdequate && decide (300 ≤ diameterMm) && inletEveryStorey &&
    branchAnglesDeg.all (fun g => decide (45 ≤ g)) && materialOk && inletsOk)

/-! ### Art. 100 — building connections -/

/-- Source: DL 38382/1951 [anexo] art. 100 (vigor 1900-01-01). Connection slope in mm per metre: 20–40 "em
regra"; the exception (justified departure) is an input. Section/bedding/inspection as inputs. -/
def connectionOk (sectionAdequate solidInspectable : Bool) (slopeMmPerM : Nat) (exception : Bool) : Bool :=
  sectionAdequate && solidInspectable && (exception || (decide (20 ≤ slopeMmPerM) && decide (slopeMmPerM ≤ 40)))

/-! ### Art. 105 — wells -/

/-- Source: DL 38382/1951 [anexo] art. 105 (vigor 1900-01-01). Well: impermeable lining, parapet ≥ 0,50 m
above ground, protected strip ≥ 1,50 m sloping outwards, watertight cover, vents per art. 103 § único. -/
def wellOk (liningImpermeable : Bool) (parapetMm stripWidthMm : Nat)
    (stripSlopesOut coverWatertight ventsPerArt103 : Bool) : Bool :=
  liningImpermeable && decide (500 ≤ parapetMm) && decide (1500 ≤ stripWidthMm) &&
  stripSlopesOut && coverWatertight && ventsPerArt103

/-! ### Art. 111–113 — chimneys and flues -/

/-- Source: DL 38382/1951 [anexo] art. 111 (vigor 1900-01-01). Flues incombustible and ≥ 0,20 m from any
combustible material; grouped flues separated, smooth interiors, dampers never close fully (inputs). -/
def flueMaterialOk (incombustible : Bool) (distToCombustibleMm : Nat)
    (separatedIfGrouped smoothInside damperPartial : Bool) : Bool :=
  incombustible && decide (200 ≤ distToCombustibleMm) && separatedIfGrouped && smoothInside && damperPartial

/-- Source: DL 38382/1951 [anexo] art. 112 (vigor 1900-01-01). Flue geometry: ≤ 30º from vertical,
section (rectangle a × b cm) ≥ 4 dm² = 400 cm², larger side ≤ 3 × smaller; good draught as input. -/
def flueGeometryOk (angleDeg a b : Nat) (goodDraught : Bool) : Bool :=
  decide (angleDeg ≤ 30) && decide (400 ≤ a * b) && decide (max a b ≤ 3 * min a b) && goodDraught

/-- Any compliant flue has its smaller side at least 12 cm. -/
theorem flue_min_side (g a b : Nat) (d : Bool) (h : flueGeometryOk g a b d = true) : 12 ≤ min a b := by
  simp [flueGeometryOk] at h
  obtain ⟨⟨⟨_, harea⟩, hr⟩, _⟩ := h
  rcases Nat.le_total a b with hab | hab
  · rw [Nat.min_eq_left hab] at hr ⊢; rw [Nat.max_eq_right hab] at hr
    apply Nat.lt_of_not_le; intro hs
    have : a * b ≤ 11 * 33 := Nat.mul_le_mul (by omega) (by omega)
    omega
  · rw [Nat.min_eq_right hab] at hr ⊢; rw [Nat.max_eq_left hab] at hr
    apply Nat.lt_of_not_le; intro hs
    have : a * b ≤ 33 * 11 := Nat.mul_le_mul (by omega) (by omega)
    omega

/-- Source: DL 38382/1951 [anexo] art. 113 (vigor 1900-01-01). Flue outlet ≥ 0,50 m above the highest part of
the roofs of the building and of contiguous buildings within 10 m ("em regra": exception input); mouth ≥ 1,50 m
from dwelling openings; accessible. `neighbours`: (distance mm, outlet height above that roof mm). -/
def flueOutletOk (exception : Bool) (aboveOwnRoofMm : Nat) (neighbours : List (Nat × Int))
    (distToOpeningsMm : Nat) (accessible : Bool) : Bool :=
  (exception || (decide (500 ≤ aboveOwnRoofMm) &&
      neighbours.all (fun n => decide (10000 < n.1) || decide ((500 : Int) ≤ n.2)))) &&
  decide (1500 ≤ distToOpeningsMm) && accessible

/-! ### Art. 118 — stables -/

/-- Source: DL 38382/1951 [anexo] art. 118 (vigor 1900-01-01). Stable walls lined to ≥ 1,50 m with resistant,
impermeable, smooth material; above it plastered/painted or whitewashed; floor draining via a trap to the sewer,
or (§ único, rural, reuse intended) to distant watertight tanks under strict salubrity conditions. -/
def stableOk (liningHeightMm : Nat) (liningMaterialOk upperFinishOk floorDrains : Bool)
    (trapToSewer rural reuseIntended tankDistantWatertight noHarm : Bool) : Bool :=
  decide (1500 ≤ liningHeightMm) && liningMaterialOk && upperFinishOk && floorDrains &&
  (trapToSewer || (rural && reuseIntended && tankDistantWatertight && noHarm))

/-! ### Art. 162 — coimas (escudos) -/

/-- Kind of infraction under art. 162. -/
inductive Infraction
  | works            -- body: works violating the regulation
  | trees            -- § 1: felling notified-protected trees (art. 126)
  | liftsOutOfUse    -- § 2: required vertical transport unusable
  | residual         -- n.º 3: other violations without special sanction
  deriving DecidableEq, Repr

/-- Source: DL 38382/1951 [anexo] art. 162 (vigor 1993-03-08). Coima frame (min, max) in escudos; for lifts,
per apparatus and per day, multiplied out. `none` when the body/n.º 3 conduct is already sanctioned under
DL 445/91, or the trees owner was not previously notified. -/
def coimaFrame : Infraction → (sanctionedUnder445 notified : Bool) → (apparatus days : Nat) →
    Option (Nat × Nat)
  | .works, s, _, _, _ => if s then none else some (5000, 500000)
  | .trees, _, n, _, _ => if n then some (5000, 500000) else none
  | .liftsOutOfUse, _, _, k, d => some (2000 * k * d, 5000 * k * d)
  | .residual, s, _, _, _ => if s then none else some (5000, 500000)

/-- The lift total reaches the general maximum at 100 apparatus-days. -/
theorem lift_total_reaches_general_max (k d : Nat) (h : 100 ≤ k * d) :
    ∃ mn mx, coimaFrame .liftsOutOfUse false false k d = some (mn, mx) ∧ 500000 ≤ mx := by
  refine ⟨_, _, rfl, ?_⟩
  rw [Nat.mul_assoc]; omega

/-- Frames are never inverted. -/
theorem coima_frame_ordered (i : Infraction) (s n : Bool) (k d mn mx : Nat)
    (h : coimaFrame i s n k d = some (mn, mx)) : mn ≤ mx := by
  cases i <;> cases s <;> cases n <;> simp [coimaFrame] at h <;>
    (try (obtain ⟨rfl, rfl⟩ := h; omega))
  all_goals (obtain ⟨rfl, rfl⟩ := h; rw [Nat.mul_assoc, Nat.mul_assoc]; omega)

end Law.Acts.DL_38382_1951.P014
