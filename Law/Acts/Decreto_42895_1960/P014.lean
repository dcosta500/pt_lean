import Law.Common

/-!
# Decreto 42895/1960 (Regulamento de Segurança de Subestações e Postos de Transformação e de Seccionamento),
# anexo arts. 77, 79, 98, 105

## Articles formalized
* art. 77: substations/posts inside buildings also used for other purposes (fire/gas measures, a judgment input);
  transformers in incombustible liquid above 20 kVA need an overpressure safety valve, and, if the cell is not well
  ventilated, either a chimney to the outside on the valve or a gas-absorption device (§ 1); no special precautions
  for incombustible-liquid transformers of at most 20 kVA or for dry-type ones (§ 2).
* art. 79 (corpo): protective grids/nets/balustrades are required in outdoor installations when unprotected live
  parts are less than `220 cm + 1 cm/kV` (minimum 2,50 m) above the floor.
* art. 98: battery insulators; insulation of the supports from the ground (open vessel and > 50 V); arrangement
  against simultaneous touch of parts with more than 250 V between them; insulating floor when the battery voltage
  exceeds 250 V; electrolyte precautions (judgment).
* art. 105: earthing and short-circuit when the sectioning cannot be completely assured; conductors of at least
  10 mm²; earthing allowed only when not dangerous or after the operator has certified the sectioning.

## Modelling choices and readings
* Distances in whole centimetres, service voltage in whole kilovolts, battery voltage in volts, power in kVA,
  conductor section in mm², all `Nat`. "Menos de" is strict (`<`); "superior a" is strict (`>`); "não superior a" is `≤`.
* Art. 79: the threshold is `max (220 + kV) 250` cm; the guard is required iff the height is strictly below it.
* Art. 77 §§ 1-2 speak only of incombustible-liquid and dry-type transformers; other types (e.g. mineral oil) get
  no rule from this article (`TransformerKind.other` yields no obligation here).
* Judgments ("medidas convenientes", "bem ventilada", "precauções adequadas", "não ofereça perigo") are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* Art. 79: the 2,50 m minimum binds exactly for service voltages up to 30 kV (`art79_minimum_binds_iff`); the
  threshold is monotone in the voltage (`art79_threshold_mono`).
* Art. 79 § único and art. 74: the table of the distance `d` is "(ver documento original)" in the DB; the
  `d`, `d + 100`, `d + 1000` scheme (art. 74, read from the DB) is encoded with `d` as a parameter.
* Art. 98: a sealed-vessel battery above 250 V needs an insulating floor but not insulated supports
  (`art98_floor_without_support_isolation`); for open vessels the floor rule implies the support rule.
* Art. 105: where the sectioning cannot be assured, the operation is dangerous and the operator cannot certify it,
  the corpo requires earthing that § 2 forbids (`art105_required_but_forbidden`); read as "the work may not proceed",
  not as a contradiction. Comments are recommendations and are not encoded.
* Art. 77 § 2 "não serão exigidas precauções especiais" is read as relieving only the § 1 valve/chimney duties, not
  the corpo's fire/gas measures for mixed-use buildings.
-/

namespace Law.Acts.Decreto_42895_1960.P014

/-! ## Art. 77 -/

inductive TransformerKind where
  | incombustibleLiquid
  | dry
  | other
  deriving DecidableEq, Repr

/-- Source: Decreto 42895/1960 [anexo] art. 77 (vigor 1900-01-01). A post/substation may be installed in a building
also used for other purposes only with suitable measures against fire and harmful gases (judgment input). -/
def art77_mixedUseAllowed (mixedUseBuilding fireGasMeasures : Bool) : Bool :=
  !mixedUseBuilding || fireGasMeasures

/-- Source: Decreto 42895/1960 [anexo] art. 77 § 1 (vigor 1900-01-01). Overpressure safety valve required for
incombustible-liquid transformers above 20 kVA. -/
def art77_valveRequired (kind : TransformerKind) (kVA : Nat) : Bool :=
  kind == .incombustibleLiquid && kVA > 20

