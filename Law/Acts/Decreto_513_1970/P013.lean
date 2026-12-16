import Law.Common

/-!
# Decreto 513/1970 (Regulamento de Segurança de Elevadores Eléctricos), anexo, batch 013

## Articles formalized
* 2 (campo de aplicação): scope test (electric traction or command; excluded kinds; goods lifts of rated load
  ≤ 10 kg) and the conditions under which the Government inspectorate may authorize variants (n.º 3).
* 5 (resistência mecânica): dynamic factor 2 on suspension forces, factor 1,25 on load coefficients or 0,80 on
  safe stresses (unless the governing loads are not due to the lift), deflection ≤ span/1500.
* 9 (vedação da caixa): admissible openings, wire-mesh panels (wire ≥ 3 mm, mesh ≤ 75 × 75 mm, ≥ 2,50 m up).
* 10 (aberturas de visita ou de socorro): when required (> 10 m between consecutive sills, unless dispensed),
  door and key requirements (incl. the link to art. 33 n.º 1).
* 12 (evacuação de fumos): when the shaft "forma chaminé" (n.º 4), the three admissible routes, and the area rule
  (≥ 2,5 % of the shaft area, minimum 0,07 m² per lift, glazed part ≤ 2/3 with glass < 3 mm).
* 13 (paredes da caixa): continuity; finish for doorless cars (< 5 mm projections, ramp ≥ 75º or rounded if
  ≤ 1 mm, no plaster); for cars with doors over at least half the unlocking zone below the sills (ramp ≥ 60º).
* 15 (caixa comum): pit partitions ≥ 2,50 m, full height when a car passes < 30 cm from another car/counterweight.
* 16, 17 (dimensionamento vertical): run-by and clearance formulas 0,035 V² (min 0,25 m), 1 + 0,035 V²,
  0,16 + 0,65 V² (min 0,25 m), 1 m.
* 19 (poço): ≥ 0,50 m under the car, except goods lifts whose pit admits no person.
* 22 (casa das máquinas): fencing, access, auxiliary stairs (width ≥ 0,70 m, ≤ 60º, handrail, grips).
* 24 (dimensões da casa das máquinas): 1,80 m / 0,75 m / 0,30 m; goods-lift variants (0,75 m, 0,60 m).
* 31 (locais de rodas de desvio): height ≥ 1,20 m, switch, lighting and socket and their exemption (n.º 6).
* 33 (portas de patamar): visors (one dimension ≤ 15 cm), 30 kgf test, elastic deflection ≤ 5 mm.
* 34: landing-access height ≥ 1,95 m.
* 38 (portas de guilhotina): finger protection > 40 kg, retention device > 5 kg, acoustic signal.
* 39 (encravamento): which doors must be locked, start condition, unlocking zone (2 × 30 / 2 × 17 cm), goods-lift
  exception for sills ≥ 0,60 m.
* 40 (contrôle): when the lock-control (n.º 1/4) is required, exemption n.º 5, two-abnormal-manoeuvre rule n.º 6.
* 41 (movimento com portas abertas): re-levelling within the zone; loading rise ≤ 1,60 m with entry ≥ 1,50 m,
  hold-to-run, ≤ 0,40 m/s, toe guard.
* 42 (lotação): car height ≥ 2 m, access height ≥ lowest landing access; the extrapolation for n > 20 persons
  (≥ 75 n kg, area of 20 persons + (n − 20) × 0,12 m²); exemptions n.ºs 3–5.
* 43 (monta-cargas): the three admissible car-size classes.
* 46 (cabina sem portas): ≤ 1 m/s, one access (two for bed/goods lifts at ≤ 0,40 m/s), sill device.
* 47 (portas da cabina): solid, mesh doors for goods lifts (≤ 1 × 6 cm), automatic per art. 37 n.º 1, old-building
  authorization tied to art. 13 n.º 2.

## Triaged
* 26: only "reduzidas ao mínimo" (open-textured); the 5 cm tube is a non-binding recommendation.

## Modelling choices and readings
* Lengths in mm (ℕ), wire diameter and wall projections in tenths of a mm, areas in cm², speeds in mm/s, masses in
  kg, angles in degrees.  Inequalities follow the words: "não inferior"/"pelo menos" ≥, "superior" >,
  "inferior" <, "não superior"/"não exceder" ≤.
* Formulas in V (m/s) are compared exactly after scaling: 0,035 V² m = 35 v² / 10⁶ mm for v in mm/s.
* Art. 42 n.º 2: the table for up to 20 persons is "ver documento original" (missing); it is a parameter
  (`CapacityTable`, minimum load and maximum area per n).  For n > 20 the load is a minimum ("pelo menos") and the
  area is read as a maximum (n.º 4 speaks of an area "superior à indicada no quadro" as the exception).
  N.º 3 "compreendida entre 750 kg e 1650 kg" read inclusively.  N.ºs 4–5 relax the area limit only.
* Art. 41 n.º 2: the "altura livre de entrada da cabina" while the car rises by h is read as landing access height
  − h.  Then with the minimum landing access of art. 34 (1,95 m) the effective rise cap is 0,45 m, and the 1,60 m
  cap only binds for landing accesses ≥ 3,10 m (`loading_rise_cap_min_access`, `loading_rise_1600_binds_iff`).
* Art. 40 n.º 6: the sill qualifier is read as applying to goods lifts only (passenger lifts always need two
  abnormal manoeuvres).  At exactly 0,60 m, n.º 5 ("pelo menos") and n.º 6 ("a menos de") partition the goods lifts
  without gap or overlap (`art40_n5_n6_partition`).
