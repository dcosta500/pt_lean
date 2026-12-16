import Law.Common

/-!
# DR 23/1995 (water distribution and drainage regulation), annex arts. 232-304 (batch 021)

## Articles formalized
* 232, 247: minimum nominal diameters of fall pipes (max of connected branches, ≥ 50 mm) and of building collectors
  (max of connected pipes, ≥ 100 mm).
* 233: fall-pipe layout: translation ≤ 10 × diameter (else the intermediate stretch is a collector), transition
  curves (radius ≥ 3 × diameter or two 45° bends), and the four conditions for the open top end (n.º 5 a-d).
* 236: discharge of fall pipes: forquilha vs inspection chamber, the 10 × diameter trigger for ventilation, and the
  two admissible discharge points for rainwater fall pipes.
* 238: when ventilation columns are required (occupation rate above the minimum of art. 231, ventilation branches,
  or no fall pipes).
* 241: ventilation column layout (origin, top end ≥ 1 m above the highest branch insertion or per 233 n.º 5,
  connection to the fall pipe at least every three floors, origin upstream when there are no fall pipes).
* 246: collector slope (10-40 mm/m, rainwater down to 5 mm/m) and filling (half section / full section).
* 254, 255, 258: traps (diameter bounds, water seal 50-75 / 50-100 mm, placement ≤ 3 m, no double trapping,
  individual traps in batteries) and drains (useful area ≥ 2/3 or ≥ 1,5 × section).
* 261: inspection chambers (access devices dispensed below 1 m; minimum plan dimension 0,8 × height below 1 m,
  art. 158 dimensions above 1 m).
* 269: leak tests (400 Pa air/smoke for ≥ 15 min; water tests for ≥ 15 min).
* 290 n.º 2 and n.º 4: oxygen bands and 1 h / 8 h exposure limits for CO, H2S and chlorine.
* 294: exemption of the managing entity from liability and its liability for pressure damage.
* 298: reading frequency (at least every four months) and suspension for refusing yearly access.
* 300: which months a metering correction affects (deviation > 25 % from the reference mean).
* 304: contract termination, 15-day reading period and continued liability.

## Modelling choices and readings
* Lengths in mm, areas in mm², slopes in mm/m, pressure in Pa, durations in minutes, gas contents in parts per
  billion by volume (1 % = 10 000 000 ppb), oxygen in milli-percent (`Rate`). Judgments ("facilmente acessíveis",
  "solução equivalente", "devidamente protegidos") are `Bool` inputs.
* 233 n.º 5 a) says "Localizar-se a 0,5 m acima" without "pelo menos" (unlike b and c); read as a minimum height.
* 238 n.º 1 "valor mínimo indicado no artigo 231.º": art. 231 n.º 1 b) (read from the DB) sets the occupation rate
  at no more than 1/3 with secondary ventilation, down to 1/7 without; the "minimum" is 1/7. The two articles agree:
  any rate allowed without secondary ventilation never triggers a column (`art238_unventilated_limit_needs_no_column`).
* 241 n.º 2 a) "cerca de 10 vezes" is approximate: the origin distance is a `Bool` judgment, not a test.
* 254 n.º 2: the 50 mm floor applies to both domestic and rainwater traps; only the ceiling differs (75 / 100 mm).
* 261: the chamber height (soleira to pavement) is used as the "profundidade" of art. 158 (read from the DB:
  1 m below 2,5 m depth, 1,25 m at or above).
* 290 n.º 4 gives H2S for 1 h as "0,02% a 0,03%": the ceiling is a reading parameter (strict 0,02 % / lenient
  0,03 %); `art290_h2s_readings_differ` shows the exact gap.
* 294 n.º 1: whether the two-day notice conditions only programmed works or also force majeure is a reading
  parameter; `art294_readings_differ` shows they differ exactly for unannounced force-majeure interruptions. The
  natural reading (force majeure cannot be announced) is the narrow one.
* 300: the correction formula itself ("percentagem de erro verificado no controlo metrológico") is applied by a
  supplied function; we formalize which months it touches. Deviation is tested exactly:
  `|c·n − Σ| · 100 > 25 · Σ` with `Σ/n` the reference mean.
* 304: the 15 days are counted from the written communication; after the period without a reading the user stays
  liable for charges until the reading is provided.

