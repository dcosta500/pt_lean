import Law.Common

/-!
# DL 349-C/1983 (REBAP, reinforced and prestressed concrete), articles 53-78 (selection)

## Validity
DL 95/2019 art. 18 n.º 2 b) revoked the REBAP «no que diz respeito à aplicação a estruturas de betão
para edifícios», from 2019-11-15 (120 days after the publication of 2019-07-18, art. 21). For
buildings this module formalizes the text before the revocation; for other structures the REBAP is
not revoked.

## Articles formalized
* 53 (esforço transverso): V_Rd = V_cd + V_wd capped by τ₂ b_w d; the case factors of 53.2 a)-d) (near-support
  enhancement with its conditions, slab factor 0,6 (1,6 − d) ≥ 0,6, V_cd = 0 under significant tension, compression
  factor 1 + M₀/M_Sd ≤ 2); V_wd of 53.3 with 45° ≤ α ≤ 90°; web-width reduction for bars wider than b_w/8.
* 54 (punçoamento): conditions of applicability (5 d from a free edge), η = 1,6 − d ≥ 1, V_Rd = η τ₁ d u, the
  reinforced resistance 4/3 of the steel force (stress ≤ 350 MPa) capped at 1,6 times 54.2, the safety check, and the
  commentary's limits of the loaded area (3,5 d; 11 d; ratio 2; corner zones ≤ min(11 d, 6 a + 3 d)).
* 55 (torção): T_Rd = min(T_cd + T_td, T_ld) ≤ 2 τ₂ h_ef A_ef; h_ef = d_ef/6; T/L sections (smallest h_ef, flange
  rectangle length ≤ 3 × thickness).
* 61 (encurvadura): added moment N_Sd (e_a + e_2 + e_c), linear biaxial interaction, and the two dispensations of 61.4.
* 63 (excentricidades): e_a = l₀/300 ≥ 2 cm, e_2 = (1/r) l₀²/10 with 1/r = 5/h·10⁻³ η, η ≤ 1, Euler load, creep
  exponent with φ = 2,5, creep eccentricity, and its two dispensations.
* 64: slenderness λ ≤ 140.
* 67: classes of environment aggressiveness and sensitivity of reinforcement to corrosion.
* 70: w_k = 1,7 S_rm ε_sm, ε_sm with β₁, β₂ and the floor 0,4 σ_s/E_s, the 70.3 deemed-to-satisfy rule.
* 71: compression stress limit 0,8 f_cd, or 0,8 f_ck,j/1,5 before 28 days; cracked/uncracked section choice.
* 72: deflection span/400, at most 1,5 cm when partitions are affected and no measures are taken.
* 74: the stitching rule v_Sd ≤ (A_s/s) f_syd (1 + cotg α) sin α, 45° ≤ α ≤ 90°.
* 76: maximum size of groups of bars, ducts and pre-tensioned tendons.
* 77: minimum clear distances between reinforcement, ducts and groups.
* 78: minimum cover by environment, prestressing, laminar elements and concrete class, floor 1,5 cm, and the
  diameter-based minima.

## Units and modelling choices
* Lengths in mm, stresses in kPa (1 MPa = 1000), so forces in mN (kPa·mm²) and moments in mN·mm. Dimensionless
  factors in thousandths (`Milli`) or millionths (`Micro`). λ in thousandths. Slenderness and moment ratios that can
  be negative (61.4) are `Int`. Divisions floor; the regulation states no rounding.
* QUADROS VI and VII (τ₁, τ₂) are "ver documento original" in the DB: τ₁, τ₂ are parameters. The commentary formulas
  τ₁ = 0,6 f_ctd, τ₂ = 0,3 f_cd are not used. Likewise the equivalent diameter of 76.1, the crack spacing S_rm of
  70.2 a), figure 4 of 55.3 and the eccentric-punching formulas of 54 are missing and enter as parameters or are left out.
* Trigonometry and `exp` are not in Lean core: (1 + cotg α) sin α (53.3, 74) and exp(x) − 1 (63.4) are supplied
  values in thousandths; only the admissible angle range is checked.
* 53.4 "não pode ser superior" is read as a cap: V_Rd = min(V_cd + V_wd, τ₂ b_w d) (likewise T_Rd in 55.2).
* 53.2 a) near-support factor: applies only within 2 d of the support axis and only if the loads form a strut with
  the reaction and the anchorage requirement of the support type is met (`Bool` inputs). V_Sd,red reduces each load
  at distance a < 2 d by a/(2 d).
* 54.3 "poderá considerar-se igual a quatro terços": two readings. Literal replacement (`punchingVRdReinforced`) can
  give less than the unreinforced resistance (`reinforced_zero_steel`); the permissive reading
  (`punchingVRdOptional`) never does (`optional_reading_ge_plain`). Not a finding: "poderá" makes the rule optional.
* 61.4: M_Sd,b/M_Sd,a is a parameter in thousandths; its sign and range come from 62.2, whose decisive part is
  "ver documento original" in the DB, so no bound is assumed.
* 67.2: the most aggressive class whose description is met wins (judgment facts are `Bool` inputs).
* 70.2 b) β₁ = 1 for high-bond bars, A 400 EL bars and A 500 EL welded meshes; 0,5 otherwise.
* 78.2: "B30, B35 e B40" read as classes 30 to 40 inclusive, "superiores a B40" as above 40.