* Art. 24 comentário 1 (5,5 kW) is encoded as the stated interpretation of the 0,30 m space.
* Judgment facts ("resistência suficiente", "julgue necessárias", "devidamente justificados", "quando
  necessário", "em regra") are `Bool` inputs.
* Art. 47 n.º 4 refers to art. 37 n.º 1; its a)–c) limits (9,8 J, 15 kgf, protective device) are defined locally
  from the DB text of art. 37.

## Notes (not findings)
* Art. 16 n.º 3 (counterweight run-by 0,035 V²) has no 0,25 m minimum, unlike n.º 1; art. 17 n.º 1 is stricter than
  art. 16 n.º 1 for every speed (`art17_car_stricter_than_art16`).  The 0,25 m floor of art. 16 n.º 1 governs up to
  2,672 m/s (`art16_floor_binds`), that of art. 17 n.º 1 up to 0,372 m/s (`art17_floor_binds`).
* Art. 31 n.º 1 imports art. 22 n.º 2 (access by the building stair) while n.º 5 admits access over the car roof for
  passenger lifts: the special rule prevails; no conflict modelled.
* Art. 12 n.º 3: for one lift the 0,07 m² minimum governs exactly when the shaft area is ≤ 2,8 m²
  (`art12_minimum_governs`).

## Findings
None.
-/

namespace Law.Acts.Decreto_513_1970.P013

/-! ## Art. 2 — scope -/

/-- Kinds of lift named in art. 2 n.º 2 (and `ordinary` for every other kind). -/
inductive LiftKind
  | ordinary | hydraulic | paternoster | rackOrScrew | theatre | constructionHoist | mine | ship
  deriving DecidableEq, Repr

structure ScopeInput where
  kind : LiftKind
  /-- "de tracção eléctrica ou comando eléctrico" -/
  electricTractionOrCommand : Bool
  /-- monta-cargas (goods-only lift) -/
  isGoodsLift : Bool
  ratedLoadKg : Nat

/-- Source: Decreto 513/1970 [anexo] art. 2 n.º 1 e n.º 2 (vigor 1980-11-12). The Regulamento applies to electric
lifts, except hydraulic, paternoster, rack/screw, theatre, construction, mine and ship lifts and goods lifts of rated
load ≤ 10 kg. -/
def inScope (l : ScopeInput) : Bool :=
  l.electricTractionOrCommand && l.kind == .ordinary && !(l.isGoodsLift && decide (l.ratedLoadKg ≤ 10))

/-- Source: Decreto 513/1970 [anexo] art. 2 n.º 3 (vigor 1980-11-12). The inspectorate may authorize a variant in
justified cases of execution difficulty, cost or technical evolution, provided safety is not reduced. -/
def variantMayBeAuthorized (justified executionDifficulty cost technicalEvolution safetyReduced : Bool) : Bool :=
  justified && (executionDifficulty || cost || technicalEvolution) && !safetyReduced

theorem goods_lift_10kg_boundary :
    inScope ⟨.ordinary, true, true, 10⟩ = false ∧ inScope ⟨.ordinary, true, true, 11⟩ = true := by decide

/-! ## Art. 5 — structural strength -/

/-- Source: Decreto 513/1970 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Design force in ropes/chains: twice the static
force with the car at rated load. -/
def suspensionDesignForce (staticAtRatedLoad : Nat) : Nat := 2 * staticAtRatedLoad

/-- Source: Decreto 513/1970 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Factor (in hundredths) on the load coefficients
of the structural regulations: 1,25 when the governing loads come from the lift, else 1. -/
def loadCoefficientFactorPct (governedByLift : Bool) : Nat := if governedByLift then 125 else 100

/-- Source: Decreto 513/1970 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Alternative factor (in hundredths) on the safe
stresses: 0,80 when the governing loads come from the lift, else 1. -/
def safeStressFactorPct (governedByLift : Bool) : Nat := if governedByLift then 80 else 100

/-- Source: Decreto 513/1970 [anexo] art. 5 n.º 4 (vigor 1900-01-01). Structures directly supporting machines and
suspension: deflection not above 1/1500 of the span. -/
def deflectionOk (deflectionMm spanMm : Nat) : Bool := decide (1500 * deflectionMm ≤ spanMm)

/-- Source: Decreto 513/1970 [anexo] art. 5 n.º 1 e n.º 5 (vigor 1900-01-01). Overall structural compliance; the
judgment conditions (sufficient strength for dynamic actions, free fall of suspended parts harmless) are inputs. -/
def art5Ok (dynamicStrengthSufficient freeFallHarmless : Bool) (deflectionMm spanMm : Nat) : Bool :=
  dynamicStrengthSufficient && freeFallHarmless && deflectionOk deflectionMm spanMm

/-! ## Art. 9 — shaft enclosure -/

inductive ShaftOpening | access | inspectionOrRescue | ventilation | toMachineOrPulleyRoom | other
  deriving DecidableEq, Repr

/-- Source: Decreto 513/1970 [anexo] art. 9 n.º 2 (vigor 1970-11-30). Only the four listed kinds of opening are
allowed in the shaft. -/
def openingAllowed (o : ShaftOpening) : Bool := o != .other

/-- Source: Decreto 513/1970 [anexo] art. 9 n.º 3 (vigor 1970-11-30). Wire-mesh panels in the shaft walls: wire
diameter ≥ 3 mm (here tenths of mm), mesh ≤ 75 × 75 mm, at least 2,50 m above landings or stair steps (art. 13
reserved). -/
def meshPanelOk (wireDiamTenthMm meshWMm meshHMm heightAboveLandingMm : Nat) : Bool :=
  decide (wireDiamTenthMm ≥ 30) && decide (meshWMm ≤ 75) && decide (meshHMm ≤ 75) &&
    decide (heightAboveLandingMm ≥ 2500)