## Notes (not findings)
* 261: n.º 2 covers heights "inferiores a 1 m" and n.º 3 "superiores a 1 m"; a chamber exactly 1 m high has no
  minimum plan dimension (`art261_gap_at_one_metre`), and the minimum jumps from about 0,8 m to 1 m across 1 m
  (`art261_cliff_at_one_metre`). A boundary slip in a technical rule; not reported as a finding.
* 233 n.º 6 and 254 n.º 1 point to annexes XX and XIV; the annex XIV trap diameter is a parameter.
* 290 n.º 2 leaves the band 10 %-14 % oxygen unclassified (neither "sem efeitos" nor "perigoso"); descriptive text.
* The 8 h exposure limits of 290 n.º 4 are all below the 1 h limits (`art290_8h_stricter_than_1h`).

## Left out
290 n.º 1, 3 and 5 (lists of risks and gases, no test); 246 n.º 1 a) and c) (factors to consider); 255 n.º 1
"locais acessíveis"; 298 n.º 2 (user may report readings: a faculty, nothing to compute).
-/

namespace Law.Acts.DR_23_1995.P021

open Law

/-! ## Arts. 232 and 247 — minimum diameters -/

/-- Source: DR 23/1995 [anexo] art. 232 (vigor 1900-01-01). Minimum nominal diameter (mm) of a fall pipe: the
largest connected branch diameter, with a floor of 50 mm. -/
def fallPipeMinDiameter (branches : List Nat) : Nat := branches.foldl max 50

/-- Source: DR 23/1995 [anexo] art. 232 (vigor 1900-01-01). A fall pipe diameter complies. -/
def fallPipeDiameterOk (d : Nat) (branches : List Nat) : Bool := decide (d ≥ fallPipeMinDiameter branches)

/-- Source: DR 23/1995 [anexo] art. 247 (vigor 1900-01-01). Minimum nominal diameter (mm) of a building collector:
the largest connected pipe diameter, with a floor of 100 mm. -/
def collectorMinDiameter (pipes : List Nat) : Nat := pipes.foldl max 100

/-- Source: DR 23/1995 [anexo] art. 247 (vigor 1900-01-01). A collector diameter complies. -/
def collectorDiameterOk (d : Nat) (pipes : List Nat) : Bool := decide (d ≥ collectorMinDiameter pipes)

theorem foldl_max_ge_init (l : List Nat) (a : Nat) : a ≤ l.foldl max a := by
  induction l generalizing a with
  | nil => simp
  | cons x xs ih => simp only [List.foldl]; exact Nat.le_trans (Nat.le_max_left a x) (ih _)

theorem foldl_max_ge_mem (l : List Nat) (a x : Nat) (h : x ∈ l) : x ≤ l.foldl max a := by
  induction l generalizing a with
  | nil => simp at h
  | cons y ys ih =>
    simp only [List.foldl]
    rcases List.mem_cons.mp h with rfl | h'
    · exact Nat.le_trans (Nat.le_max_right a x) (foldl_max_ge_init _ _)
    · exact ih _ h'

/-- A compliant collector is never narrower than any fall pipe or branch discharging into it, nor than 100 mm. -/
theorem art247_collector_dominates (d : Nat) (pipes : List Nat) (h : collectorDiameterOk d pipes = true) :
    d ≥ 100 ∧ ∀ x ∈ pipes, x ≤ d := by
  simp only [collectorDiameterOk, decide_eq_true_eq, collectorMinDiameter] at h
  exact ⟨Nat.le_trans (foldl_max_ge_init _ _) h, fun x hx => Nat.le_trans (foldl_max_ge_mem _ _ _ hx) h⟩

/-! ## Art. 233 — fall-pipe layout -/

/-- Source: DR 23/1995 [anexo] art. 233 n.º 2 (vigor 1900-01-01). A change of direction is a proper fall-pipe
offset only when the translation does not exceed 10 × the fall-pipe diameter. -/
def offsetWithinLimit (translationMm diameterMm : Nat) : Bool := decide (translationMm ≤ 10 * diameterMm)

/-- Source: DR 23/1995 [anexo] art. 233 n.º 3 (vigor 1900-01-01). Above that limit, the low-slope intermediate stretch
must be treated (and dimensioned) as a building collector. -/
def intermediateIsCollector (translationMm diameterMm : Nat) : Bool := !offsetWithinLimit translationMm diameterMm

inductive Transition where
  | curve (radiusMm : Nat)      -- transition curve, radius measured on the pipe axis
  | two45 (straightBetween : Bool)
