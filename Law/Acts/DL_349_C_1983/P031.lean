import Law.Common

/-!
# DL 349-C/1983 — REBAP (reinforced and prestressed concrete), batch 031

## Validity
DL 95/2019 art. 18 n.º 2 b) revoked the REBAP «no que diz respeito à aplicação a estruturas de betão
para edifícios», from 2019-11-15 (120 days after the publication of 2019-07-18, art. 21). For
buildings this module formalizes the text before the revocation; for other structures the REBAP is
not revoked.

## Articles formalized ([decreto])
1 (scope: excluded structures, light / very dense concrete, LNEC homologation),
13 (B15 only for minor structures, prestressed ≥ B30), 14 (300 kg/m³ cement floor, design as B15),
15 (test specimens and 28-day age), 17 (Poisson coefficient, modulus adjustments of the commentary),
22 (identification marks, welded-mesh geometry, f_t/f_y ≥ 1,05, weld shear ≥ 0,3 of yield force),
25 (γ_s = 1,15, bilinear design diagram, strain domain), 28 (relaxation tests and default relaxation),
33 (behaviour coefficients for current buildings and bridges, −30 % for post-earthquake operability, floor 1),
36 (maximum initial prestress), 44 (upper / lower characteristic prestress, losses ∓30 %),
47 (S_d ≤ R_d, reductions of γ_g, γ_c / γ_s), 48 (plastic analysis of slabs), 49 (moment redistribution
in frames), 50 (±25 % redistribution in continuous slabs), 52 (ultimate strain limits).

Triaged: art. 3 (spent transitional window), 16 (Quadro II missing), 21 and 26 (characterisation lists
referred to standards).

## Modelling choices and readings
* The REBAP text in the DB interleaves the operative numbered paragraphs with the official commentary
  (unnumbered). Numbers taken from the commentary are flagged as such in each docstring.
* Units: stresses in MPa (`Nat`/`Int`), strains in microstrain (10⁻⁶), ratios such as x/d, δ and ν in
  thousandths, coefficients (γ, q) in hundredths. Divisions by γ are kept exact by cross-multiplication.
* Concrete classes are identified by their number (B15 = 15, B30 = 30, B40 = 40); Quadro I itself is
  "ver documento original", so no class list is assumed.
* Art. 14.2 "deve ser sempre considerado como pertencendo à classe B15" is read as making art. 13.3
  (B15 only in structures of minor importance) and 13.4 (prestressed ≥ B30) apply; then concrete without a
  prior mix study or without acceptance tests is confined to minor non-prestressed structures
  (`untested_concrete_confined`). This is the evident design of the text, not a finding.
* Art. 28 commentary: below 0,5 f_pu the linear rule "anula-se" is read as zero relaxation; at or above
  0,8 f_pu the simplified estimate is not available (`none`).
* Art. 33.4: 30 % reduction then floor at 1,00; all table values are multiples of 0,10 so the reduction is exact.
* Art. 49: the δ lower bound only matters when moments are actually redistributed; δ = 1 (no
  redistribution) with x/d above the bound is not treated as a violation (`redistribution_feasible_iff`).
* Art. 50 / 48 b): moments are magnitudes of the same sign.

## Notes (not findings)
* Art. 49: redistribution is possible at all only for x/d ≤ 0,448 (classes ≤ B40) or x/d ≤ 0,352
  (other classes) — `redistribution_feasible_iff`, `redistribution_feasible_iff_high`.
* Art. 50 window [0,75; 1,25]·M_el lies inside the art. 48 b) plastic window [0,5; 1,25]·M_el
  (`slab_elastic_window_in_plastic`); consistent.
* Art. 33.4: the floor makes the effective reduction smaller than 30 % for bridges absorbing energy by
  shear in the piers (normal ductility, 1,4 → 1,0) and by the abutments (1,2 → 1,0) — `operational_floor_binds`.
* Art. 52 commentary: the 3/7-depth pivot at 2‰ follows from ε_c1 = 3,5‰ − ¾ ε_c2 (`pivot_three_sevenths`),
  and the limit is continuous at the boundary between partly and wholly compressed sections.