/-- Source: Decreto 513/1970 [anexo] art. 9 n.º 1 (vigor 1970-11-30). Shaft enclosed over its whole height by
flame-retardant, sufficiently strong materials (judgment inputs). -/
def enclosureOk (wholeHeight flameRetardant strongEnough : Bool) : Bool :=
  wholeHeight && flameRetardant && strongEnough

/-! ## Art. 10 — inspection / rescue openings -/

/-- Source: Decreto 513/1970 [anexo] art. 10 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Rescue openings are required
when the inspectorate deems them necessary, or in passenger lifts with more than 10 m between consecutive landing
sills unless dispensed in justified special cases. -/
def rescueOpeningRequired (inspectorateDeemsNecessary isPassengerLift : Bool) (maxSillGapMm : Nat)
    (dispensed : Bool) : Bool :=
  inspectorateDeemsNecessary || (isPassengerLift && decide (maxSillGapMm > 10000) && !dispensed)

/-- Source: Decreto 513/1970 [anexo] art. 10 n.º 4 e n.º 5 (vigor 1900-01-01). Door of a rescue opening: solid, with
lock, not opening into the shaft, meeting art. 33 n.º 1, stopping the car unless locked; key removable only when
locked, unique in the building, kept identified and visible in the machine room. -/
def rescueDoorOk (solid hasLock opensInward meetsArt33n1 stopsCarUnlessLocked
    keyRemovableOnlyLocked keyUnique keyInMachineRoom : Bool) : Bool :=
  solid && hasLock && !opensInward && meetsArt33n1 && stopsCarUnlessLocked &&
    keyRemovableOnlyLocked && keyUnique && keyInMachineRoom

theorem rescue_10m_strict : rescueOpeningRequired false true 10000 false = false ∧
    rescueOpeningRequired false true 10001 false = true := by decide

/-! ## Art. 12 — smoke evacuation -/

/-- Source: Decreto 513/1970 [anexo] art. 12 n.º 4 (vigor 1900-01-01). The shaft can form a chimney unless every
landing door opens directly onto the staircase or onto corridors/courts running the full height served. -/
def formsChimney (allDoorsOpenToStairOrFullHeightSpace : Bool) : Bool := !allDoorsOpenToStairOrFullHeightSpace

inductive SmokeRoute
  | direct
  /-- through a non-combustible duct of the given section (cm²) -/
  | duct (sectionCm2 : Nat)
  /-- through the machine or pulley room, whose outside opening has the given section (cm²) -/
  | viaRoom (outsideSectionCm2 : Nat)

/-- Source: Decreto 513/1970 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Total opening area ≥ 2,5 % of the shaft area
and ≥ 0,07 m² (700 cm²) per lift; at most two thirds may be ordinary glass thinner than 3 mm. -/
def smokeAreaOk (openingCm2 shaftCm2 nLifts glazedCm2 glassTenthMm : Nat) : Bool :=
  decide (40 * openingCm2 ≥ shaftCm2) && decide (openingCm2 ≥ 700 * nLifts) &&
    decide (3 * glazedCm2 ≤ 2 * openingCm2) && (decide (glazedCm2 = 0) || decide (glassTenthMm < 30))

/-- Source: Decreto 513/1970 [anexo] art. 12 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Smoke evacuation compliance:
nothing required unless the shaft forms a chimney; otherwise top openings by one of the three routes, the duct or
room outlet not smaller than the required openings. -/
def smokeEvacuationOk (chimney : Bool) (atTop : Bool) (route : SmokeRoute)
    (openingCm2 shaftCm2 nLifts glazedCm2 glassTenthMm : Nat) : Bool :=
  !chimney || (atTop && smokeAreaOk openingCm2 shaftCm2 nLifts glazedCm2 glassTenthMm &&
    match route with
    | .direct => true
    | .duct s => decide (s ≥ openingCm2)
    | .viaRoom s => decide (s ≥ openingCm2))

/-- For one lift, the 0,07 m² minimum is the governing condition exactly when the shaft area is ≤ 2,8 m². -/
theorem art12_minimum_governs (a s : Nat) (hs : s ≤ 28000) :
    (40 * a ≥ s ∧ a ≥ 700 * 1) ↔ a ≥ 700 := by omega

/-! ## Art. 13 — shaft walls with accesses -/

/-- Source: Decreto 513/1970 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Finish for doorless cars: continuous,
smooth, hard and durable, no plaster, projections/recesses < 5 mm (tenths of mm), each ending in a ramp ≥ 75º or,
if ≤ 1 mm, rounded. -/
def doorlessFinishOk (continuous smooth hardDurable plaster : Bool) (projTenthMm rampDeg : Nat)
    (rounded : Bool) : Bool :=
  continuous && smooth && hardDurable && !plaster && decide (projTenthMm < 50) &&
    (decide (projTenthMm = 0) || decide (rampDeg ≥ 75) || (rounded && decide (projTenthMm ≤ 10)))

/-- Source: Decreto 513/1970 [anexo] art. 13 n.º 1 e n.º 3 (vigor 1900-01-01). Cars with doors: continuous surfaces,
and the n.º 2 finish over at least half the unlocking zone below the landing sills, joined to the wall by a hard
smooth ramp ≥ 60º. -/
def withDoorsFinishOk (continuous finishOkBelowSill : Bool) (extentBelowSillMm unlockZoneMm rampDeg : Nat) :
    Bool :=
  continuous && finishOkBelowSill && decide (2 * extentBelowSillMm ≥ unlockZoneMm) && decide (rampDeg ≥ 60)

/-! ## Art. 15 — common shafts -/

inductive Partition | none | pit2500 | fullHeight
  deriving DecidableEq, Repr