deriving Repr, DecidableEq

/-- Source: DR 23/1995 [anexo] art. 233 n.º 4 (vigor 1900-01-01). Transition of a domestic fall pipe to a low-slope
stretch: radius ≥ 3 × diameter, or two 45° bends (optionally joined by a straight piece). -/
def transitionOk (diameterMm : Nat) : Transition → Bool
  | .curve r => decide (r ≥ 3 * diameterMm)
  | .two45 _ => true

/-- Geometry of the open top end of a domestic fall pipe (all heights/distances in mm). -/
structure TopEnd where
  roofIsTerrace : Bool
  heightAboveRoof : Nat
  /-- chimneys within the given horizontal distance: (distance, height of the opening above the chimney cap, as Int) -/
  chimneys : List (Nat × Int)
  /-- openings (doors, windows, air intakes): (distance, height of the pipe opening above their lintel, as Int) -/
  openings : List (Nat × Int)
  meshProtected : Bool

/-- Source: DR 23/1995 [anexo] art. 233 n.º 5 (vigor 1900-01-01). The four conditions on the open top end: ≥ 0,5 m
above the roof (2 m above a terrace); ≥ 0,2 m above the cap of any chimney nearer than 0,5 m; ≥ 1 m above the lintel
of any door/window/air intake nearer than 4 m; mesh protection. -/
def topEndOk (t : TopEnd) : Bool :=
  decide (t.heightAboveRoof ≥ (if t.roofIsTerrace then 2000 else 500)) &&
  t.chimneys.all (fun c => decide (c.1 < 500 → c.2 ≥ 200)) &&
  t.openings.all (fun o => decide (o.1 < 4000 → o.2 ≥ 1000)) &&
  t.meshProtected

/-! ## Art. 236 — discharge of fall pipes -/

inductive Insertion where
  | forquilha
  | inspectionChamber
deriving Repr, DecidableEq

/-- Source: DR 23/1995 [anexo] art. 236 n.º 1 (vigor 1900-01-01). Domestic fall pipe into a collector: transition
curves per 233 n.º 4, inserted by forquilha if the collector is easily accessible, by inspection chamber if buried. -/
def domesticDischargeOk (diameterMm : Nat) (tr : Transition) (collectorAccessible : Bool) (ins : Insertion) : Bool :=
  transitionOk diameterMm tr &&
  (if collectorAccessible then ins == .forquilha else ins == .inspectionChamber)

/-- Source: DR 23/1995 [anexo] art. 236 n.º 2 (vigor 1900-01-01). If the distance from the collector to the vertical
stretch exceeds 10 × the diameter, one of: secondary ventilation, an inspection chamber at that distance, or an
equivalent solution ensuring primary ventilation. -/
def hydraulicJumpMeasureOk (distanceMm diameterMm : Nat)
    (secondaryVentilation chamberAtDistance equivalentSolution : Bool) : Bool :=
  decide (distanceMm ≤ 10 * diameterMm) || secondaryVentilation || chamberAtDistance || equivalentSolution

inductive RainOutlet where
  | collector (ins : Insertion) (transitionCurves : Bool)
  | streetGutter (protectedAgainstLoads : Bool)
deriving Repr, DecidableEq

/-- Source: DR 23/1995 [anexo] art. 236 n.º 3 (vigor 1900-01-01). Rainwater fall pipes discharge into collectors (by
forquilha or inspection chamber, with transition curves) or into street gutters (directly, or by channels/pipes
duly protected against loads). -/
def rainDischargeOk : RainOutlet → Bool
  | .collector _ curves => curves
  | .streetGutter prot => prot

/-! ## Art. 238 — when ventilation columns are required -/

/-- Source: DR 23/1995 [anexo] art. 231 n.º 1 b) (vigor 1900-01-01). Occupation-rate ceiling `num/den`: 1/3 with
secondary ventilation, 1/7 without (used by art. 238 as its "valor mínimo"). -/
def occupationCeiling (secondaryVentilation : Bool) : Nat × Nat :=
  if secondaryVentilation then (1, 3) else (1, 7)

/-- Source: DR 23/1995 [anexo] art. 231 n.º 1 b) (vigor 1900-01-01). Occupation rate `occ/sec` (areas) within the
ceiling. -/
def occupationOk (secondaryVentilation : Bool) (occ sec : Nat) : Bool :=
  let c := occupationCeiling secondaryVentilation
  decide (occ * c.2 ≤ sec * c.1)

