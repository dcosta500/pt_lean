/-!
# DL 132/2002 (anexo) art. 447 — geometric visibility of the non-triangular side reflector

Articles formalized:
* art. 447 n.º 1 and n.º 2 (geometric visibility angles), in Subsecção XIII, whose neighbouring
  art. 446 deals with the "reflector lateral não triangular".

Modelling choices:
* Angles are whole degrees (`Nat`), heights whole millimetres (`Nat`).
* «devem ter 30º» / «devem ter 15º» are read as the minimum field of visibility the device must
  cover: a measured field complies when it is at least the required angle.
* n.º 2 reduction: «podendo o ângulo vertical abaixo da horizontal ser reduzido a 5º, se a altura
  do reflector acima do solo for inferior a 750 mm» — strict inequality (750 mm itself does not
  qualify). The reduction is optional ("podendo"), so the required downward angle is 5º when the
  condition holds and 15º otherwise; a 15º field always complies.
* For context, the mounting-height range of art. 446 n.º 2 (300 mm to 900 mm) is defined locally,
  read from the DB, to show that both branches of n.º 2 are reachable for a correctly mounted
  reflector.

Findings: none.
-/

namespace Law.Acts.DL_132_2002.P035

/-- Source: DL 132/2002 [anexo] art. 447 n.º 1 (vigor 1900-01-01). Horizontal angle, forwards and rearwards: 30º. -/
def horizontalAngleDeg : Nat := 30

/-- Source: DL 132/2002 [anexo] art. 447 n.º 2 (vigor 1900-01-01). Vertical angle above the horizontal: 15º. -/
def verticalUpAngleDeg : Nat := 15

/-- Source: DL 132/2002 [anexo] art. 447 n.º 2 (vigor 1900-01-01). Height threshold (mm) below which the downward angle may be reduced. -/
def reducedHeightThresholdMm : Nat := 750

/-- Source: DL 132/2002 [anexo] art. 447 n.º 2 (vigor 1900-01-01). Required vertical angle below the horizontal: 5º if the reflector is lower than 750 mm above the ground, 15º otherwise. -/
def verticalDownAngleDeg (heightMm : Nat) : Nat :=
  if heightMm < reducedHeightThresholdMm then 5 else 15

/-- A measured visibility field of the reflector (whole degrees). -/
structure VisibilityField where
  forwardDeg  : Nat
  rearwardDeg : Nat
  upDeg       : Nat
  downDeg     : Nat
  deriving Repr, DecidableEq

/-- Source: DL 132/2002 [anexo] art. 447 n.º 1 e n.º 2 (vigor 1900-01-01). Compliance of a measured field with the geometric-visibility angles, given the reflector's height above the ground. -/
def complies (f : VisibilityField) (heightMm : Nat) : Bool :=
  decide (horizontalAngleDeg ≤ f.forwardDeg) && decide (horizontalAngleDeg ≤ f.rearwardDeg) &&
  decide (verticalUpAngleDeg ≤ f.upDeg) && decide (verticalDownAngleDeg heightMm ≤ f.downDeg)

/-- Source: DL 132/2002 [anexo] art. 446 n.º 2 (vigor 1900-01-01). Mounting height of the non-triangular side reflector: at least 300 mm and at most 900 mm above the ground. -/
def heightAllowed (heightMm : Nat) : Bool :=
  decide (300 ≤ heightMm) && decide (heightMm ≤ 900)

/-- The downward requirement never exceeds the upward one and is at least 5º. -/
theorem verticalDown_bounds (h : Nat) :
    5 ≤ verticalDownAngleDeg h ∧ verticalDownAngleDeg h ≤ verticalUpAngleDeg := by
  unfold verticalDownAngleDeg verticalUpAngleDeg
  split <;> omega

/-- Requirement is monotone in height: a higher reflector never needs a smaller downward angle. -/
theorem verticalDown_monotone {h₁ h₂ : Nat} (hle : h₁ ≤ h₂) :
    verticalDownAngleDeg h₁ ≤ verticalDownAngleDeg h₂ := by
  unfold verticalDownAngleDeg reducedHeightThresholdMm
  split <;> split <;> omega

/-- Cliff at 750 mm: 749 mm qualifies for the 5º reduction, 750 mm does not. -/
theorem cliff_at_750 : verticalDownAngleDeg 749 = 5 ∧ verticalDownAngleDeg 750 = 15 := by
  decide

/-- The reduction is optional: a field meeting the full 15º downward angle complies at any height. -/
theorem full_field_complies_any_height (f : VisibilityField) (h : Nat)
    (hf : 30 ≤ f.forwardDeg) (hr : 30 ≤ f.rearwardDeg) (hu : 15 ≤ f.upDeg) (hd : 15 ≤ f.downDeg) :
    complies f h = true := by
  have := (verticalDown_bounds h).2
  unfold verticalUpAngleDeg at this
  simp [complies, horizontalAngleDeg, verticalUpAngleDeg]
  omega

/-- Both branches of n.º 2 are reachable within the mounting range of art. 446 n.º 2. -/
theorem both_branches_within_mounting_range :
    (heightAllowed 300 = true ∧ verticalDownAngleDeg 300 = 5) ∧
    (heightAllowed 900 = true ∧ verticalDownAngleDeg 900 = 15) := by
  decide

end Law.Acts.DL_132_2002.P035