/-- Source: Decreto 513/1970 [anexo] art. 15 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Partition required between
lifts in a common shaft: at least 2,50 m at the pit bottom; full height when a passenger car (or a goods-lift car
whose roof can carry a person) passes less than 30 cm from another car or counterweight. -/
def requiredPartition (sharedShaft isPassengerLift goodsRoofCarriesPerson : Bool) (minGapMm : Nat) : Partition :=
  if !sharedShaft then .none
  else if (isPassengerLift || goodsRoofCarriesPerson) && decide (minGapMm < 300) then .fullHeight
  else .pit2500

/-! ## Art. 16 / 17 — vertical dimensions -/

/-- Source: Decreto 513/1970 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Traction lifts: car run-by d ≥ 0,035 V² m,
minimum 0,25 m (d in mm, v in mm/s: 10⁶ d ≥ 35 v²). -/
def art16CarOk (v d : Nat) : Prop := 1000000 * d ≥ 35 * (v * v) ∧ d ≥ 250

/-- Source: Decreto 513/1970 [anexo] art. 16 n.º 2 e n.º 4 (vigor 1900-01-01). Clearance above the car roof
≥ 1 + 0,035 V² m, required for goods lifts only when a person can stand on the roof. -/
def art16ClearanceOk (applicable : Bool) (v c : Nat) : Prop :=
  applicable = true → 1000000 * c ≥ 1000000000 + 35 * (v * v)

/-- Source: Decreto 513/1970 [anexo] art. 16 n.º 3 (vigor 1900-01-01). Counterweight run-by ≥ 0,035 V² m (no
minimum stated). -/
def art16CounterweightOk (v d : Nat) : Prop := 1000000 * d ≥ 35 * (v * v)

/-- Source: Decreto 513/1970 [anexo] art. 17 n.º 1 e n.º 3 (vigor 1970-11-30). Drum or chain lifts: car run-by beyond
the top stop ≥ 0,16 + 0,65 V² m, minimum 0,25 m; the same formula (no minimum) for the counterweight, if any. -/
def art17CarOk (v d : Nat) : Prop := 1000000 * d ≥ 160000000 + 650 * (v * v) ∧ d ≥ 250

/-- Source: Decreto 513/1970 [anexo] art. 17 n.º 2 e n.º 4 (vigor 1970-11-30). Clearance of 1 m above the roof with
the car on the compressed top buffers; for goods lifts only when a person can stand on the roof. -/
def art17ClearanceOk (applicable : Bool) (c : Nat) : Prop := applicable = true → c ≥ 1000

/-- Source: Decreto 513/1970 [anexo] art. 17 n.º 3 (vigor 1970-11-30). Counterweight run-by from the bottom stop. -/
def art17CounterweightOk (hasCounterweight : Bool) (v d : Nat) : Prop :=
  hasCounterweight = true → 1000000 * d ≥ 160000000 + 650 * (v * v)

theorem art17_car_stricter_than_art16 (v d : Nat) : art17CarOk v d → art16CarOk v d := by
  unfold art17CarOk art16CarOk
  generalize v * v = w
  omega

/-- Up to 2,672 m/s the 0,25 m floor of art. 16 n.º 1 is the binding term. -/
theorem art16_floor_binds (v d : Nat) (hv : v ≤ 2672) : art16CarOk v d ↔ d ≥ 250 := by
  unfold art16CarOk
  have : v * v ≤ 2672 * 2672 := Nat.mul_le_mul hv hv
  generalize v * v = w at *
  omega

/-- From 2,673 m/s the formula 0,035 V² exceeds 0,25 m. -/
theorem art16_formula_binds (v : Nat) (hv : v ≥ 2673) : ¬ art16CarOk v 250 := by
  unfold art16CarOk
  have : v * v ≥ 2673 * 2673 := Nat.mul_le_mul hv hv
  generalize v * v = w at *
  omega

/-- Up to 0,372 m/s the 0,25 m floor of art. 17 n.º 1 is the binding term. -/
theorem art17_floor_binds (v d : Nat) (hv : v ≤ 372) : art17CarOk v d ↔ d ≥ 250 := by
  unfold art17CarOk
  have : v * v ≤ 372 * 372 := Nat.mul_le_mul hv hv
  generalize v * v = w at *
  omega

theorem art17_formula_binds (v : Nat) (hv : v ≥ 373) : ¬ art17CarOk v 250 := by
  unfold art17CarOk
  have : v * v ≥ 373 * 373 := Nat.mul_le_mul hv hv
  generalize v * v = w at *
  omega

/-! ## Art. 19 — pit -/

/-- Source: Decreto 513/1970 [anexo] art. 19 n.º 1 e n.º 2 (vigor 1900-01-01). With the car on compressed buffers,
at least 0,50 m between its lowest part and the pit floor, except goods lifts whose pit admits no person. -/
def pitClearanceOk (isGoodsLift pitAdmitsPerson : Bool) (clearanceMm : Nat) : Bool :=
  (isGoodsLift && !pitAdmitsPerson) || decide (clearanceMm ≥ 500)

/-! ## Art. 22 — machine room location and access -/

/-- Source: Decreto 513/1970 [anexo] art. 22 n.º 3 (vigor 1900-01-01). An auxiliary access stair: fixed or hinged on
a fixed pivot, handrail, width ≥ 0,70 m, slope ≤ 60º, top grips when necessary. -/
def auxStairOk (fixedOrHinged handrail : Bool) (widthMm angleDeg : Nat) (gripsNeeded grips : Bool) : Bool :=
  fixedOrHinged && handrail && decide (widthMm ≥ 700) && decide (angleDeg ≤ 60) && (!gripsNeeded || grips)