/-- Source: DR 23/1995 [anexo] art. 238 (vigor 1900-01-01). A ventilation column is required when the occupation rate
of the fall pipe exceeds the minimum value of art. 231 (1/7), when ventilation branches require it, or (n.º 2) when
there are no fall pipes. -/
def ventilationColumnRequired (hasFallPipes : Bool) (occ sec : Nat) (ventBranchesRequire : Bool) : Bool :=
  !hasFallPipes || decide (occ * 7 > sec) || ventBranchesRequire

/-- Arts. 231/238 agree: any occupation rate allowed without secondary ventilation never triggers a column by rate. -/
theorem art238_unventilated_limit_needs_no_column (occ sec : Nat) (h : occupationOk false occ sec = true) :
    ventilationColumnRequired true occ sec false = false := by
  simp [occupationOk, occupationCeiling, ventilationColumnRequired] at *
  omega

/-- Any rate that needs secondary ventilation to be lawful (above 1/7) triggers a column. -/
theorem art238_above_unventilated_limit_needs_column (occ sec : Nat) (h : occupationOk false occ sec = false) :
    ventilationColumnRequired true occ sec false = true := by
  simp [occupationOk, occupationCeiling, ventilationColumnRequired] at *
  omega

/-! ## Art. 241 — ventilation column layout -/

/-- Source: DR 23/1995 [anexo] art. 241 n.º 2 c) (vigor 1900-01-01). The floors at which the column is connected to
the fall pipe (sorted) leave no gap larger than three floors, starting from floor `first` up to floor `last`. -/
def connectionsEveryThreeFloors (first last : Nat) : List Nat → Bool
  | [] => decide (last ≤ first + 3)
  | f :: fs => decide (f ≤ first + 3) && connectionsEveryThreeFloors f last fs

/-- Source: DR 23/1995 [anexo] art. 241 n.º 2 (vigor 1900-01-01). Column layout: origin on the collector at about
10 × the fall-pipe diameter (judgment `originAboutTenD`), or at the upstream end of the collectors when there are no
fall pipes; top end ≥ 1 m above the highest branch insertion (mm, signed) or opening to the air per 233 n.º 5;
connections at least every three floors. -/
def columnLayoutOk (hasFallPipes originAboutTenD originUpstream : Bool)
    (topAboveHighestInsertion : Option Int) (opensPerArt233 : Bool) (connectionsOk : Bool) : Bool :=
  (if hasFallPipes then originAboutTenD else originUpstream) &&
  (match topAboveHighestInsertion with
   | some h => decide (h ≥ 1000)
   | none => opensPerArt233) &&
  (!hasFallPipes || connectionsOk)

/-! ## Art. 246 — collector slope and filling -/

/-- Source: DR 23/1995 [anexo] art. 246 n.º 1 b) (vigor 1900-01-01). Slope (mm/m) of a building collector: 10-40,
or down to 5 for rainwater collectors. -/
def collectorSlopeOk (rainwater : Bool) (slope : Nat) : Bool :=
  decide ((if rainwater then 5 else 10) ≤ slope ∧ slope ≤ 40)

/-- Source: DR 23/1995 [anexo] art. 246 n.º 2 (vigor 1900-01-01). Design filling (as a fraction `fill/section` of
the cross-section): at most half section for domestic, full section for rainwater collectors. -/
def collectorFillingOk (rainwater : Bool) (fill sect : Nat) : Bool :=
  if rainwater then decide (fill ≤ sect) else decide (2 * fill ≤ sect)

/-! ## Arts. 254, 255, 258 — traps and drains -/

/-- Source: DR 23/1995 [anexo] art. 254 n.º 1 (vigor 1900-01-01). Trap diameter between the annex XIV minimum for the
appliance (parameter) and the diameter of its discharge branch. -/
def trapDiameterOk (annexXIVMin branchDiameter d : Nat) : Bool :=
  decide (annexXIVMin ≤ d ∧ d ≤ branchDiameter)

/-- Source: DR 23/1995 [anexo] art. 254 n.º 2 (vigor 1900-01-01). Water seal (mm): 50-75 for domestic wastewater,
50-100 for rainwater. -/
def waterSealOk (rainwater : Bool) (sealMm : Nat) : Bool :=
  decide (50 ≤ sealMm ∧ sealMm ≤ (if rainwater then 100 else 75))