* Art. 28 commentary reads "t₂ superior a 100 h" against "t₁ não menor que 1000 h": likely a slip for
  1000 h; the power law (non-linear) is not formalized, only its parameters.
* Art. 15 "15 em de diâmetro" is a DB OCR slip for "15 cm".

## Findings
None.

## Left out
Quadros I, II, III, V and figure 2 (images); the CEB curvilinear diagram and the relaxation power law
(non-integer exponents); the biaxial-bending interaction formula (exponent α); §9.5 RSA corrections.
-/

namespace Law.Acts.DL_349_C_1983.P031

/-! ## Art. 1 — scope -/

/-- Inputs describing a structure for the scope test of art. 1. -/
structure ScopeInput where
  /-- "acções térmicas muito mais intensas do que as de natureza climática" (judgment; ~80 ºC per commentary). -/
  extremeThermal : Bool
  mixedSteelConcrete : Bool
  /-- density of the concrete, kg/m³ -/
  density : Nat
  prestressed : Bool
  unbondedTendons : Bool
  /-- prestress not produced by tensioned tendons -/
  prestressNotByTensionedTendons : Bool
  deriving Repr

/-- Source: DL 349-C/1983 [decreto] art. 1 n.º 1.2 (vigor 1900-01-01). Light / very dense concrete: density below 2000 or above 2800 kg/m³ (commentary). -/
def normalWeight (density : Nat) : Bool := 2000 ≤ density && density ≤ 2800

/-- Source: DL 349-C/1983 [decreto] art. 1 n.º 1.2 (vigor 1900-01-01). The structure is within the REBAP: none of the excluded kinds. -/
def inScope (s : ScopeInput) : Bool :=
  !s.extremeThermal && !s.mixedSteelConcrete && normalWeight s.density &&
  !(s.prestressed && (s.unbondedTendons || s.prestressNotByTensionedTendons))

/-- Source: DL 349-C/1983 [decreto] art. 1 n.º 1.3 (vigor 1900-01-01). Industrialised non-traditional construction processes need LNEC homologation, case by case. -/
def processAllowed (industrialisedNonTraditional lnecHomologation : Bool) : Bool :=
  !industrialisedNonTraditional || lnecHomologation

/-! ## Arts. 13–14 — concrete classes and cement content -/

/-- Source: DL 349-C/1983 [decreto] art. 14 n.º 14.2 (vigor 1900-01-01). Without a prior mix study or without acceptance tests the cement content must be ≥ 300 kg/m³ (besides the RBLH minimum, a parameter). -/
def cementOk (priorStudy acceptanceTests : Bool) (rblhMin cement : Nat) : Bool :=
  rblhMin ≤ cement && ((priorStudy && acceptanceTests) || 300 ≤ cement)

/-- Source: DL 349-C/1983 [decreto] art. 14 n.º 14.2 (vigor 1900-01-01). Class used for design: B15 whenever the mix study or the acceptance tests are missing. -/
def designClass (priorStudy acceptanceTests : Bool) (declared : Nat) : Nat :=
  if priorStudy && acceptanceTests then declared else 15

/-- Source: DL 349-C/1983 [decreto] art. 13 n.º 13.3 (vigor 1900-01-01). B15 concrete only in structures of minor importance; dispensed of mix study and acceptance tests if the 14.2 condition (≥ 300 kg/m³) holds. -/
def classAllowedForImportance (cls : Nat) (minorStructure : Bool) : Bool :=
  cls != 15 || minorStructure

/-- Source: DL 349-C/1983 [decreto] art. 13 n.º 13.3 (vigor 1900-01-01). B15 concrete may skip the mix study and acceptance tests when cement ≥ 300 kg/m³. -/
def b15TestsDispensed (cls cement : Nat) : Bool := cls == 15 && 300 ≤ cement

/-- Source: DL 349-C/1983 [decreto] art. 13 n.º 13.4 (vigor 1900-01-01). No class below B30 in prestressed elements. -/
def classAllowedForPrestress (cls : Nat) (prestressed : Bool) : Bool :=
  !prestressed || 30 ≤ cls