/-- Source: Decreto 513/1970 [anexo] art. 22 n.º 1, n.º 2, n.º 3 e n.º 4 (vigor 1900-01-01). Machine room: fenced,
above the shaft as a rule (justified deviation as input), easy safe access by the building stair without foreign
premises; any auxiliary stair meets n.º 3 unless the inspectorate dispenses it for a goods lift. -/
def machineRoomAccessOk (fenced aboveShaftOrJustified easySafeAccess viaBuildingStair noForeignPremises : Bool)
    (usesAuxStair auxOk isGoodsLift dispensed : Bool) : Bool :=
  fenced && aboveShaftOrJustified && easySafeAccess && viaBuildingStair && noForeignPremises &&
    (!usesAuxStair || auxOk || (isGoodsLift && dispensed))

/-! ## Art. 24 — machine room dimensions -/

/-- Source: Decreto 513/1970 [anexo] art. 24 n.º 2 e n.º 3 (vigor 1980-11-12). Passenger-lift machine rooms (and
goods-lift rooms that admit persons): clear height ≥ 1,80 m, ≥ 0,75 m in front of electrical apparatus, 0,30 m for
manual moving of the car. -/
def walkInRoomOk (heightMm frontMm manualMm : Nat) : Bool :=
  decide (heightMm ≥ 1800) && decide (frontMm ≥ 750) && decide (manualMm ≥ 300)

/-- Source: Decreto 513/1970 [anexo] art. 24 n.º 1, n.º 2, n.º 3 e n.º 4 (vigor 1980-11-12). Which dimensional rule
applies: walk-in rule for passenger lifts and walk-in goods-lift rooms; otherwise ≥ 0,75 m free in front of the
organs (from outside) and ≥ 0,60 m in front of the room door. -/
def machineRoomDimsOk (isPassengerLift admitsPersons : Bool) (heightMm frontMm manualMm outsideDoorMm : Nat) : Bool :=
  if isPassengerLift || admitsPersons then walkInRoomOk heightMm frontMm manualMm
  else decide (frontMm ≥ 750) && decide (outsideDoorMm ≥ 600)

/-- Source: Decreto 513/1970 [anexo] art. 24 n.º 2 (vigor 1980-11-12), comentário 1. With motors of ≥ 5,5 kW the
0,30 m space must face the axis of the manual device; below that it may be lateral. -/
def manualSpaceMayBeLateral (motorW : Nat) : Bool := decide (motorW < 5500)

/-! ## Art. 31 — pulley rooms -/

/-- Source: Decreto 513/1970 [anexo] art. 31 n.º 2 (vigor 1970-11-30). Headroom and door height (if any) ≥ 1,20 m. -/
def pulleyRoomHeightOk (headroomMm : Nat) (doorHeightMm : Option Nat) : Bool :=
  decide (headroomMm ≥ 1200) && (match doorHeightMm with | none => true | some h => decide (h ≥ 1200))

/-- Source: Decreto 513/1970 [anexo] art. 31 n.º 3, n.º 4 e n.º 6 (vigor 1970-11-30). Stop switch, lighting with a
switch by the door and a socket are required, except for passenger lifts whose pulley room is reachable only over
the car roof. -/
def pulleyRoomEquipmentRequired (isPassengerLift onlyViaCarRoof : Bool) : Bool :=
  !(isPassengerLift && onlyViaCarRoof)

/-- Source: Decreto 513/1970 [anexo] art. 31 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5 e n.º 6 (vigor 1970-11-30). Compliance
of a separate pulley room: the cross-referred rules (input), height, equipment where required; a floor is not needed
at the top of the shaft. -/
def pulleyRoomOk (integratedInMachineRoom crossRefRulesOk : Bool) (headroomMm : Nat) (doorHeightMm : Option Nat)
    (isPassengerLift onlyViaCarRoof switch lighting socket atShaftTop hasFloor : Bool) : Bool :=
  integratedInMachineRoom ||
    (crossRefRulesOk && pulleyRoomHeightOk headroomMm doorHeightMm &&
      (!pulleyRoomEquipmentRequired isPassengerLift onlyViaCarRoof || (switch && lighting && socket)) &&
      (atShaftTop || hasFloor))

/-! ## Art. 33 / 34 — landing doors -/

/-- Source: Decreto 513/1970 [anexo] art. 33 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Construction: rigid metal
structure in a metal frame; glass/plastic only in visors, one of whose dimensions is ≤ 15 cm. -/
def landingDoorConstructionOk (metalStructureAndFrame glassOnlyInVisors : Bool) (visors : List (Nat × Nat)) :
    Bool :=
  metalStructureAndFrame && glassOnlyInVisors && visors.all (fun (w, h) => decide (w ≤ 150 ∨ h ≤ 150))

/-- Source: Decreto 513/1970 [anexo] art. 33 n.º 4 e n.º 5 (vigor 1900-01-01). Under 30 kgf on 25 cm² the closed,
locked door shows no permanent deformation; for doorless cars the elastic deflection is ≤ 5 mm. Inputs are the
test results (deflection in tenths of mm). -/
def landingDoorTestOk (testForceKgf testAreaCm2 : Nat) (permanentDeformation : Bool) (doorlessCar : Bool)
    (elasticTenthMm : Nat) : Bool :=
  decide (testForceKgf = 30) && decide (testAreaCm2 = 25) && !permanentDeformation &&
    (!doorlessCar || decide (elasticTenthMm ≤ 50))

/-- Source: Decreto 513/1970 [anexo] art. 34 (vigor 1900-01-01). Clear height of passenger-lift landing accesses
≥ 1,95 m. -/
def landingAccessHeightOk (heightMm : Nat) : Bool := decide (heightMm ≥ 1950)

/-! ## Art. 38 — guillotine doors -/