/-- Every domestic-compliant seal also satisfies the rainwater range. -/
theorem art254_domestic_seal_ok_for_rain (s : Nat) (h : waterSealOk false s = true) : waterSealOk true s = true := by
  simp [waterSealOk] at *; omega

/-- A trap installation. -/
structure Trap where
  vertical : Bool
  accessible : Bool
  incorporatedInAppliance : Bool
  distanceMm : Nat           -- distance to the appliance when not incorporated
  appliancesServed : Nat
  allSoapyWater : Bool       -- every appliance served produces "águas de sabão"
  inBattery : Bool
  /-- the discharge passes through another trap (double trapping) -/
  doubleTrapped : Bool

/-- Source: DR 23/1995 [anexo] art. 255 (vigor 1900-01-01). Vertical and accessible; ≤ 3 m from the appliance when not
incorporated; collective traps only for soapy-water appliances; no double trapping; individual traps in batteries. -/
def trapPlacementOk (t : Trap) : Bool :=
  t.vertical && t.accessible &&
  (t.incorporatedInAppliance || decide (t.distanceMm ≤ 3000)) &&
  (decide (t.appliancesServed ≤ 1) || (t.allSoapyWater && !t.inBattery)) &&
  !t.doubleTrapped

/-- Source: DR 23/1995 [anexo] art. 258 n.º 1 (vigor 1900-01-01). Useful area of a domestic drain ≥ 2/3 of the
section of its discharge branch (mm²). -/
def domesticDrainOk (usefulArea branchSection : Nat) : Bool := decide (3 * usefulArea ≥ 2 * branchSection)

/-- Source: DR 23/1995 [anexo] art. 258 n.º 2 (vigor 1900-01-01). Drain at the top of a rainwater fall pipe: useful
area ≥ 1,5 × the pipe section (mm²). -/
def rainTopDrainOk (usefulArea pipeSection : Nat) : Bool := decide (2 * usefulArea ≥ 3 * pipeSection)

/-! ## Art. 261 — inspection chambers -/

/-- Source: DR 23/1995 [anexo] art. 158 n.º 1 (vigor 1900-01-01). Minimum plan dimension / diameter (mm) of a manhole:
1 m below 2,5 m depth, 1,25 m at or above. -/
def art158MinDimension (depthMm : Nat) : Nat := if depthMm < 2500 then 1000 else 1250

/-- Source: DR 23/1995 [anexo] art. 261 n.º 1 (vigor 1900-01-01). Access devices (art. 157 d) are dispensed for
chambers lower than 1 m. -/
def accessDeviceRequired (heightMm : Nat) : Bool := decide (heightMm ≥ 1000)

/-- Source: DR 23/1995 [anexo] art. 261 n.º 2-3 (vigor 1900-01-01). Minimum plan dimension test of an inspection
chamber of height `h` (soleira to pavement, mm): below 1 m, `10·dim ≥ 8·h`; above 1 m, the art. 158 dimensions;
at exactly 1 m, no rule (`none`). -/
def chamberDimensionOk (h dim : Nat) : Option Bool :=
  if h < 1000 then some (decide (10 * dim ≥ 8 * h))
  else if h > 1000 then some (decide (dim ≥ art158MinDimension h))
  else none

theorem art261_gap_at_one_metre : ∀ dim, chamberDimensionOk 1000 dim = none := by
  intro dim; simp [chamberDimensionOk]

/-- An 800 mm plan dimension suffices at 999 mm height but fails at 1001 mm. -/
theorem art261_cliff_at_one_metre :
    chamberDimensionOk 999 800 = some true ∧ chamberDimensionOk 1001 800 = some false := by decide

/-! ## Art. 269 — leak tests -/

/-- Source: DR 23/1995 [anexo] art. 269 n.º 1 (vigor 1900-01-01). Air/smoke test of domestic networks: injection at
400 Pa through one end (others closed or trapped), no manometer variation for at least 15 minutes; with air, an
odorant must be added. -/
def airSmokeTestPassed (pressurePa : Nat) (otherEndsSealed : Bool) (minutesWithoutVariation : Nat)
    (usesAir odorantAdded : Bool) : Bool :=
  decide (pressurePa = 400) && otherEndsSealed && decide (minutesWithoutVariation ≥ 15) &&
  (!usesAir || odorantAdded)