/-- Source: DL 349-C/1983 [decreto] art. 13 n.º 13.1 (vigor 1900-01-01). Concrete use check combining 13.1 (type B, also BD in aggressive environment), 13.3, 13.4 and 14.2. -/
def concreteUseOk (typeB typeBD aggressive priorStudy tests minor prestressed : Bool)
    (declared rblhMin cement : Nat) : Bool :=
  typeB && (!aggressive || typeBD) && cementOk priorStudy tests rblhMin cement &&
  classAllowedForImportance (designClass priorStudy tests declared) minor &&
  classAllowedForPrestress (designClass priorStudy tests declared) prestressed

/-- Concrete without a mix study or acceptance tests may only be used in minor, non-prestressed structures
(reading: 14.2's "considered B15" triggers 13.3 and 13.4). -/
theorem untested_concrete_confined (typeB typeBD aggressive study tests minor pre : Bool)
    (declared rblhMin cement : Nat) (h : (study && tests) = false)
    (ok : concreteUseOk typeB typeBD aggressive study tests minor pre declared rblhMin cement = true) :
    minor = true ∧ pre = false ∧ 300 ≤ cement := by
  cases study <;> cases tests <;> cases minor <;> cases pre <;>
    simp_all [concreteUseOk, designClass, classAllowedForImportance, classAllowedForPrestress, cementOk]

/-! ## Art. 15 — compressive strength tests -/

inductive Specimen where
  | cube (edgeMm : Nat)
  | cylinder (diameterMm heightMm : Nat)
  | other
  deriving Repr, DecidableEq

/-- Source: DL 349-C/1983 [decreto] art. 15 (vigor 1900-01-01). Compressive strength by 20 cm cubes or 15×30 cm cylinders; other specimens only in special cases with proper conversion (commentary); classification tests at 28 days. -/
def classificationTestOk (s : Specimen) (ageDays : Nat) (specialCaseConverted : Bool) : Bool :=
  ageDays == 28 &&
  match s with
  | .cube e => e == 200 || specialCaseConverted
  | .cylinder d h => (d == 150 && h == 300) || specialCaseConverted
  | .other => specialCaseConverted

/-! ## Art. 17 — elastic constants -/

/-- Source: DL 349-C/1983 [decreto] art. 17 n.º 17.2 (vigor 1900-01-01). Poisson coefficient (thousandths): 0,2 uncracked, 0 when tensioned concrete is taken as cracked; 0,2 in current applications. -/
def poisson (crackedTension : Bool) : Nat := if crackedTension then 0 else 200

/-- Source: DL 349-C/1983 [decreto] art. 17 n.º 17.2 (vigor 1900-01-01). Admissible range of ν: between 0 and 0,2. -/
def poissonAdmissible (nu : Nat) : Bool := nu ≤ 200

/-- Source: DL 349-C/1983 [decreto] art. 17 n.º 17.1 (vigor 1900-01-01). Commentary: f_cm,28 = f_ck + 8 MPa (cylinders). -/
def fcm28 (fck : Nat) : Nat := fck + 8

/-- Source: DL 349-C/1983 [decreto] art. 17 n.º 17.1 (vigor 1900-01-01). Commentary: secant modulus +10 % at stress ≈ 0,1 f_ck, and +25 % for very rapid deformation; result ×10 000. -/
def modulusAdjustedX10000 (e : Nat) (lowStress veryRapid : Bool) : Nat :=
  e * (if lowStress then 110 else 100) * (if veryRapid then 125 else 100)

theorem poisson_admissible (c : Bool) : poissonAdmissible (poisson c) = true := by
  cases c <;> rfl

/-! ## Art. 22 — current ordinary reinforcement -/

/-- Source: DL 349-C/1983 [decreto] art. 22 n.º 22.2 (vigor 1900-01-01). Indelible identification marks are required for all reinforcement except A235 NL bars. -/
def marksRequired (isA235NL : Bool) : Bool := !isA235NL

/-- Source: DL 349-C/1983 [decreto] art. 22 n.º 22.3 (vigor 1900-01-01). Welded mesh bars: diameter 3–12 mm and spacing ≥ 5 cm. -/
def meshGeometryOk (diameterMm spacingMm : Nat) : Bool :=
  3 ≤ diameterMm && diameterMm ≤ 12 && 50 ≤ spacingMm

/-- Source: DL 349-C/1983 [decreto] art. 22 n.º 22.1 (vigor 1900-01-01). Commentary: characteristic ratio tensile / yield strength ≥ 1,05. -/
def ductilityRatioOk (ft fy : Nat) : Bool := 105 * fy ≤ 100 * ft

/-- Source: DL 349-C/1983 [decreto] art. 22 n.º 22.1 (vigor 1900-01-01). Commentary: mesh weld shear force ≥ 3/10 of the longitudinal bar yield force, unless the mesh is of high-bond bars (then special anchorage rules flagged in the classification document). -/
def weldShearOk (weldShear yieldForce : Nat) (highBond flaggedInClassification : Bool) : Bool :=
  10 * weldShear ≥ 3 * yieldForce || (highBond && flaggedInClassification)

/-- Source: DL 349-C/1983 [decreto] art. 22 n.º 22.1 (vigor 1900-01-01). Commentary: no cracks after bending tests with probability ≥ 95 % (per mille input). -/
def bendingOk (probPermille : Nat) : Bool := 950 ≤ probPermille

/-! ## Art. 25 — design stress-strain of ordinary steel -/

/-- Source: DL 349-C/1983 [decreto] art. 25 n.º 25.1 (vigor 1900-01-01). γ_s = 1,15 (hundredths). -/
def gammaS : Nat := 115

/-- Source: DL 349-C/1983 [decreto] art. 25 n.º 25.1 (vigor 1900-01-01). Commentary: strain domain −3,5‰ (shortening) to +10‰ (elongation), microstrain. -/
def steelStrainInDomain (eps : Int) : Bool := -3500 ≤ eps && eps ≤ 10000

/-- Source: DL 349-C/1983 [decreto] art. 25 n.º 25.1 (vigor 1900-01-01). Bilinear design diagram (figure 2): σ = E_s·ε capped at ±f_syd = f_syk/γ_s. Returned as 115·10⁶·σ (MPa), E_s in MPa, ε in microstrain. `fycCold` overrides f_sycd for cold-worked-by-traction steel whose classification document says so (given as 115·10⁶·|f_sycd|). -/
def designStressScaled (es fyk : Nat) (fycCold : Option Nat) (eps : Int) : Int :=
  let lin : Int := 115 * (es : Int) * eps
  let capT : Int := 100 * (fyk : Int) * 1000000
  let capC : Int := match fycCold with
    | some c => (c : Int)
    | none => capT
  if eps ≥ 0 then min lin capT else max lin (-capC)

theorem design_stress_bounded (es fyk : Nat) (eps : Int) :
    designStressScaled es fyk none eps ≤ 100 * (fyk : Int) * 1000000 ∧
    -(100 * (fyk : Int) * 1000000) ≤ designStressScaled es fyk none eps := by
  unfold designStressScaled
  have h1 : (0 : Int) ≤ 100 * (fyk : Int) * 1000000 := by omega
  by_cases h : eps ≥ 0
  · simp only [h, if_true]
    constructor
    · exact Int.min_le_right _ _
    · have : (0 : Int) ≤ 115 * (es : Int) * eps :=
        Int.mul_nonneg (by omega) h
      exact Int.le_trans (by omega) (Int.le_min.mpr ⟨by omega, h1⟩)
  · simp only [h, if_false]
    constructor
    · have : 115 * (es : Int) * eps ≤ 0 :=
        Int.mul_nonpos_of_nonneg_of_nonpos (by omega) (by omega)
      exact Int.le_trans (Int.max_le.mpr ⟨this, by omega⟩) h1
    · exact Int.le_max_right _ _

/-! ## Art. 28 — relaxation of prestressing steel -/

/-- Source: DL 349-C/1983 [decreto] art. 28 (vigor 1900-01-01). Relaxation tests in general at initial stresses 0,6 / 0,7 / 0,8 f_pu (per mille) and 20 ºC. -/
def standardRelaxationTest (ratioPermille tempC : Nat) : Bool :=
  (ratioPermille == 600 || ratioPermille == 700 || ratioPermille == 800) && tempC == 20

/-- Source: DL 349-C/1983 [decreto] art. 28 (vigor 1900-01-01). Commentary: power-law exponent β in [0,15; 0,25], default 0,20 (thousandths); t = 10⁵ h for infinite time. -/
def betaDefault : Nat := 200
def betaAdmissible (b : Nat) : Bool := 150 ≤ b && b ≤ 250
def tInfinityHours : Nat := 100000

/-- Source: DL 349-C/1983 [decreto] art. 28 (vigor 1900-01-01). Commentary: infinite-time relaxation without test data, in milli-percent of the initial stress: 15 % (normal) / 6 % (low relaxation) at 0,7 f_pu, linear and zero at 0,5 f_pu, only below 0,8 f_pu. -/
def defaultRelaxation (lowRelaxation : Bool) (ratioPermille : Nat) : Option Nat :=
  if ratioPermille ≥ 800 then none
  else some ((if lowRelaxation then 30 else 75) * (ratioPermille - 500))

theorem default_relaxation_at_07 :
    defaultRelaxation false 700 = some 15000 ∧ defaultRelaxation true 700 = some 6000 := by decide

theorem default_relaxation_mono (low : Bool) (r s : Nat) (hrs : r ≤ s) (hs : s < 800) :
    ∃ a b, defaultRelaxation low r = some a ∧ defaultRelaxation low s = some b ∧ a ≤ b := by
  refine ⟨(if low then 30 else 75) * (r - 500), (if low then 30 else 75) * (s - 500), ?_, ?_, ?_⟩
  · simp [defaultRelaxation, show ¬ r ≥ 800 by omega]
  · simp [defaultRelaxation, show ¬ s ≥ 800 by omega]
  · exact Nat.mul_le_mul_left _ (by omega)

/-! ## Art. 33 — behaviour coefficients -/

inductive Ductility | normal | improved deriving Repr, DecidableEq
inductive BuildingFrame | frame | frameWall | wall deriving Repr, DecidableEq
inductive BridgeKind | pierFlexure | pierShear | abutments deriving Repr, DecidableEq

/-- Source: DL 349-C/1983 [decreto] art. 33 n.º 33.2 (vigor 1900-01-01). Current buildings, horizontal directions, forces (hundredths). -/
def qBuilding : BuildingFrame → Ductility → Nat
  | .frame, .normal => 250 | .frame, .improved => 350
  | .frameWall, .normal => 200 | .frameWall, .improved => 250
  | .wall, .normal => 150 | .wall, .improved => 200

/-- Source: DL 349-C/1983 [decreto] art. 33 n.º 33.3 (vigor 1900-01-01). Current bridges, horizontal directions, forces (hundredths). -/
def qBridge : BridgeKind → Ductility → Nat
  | .pierFlexure, .normal => 200 | .pierFlexure, .improved => 300
  | .pierShear, .normal => 140 | .pierShear, .improved => 170
  | .abutments, _ => 120

/-- Source: DL 349-C/1983 [decreto] art. 33 n.º 33.4 (vigor 1900-01-01). Construction that must stay operational after a strong earthquake: 30 % lower, but not below 1. -/
def qOperational (q : Nat) : Nat := max 100 (q * 70 / 100)

inductive Construction
  | building (f : BuildingFrame)
  | bridge (k : BridgeKind)
  deriving Repr, DecidableEq

/-- Source: DL 349-C/1983 [decreto] art. 33 n.º 33.2 (vigor 1900-01-01). Behaviour coefficient for current buildings and bridges (33.2 / 33.3), = 1 for vertical vibration and for deformations, reduced by 33.4 if operability is required. -/
def behaviourCoefficient (c : Construction) (d : Ductility) (horizontalForces operational : Bool) : Nat :=
  if !horizontalForces then 100 else
  let q := match c with
    | .building f => qBuilding f d
    | .bridge k => qBridge k d
  if operational then qOperational q else q

/-- Source: DL 349-C/1983 [decreto] art. 33 n.º 33.1 (vigor 1900-01-01). Non-current constructions: justified coefficient, with the table values as upper bounds (commentary). -/
def nonCurrentOk (c : Construction) (d : Ductility) (horizontalForces operational justified : Bool) (q : Nat) : Bool :=
  justified && q ≤ behaviourCoefficient c d horizontalForces operational

theorem improved_ge_normal (c : Construction) (h o : Bool) :
    behaviourCoefficient c .normal h o ≤ behaviourCoefficient c .improved h o := by
  cases c with
  | building f => cases f <;> cases h <;> cases o <;> decide
  | bridge k => cases k <;> cases h <;> cases o <;> decide

theorem coefficient_ge_one (c : Construction) (d : Ductility) (h o : Bool) :
    100 ≤ behaviourCoefficient c d h o := by
  cases c with
  | building f => cases f <;> cases d <;> cases h <;> cases o <;> decide
  | bridge k => cases k <;> cases d <;> cases h <;> cases o <;> decide

/-- The floor of 1 cuts the 30 % reduction exactly for shear-pier bridges of normal ductility and abutment bridges. -/
theorem operational_floor_binds (k : BridgeKind) (d : Ductility) :
    (qBridge k d * 70 / 100 < 100) ↔ (k = .abutments ∨ (k = .pierShear ∧ d = .normal)) := by
  cases k <;> cases d <;> decide

/-! ## Art. 36 — maximum initial prestress -/

/-- Source: DL 349-C/1983 [decreto] art. 36 (vigor 1900-01-01). σ_po' ≤ 0,75 f_puk and ≤ 0,85 f_p0,1k. -/
def initialPrestressOk (sigma fpuk fp01k : Nat) : Bool :=
  100 * sigma ≤ 75 * fpuk && 100 * sigma ≤ 85 * fp01k

/-- Which limit governs: the 0,1 % proof stress when 85 f_p0,1k ≤ 75 f_puk, otherwise the tensile strength. -/
theorem governing_limit (fpuk fp01k s : Nat) :
    (85 * fp01k ≤ 75 * fpuk → (initialPrestressOk s fpuk fp01k = true ↔ 100 * s ≤ 85 * fp01k)) ∧
    (75 * fpuk ≤ 85 * fp01k → (initialPrestressOk s fpuk fp01k = true ↔ 100 * s ≤ 75 * fpuk)) := by
  constructor <;> intro h <;> simp [initialPrestressOk] <;> omega

/-! ## Art. 44 — characteristic prestress -/

/-- Source: DL 349-C/1983 [decreto] art. 44 (vigor 1900-01-01). Characteristic stress = value from art. 41 (initial) or 43 (final); commentary: upper / lower values with losses 30 % smaller / larger. Results ×10. -/
def charPrestressX10 (sigma0 loss : Int) : Int := 10 * (sigma0 - loss)
def charPrestressSupX10 (sigma0 loss : Int) : Int := 10 * sigma0 - 7 * loss
def charPrestressInfX10 (sigma0 loss : Int) : Int := 10 * sigma0 - 13 * loss

theorem char_prestress_bracket (s l : Int) (hl : 0 ≤ l) :
    charPrestressInfX10 s l ≤ charPrestressX10 s l ∧ charPrestressX10 s l ≤ charPrestressSupX10 s l := by
  simp only [charPrestressInfX10, charPrestressX10, charPrestressSupX10]; omega

/-! ## Art. 47 — safety in terms of forces -/

inductive PermanentKind
  | prestressNotPredominant | prestressPredominant | preciselyForeseeable | other
  deriving Repr, DecidableEq

/-- Source: DL 349-C/1983 [decreto] art. 47 n.º 47.2 (vigor 1900-01-01). Lowest admissible γ_g (hundredths): 1,5 by default, down to 1,2 for prestress, but ≥ 1,35 when prestress governs, and down to 1,35 for precisely foreseeable permanent actions. -/
def gammaGMin : PermanentKind → Nat
  | .prestressNotPredominant => 120
  | .prestressPredominant => 135
  | .preciselyForeseeable => 135
  | .other => 150

/-- Source: DL 349-C/1983 [decreto] art. 47 n.º 47.2 (vigor 1900-01-01). Admissible γ_g between the minimum and the RSA value 1,5. -/
def gammaGAdmissible (k : PermanentKind) (g : Nat) : Bool := gammaGMin k ≤ g && g ≤ 150

/-- Source: DL 349-C/1983 [decreto] art. 47 n.º 47.1 (vigor 1900-01-01). Safety condition S_d ≤ R_d. -/
def safetyOk (sd rd : Int) : Bool := sd ≤ rd

/-- Source: DL 349-C/1983 [decreto] art. 47 n.º 47.3 (vigor 1900-01-01). Commentary: γ_c = 1,5 (concrete), γ_s = 1,15 (ordinary and prestressing steel); design strength f_d = f_k/γ_m, checked by cross-multiplication. -/
def gammaC : Nat := 150
def withinDesignStrength (gammaM : Nat) (stress fk : Nat) : Bool := gammaM * stress ≤ 100 * fk

/-- Cliff: when prestress becomes the predominant effect, the admissible γ_g floor jumps from 1,20 to 1,35. -/
theorem prestress_predominance_cliff :
    gammaGAdmissible .prestressNotPredominant 120 = true ∧
    gammaGAdmissible .prestressPredominant 120 = false := by decide

/-! ## Art. 48 — plastic analysis of slabs -/

/-- Source: DL 349-C/1983 [decreto] art. 48 n.º 48.3 a) (vigor 1900-01-01). Tension reinforcement limited to x/d ≤ 0,25 (thousandths). -/
def slabDuctilityOk (xdPermille : Nat) : Bool := xdPermille ≤ 250