/-- Source: Decreto 513/1970 [anexo] art. 38 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Guillotine doors: finger
protection when panels weigh > 40 kg; with central suspension, a device fixing the upper panel to its guides when it
weighs > 5 kg; automatic guillotine landing doors of passenger lifts need an acoustic signal in the car. -/
def guillotineOk (panelsKg upperPanelKg : Nat) (centralSuspension isPassengerLift automatic : Bool)
    (fingerProtection retentionDevice acousticSignal : Bool) : Bool :=
  (decide (panelsKg ≤ 40) || fingerProtection) &&
    (!centralSuspension || decide (upperPanelKg ≤ 5) || retentionDevice) &&
    (!(isPassengerLift && automatic) || acousticSignal)

/-! ## Art. 39 / 40 — locking and its electrical control -/

/-- Source: Decreto 513/1970 [anexo] art. 39 n.º 2 (vigor 1980-11-12). Half-extension (each side of the landing)
of the unlocking zone: at most 30 cm with automatic doors, 17 cm otherwise. -/
def unlockHalfZoneMaxMm (automaticDoors : Bool) : Nat := if automaticDoors then 300 else 170

/-- Source: Decreto 513/1970 [anexo] art. 39 n.º 2 (vigor 1980-11-12). A declared half-zone is admissible. -/
def unlockZoneOk (automaticDoors : Bool) (halfZoneMm : Nat) : Bool :=
  decide (halfZoneMm ≤ unlockHalfZoneMaxMm automaticDoors)

/-- Snapshot of the car and one landing door for art. 39 n.º 1. -/
structure LandingSnapshot where
  /-- the car is parked at this landing -/
  carParkedHere : Bool
  /-- this landing is the car's destination -/
  isDestination : Bool
  /-- distance of the car sill from this landing sill, mm -/
  sillOffsetMm : Int
  halfZoneMm : Nat

/-- Source: Decreto 513/1970 [anexo] art. 39 n.º 1 a) e c) (vigor 1980-11-12). A landing door may be unlocked only at
the landing where the car is parked, or at the destination once the car sill is within its unlocking zone. -/
def mayBeUnlocked (s : LandingSnapshot) : Bool :=
  s.carParkedHere || (s.isDestination && decide (s.sillOffsetMm.natAbs ≤ s.halfZoneMm))

/-- Source: Decreto 513/1970 [anexo] art. 39 n.º 1 b) (vigor 1980-11-12). The car may start only with every landing
door locked, except in the cases of art. 41. -/
def mayStart (allLocked art41Case : Bool) : Bool := allLocked || art41Case

/-- Source: Decreto 513/1970 [anexo] art. 39 n.º 1 d) (vigor 1980-11-12). Goods lifts with landing sill ≥ 0,60 m
above the floor may leave with that door unlocked, provided it locks before the car sill leaves the zone. -/
def mayLeaveUnlocked (isGoodsLift : Bool) (sillAboveFloorMm : Nat) (locksBeforeLeavingZone : Bool) : Bool :=
  isGoodsLift && decide (sillAboveFloorMm ≥ 600) && locksBeforeLeavingZone

/-- Source: Decreto 513/1970 [anexo] art. 39 n.º 3 e n.º 4 (vigor 1980-11-12). Bolts not opened by gravity;
emergency key kept identified in the machine room; no unlocking left on a closed door; closing spring/weight for
coupled doors. -/
def lockingHardwareOk (gravityProof keyInMachineRoom noResidualUnlock coupledDoors closer : Bool) : Bool :=
  gravityProof && keyInMachineRoom && noResidualUnlock && (!coupledDoors || closer)

/-- Source: Decreto 513/1970 [anexo] art. 40 n.º 1, n.º 4 e n.º 5 (vigor 1980-11-12). The electrical lock control
(n.º 1) and the forced contact separation (n.º 4) are not required for goods lifts whose landing sill is at least
0,60 m above the floor. -/
def lockControlRequired (isGoodsLift : Bool) (sillAboveFloorMm : Nat) : Bool :=
  !(isGoodsLift && decide (sillAboveFloorMm ≥ 600))

/-- Source: Decreto 513/1970 [anexo] art. 40 n.º 6 (vigor 1980-11-12). Passenger lifts, and goods lifts with sill
< 0,60 m, must need at least two abnormal manoeuvres to run with landing doors open. -/
def twoManoeuvreRuleApplies (isGoodsLift : Bool) (sillAboveFloorMm : Nat) : Bool :=
  !isGoodsLift || decide (sillAboveFloorMm < 600)

/-- Source: Decreto 513/1970 [anexo] art. 40 n.º 6 (vigor 1980-11-12). Compliance with n.º 6. -/
def art40n6Ok (isGoodsLift : Bool) (sillAboveFloorMm minAbnormalManoeuvres : Nat) : Bool :=
  !twoManoeuvreRuleApplies isGoodsLift sillAboveFloorMm || decide (minAbnormalManoeuvres ≥ 2)

/-- Source: Decreto 513/1970 [anexo] art. 40 n.º 2 (vigor 1980-11-12). The closure control must prevent movement with
a landing door open, except the cases of art. 41 and of art. 39 n.º 1 c). -/
def movementWithOpenLandingDoorAllowed (art41Case art39cCase : Bool) : Bool := art41Case || art39cCase

/-- For goods lifts, the lock-control exemption (n.º 5) and the two-manoeuvre rule (n.º 6) partition the sill
heights at 0,60 m, with no gap or overlap; and the threshold matches art. 39 n.º 1 d). -/
theorem art40_n5_n6_partition (h : Nat) :
    lockControlRequired true h = twoManoeuvreRuleApplies true h ∧
    (lockControlRequired true h = false ↔ mayLeaveUnlocked true h true = true) := by
  unfold lockControlRequired twoManoeuvreRuleApplies mayLeaveUnlocked
  by_cases h600 : h ≥ 600 <;> simp [h600] <;> omega

theorem unlock_zone_nested (z : Nat) : unlockZoneOk false z = true → unlockZoneOk true z = true := by
  unfold unlockZoneOk unlockHalfZoneMaxMm; simp; omega

