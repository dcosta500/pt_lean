import Law.Common

/-!
# Decreto-Lei n.º 349-C/83 (REBAP) — batch 035

## Validity
DL 95/2019 art. 18 n.º 2 b) revoked the REBAP «no que diz respeito à aplicação a estruturas de betão
para edifícios», from 2019-11-15 (120 days after the publication of 2019-07-18, art. 21). For
buildings this module formalizes the text before the revocation; for other structures the REBAP is
not revoked.

## Articles formalized
Context `decreto`: 160 (cutting and bending of prestressing tendons), 176 (maintenance and
recommended inspection periodicity). Nothing triaged.

## Modelling choices and readings
* Art. 160.1: mechanical cutting is the preferred method and always admissible; oxy-acetylene torch cutting is
  admissible only with excess oxygen, precautions against flame contact with anchorages or other cables, and a distance
  "não inferior a cerca de 30 mm" from the anchorage. "cerca de" is approximate: the distance threshold is the
  parameter `torchMinDistanceMm` (30 mm as default) so a caller may apply a tolerance. Methods other than these two
  are not addressed by the text and are not modelled.
* Art. 160.1 second paragraph "deve ser evitado" (cutting under tension) is a recommendation, encoded as a separate
  check (`cutAvoidsTension`), not as a ban.
* Art. 160.2: bending is admissible only in special prestressing processes that require it, following the process
  specification, by mechanical means, at constant speed, with a constant radius (all `Bool` inputs). Unbending is
  never permitted.
* Art. 176.3: the periodicity table is a recommendation ("podem ser recomendadas") for ordinary structures not in
  particularly aggressive environments; outside that scope the table gives nothing (`none`). Periods in whole years.
* Art. 176.3: whether the causes were investigated and whether the repaired structure is safe are
  judgments, inputs of `repairCompliant`.

## Findings
None.

## Left out
Of art. 176: the duties to keep the structure fit and to inspect it regularly (176.1, 176.2), what
to look for in the inspections and the factors of their periodicity (176.2), and the plates with
the maximum loads, which «poderá ser conveniente» to place (176.3). They have no condition to
decide.

## Theorems
* `railway_within_road`: the railway-bridge range is contained in the road-bridge range.
* `road_industrial_meet_at_5`: road bridges and industrial buildings share exactly the 5-year period.
* `housing_longest`: housing's period is at least the maximum of every other class.
* `unbending_never`: unbending is never admissible.
* `torch_too_close`: a torch cut nearer than the threshold is inadmissible whatever the precautions.
-/

namespace Law.Acts.DL_349_C_1983.P035

/-! ## Art. 160 -/

/-- Cutting methods named in art. 160.1. -/
inductive CutMethod
  | mechanical          -- discos abrasivos, serras de aço rápido, etc.
  | oxyAcetyleneTorch
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 160 n.º 1 (vigor 1900-01-01). Approximate minimum torch distance to the anchorage ("cerca de 30 mm"), in mm. -/
def torchMinDistanceMm : Nat := 30

/-- Facts about a cut of a prestressing tendon. -/
structure Cut where
  method : CutMethod
  excessOxygen : Bool
  flameContactPrecautions : Bool
  distanceToAnchorageMm : Nat
  underTension : Bool

/-- Source: DL 349-C/1983 [decreto] art. 160 n.º 1 (vigor 1900-01-01). Admissible cutting method: mechanical always; torch only with excess oxygen, precautions and distance ≥ ~30 mm. -/
def cutMethodAdmissible (c : Cut) (minDist : Nat := torchMinDistanceMm) : Bool :=
  match c.method with
  | .mechanical => true
  | .oxyAcetyleneTorch =>
      c.excessOxygen && c.flameContactPrecautions && decide (c.distanceToAnchorageMm ≥ minDist)

/-- Source: DL 349-C/1983 [decreto] art. 160 n.º 1 (vigor 1900-01-01). Recommendation: cutting of tendons under tension should be avoided. -/
def cutAvoidsTension (c : Cut) : Bool := !c.underTension