/-- Source: DL 349-C/1983 [decreto] art. 48 n.º 48.3 b) (vigor 1900-01-01). Static method: support moment between half the elastic value and 25 % above it (magnitudes). -/
def staticSupportOk (mSupport mElastic : Nat) : Bool :=
  mElastic ≤ 2 * mSupport && 4 * mSupport ≤ 5 * mElastic

/-- Source: DL 349-C/1983 [decreto] art. 48 n.º 48.3 c) (vigor 1900-01-01). Kinematic method: |M_support / M_span| between 0,5 and 2,0 for fixed or continuous slabs. -/
def kinematicRatioOk (mSupport mSpan : Nat) : Bool :=
  mSpan ≤ 2 * mSupport && mSupport ≤ 2 * mSpan

inductive PlasticMethod | static | kinematic deriving Repr, DecidableEq

/-- Source: DL 349-C/1983 [decreto] art. 48 n.º 48.1 (vigor 1900-01-01). Slab plastic check: design actions below design resistance in terms of actions (48.1-48.2), plus 48.3 a) and the method condition. -/
def slabPlasticOk (actionD resistanceD : Int) (xd : Nat) (m : PlasticMethod)
    (mSupport mElastic mSpan : Nat) : Bool :=
  actionD < resistanceD && slabDuctilityOk xd &&
  match m with
  | .static => staticSupportOk mSupport mElastic
  | .kinematic => kinematicRatioOk mSupport mSpan