## Theorems (selection)
* `slab_factor_eq_punching_eta`: the slab factor of 53.2 b) is exactly 0,6 × η of 54.2 (both floored at d = 0,6 m).
* `slab_factor_below_one`: for slabs without shear reinforcement V_cd is always reduced (factor < 1 for d > 0); `slab_floor_from_600`.
* `compression_factor_bounds`, `tension_case_zero`, `vRd_le_limit`.
* `punching_reinforced_le_cap`, `reinforced_zero_steel`, `optional_reading_ge_plain`.
* `torsion_needs_longitudinal_steel`: T_Rd = 0 without longitudinal torsion reinforcement.
* `ecc_dispensation_continuous`: the two branches of 61.4 agree at λ = 70.
* `accidental_floor_iff`: e_a = 2 cm exactly when l₀ < 6,3 m.
* `strain_floor_inactive`: the 0,4 σ_s/E_s floor never governs unless β₁β₂ > 0,5 or σ_sr > σ_s.
* `limits_agree_at_28_days` (71), `partition_cap_binds_iff` (72: from 6 m spans),
  `duct_group_cliff` (76), `pre_groups_not_lower`, `post_group_not_lower` (77),
  `cover_bounds`, `cover_floor_inactive_high`, `cover_monotone_env` (78).

## Findings
None.

## Left out
Purely descriptive or judgment parts: the Mörsch-truss narrative and commentary on stirrups (53), eccentric punching
(tables missing), warping remarks (55), 61.1 "em geral", the general creep rule of 63.4 first sentence, the general
statement of 72.1 ("convenientemente estabelecidos em cada caso"), the general duty of 74 first paragraph, 77.1 and
78.1 (betonagem "em boas condições"), commentary on inert size and fire protection.
-/

namespace Law.Acts.DL_349_C_1983.P032

/-! ## Article 53 — shear -/

/-- Source: DL 349-C/1983 [decreto] art. 53 n.º 2 b) (vigor 1900-01-01). Slab factor 0,6 (1,6 − d), d in metres, not below 0,6; d in mm, factor in millionths. -/
def slabFactorMicro (dMm : Nat) : Nat := max 600000 (600 * (1600 - dMm))

/-- Source: DL 349-C/1983 [decreto] art. 53 n.º 2 d) (vigor 1900-01-01). Compression/prestress factor 1 + M₀/M_Sd, not above 2, in millionths (M_Sd > 0). -/
def compressionFactorMicro (m0 mSd : Nat) : Nat := min 2000000 (1000000 + 1000000 * m0 / mSd)

/-- The cases of 53.2 for the term V_cd. -/
inductive ShearCase
  | general
  | slabWithoutShearReinf
  | significantTension
  /-- flexure with compression or prestress, using the optional factor of d) -/
  | compression (m0 mSd : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 53 n.º 2 (vigor 1900-01-01). Factor applied to τ₁ b_w d in each case of a)-d), in millionths; c) significant tension (neutral axis outside the section) gives 0. -/
def caseFactorMicro (dMm : Nat) : ShearCase → Nat
  | .general => 1000000
  | .slabWithoutShearReinf => slabFactorMicro dMm
  | .significantTension => 0
  | .compression m0 mSd => compressionFactorMicro m0 mSd

/-- Source: DL 349-C/1983 [decreto] art. 53 n.º 2 a) (vigor 1900-01-01). For V_Sd,red, a load at distance a < 2 d from the support axis is reduced in the proportion a/(2 d). -/
def reducedLoad (p a dMm : Nat) : Nat := if a < 2 * dMm then p * a / (2 * dMm) else p

/-- Source: DL 349-C/1983 [decreto] art. 53 n.º 2 a) (vigor 1900-01-01). Near-support factor V_Sd/V_Sd,red (millionths), only within 2 d of the support axis, if the loads form a diagonal strut with the reaction and the tension reinforcement is extended and anchored as required. -/
def supportFactorMicro (xFromAxis dMm vSd vSdRed : Nat) (strutForms anchored : Bool) : Nat :=
  if xFromAxis ≤ 2 * dMm && strutForms && anchored && 0 < vSdRed then 1000000 * vSd / vSdRed else 1000000

/-- Source: DL 349-C/1983 [decreto] art. 53 n.º 2 a) (vigor 1900-01-01). V_cd = τ₁ b_w d times the case and support factors (mN); τ₁ from QUADRO VI is a parameter. -/
def vcd (tau1 bw dMm : Nat) (c : ShearCase) (supportMicro : Nat) : Nat :=
  tau1 * bw * dMm * caseFactorMicro dMm c * supportMicro / 1000000000000

/-- Source: DL 349-C/1983 [decreto] art. 53 n.º 3 (vigor 1900-01-01). The angle α of the shear reinforcement with the axis must satisfy 45° ≤ α ≤ 90°. -/
def shearAngleAdmissible (alphaDeg : Nat) : Bool := 45 ≤ alphaDeg && alphaDeg ≤ 90