/-- Source: DR 23/1995 [anexo] art. 269 n.º 2 (vigor 1900-01-01). Water test of domestic collectors: each fall pipe
filled to the level of the lowest appliance discharging into it; buried collectors: no pressure drop for ≥ 15 min. -/
def domesticWaterTestPassed (filledToLowestAppliance buried : Bool) (minutesWithoutDrop : Nat) : Bool :=
  filledToLowestAppliance && (!buried || decide (minutesWithoutDrop ≥ 15))

/-- Source: DR 23/1995 [anexo] art. 269 n.º 3 (vigor 1900-01-01). Interior rainwater networks: filled from the top
ends (others closed), no level drop for ≥ 15 minutes (air or smoke at equivalent pressure also allowed). -/
def rainWaterTestPassed (minutesWithoutDrop : Nat) : Bool := decide (minutesWithoutDrop ≥ 15)

/-! ## Art. 290 — oxygen and toxic gases -/

inductive OxygenBand where
  | noSensibleEffect8h
  | unclassified
  | dangerous
  | fatal
deriving Repr, DecidableEq

/-- Source: DR 23/1995 [anexo] art. 290 n.º 2 (vigor 1900-01-01). Oxygen content (milli-percent): above 14 % no
sensible effects over eight hours; below 10 % dangerous; below 7 % fatal. -/
def oxygenBand (o2 : Rate) : OxygenBand :=
  if o2 > 14000 then .noSensibleEffect8h
  else if o2 < 7000 then .fatal
  else if o2 < 10000 then .dangerous
  else .unclassified

/-- Exposure duration covered by 290 n.º 4. -/
inductive Exposure where
  | oneHour
  | eightHours
deriving Repr, DecidableEq

/-- Reading of "0,02% a 0,03%" for one-hour H2S: strict (0,02 %) or lenient (0,03 %). -/
inductive H2SReading where
  | strict
  | lenient
deriving Repr, DecidableEq

/-- Source: DR 23/1995 [anexo] art. 290 n.º 4 (vigor 1900-01-01). Limits in ppb by volume (CO, H2S, Cl2):
1 h: 0,04 %, 0,02-0,03 %, 0,0004 %; 8 h: 0,01 %, 0,002 %, 0,00005 %. -/
def gasLimits (r : H2SReading) : Exposure → Nat × Nat × Nat
  | .oneHour => (400000, (if r = .strict then 200000 else 300000), 4000)
  | .eightHours => (100000, 20000, 500)

/-- Source: DR 23/1995 [anexo] art. 290 n.º 4 (vigor 1900-01-01). An atmosphere (CO, H2S, Cl2 in ppb) is acceptable
for the given exposure. -/
def atmosphereAcceptable (r : H2SReading) (e : Exposure) (co h2s cl : Nat) : Bool :=
  let l := gasLimits r e
  decide (co ≤ l.1 ∧ h2s ≤ l.2.1 ∧ cl ≤ l.2.2)

theorem art290_8h_stricter_than_1h (r : H2SReading) (co h2s cl : Nat)
    (h : atmosphereAcceptable r .eightHours co h2s cl = true) :
    atmosphereAcceptable r .oneHour co h2s cl = true := by
  cases r <;> simp [atmosphereAcceptable, gasLimits] at * <;> omega

theorem art290_h2s_readings_differ (h2s : Nat) :
    atmosphereAcceptable .strict .oneHour 0 h2s 0 ≠ atmosphereAcceptable .lenient .oneHour 0 h2s 0 ↔
      200000 < h2s ∧ h2s ≤ 300000 := by
  simp only [atmosphereAcceptable, gasLimits]
  by_cases h1 : h2s ≤ 200000 <;> by_cases h2 : h2s ≤ 300000 <;> simp [h1, h2] <;> omega

/-! ## Art. 294 — liability -/

inductive InterruptionCause where
  | forceMajeure          -- caso fortuito ou de força maior
  | programmedWorks
  | other
deriving Repr, DecidableEq

/-- Source: DR 23/1995 [anexo] art. 294 n.º 1 (vigor 1900-01-01). The managing entity is not liable for damage from
interruptions due to force majeure or to programmed works, provided the users were notified at least two days
before. `noticeAppliesToAll`: whether the notice condition also governs force majeure. -/
def entityExempt (noticeAppliesToAll : Bool) (cause : InterruptionCause) (noticeDays : Option Nat) : Bool :=
  let notified := match noticeDays with | some d => decide (d ≥ 2) | none => false
  match cause with
  | .forceMajeure => !noticeAppliesToAll || notified
  | .programmedWorks => notified
  | .other => false