/-- Equipment of a transformer relevant to art. 77 § 1. -/
structure Art77Equipment where
  safetyValve : Bool
  valveToChimney : Bool
  gasAbsorption : Bool

/-- Source: Decreto 42895/1960 [anexo] art. 77 §§ 1-2 (vigor 1900-01-01). Compliance of the transformer equipment:
above 20 kVA in incombustible liquid, a valve, and if the cell is not well ventilated, a chimney on the valve or a
gas-absorption device; otherwise (≤ 20 kVA or dry type) no special precaution. -/
def art77_equipmentOk (kind : TransformerKind) (kVA : Nat) (wellVentilated : Bool) (e : Art77Equipment) : Bool :=
  if art77_valveRequired kind kVA then
    e.safetyValve && (wellVentilated || (e.valveToChimney || e.gasAbsorption))
  else true

/-- Dry-type transformers never have art. 77 § 1 duties, whatever the power. -/
theorem art77_dry_always_ok (kVA : Nat) (v : Bool) (e : Art77Equipment) :
    art77_equipmentOk .dry kVA v e = true := by
  simp [art77_equipmentOk, art77_valveRequired]

/-- The § 1 / § 2 cut at 20 kVA leaves no gap: at most 20 kVA nothing is required, above it the valve is. -/
theorem art77_cut (kVA : Nat) :
    art77_valveRequired .incombustibleLiquid kVA = true ↔ 20 < kVA := by
  simp [art77_valveRequired]

/-! ## Art. 79 (and the art. 74 distance scheme) -/

/-- Source: Decreto 42895/1960 [anexo] art. 79 (vigor 1900-01-01). Height threshold in cm: 220 cm + 1 cm per kV of
service voltage, with a minimum of 2,50 m. -/
def art79_threshold (kV : Nat) : Nat := max (220 + kV) 250

/-- Source: Decreto 42895/1960 [anexo] art. 79 (vigor 1900-01-01). Protective grids, nets or balustrades are required
when unprotected high-voltage parts are less than the threshold above the floor. -/
def art79_guardRequired (kV heightCm : Nat) (insulated : Bool) : Bool :=
  !insulated && decide (heightCm < art79_threshold kV)

/-- Source: Decreto 42895/1960 [anexo] art. 79 § único, art. 74 a)-c) (vigor 1900-01-01). Minimum distances (mm)
d, d + 100 and d + 1000 by obstacle class; `d` comes from a table missing in the DB, so it is a parameter. -/
inductive Art74Obstacle where
  | wallOrEarthed   -- a)
  | doorOrFence     -- b)
  | gateOrBalustrade -- c)
  deriving DecidableEq, Repr

/-- Source: Decreto 42895/1960 [anexo] art. 79 § único, art. 74 a)-c) (vigor 1900-01-01). Minimum distance in mm
given the tabled `d`. -/
def art79_minDistance (d : Nat) : Art74Obstacle → Nat
  | .wallOrEarthed => d
  | .doorOrFence => d + 100
  | .gateOrBalustrade => d + 1000

theorem art79_minimum_binds_iff (kV : Nat) : art79_threshold kV = 250 ↔ kV ≤ 30 := by
  unfold art79_threshold; omega

theorem art79_threshold_mono {a b : Nat} (h : a ≤ b) : art79_threshold a ≤ art79_threshold b := by
  unfold art79_threshold; omega

/-- A higher service voltage never removes the guard obligation at a given height. -/
theorem art79_guard_mono {a b h : Nat} {ins : Bool} (hab : a ≤ b)
    (g : art79_guardRequired a h ins = true) : art79_guardRequired b h ins = true := by
  have := art79_threshold_mono hab
  simp [art79_guardRequired] at *
  exact ⟨g.1, by omega⟩

/-! ## Art. 98 -/

/-- Battery data for art. 98. -/
structure Battery where
  volts : Nat
  openVessel : Bool

/-- Source: Decreto 42895/1960 [anexo] art. 98 (vigor 1900-01-01). Supports must be insulated from the ground for
open-vessel batteries above 50 V. -/
def art98_supportIsolationRequired (b : Battery) : Bool := b.openVessel && b.volts > 50