/-- Source: DL 349-C/1983 [decreto] art. 53 n.º 3 (vigor 1900-01-01). V_wd = 0,9 d (A_sw/s) f_syd (1 + cotg α) sin α; trig factor supplied in thousandths (1000 for α = 90°); result in mN. -/
def vwd (dMm asw s fsyd trigMilli : Nat) : Nat := 9 * dMm * asw * fsyd * trigMilli / (10000 * s)

/-- Source: DL 349-C/1983 [decreto] art. 53 n.º 4 (vigor 1900-01-01). Upper limit τ₂ b_w d (τ₂ from QUADRO VII, a parameter). -/
def vRdLimit (tau2 bw dMm : Nat) : Nat := tau2 * bw * dMm

/-- Source: DL 349-C/1983 [decreto] art. 53 n.º 1 (vigor 1900-01-01). V_Rd = V_cd + V_wd, never above the 53.4 limit. -/
def vRd (vcdVal vwdVal limit : Nat) : Nat := min (vcdVal + vwdVal) limit

/-- Source: DL 349-C/1983 [decreto] art. 53 n.º 4 (vigor 1900-01-01). Web width at a level, doubled for exactness: the width less half the sum of the diameters of bars or cables wider than one eighth of it. -/
def effectiveWidthX2 (b : Nat) (diams : List Nat) : Nat :=
  2 * b - (diams.filter (fun φ => decide (b < 8 * φ))).sum

theorem slab_factor_eq_punching_eta (d : Nat) :
    slabFactorMicro d = 600 * max 1000 (1600 - d) := by
  unfold slabFactorMicro; omega

/-- Slabs without shear reinforcement never get the full V_cd: the factor is below 1 for any positive d. -/
theorem slab_factor_below_one (d : Nat) (h : 0 < d) : slabFactorMicro d < 1000000 := by
  unfold slabFactorMicro; omega

/-- The 0,6 floor governs from d = 0,6 m. -/
theorem slab_floor_from_600 (d : Nat) : slabFactorMicro d = 600000 ↔ 600 ≤ d := by
  unfold slabFactorMicro; omega

theorem compression_factor_bounds (m0 mSd : Nat) :
    1000000 ≤ compressionFactorMicro m0 mSd ∧ compressionFactorMicro m0 mSd ≤ 2000000 := by
  unfold compressionFactorMicro
  have := Nat.zero_le (1000000 * m0 / mSd)
  omega

theorem tension_case_zero (tau1 bw d s : Nat) : vcd tau1 bw d .significantTension s = 0 := by
  simp [vcd, caseFactorMicro]

theorem vRd_le_limit (a b l : Nat) : vRd a b l ≤ l := by unfold vRd; omega

/-! ## Article 54 — punching -/

/-- Source: DL 349-C/1983 [decreto] art. 54 n.º 1 (vigor 1900-01-01). The rules apply only if shear from other actions is not important, no other concentrated force is near, and the loaded area is at least 5 d from a free edge or opening. -/
def punchingRulesApply (otherShearImportant nearOtherLoads : Bool) (edgeDist dMm : Nat) : Bool :=
  !otherShearImportant && !nearOtherLoads && decide (5 * dMm ≤ edgeDist)

/-- Source: DL 349-C/1983 [decreto] art. 54 n.º 2 (vigor 1900-01-01). η = 1,6 − d (d in metres), not below 1; in thousandths, d in mm. -/
def etaMilli (dMm : Nat) : Nat := max 1000 (1600 - dMm)

/-- Source: DL 349-C/1983 [decreto] art. 54 n.º 2 (vigor 1900-01-01). V_Rd = η τ₁ d u without punching reinforcement, in thousandths of mN. -/
def punchingVRd0 (tau1 dMm u : Nat) : Nat := etaMilli dMm * tau1 * dMm * u

/-- Source: DL 349-C/1983 [decreto] art. 54 n.º 3 (vigor 1900-01-01). 4/3 of the steel force normal to the slab, at f_syd but not above 350 MPa (thousandths of mN; area is the normal component). -/
def punchingSteelTerm (aswNormal fsyd : Nat) : Nat := 4000 * aswNormal * min fsyd 350000 / 3

/-- Source: DL 349-C/1983 [decreto] art. 54 n.º 3 (vigor 1900-01-01). With punching reinforcement (literal reading): the steel term, never above 1,6 times the 54.2 value. -/
def punchingVRdReinforced (tau1 dMm u aswNormal fsyd : Nat) : Nat :=
  min (punchingSteelTerm aswNormal fsyd) (16 * punchingVRd0 tau1 dMm u / 10)

/-- Source: DL 349-C/1983 [decreto] art. 54 n.º 3 (vigor 1900-01-01). Permissive reading of "poderá": the designer may keep the 54.2 value. -/
def punchingVRdOptional (tau1 dMm u aswNormal fsyd : Nat) : Nat :=
  max (punchingVRd0 tau1 dMm u) (punchingVRdReinforced tau1 dMm u aswNormal fsyd)

/-- Source: DL 349-C/1983 [decreto] art. 54 n.º 3 (vigor 1900-01-01). Safety: V_Sd ≤ V_Rd along the critical contour (both in thousandths of mN). -/
def punchingSafe (vSdMilli vRdMilli : Nat) : Bool := vSdMilli ≤ vRdMilli