/-- Source: DR 23/1995 [anexo] art. 294 n.º 2 (vigor 1900-01-01). The entity answers for damage to building systems
caused by excessive pressure or sudden pressure variations in the public network. -/
def entityLiableForPressureDamage (damageFromNetworkPressure : Bool) : Bool := damageFromNetworkPressure

theorem art294_readings_differ (c : InterruptionCause) (n : Option Nat) :
    entityExempt false c n ≠ entityExempt true c n ↔
      c = .forceMajeure ∧ ∀ d, n = some d → d < 2 := by
  cases c <;> cases n <;> simp [entityExempt] <;> omega

/-! ## Art. 298 — meter readings -/

/-- Source: DR 23/1995 [anexo] art. 298 n.º 1 (vigor 1900-01-01). Sorted reading months (month index) from `start`
leave no interval longer than four months. -/
def readingFrequencyOk (start : Nat) : List Nat → Bool
  | [] => true
  | m :: ms => decide (m ≤ start + 4) && readingFrequencyOk m ms

/-- Source: DR 23/1995 [anexo] art. 298 n.º 3 (vigor 1900-01-01). Supply may be suspended when the user has not
given access to the meter at least once in the year. -/
def suspensionForNoAccessAllowed (accessGivenInYear : Bool) : Bool := !accessGivenInYear

/-! ## Art. 300 — correction of consumption -/

/-- Source: DR 23/1995 [anexo] art. 300 n.º 2 (vigor 1900-01-01). Reference months: the six months before replacement,
or the whole operating period if shorter (`history` is the full operating history, oldest first). -/
def referenceMonths (history : List Nat) : List Nat :=
  if history.length < 6 then history else history.drop (history.length - 6)

/-- Source: DR 23/1995 [anexo] art. 300 n.º 2 (vigor 1900-01-01). A month's consumption `c` deviates by more than
25 % from the mean of the reference months. -/
def monthAffected (ref : List Nat) (c : Nat) : Bool :=
  let n := ref.length
  let s : Nat := ref.foldl (· + ·) 0
  n > 0 && decide ((Int.natAbs ((c * n : Int) - (s : Int))) * 100 > 25 * s)

/-- Source: DR 23/1995 [anexo] art. 300 (vigor 1900-01-01). The corrected series: the metrological correction
`correct` (based on the measured error percentage, up or down) applies only to affected months. -/
def correctedConsumption (history : List Nat) (correct : Nat → Nat) (months : List Nat) : List Nat :=
  let ref := referenceMonths history
  months.map (fun c => if monthAffected ref c then correct c else c)

theorem art300_unaffected_months_untouched (history : List Nat) (correct : Nat → Nat) (months : List Nat)
    (h : ∀ c ∈ months, monthAffected (referenceMonths history) c = false) :
    correctedConsumption history correct months = months := by
  simp only [correctedConsumption]
  conv => rhs; rw [← List.map_id months]
  apply List.map_congr_left
  intro c hc; simp [h c hc]

/-! ## Art. 304 — termination -/

/-- Source: DR 23/1995 [anexo] art. 304 (vigor 1900-01-01). After a written termination notice on day 0, the user is
liable for charges on day `t` unless the meter reading was provided (on day `readingDay`) by then; a reading within
15 days satisfies the condition of n.º 2. -/
def liableForCharges (writtenNotice : Bool) (readingDay : Option Nat) (t : Nat) : Bool :=
  !writtenNotice ||
  (match readingDay with
   | some r => decide (t < r)
   | none => true)

/-- Source: DR 23/1995 [anexo] art. 304 n.º 2 (vigor 1900-01-01). The reading was provided within the 15-day period. -/
def readingWithinPeriod (readingDay : Option Nat) : Bool :=
  match readingDay with | some r => decide (r ≤ 15) | none => false

/-- With a written notice and a reading inside the 15 days, no charges arise after day 15. -/
theorem art304_timely_reading_ends_liability (r t : Nat) (h : readingWithinPeriod (some r) = true) (ht : t > 15) :
    liableForCharges true (some r) t = false := by
  simp [readingWithinPeriod, liableForCharges] at *; omega

end Law.Acts.DR_23_1995.P021