/-- Bending/unbending operation on a prestressing tendon. -/
inductive BendOp | bend | unbend
  deriving DecidableEq, Repr

structure Bending where
  op : BendOp
  specialProcessRequiresBending : Bool
  followsProcessSpec : Bool
  mechanicalMeans : Bool
  constantSpeed : Bool
  constantRadius : Bool

/-- Source: DL 349-C/1983 [decreto] art. 160 n.º 2 (vigor 1900-01-01). Bending only in special processes requiring it, per spec, mechanically, at constant speed and radius; unbending never. -/
def bendingAdmissible (b : Bending) : Bool :=
  match b.op with
  | .unbend => false
  | .bend => b.specialProcessRequiresBending && b.followsProcessSpec && b.mechanicalMeans
      && b.constantSpeed && b.constantRadius

theorem unbending_never (b : Bending) (h : b.op = .unbend) : bendingAdmissible b = false := by
  simp [bendingAdmissible, h]

/-- A torch cut too close to the anchorage is never admissible, whatever the precautions. -/
theorem torch_too_close (c : Cut) (h : c.method = .oxyAcetyleneTorch)
    (hd : c.distanceToAnchorageMm < torchMinDistanceMm) : cutMethodAdmissible c = false := by
  simp [cutMethodAdmissible, h]
  intro _ _; omega

/-! ## Art. 176 -/

/-- Structure classes in the art. 176.3 table. -/
inductive StructureClass
  | housing | industrial | roadBridge | railwayBridge
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 176 n.º 3 (vigor 1900-01-01). Recommended inspection period range (min, max) in years. -/
def periodRange : StructureClass → Nat × Nat
  | .housing => (10, 10)
  | .industrial => (5, 10)
  | .roadBridge => (1, 5)
  | .railwayBridge => (1, 2)

/-- Source: DL 349-C/1983 [decreto] art. 176 n.º 3 (vigor 1900-01-01). Whether a period (years) is within the recommendation; the table applies only to ordinary structures not in particularly aggressive environments (else `none`). -/
def periodWithinRecommendation (k : StructureClass) (ordinary aggressiveEnv : Bool)
    (years : Nat) : Option Bool :=
  if ordinary && !aggressiveEnv then
    some (decide ((periodRange k).1 ≤ years ∧ years ≤ (periodRange k).2))
  else none

/-- Source: DL 349-C/1983 [decreto] art. 176 n.º 2 (vigor 1900-01-01). Year by which the next regular inspection is due, given the last one and the chosen period. -/
def nextInspectionDue (lastYear periodYears : Nat) : Nat := lastYear + periodYears

/-- Source: DL 349-C/1983 [decreto] art. 176 n.º 3 (vigor 1900-01-01). After a deficiency, causes must be investigated and the repaired structure must meet regulatory safety for the intended use. -/
def repairCompliant (deficiencyFound causesInvestigated meetsSafetyAfterRepair : Bool) : Bool :=
  !deficiencyFound || (causesInvestigated && meetsSafetyAfterRepair)

theorem ranges_nonempty (k : StructureClass) : (periodRange k).1 ≤ (periodRange k).2 := by
  cases k <;> decide

theorem railway_within_road (y : Nat)
    (h : periodWithinRecommendation .railwayBridge true false y = some true) :
    periodWithinRecommendation .roadBridge true false y = some true := by
  simp [periodWithinRecommendation, periodRange] at *
  omega

theorem road_industrial_meet_at_5 (y : Nat) :
    (periodWithinRecommendation .roadBridge true false y = some true ∧
     periodWithinRecommendation .industrial true false y = some true) ↔ y = 5 := by
  simp [periodWithinRecommendation, periodRange]
  omega

theorem housing_longest (k : StructureClass) : (periodRange k).2 ≤ (periodRange .housing).1 := by
  cases k <;> decide

end Law.Acts.DL_349_C_1983.P035