/-- Source: DL 349-C/1983 [decreto] art. 54 n.º 3 (vigor 1900-01-01). Commentary: punching alone is in general considered if a circular area has diameter ≤ 3,5 d, or a rectangular one (l ≥ w) perimeter ≤ 11 d and l/w ≤ 2. -/
def punchingRegimeCircular (diam dMm : Nat) : Bool := 10 * diam ≤ 35 * dMm

/-- Source: DL 349-C/1983 [decreto] art. 54 n.º 3 (vigor 1900-01-01). Commentary, rectangular loaded area l × w with l ≥ w. -/
def punchingRegimeRect (l w dMm : Nat) : Bool := 2 * (l + w) ≤ 11 * dMm && l ≤ 2 * w

/-- Source: DL 349-C/1983 [decreto] art. 54 n.º 3 (vigor 1900-01-01). Commentary, elongated rectangles: total corner punching length ≤ min(11 d, 6 a + 3 d), a = smaller side. -/
def cornerPunchingLength (a dMm : Nat) : Nat := min (11 * dMm) (6 * a + 3 * dMm)

theorem punching_reinforced_le_cap (t d u a f : Nat) :
    punchingVRdReinforced t d u a f ≤ 16 * punchingVRd0 t d u / 10 := by
  unfold punchingVRdReinforced; omega

/-- Read literally, a slab with (negligible) punching reinforcement has a lower resistance than one without. -/
theorem reinforced_zero_steel (t d u f : Nat) : punchingVRdReinforced t d u 0 f = 0 := by
  simp [punchingVRdReinforced, punchingSteelTerm]

theorem optional_reading_ge_plain (t d u a f : Nat) :
    punchingVRd0 t d u ≤ punchingVRdOptional t d u a f := by
  unfold punchingVRdOptional; omega

/-- The 11 d bound governs the corner zones exactly when 3 a ≥ 4 d. -/
theorem corner_length_11d_iff (a d : Nat) : cornerPunchingLength a d = 11 * d ↔ 4 * d ≤ 3 * a := by
  unfold cornerPunchingLength; omega

/-! ## Article 55 — torsion -/

/-- Source: DL 349-C/1983 [decreto] art. 55 n.º 2 (vigor 1900-01-01). Wall thickness of the effective hollow section: d_ef/12 on each side of the polygon, i.e. d_ef/6. -/
def hefOfDiameter (dEf : Nat) : Nat := dEf / 6

/-- Source: DL 349-C/1983 [decreto] art. 55 n.º 2 (vigor 1900-01-01). T_cd = 2 τ₁ h_ef A_ef (mN·mm). -/
def tcd (tau1 hef aef : Nat) : Nat := 2 * tau1 * hef * aef

/-- Source: DL 349-C/1983 [decreto] art. 55 n.º 2 (vigor 1900-01-01). T_td = 2 A_ef (A_st/s) f_syd. -/
def ttd (aef ast s fsyd : Nat) : Nat := 2 * aef * ast * fsyd / s

/-- Source: DL 349-C/1983 [decreto] art. 55 n.º 2 (vigor 1900-01-01). T_ld = 2 A_ef (A_sl/u_ef) f_syd. -/
def tld (aef asl uef fsyd : Nat) : Nat := 2 * aef * asl * fsyd / uef

/-- Source: DL 349-C/1983 [decreto] art. 55 n.º 2 (vigor 1900-01-01). T_Rd = min(T_cd + T_td, T_ld), never above 2 τ₂ h_ef A_ef. -/
def tRd (tau1 tau2 hef aef ast s asl uef fsydT fsydL : Nat) : Nat :=
  min (min (tcd tau1 hef aef + ttd aef ast s fsydT) (tld aef asl uef fsydL)) (2 * tau2 * hef * aef)

/-- Source: DL 349-C/1983 [decreto] art. 55 n.º 3 (vigor 1900-01-01). T or L sections: the smallest wall thickness of the component rectangles is used. -/
def compositeHef : List Nat → Nat
  | [] => 0
  | h :: t => t.foldl min h

/-- Source: DL 349-C/1983 [decreto] art. 55 n.º 3 (vigor 1900-01-01). Each flange rectangle may not be longer than 3 times the flange thickness. -/
def flangeRectangleOk (len thick : Nat) : Bool := len ≤ 3 * thick

theorem torsion_needs_longitudinal_steel (t1 t2 h a ast s u f1 f2 : Nat) :
    tRd t1 t2 h a ast s 0 u f1 f2 = 0 := by
  simp [tRd, tld]

theorem tRd_le_tld (t1 t2 h a ast s asl u f1 f2 : Nat) :
    tRd t1 t2 h a ast s asl u f1 f2 ≤ tld a asl u f2 := by
  unfold tRd; omega

/-! ## Article 61 — buckling of columns -/

/-- Source: DL 349-C/1983 [decreto] art. 61 n.º 2 (vigor 1900-01-01). Design moment in one direction: M_Sd + N_Sd (e_a + e_2 + e_c). -/
def bucklingMoment (mSd nSd ea e2 ec : Int) : Int := mSd + nSd * (ea + e2 + ec)