/-! ## Art. 41 — movement with doors open -/

/-- Source: Decreto 513/1970 [anexo] art. 41 n.º 1 (vigor 1900-01-01). Re-levelling with car and landing doors open
is allowed within the unlocking zone. -/
def relevelAllowed (sillOffsetMm : Int) (halfZoneMm : Nat) : Bool := decide (sillOffsetMm.natAbs ≤ halfZoneMm)

/-- Source: Decreto 513/1970 [anexo] art. 41 n.º 2 (vigor 1900-01-01). Loading/unloading: the car may rise with doors
open up to 1,60 m above the landing, if the free entry height stays ≥ 1,50 m, under hold-to-run control, at
≤ 0,40 m/s, with a toe guard reaching the landing level. -/
def loadingRiseAllowed (riseMm entryHeightMm speedMmS : Nat) (holdToRun toeGuard : Bool) : Bool :=
  decide (riseMm ≤ 1600) && decide (entryHeightMm ≥ 1500) && holdToRun && decide (speedMmS ≤ 400) && toeGuard

/-- Reading: entry height = landing access height − rise.  At the art. 34 minimum access of 1,95 m the admissible
rise is 0,45 m, not 1,60 m. -/
theorem loading_rise_cap_min_access (rise : Nat) :
    loadingRiseAllowed rise (1950 - rise) 400 true true = true ↔ rise ≤ 450 := by
  unfold loadingRiseAllowed; simp; omega

/-- Reading as above: the 1,60 m cap is reached only when the landing access is at least 3,10 m high. -/
theorem loading_rise_1600_binds_iff (access : Nat) :
    loadingRiseAllowed 1600 (access - 1600) 400 true true = true ↔ access ≥ 3100 := by
  unfold loadingRiseAllowed; simp; omega

/-! ## Art. 42 — passenger-lift car -/

/-- Source: Decreto 513/1970 [anexo] art. 42 n.º 1 (vigor 1980-11-12). Car interior height ≥ 2 m and car access
height at least that of the lowest landing access. -/
def carHeightOk (interiorMm carAccessMm : Nat) (landingAccessesMm : List Nat) : Bool :=
  decide (interiorMm ≥ 2000) && landingAccessesMm.all (fun h => decide (carAccessMm ≥ h)) &&
    !landingAccessesMm.isEmpty

/-- The (missing) table of art. 42 n.º 2: for n persons (1–20), minimum rated load (kg) and maximum car area (cm²). -/
structure CapacityTable where
  minLoadKg : Nat → Nat
  maxAreaCm2 : Nat → Nat

/-- Source: Decreto 513/1970 [anexo] art. 42 n.º 2 (vigor 1980-11-12). Minimum rated load: the table up to 20
persons, n × 75 kg above. -/
def minLoadKg (t : CapacityTable) (n : Nat) : Nat := if n ≤ 20 then t.minLoadKg n else 75 * n

/-- Source: Decreto 513/1970 [anexo] art. 42 n.º 2 (vigor 1980-11-12). Maximum car area: the table up to 20 persons,
area for 20 plus (n − 20) × 0,12 m² (1200 cm²) above. -/
def maxAreaCm2 (t : CapacityTable) (n : Nat) : Nat :=
  if n ≤ 20 then t.maxAreaCm2 n else t.maxAreaCm2 20 + (n - 20) * 1200

/-- Source: Decreto 513/1970 [anexo] art. 42 n.º 2 (vigor 1980-11-12). Capacity, load and area consistent with the
table / extrapolation. -/
def capacityOk (t : CapacityTable) (n loadKg areaCm2 : Nat) : Bool :=
  decide (loadKg ≥ minLoadKg t n) && decide (areaCm2 ≤ maxAreaCm2 t n)

/-- Source: Decreto 513/1970 [anexo] art. 42 n.º 3, n.º 4 e n.º 5 (vigor 1980-11-12). Exemptions: bed lifts of
750–1650 kg with area ≤ 3,64 m², overload start-inhibitor and visual + acoustic signal (n.º 3 waives n.º 2); goods
passenger lifts with those devices and someone answerable for not overloading (n.º 4), and patient lifts likewise
with area ≤ 1,30 m² (n.º 5), may exceed the table area. -/
def art42Ok (t : CapacityTable) (n loadKg areaCm2 : Nat)
    (isBedLift isMainlyGoods isPatientLift overloadInhibitor visualSignal acousticSignal responsible : Bool) :
    Bool :=
  let devices := overloadInhibitor && visualSignal && acousticSignal
  capacityOk t n loadKg areaCm2 ||
    (isBedLift && decide (750 ≤ loadKg ∧ loadKg ≤ 1650) && decide (areaCm2 ≤ 36400) && devices) ||
    ((isMainlyGoods || (isPatientLift && decide (areaCm2 ≤ 13000))) && devices && responsible &&
      decide (loadKg ≥ minLoadKg t n))

theorem maxArea_strictly_increasing_above_20 (t : CapacityTable) (n : Nat) (h : n ≥ 20) :
    maxAreaCm2 t n < maxAreaCm2 t (n + 1) := by
  unfold maxAreaCm2
  by_cases h20 : n ≤ 20
  · have : n = 20 := by omega
    subst this; simp
  · simp [h20, show ¬ (n + 1 ≤ 20) by omega]; omega

theorem minLoad_strictly_increasing_above_20 (t : CapacityTable) (n : Nat) (h : n ≥ 21) :
    minLoadKg t n < minLoadKg t (n + 1) := by
  unfold minLoadKg; simp [show ¬ n ≤ 20 by omega, show ¬ (n + 1 ≤ 20) by omega]

/-! ## Art. 43 — goods-lift car -/