/-- Source: Decreto 42895/1960 [anexo] art. 98 (vigor 1900-01-01). An insulating floor around the battery is
required when its voltage exceeds 250 V. -/
def art98_insulatingFloorRequired (b : Battery) : Bool := b.volts > 250

/-- Source: Decreto 42895/1960 [anexo] art. 98 (vigor 1900-01-01). Two organs must not be simultaneously touchable
by inadvertence when the voltage between them exceeds 250 V. -/
def art98_touchArrangementOk (voltsBetween : Nat) (simultaneouslyTouchable : Bool) : Bool :=
  !(simultaneouslyTouchable && voltsBetween > 250)

/-- Facts of a battery installation for art. 98. -/
structure Art98Install where
  insulatorsFromSupports : Bool
  supportsIsolated : Bool
  insulatingFloor : Bool
  electrolytePrecautions : Bool   -- judgment: "precauções adequadas"
  worstTouchablePairVolts : Nat   -- largest voltage between simultaneously touchable organs (0 if none)

/-- Source: Decreto 42895/1960 [anexo] art. 98 (vigor 1900-01-01). Overall compliance of a battery installation. -/
def art98_compliant (b : Battery) (i : Art98Install) : Bool :=
  i.insulatorsFromSupports
  && (!art98_supportIsolationRequired b || i.supportsIsolated)
  && (!art98_insulatingFloorRequired b || i.insulatingFloor)
  && art98_touchArrangementOk i.worstTouchablePairVolts true
  && i.electrolytePrecautions

theorem art98_floor_without_support_isolation :
    art98_insulatingFloorRequired ⟨300, false⟩ = true ∧
    art98_supportIsolationRequired ⟨300, false⟩ = false := by decide

theorem art98_open_floor_implies_support (b : Battery) (ho : b.openVessel = true)
    (h : art98_insulatingFloorRequired b = true) : art98_supportIsolationRequired b = true := by
  simp [art98_insulatingFloorRequired, art98_supportIsolationRequired, ho] at *
  omega

/-! ## Art. 105 -/

/-- Source: Decreto 42895/1960 [anexo] art. 105 (vigor 1900-01-01). Earthing and short-circuit at or near the work
site are required when the sectioning of the part being worked on cannot be completely assured. -/
def art105_earthingRequired (sectioningAssured : Bool) : Bool := !sectioningAssured

/-- Source: Decreto 42895/1960 [anexo] art. 105 § 1 (vigor 1900-01-01). Earthing and short-circuit conductors must
have a section of at least 10 mm². -/
def art105_conductorOk (sectionMm2 : Nat) : Bool := decide (10 ≤ sectionMm2)

/-- Source: Decreto 42895/1960 [anexo] art. 105 § 2 (vigor 1900-01-01). Earthing may be made only when the operation
is not dangerous or after the operator has certified that the part is effectively sectioned. -/
def art105_earthingPermitted (operationSafe operatorCertified : Bool) : Bool :=
  operationSafe || operatorCertified

/-- Source: Decreto 42895/1960 [anexo] art. 105 corpo, §§ 1-2 (vigor 1900-01-01). Whether work may proceed: if
earthing is required it must be permitted and made with conductors of at least 10 mm². -/
def art105_workMayProceed (sectioningAssured operationSafe operatorCertified : Bool) (sectionMm2 : Nat) : Bool :=
  !art105_earthingRequired sectioningAssured
  || (art105_earthingPermitted operationSafe operatorCertified && art105_conductorOk sectionMm2)

theorem art105_required_but_forbidden :
    art105_earthingRequired false = true ∧ art105_earthingPermitted false false = false ∧
    ∀ s, art105_workMayProceed false false false s = false := by
  refine ⟨rfl, rfl, fun s => ?_⟩
  simp [art105_workMayProceed, art105_earthingRequired, art105_earthingPermitted]

end Law.Acts.Decreto_42895_1960.P014