/-- Source: DL 349-C/1983 [decreto] art. 61 n.º 3 (vigor 1900-01-01). Linear biaxial interaction M'x/M_Rd,xo + M'y/M_Rd,yo ≤ 1, cross-multiplied (resistances positive). -/
def biaxialOk (mx my mRx0 mRy0 : Int) : Bool := mx * mRy0 + my * mRx0 ≤ mRx0 * mRy0

/-- Source: DL 349-C/1983 [decreto] art. 61 n.º 1 (vigor 1900-01-01). The complementary biaxial check may be skipped when the critical sections in the two directions are in different zones. -/
def biaxialCheckRequired (criticalSectionsSameZone : Bool) : Bool := criticalSectionsSameZone

/-- Source: DL 349-C/1983 [decreto] art. 61 n.º 4 (vigor 1900-01-01). First dispensation: M_Sd/N_Sd ≥ 3,5 h for λ ≤ 70, ≥ 3,5 h λ/70 for λ > 70 (λ in thousandths). -/
def eccentricityDispensation (m n h lamM : Int) : Bool :=
  if lamM ≤ 70000 then 35 * h * n ≤ 10 * m else 35 * h * lamM * n ≤ 700000 * m

/-- Source: DL 349-C/1983 [decreto] art. 61 n.º 4 (vigor 1900-01-01). Second dispensation: λ ≤ 35 in sway frames; λ ≤ 50 − 15 M_Sd,b/M_Sd,a in non-sway frames (ratio in thousandths). -/
def slendernessDispensation (sway : Bool) (lamM ratioMilli : Int) : Bool :=
  if sway then lamM ≤ 35000 else lamM ≤ 50000 - 15 * ratioMilli

/-- Source: DL 349-C/1983 [decreto] art. 61 n.º 1 (vigor 1900-01-01). The buckling verification is needed unless one of the 61.4 conditions holds. -/
def bucklingCheckRequired (m n h lamM : Int) (sway : Bool) (ratioMilli : Int) : Bool :=
  !(eccentricityDispensation m n h lamM || slendernessDispensation sway lamM ratioMilli)

/-- The two branches of the first dispensation coincide at λ = 70: the threshold is continuous. -/
theorem ecc_dispensation_continuous (m n h : Int) :
    (35 * h * 70000 * n ≤ 700000 * m) ↔ (35 * h * n ≤ 10 * m) := by
  have : 35 * h * 70000 * n = 70000 * (35 * h * n) := by
    simp only [Int.mul_assoc, Int.mul_comm]
  rw [this]; omega

/-- In non-sway frames the threshold is at least the sway one whenever M_Sd,b/M_Sd,a ≤ 1. -/
theorem nonsway_ge_sway (lamM r : Int) (hr : r ≤ 1000) :
    slendernessDispensation true lamM r = true → slendernessDispensation false lamM r = true := by
  simp [slendernessDispensation]; omega

/-! ## Article 63 — additional eccentricities -/

/-- Source: DL 349-C/1983 [decreto] art. 63 n.º 2 (vigor 1900-01-01). Accidental eccentricity in current cases: l₀/300, at least 2 cm (mm). -/
def accidentalEcc (l0 : Nat) : Nat := max (l0 / 300) 20

/-- Source: DL 349-C/1983 [decreto] art. 63 n.º 3 (vigor 1900-01-01). η = 0,4 f_cd A_c / N_Sd, not above 1 (thousandths; N_Sd > 0). -/
def eta63Milli (fcd ac nSd : Nat) : Nat := min 1000 (400 * fcd * ac / nSd)

/-- Source: DL 349-C/1983 [decreto] art. 63 n.º 3 (vigor 1900-01-01). e₂ = (1/r) l₀²/10 with 1/r = (5/h)·10⁻³ η, i.e. η l₀²/(2000 h); in micrometres. -/
def secondOrderEccMicron (etaM l0 h : Nat) : Nat := etaM * l0 * l0 / (2000 * h)

/-- Source: DL 349-C/1983 [decreto] art. 63 n.º 4 (vigor 1900-01-01). Euler load N_E = 10 E_c,28 I_c / l₀². -/
def eulerLoad (ec28 ic l0 : Nat) : Nat := 10 * ec28 * ic / (l0 * l0)

/-- Source: DL 349-C/1983 [decreto] art. 63 n.º 4 (vigor 1900-01-01). Creep coefficient φ_c(t∞, t₀) may in general be taken as 2,5 (thousandths). -/
def defaultCreepCoeffMilli : Nat := 2500

/-- Source: DL 349-C/1983 [decreto] art. 63 n.º 4 (vigor 1900-01-01). Exponent φ N_Sg/(N_E − N_Sg), thousandths (N_E > N_Sg). -/
def creepExponentMilli (phiMilli nSg nE : Nat) : Nat := phiMilli * nSg / (nE - nSg)

/-- Source: DL 349-C/1983 [decreto] art. 63 n.º 4 (vigor 1900-01-01). e_c = (M_Sg/N_Sg + e_a)(exp(x) − 1), with exp(x) − 1 supplied in thousandths. -/
def creepEcc (mSg nSg ea expm1Milli : Nat) : Nat := (mSg / nSg + ea) * expm1Milli / 1000