/-! ## Art. 49 — redistribution in framed structures -/

/-- Source: DL 349-C/1983 [decreto] art. 49 n.º 49.2 (vigor 1900-01-01). Redistribution allowed only if beam equivalent span / total height ≤ 20 and columns meet the 61.4 buckling-exemption conditions (input). -/
def redistributionApplicable (span height : Nat) (columnsExempt61_4 : Bool) : Bool :=
  span ≤ 20 * height && columnsExempt61_4

/-- Source: DL 349-C/1983 [decreto] art. 49 n.º 49.2 (vigor 1900-01-01). δ ≥ 0,44 + 1,25 x/d (≤ B40) or 0,56 + 1,25 x/d, and 0,75 ≤ δ ≤ 1 (fixed nodes) / 0,90 ≤ δ ≤ 1 (sway); δ and x/d in thousandths. -/
def deltaOk (cls : Nat) (swayFrame : Bool) (xd delta : Nat) : Bool :=
  4 * delta ≥ (if cls ≤ 40 then 1760 else 2240) + 5 * xd &&
  (if swayFrame then 900 else 750) ≤ delta && delta ≤ 1000

/-- Some δ is admissible iff x/d ≤ 0,448 for classes ≤ B40. -/
theorem redistribution_feasible_iff (cls : Nat) (hc : cls ≤ 40) (sway : Bool) (xd : Nat) :
    (∃ d, deltaOk cls sway xd d = true) ↔ xd ≤ 448 := by
  constructor
  · rintro ⟨d, h⟩
    cases sway <;> simp [deltaOk, hc] at h <;> omega
  · intro h
    exact ⟨1000, by cases sway <;> simp [deltaOk, hc] <;> omega⟩