/-- Source: Decreto 513/1970 [anexo] art. 43 (vigor 1900-01-01). Goods-lift car sizes: a) both horizontal dimensions
≤ 1 m and height ≤ 1,20 m; b) the same plan with height > 1,20 m if split by fixed shelves into compartments
≤ 1,20 m; c) one horizontal dimension or the height ≤ 0,30 m. -/
def goodsCarOk (wMm dMm hMm : Nat) (compartmented : Bool) (maxCompartmentMm : Nat) : Bool :=
  (decide (wMm ≤ 1000) && decide (dMm ≤ 1000) && decide (hMm ≤ 1200)) ||
    (decide (wMm ≤ 1000) && decide (dMm ≤ 1000) && decide (hMm > 1200) && compartmented &&
      decide (maxCompartmentMm ≤ 1200)) ||
    decide (wMm ≤ 300 ∨ dMm ≤ 300 ∨ hMm ≤ 300)

/-- A goods-lift car with a horizontal dimension above 1 m must have some dimension of at most 0,30 m. -/
theorem goods_car_wide_needs_thin (w d h m : Nat) (c : Bool) (hw : w > 1000 ∨ d > 1000)
    (ok : goodsCarOk w d h c m = true) : w ≤ 300 ∨ d ≤ 300 ∨ h ≤ 300 := by
  unfold goodsCarOk at ok; simp at ok; omega

/-! ## Art. 46 — doorless cars -/

/-- Source: Decreto 513/1970 [anexo] art. 46 n.º 1 (vigor 1900-01-01). Doorless cars: rated speed ≤ 1 m/s and one
access; two accesses only for bed lifts and mainly-goods lifts at ≤ 0,40 m/s. -/
def doorlessLayoutOk (speedMmS accesses : Nat) (isBedLift isMainlyGoods : Bool) : Bool :=
  decide (speedMmS ≤ 1000) &&
    (decide (accesses = 1) ||
      (decide (accesses = 2) && (isBedLift || isMainlyGoods) && decide (speedMmS ≤ 400)))

/-- Source: Decreto 513/1970 [anexo] art. 46 n.º 2 e n.º 3 (vigor 1900-01-01). Sill trapping device required,
except for mainly-goods lifts at ≤ 0,40 m/s. -/
def sillDeviceRequired (isMainlyGoods : Bool) (speedMmS : Nat) : Bool :=
  !(isMainlyGoods && decide (speedMmS ≤ 400))

/-- Source: Decreto 513/1970 [anexo] art. 46 n.º 1, n.º 2, n.º 3 e n.º 4 (vigor 1900-01-01). Overall doorless-car
compliance (no contact of persons/objects with the shaft walls is a judgment input). -/
def doorlessCarOk (speedMmS accesses : Nat) (isBedLift isMainlyGoods sillDevice noWallContact : Bool) : Bool :=
  doorlessLayoutOk speedMmS accesses isBedLift isMainlyGoods &&
    (!sillDeviceRequired isMainlyGoods speedMmS || sillDevice) && noWallContact

/-- Bed lifts admitted with two accesses at ≤ 0,40 m/s still need the sill device: n.º 3 exempts only goods lifts. -/
theorem bed_lift_two_access_needs_device :
    doorlessLayoutOk 400 2 true false = true ∧ sillDeviceRequired false 400 = true := by decide

/-! ## Art. 47 — car doors (with art. 37 n.º 1) -/

/-- Source: Decreto 513/1970 [anexo] art. 37 n.º 1 a) e b) (vigor 1900-01-01). Automatic doors: kinetic energy at
mean closing speed ≤ 9,8 J (here mJ) and force to hold the door ≤ 15 kgf (here tenths of kgf). -/
def art37LimitsOk (kineticMilliJ holdForceTenthKgf : Nat) : Bool :=
  decide (kineticMilliJ ≤ 9800) && decide (holdForceTenthKgf ≤ 150)

structure CarDoor where
  solid : Bool
  closedMatchesAccess : Bool
  /-- guillotine door of mesh or with mesh panels, mesh in mm (horizontal, vertical) -/
  meshGuillotine : Option (Nat × Nat)
  antiTrap : Bool
  automatic : Bool
  kineticMilliJ : Nat
  holdForceTenthKgf : Nat
  /-- art. 37 n.º 1 c) obstacle-protection device -/
  obstacleDevice : Bool

/-- Source: Decreto 513/1970 [anexo] art. 47 n.º 1, n.º 2, n.º 3, n.º 4 e n.º 5 (vigor 1900-01-01). Passenger-lift
car doors: solid (or mesh guillotine ≤ 1 × 6 cm for mainly-goods lifts), matching the access, anti-trap, automatic
and meeting art. 37 n.º 1 (device c) waived when the landing door is not automatic and the car door closes only after
it); in old buildings the inspectorate may authorize non-automatic, non-solid doors, the shaft walls then meeting
art. 13 n.º 2. -/
def carDoorOk (d : CarDoor) (isMainlyGoods landingDoorAutomatic closesAfterLanding : Bool)
    (oldBuildingAuthorized wallsMeetArt13n2 : Bool) : Bool :=
  let meshOk := match d.meshGuillotine with
    | some (h, v) => isMainlyGoods && decide (h ≤ 10) && decide (v ≤ 60)
    | none => false
  let fillingOk := d.solid || meshOk || (oldBuildingAuthorized && wallsMeetArt13n2)
  let deviceOk := d.obstacleDevice || (!landingDoorAutomatic && closesAfterLanding)
  let motionOk := (d.automatic && art37LimitsOk d.kineticMilliJ d.holdForceTenthKgf && deviceOk) ||
    oldBuildingAuthorized
  d.closedMatchesAccess && d.antiTrap && fillingOk && motionOk

end Law.Acts.Decreto_513_1970.P013