/-- Source: DL 349-C/1983 [decreto] art. 63 n.º 4 (vigor 1900-01-01). Creep eccentricity may be ignored if M_Sd/N_Sd ≥ 2 h or λ ≤ 70. -/
def creepEccDispensed (m n h lamM : Nat) : Bool := 2 * h * n ≤ m || lamM ≤ 70000

/-- e_a is the 2 cm minimum exactly when l₀ < 6,3 m. -/
theorem accidental_floor_iff (l0 : Nat) : accidentalEcc l0 = 20 ↔ l0 < 6300 := by
  unfold accidentalEcc; omega

theorem eta63_le_one (f a n : Nat) : eta63Milli f a n ≤ 1000 := by unfold eta63Milli; omega

/-! ## Article 64 -/

/-- Source: DL 349-C/1983 [decreto] art. 64 (vigor 1900-01-01). Columns may in no case have slenderness above 140 (λ in thousandths). -/
def slendernessAdmissible (lamM : Int) : Bool := lamM ≤ 140000

/-! ## Article 67 — environment and corrosion sensitivity -/

inductive Environment | low | moderate | high
  deriving DecidableEq, Repr

inductive ReinfKind | ordinary | prestressing
  deriving DecidableEq, Repr

inductive Sensitivity | low | high
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 67 n.º 2 (vigor 1900-01-01). Classification by aggressiveness; the most aggressive matching description wins, otherwise "pouco agressivo". -/
def classifyEnvironment (strongCorrosive aggressiveLiquid aggressiveSoil : Bool)
    (humidInterior tempCorrosive exterior ordinaryWaterOrSoil : Bool) : Environment :=
  if strongCorrosive || aggressiveLiquid || aggressiveSoil then .high
  else if humidInterior || tempCorrosive || exterior || ordinaryWaterOrSoil then .moderate
  else .low

/-- Source: DL 349-C/1983 [decreto] art. 67 n.º 3 (vigor 1900-01-01). Prestressing reinforcement is very sensitive to corrosion, ordinary reinforcement little sensitive. -/
def sensitivity : ReinfKind → Sensitivity
  | .ordinary => .low
  | .prestressing => .high

/-! ## Article 70 — crack width -/

/-- Source: DL 349-C/1983 [decreto] art. 70 n.º 2 b) (vigor 1900-01-01). β₁ = 1 for high-bond bars (A 400 EL bars and A 500 EL welded meshes count as such), 0,5 otherwise (thousandths). -/
def beta1Milli (highBond a400elBar a500elMesh : Bool) : Nat :=
  if highBond || a400elBar || a500elMesh then 1000 else 500

/-- Source: DL 349-C/1983 [decreto] art. 70 n.º 2 b) (vigor 1900-01-01). β₂ = 1,0 for rare combinations, 0,5 for frequent or quasi-permanent ones (thousandths). -/
def beta2Milli (rare : Bool) : Nat := if rare then 1000 else 500

/-- Source: DL 349-C/1983 [decreto] art. 70 n.º 2 b) (vigor 1900-01-01). ε_sm = σ_s/E_s [1 − β₁β₂(σ_sr/σ_s)²], never below 0,4 σ_s/E_s; micro-strain. -/
def meanStrainMicro (sigmaS sigmaSr es b1 b2 : Nat) : Nat :=
  max ((1000000 * sigmaS * sigmaS - b1 * b2 * sigmaSr * sigmaSr) / (es * sigmaS)) (400000 * sigmaS / es)

/-- Source: DL 349-C/1983 [decreto] art. 70 n.º 1 (vigor 1900-01-01). w_k = 1,7 w_m with w_m = S_rm ε_sm (S_rm in mm, result in nm). -/
def characteristicCrackWidthNm (srm strainMicro : Nat) : Nat := 17 * (srm * strainMicro) / 10

/-- Source: DL 349-C/1983 [decreto] art. 70 n.º 1 (vigor 1900-01-01). Satisfied if w_k does not exceed the art. 68 value W (a parameter, nm). -/
def crackWidthOk (wkNm wNm : Nat) : Bool := wkNm ≤ wNm

/-- Source: DL 349-C/1983 [decreto] art. 70 n.º 3 (vigor 1900-01-01). Deemed satisfied for current beams and slabs with ordinary reinforcement in low or moderate environments if the spacing rules of arts. 91 and 105 are met. -/
def crackDeemedSatisfied (currentBeamOrSlab : Bool) (k : ReinfKind) (env : Environment) (spacingRulesMet : Bool) : Bool :=
  currentBeamOrSlab && k == .ordinary && env != .high && spacingRulesMet

/-- Whether the reduction term would bring ε_sm under the floor: β₁β₂(σ_sr/σ_s)² > 0,6. -/
def strainFloorGoverns (sigmaS sigmaSr b1 b2 : Nat) : Bool :=
  600000 * (sigmaS * sigmaS) < b1 * b2 * (sigmaSr * sigmaSr)

/-- The floor of 70.2 never governs when β₁β₂ ≤ 0,5 (any non-rare combination or normal bond) and σ_sr ≤ σ_s. -/
theorem strain_floor_inactive (s r b1 b2 : Nat) (hb : b1 * b2 ≤ 500000) (hr : r ≤ s) :
    strainFloorGoverns s r b1 b2 = false := by
  have h1 : r * r ≤ s * s := Nat.mul_le_mul hr hr
  have h2 : b1 * b2 * (r * r) ≤ 500000 * (s * s) := Nat.mul_le_mul hb h1
  simp [strainFloorGoverns]; omega