/-- Some δ is admissible iff x/d ≤ 0,352 for classes above B40. -/
theorem redistribution_feasible_iff_high (cls : Nat) (hc : 40 < cls) (sway : Bool) (xd : Nat) :
    (∃ d, deltaOk cls sway xd d = true) ↔ xd ≤ 352 := by
  have hc' : ¬ cls ≤ 40 := by omega
  constructor
  · rintro ⟨d, h⟩
    cases sway <;> simp [deltaOk, hc'] at h <;> omega
  · intro h
    exact ⟨1000, by cases sway <;> simp [deltaOk, hc'] <;> omega⟩

/-- For fixed-node frames in classes ≤ B40 the 0,75 floor governs exactly when x/d ≤ 0,248. -/
theorem fixed_floor_governs (xd : Nat) :
    deltaOk 40 false xd 750 = true ↔ xd ≤ 248 := by
  simp [deltaOk]; omega

/-! ## Art. 50 — continuous slabs -/

/-- Source: DL 349-C/1983 [decreto] art. 50 n.º 50.2 (vigor 1900-01-01). Support moments may be raised or lowered by at most 25 % of the elastic value (magnitudes), with span moments re-equilibrated (input). -/
def slabRedistributionOk (mElastic mRedistributed : Nat) (spanRebalanced : Bool) : Bool :=
  3 * mElastic ≤ 4 * mRedistributed && 4 * mRedistributed ≤ 5 * mElastic && spanRebalanced

theorem slab_elastic_window_in_plastic (me mr : Nat) (h : slabRedistributionOk me mr true = true) :
    staticSupportOk mr me = true := by
  simp [slabRedistributionOk, staticSupportOk] at *; omega

/-! ## Art. 52 — ultimate strains -/

/-- Source: DL 349-C/1983 [decreto] art. 52 (vigor 1900-01-01). Concrete shortening limit (microstrain, compression positive): 3,5‰ unless the whole section is compressed, then ε_c1 ≤ 3,5‰ − ¾ ε_c2 (commentary), ε_c2 the least compressed fibre. -/
def concreteStrainOk (eps1 eps2 : Int) : Bool :=
  if eps2 > 0 then 4 * eps1 + 3 * eps2 ≤ 14000 else eps1 ≤ 3500

/-- Source: DL 349-C/1983 [decreto] art. 52 (vigor 1900-01-01). Reinforcement elongation ≤ 10‰, counted for prestressing steel from the strain at the characteristic prestress (art. 44). -/
def steelElongationOk (eps epsPrestress : Int) : Bool := eps - epsPrestress ≤ 10000

theorem uniform_compression_limit (e : Int) (he : 0 < e) :
    concreteStrainOk e e = true ↔ e ≤ 2000 := by
  simp [concreteStrainOk, he]; omega

/-- On the limit line the strain at 3/7 of the depth is 2‰. -/
theorem pivot_three_sevenths (e1 e2 : Int) (h : 4 * e1 + 3 * e2 = 14000) :
    7 * e1 + 3 * (e2 - e1) = 7 * 2000 := by omega

/-- Continuity at ε_c2 = 0 between the two regimes. -/
theorem limit_continuous (e1 : Int) :
    (4 * e1 + 3 * 0 ≤ 14000) ↔ (e1 ≤ 3500) := by omega

end Law.Acts.DL_349_C_1983.P031