/-! ## Article 71 — maximum compressive stress -/

/-- Source: DL 349-C/1983 [decreto] art. 71 (vigor 1984-09-29). Limit for rare combinations: 0,8 f_cd, or 0,8 f_ck,j/γ_c with γ_c = 1,5 before 28 days (kPa). -/
def compressionStressLimit (ageDays fcd fckj : Nat) : Nat :=
  if 28 ≤ ageDays then 4 * fcd / 5 else 8 * fckj / 15

/-- Source: DL 349-C/1983 [decreto] art. 71 (vigor 1984-09-29). Cracked section used when the uncracked tensile stress exceeds f_ctm. -/
def useCrackedSection (maxTensileUncracked fctm : Nat) : Bool := fctm < maxTensileUncracked

/-- Source: DL 349-C/1983 [decreto] art. 71 (vigor 1984-09-29). The compressive stress check. -/
def compressionStressOk (sigmaC ageDays fcd fckj : Nat) : Bool :=
  sigmaC ≤ compressionStressLimit ageDays fcd fckj

/-- If f_cd = f_ck,j/1,5 the two limits give the same value: no jump at 28 days. -/
theorem limits_agree_at_28_days (fcd fckj : Nat) (h : 3 * fcd = 2 * fckj) :
    compressionStressLimit 28 fcd fckj = compressionStressLimit 27 fcd fckj := by
  simp [compressionStressLimit]; omega

/-! ## Article 72 — deflection -/

/-- Source: DL 349-C/1983 [decreto] art. 72 n.º 2 (vigor 1900-01-01). Current beams and slabs, frequent combinations: span/400, and at most 1,5 cm if partitions are affected and their cracking is not prevented; micrometres. -/
def deflectionLimitMicron (spanMm : Nat) (affectsPartitions measuresTaken : Bool) : Nat :=
  if affectsPartitions && !measuresTaken then min (spanMm * 5 / 2) 15000 else spanMm * 5 / 2

/-- Source: DL 349-C/1983 [decreto] art. 72 n.º 3 (vigor 1900-01-01). Deemed satisfied if the conditions of arts. 89, 102 and 113 hold (input). -/
def deflectionOk (deflMicron spanMm : Nat) (affects measures conditions89_102_113 : Bool) : Bool :=
  conditions89_102_113 || decide (deflMicron ≤ deflectionLimitMicron spanMm affects measures)

theorem partition_cap_binds_iff (span : Nat) :
    deflectionLimitMicron span true false < deflectionLimitMicron span false false ↔ 6000 < span := by
  simp [deflectionLimitMicron]; omega

/-! ## Article 74 — stitching rule -/

/-- Source: DL 349-C/1983 [decreto] art. 74 (vigor 1900-01-01). Stitching reinforcement crossing a sliding surface at 45°-90°: v_Sd ≤ (A_s/s) f_syd (1 + cotg α) sin α (v_Sd in kPa·mm, trig factor in thousandths). -/
def stitchingOk (vSd asArea s fsyd alphaDeg trigMilli : Nat) : Bool :=
  45 ≤ alphaDeg && alphaDeg ≤ 90 && vSd * s * 1000 ≤ asArea * fsyd * trigMilli

/-! ## Article 76 — grouping -/

inductive GroupKind
  | ordinary (verticalAlwaysCompressed : Bool)
  | postTensioned (ductDiamMm : Nat) (beamOrSlab : Bool)
  | preTensioned
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 76 (vigor 1900-01-01). Maximum number of elements in a group: 3 bars (4 for always-compressed vertical bars), 4 ducts up to 50 mm, 2 above, 2 pre-tensioned tendons. -/
def maxGroupSize : GroupKind → Nat
  | .ordinary vc => if vc then 4 else 3
  | .postTensioned d _ => if d ≤ 50 then 4 else 2
  | .preTensioned => 2

/-- Source: DL 349-C/1983 [decreto] art. 76 (vigor 1900-01-01). A group is admissible if within the size, with at most 2 in contact per direction (bars, ducts ≤ 50 mm), and large ducts in beams and slabs grouped only vertically. -/
def groupAdmissible (k : GroupKind) (n maxContact : Nat) (vertical : Bool) : Bool :=
  n ≤ maxGroupSize k &&
  match k with
  | .ordinary _ => maxContact ≤ 2
  | .postTensioned d bs => if d ≤ 50 then maxContact ≤ 2 else (!bs || vertical || n ≤ 1)
  | .preTensioned => true

theorem duct_group_cliff (bs : Bool) :
    maxGroupSize (.postTensioned 50 bs) = 4 ∧ maxGroupSize (.postTensioned 51 bs) = 2 := by
  simp [maxGroupSize]

/-! ## Article 77 — minimum clear distance -/

inductive Dir | vertical | horizontal
  deriving DecidableEq, Repr

inductive Grouping | single | verticalGroup | horizontalGroup
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 77 n.º 2 (vigor 1900-01-01). Ordinary bars: largest diameter (or group equivalent diameter), at least 2 cm (mm). -/
def minClearOrdinary (phiMax : Nat) : Nat := max phiMax 20

/-- Source: DL 349-C/1983 [decreto] art. 77 n.º 3 (vigor 1900-01-01). Post-tensioned ducts, tenths of mm: largest duct diameter, at least 4,0 / 5,0 cm vertically / horizontally; next to a horizontal group also 1,2 / 1,5 diameters. -/
def minClearPost (d : Dir) (horizontalGroup : Bool) (phi : Nat) : Nat :=
  let base := max (10 * phi) (match d with | .vertical => 400 | .horizontal => 500)
  if horizontalGroup then max base (match d with | .vertical => 12 * phi | .horizontal => 15 * phi) else base

/-- Source: DL 349-C/1983 [decreto] art. 77 n.º 4 (vigor 1900-01-01). Pre-tensioned tendons, tenths of mm: single max(φ, 1,0 / 2,0 cm); vertical group max(1,5 φ, 1,0 / 2,5 cm); horizontal group max(2 φ, 3,0 cm). -/
def minClearPre (d : Dir) (g : Grouping) (phi : Nat) : Nat :=
  match g, d with
  | .single, .vertical => max (10 * phi) 100
  | .single, .horizontal => max (10 * phi) 200
  | .verticalGroup, .vertical => max (15 * phi) 100
  | .verticalGroup, .horizontal => max (15 * phi) 250
  | .horizontalGroup, _ => max (20 * phi) 300

/-- Source: DL 349-C/1983 [decreto] art. 77 n.º 5 (vigor 1900-01-01). The minima do not apply at crossings or lap splices. -/
def clearDistanceOk (crossingOrLap : Bool) (clear required : Nat) : Bool := crossingOrLap || decide (required ≤ clear)

theorem pre_groups_not_lower (d : Dir) (g : Grouping) (phi : Nat) :
    minClearPre d .single phi ≤ minClearPre d g phi := by
  cases d <;> cases g <;> simp [minClearPre] <;> omega

theorem post_group_not_lower (d : Dir) (phi : Nat) : minClearPost d false phi ≤ minClearPost d true phi := by
  cases d <;> simp [minClearPost] <;> omega

/-! ## Article 78 — minimum cover -/

/-- Source: DL 349-C/1983 [decreto] art. 78 n.º 2 (vigor 1900-01-01). Base cover for non-laminar elements, class below B30, ordinary steel: 2,0 / 3,0 / 4,0 cm. -/
def baseCover : Environment → Nat
  | .low => 20
  | .moderate => 30
  | .high => 40

/-- Source: DL 349-C/1983 [decreto] art. 78 n.º 2 (vigor 1900-01-01). +1,0 cm for prestressing; −0,5 cm laminar, −0,5 cm B30-B40, −1,0 cm above B40, cumulative; never below 1,5 cm (mm). -/
def minCover (env : Environment) (prestress laminar : Bool) (classB : Nat) : Nat :=
  let base := baseCover env + (if prestress then 10 else 0)
  let red := (if laminar then 5 else 0) + (if 40 < classB then 10 else if 30 ≤ classB then 5 else 0)
  max 15 (base - red)

inductive CoverReinf
  | ordinary (phiOrEquivalent : Nat)
  | postTensioned (ductDiam : Nat)
  | preTensioned (phi : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 78 n.º 2 (vigor 1900-01-01). Also: not below the bar (or group equivalent) diameter; post-tensioned: duct diameter, at least 4,0 cm; pre-tensioned: 2 diameters, at least 2,0 cm. -/
def requiredCover (env : Environment) (laminar : Bool) (classB : Nat) : CoverReinf → Nat
  | .ordinary phi => max (minCover env false laminar classB) phi
  | .postTensioned dd => max (minCover env true laminar classB) (max dd 40)
  | .preTensioned phi => max (minCover env true laminar classB) (max (2 * phi) 20)

/-- Source: DL 349-C/1983 [decreto] art. 78 n.º 2 (vigor 1900-01-01). Lateral cover of a horizontal group of post-tensioned ducts: at least twice the largest duct diameter. -/
def lateralCoverHorizontalPostGroup (ductMax : Nat) : Nat := 2 * ductMax

theorem cover_bounds (e : Environment) (p l : Bool) (c : Nat) :
    15 ≤ minCover e p l c ∧ minCover e p l c ≤ 50 := by
  cases e <;> cases p <;> cases l <;> simp [minCover, baseCover] <;> split <;> (try split) <;> omega

/-- In very aggressive environments the 1,5 cm floor never governs. -/
theorem cover_floor_inactive_high (p l : Bool) (c : Nat) : 25 ≤ minCover .high p l c := by
  cases p <;> cases l <;> simp [minCover, baseCover] <;> split <;> (try split) <;> omega

theorem cover_monotone_env (p l : Bool) (c : Nat) :
    minCover .low p l c ≤ minCover .moderate p l c ∧ minCover .moderate p l c ≤ minCover .high p l c := by
  cases p <;> cases l <;> simp [minCover, baseCover] <;> split <;> (try split) <;> omega

end Law.Acts.DL_349_C_1983.P032
