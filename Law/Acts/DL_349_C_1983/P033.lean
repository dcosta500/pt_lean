import Law.Common

/-!
# Decreto-Lei n.º 349-C/83 (REBAP) — batch 033

## Validity
DL 95/2019 art. 18 n.º 2 b) revoked the REBAP «no que diz respeito à aplicação a estruturas de betão
para edifícios», from 2019-11-15 (120 days after the publication of 2019-07-18, art. 21). For
buildings this module formalizes the text before the revocation; for other structures the REBAP is
not revoked.

## Articles formalized
Context `decreto`: 81, 82, 84, 85 (anchorage and splicing of bars and welded meshes),
87, 90, 92, 93, 94, 95, 96 (beams), 102, 105, 106, 107, 108, 109, 111 (solid slabs), 114, 115, 116, 117 (ribbed
slabs), 119 (flat slabs), 120 (columns). Nothing triaged.

## Units and modelling choices
* Lengths are natural numbers in **mm**; mesh diameters (8,5 mm, 6,5 mm thresholds) are in **tenths of mm**.
  Every "k × value" or "fraction of value" rule is checked by cross-multiplication, so no rounding is introduced.
* Reinforcement ratios (art. 90, 94.2) are in **hundredths of a percent** (0,25 % = 25).
* Shear comparisons "V_Sd ≤ k · τ b_w d" take the product `τ b_w d` as one input `vRef` in the same unit as `V_Sd`
  (the τ values belong to art. 53, outside this batch, and are not restated).
* Coefficients whose tables or symbols are missing in the DB text ("ver documento original": the second floor of
  l_b,net in 81.4, the l_b formula itself, α₂ of Quadro XII, the extra floor of l_b,o in 84.2 b), α of Quadro XV,
  the percentages of Quadro XVII) are parameters. The basic anchorage length `lb` is therefore an input.
* Rules the statute leaves to judgment ("adequada justificação", "relativamente grande", "convenientemente") are
  `Bool` inputs.
* Comments ("A determinação dos comprimentos…", "As regras estabelecidas podem não traduzir…") are part of the DB
  text of the article; the ones with a decidable rule (87: wide supports, cantilevers) are encoded, marked as such.

## Readings
* 81.2: for normal-bond bars always in compression, "convirá usar amarrações rectas" is a recommendation; hooks remain
  admissible (`anchorageAdmissible`), straight is the recommended one (`anchorageRecommended`).
* 82.1/82.2: the extra transverse bar of 82.2 is added after the proportional reduction of 82.1 (rounded up).
* 94.2: the relational symbol in «V(índice Sd) [?] (tau)(índice 1) b(índice w) d» is lost in the DB text; we read
  "≤" (multiplying by V/(τ₁ b_w d) only lowers the minimum then). DB artefact, not a finding.
* 102.2 b): «l_i/h ≤ 180/l_i (η)» read as l_i/h ≤ 180 η / l_i with l_i, h in metres, i.e. in mm
  `l_i² · 1000 ≤ 180 000 · η · h` with η in thousandths: `l_i² ≤ 180 · ηMilli · h`.
* 85.1 writes «A(índice s,dal)» for A_s,cal: drafting/DB slip, harmless.

## Theorems (selection)
* `loop_splice_vs_anchor`: a loop lap (84.5) is exactly twice a loop anchorage (81.6) plus one bar diameter.
* `tie_fraction_never_looser`: the tie-splice ceiling of 84.3 a) (1/4) is never above the general 84.2 c) ceiling.
* `weld_cliff`: the 80 % welded-section penalty of 84.6 switches on just above 1/5 of welded section.
* `span_order`: theoretical span simply supported ≤ fixed ≤ continuous (same geometry).
* `shift_le_d`, `slab_shift_exceeds_beam`: the beam shift a_l never exceeds d; the slab shift without shear
  reinforcement (1,5 d, art. 106) exceeds every beam shift.
* `stirrup_spacing_monotone`: the stirrup spacing ceiling never increases with the shear zone.
* `inclination_useless_deep`: in the low-shear zone, for d ≥ 334 mm the 30 cm cap makes the (1+cotg α) bonus void.
* `slab_b_implied_short`, `slab_b_binds_long`: the partition-wall condition 102.2 b) adds nothing to 102.2 a) for
  l_i ≤ 6 m and can bind beyond.
* `min_ratio_below_max`: the minimum ratios of art. 90 are all below the 4 % ceiling.
* `topping_monotone`, `slab_thickness_monotone`: minimum thicknesses ordered as the statute lists them.

## Findings
None.

## Left out
* Figures 6, 7, 9 and Quadros XII, XV, XVII (missing from the DB text): only their role as parameters.
* Art. 92.1 diagram translation itself (graphical); 108.1/111 "armadura adequada" for local moments; 119.1 b) (no
  load sharing between orthogonal frames) is a modelling instruction with no number.
-/

namespace Law.Acts.DL_349_C_1983.P033

/-- Steel grades named in the batch. -/
inductive Steel | A235 | A400 | A500
  deriving DecidableEq, Repr

/-- Bond class of a bar. -/
inductive Bond | normal | high
  deriving DecidableEq, Repr

/-! ## Art. 81 — anchorage of ordinary bars -/

/-- Anchorage forms (81.1/81.2). -/
inductive Anchorage | straight | hook | elbow | loop | mechanical
  deriving DecidableEq, Repr

/-- Stress state of the bar over its life. -/
inductive Stress | alwaysTension | alwaysCompression | mixed
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 81 n.º 2 (vigor 1900-01-01). Admissible prolongation anchorages: normal bond → hooks only (straight also when always compressed); high bond → straight (hooks/elbows also when always in tension). Loops need nothing here; mechanical devices need justification (81.7). -/
def anchorageAdmissible (b : Bond) (s : Stress) (a : Anchorage) (mechJustified : Bool) : Bool :=
  match a with
  | .loop => true
  | .mechanical => mechJustified
  | .straight => b == .high || s == .alwaysCompression
  | .hook => b == .normal || s == .alwaysTension
  | .elbow => b == .high && s == .alwaysTension

/-- Source: DL 349-C/1983 [decreto] art. 81 n.º 2 (vigor 1900-01-01). Recommended form: normal bond always compressed → straight ("convirá"). -/
def anchorageRecommended (b : Bond) (s : Stress) : Anchorage :=
  match b, s with
  | .normal, .alwaysCompression => .straight
  | .normal, _ => .hook
  | .high, _ => .straight

/-- Source: DL 349-C/1983 [decreto] art. 81 n.º 3 (vigor 1900-01-01). Confinement: distributed along the zone for straight tension anchorages, concentrated at the ends otherwise; for compressed bars it extends 4 φ beyond; waivable under transverse compression or large cover/spacing. -/
structure Confinement where
  distributed : Bool
  extensionBeyondMm : Nat
  required : Bool

/-- Source: DL 349-C/1983 [decreto] art. 81 n.º 3 (vigor 1900-01-01). Confinement requirement for an anchorage. -/
def confinement (tension straight : Bool) (phiMm : Nat) (transverseCompression largeCover : Bool) : Confinement :=
  { distributed := tension && straight
    extensionBeyondMm := if tension then 0 else 4 * phiMm
    required := !((tension && transverseCompression) || largeCover) }

/-- Source: DL 349-C/1983 [decreto] art. 81 n.º 4 (vigor 1900-01-01). α₁ in hundredths: 0,7 for curved anchorages in tension, 1 otherwise. -/
def alpha1 (curved tension : Bool) : Nat := if curved && tension then 70 else 100

/-- Source: DL 349-C/1983 [decreto] art. 81 n.º 4 (vigor 1900-01-01). l_b,net = l_b (A_s,cal/A_s,ef) α₁ with floors 100 mm, 0,3 l_b (tension) / 0,6 l_b (compression) and the floor lost in the DB (`docMin`). Checks a provided length `l` (mm). -/
def anchorageLengthOK (l lb asCal asEf docMin : Nat) (curved tension : Bool) : Bool :=
  lb * asCal * alpha1 curved tension ≤ 100 * l * asEf &&
  100 ≤ l && docMin ≤ l &&
  (if tension then 3 * lb ≤ 10 * l else 6 * lb ≤ 10 * l)

/-- Source: DL 349-C/1983 [decreto] art. 81 n.º 5 (vigor 1900-01-01). Bundled bars anchored individually: ends separated by at least 1,3 × anchorage length. -/
def bundleEndsOK (separation anchorLen : Nat) : Bool := 13 * anchorLen ≤ 10 * separation

/-- Source: DL 349-C/1983 [decreto] art. 81 n.º 6 (vigor 1900-01-01). Loop anchorage, in half-mm: secured at half the inner loop diameter plus 3 φ from the outer tangent. -/
def loopAnchorHalfMm (innerDiam phi : Nat) : Nat := innerDiam + 6 * phi

/-- With the same section required as adopted and α₁ = 1, any length ≥ l_b and ≥ 100 mm and the DB floor passes. -/
theorem full_lb_suffices (lb a docMin : Nat) (curved : Bool) (tension : Bool) (h : 100 ≤ lb) (hd : docMin ≤ lb) :
    anchorageLengthOK lb lb a a docMin curved tension = true := by
  have ha : alpha1 curved tension ≤ 100 := by unfold alpha1; split <;> omega
  have key : lb * a * alpha1 curved tension ≤ 100 * lb * a := by
    calc lb * a * alpha1 curved tension ≤ lb * a * 100 := Nat.mul_le_mul_left _ ha
      _ = 100 * lb * a := by rw [Nat.mul_comm, ← Nat.mul_assoc]
  unfold anchorageLengthOK
  cases tension <;> simp [key, h, hd] <;> omega

/-- High-bond bars may never be anchored by a hook unless always in tension. -/
theorem high_bond_hook_only_tension (s : Stress) :
    anchorageAdmissible .high s .hook false = true ↔ s = .alwaysTension := by
  cases s <;> decide

/-! ## Art. 82 — anchorage of welded meshes -/

/-- Source: DL 349-C/1983 [decreto] art. 82 n.º 1 (vigor 1900-01-01). Minimum transverse bars: simple meshes or double with φ ≤ 8,5 mm: 3 (normal) / 2 (high); double with φ > 8,5 mm: 4 / 3. Diameter in tenths of mm. -/
def meshAnchorBars (double : Bool) (phiTenths : Nat) (b : Bond) : Nat :=
  let big := double && phiTenths > 85
  match b with
  | .normal => if big then 4 else 3
  | .high => if big then 3 else 2

/-- Source: DL 349-C/1983 [decreto] art. 82 n.º 1 (vigor 1900-01-01). Required transverse bars after proportional reduction (rounded up), plus one under frequent large stress variations (82.2). -/
def meshAnchorBarsReq (double : Bool) (phiTenths : Nat) (b : Bond) (asCal asEf : Nat) (fatigue : Bool) : Nat :=
  (meshAnchorBars double phiTenths b * asCal + asEf - 1) / asEf + (if fatigue then 1 else 0)

/-- Source: DL 349-C/1983 [decreto] art. 82 n.º 1 (vigor 1900-01-01). Length: more than 350 mm reduced in proportion A_s,cal/A_s,ef, never under 100 mm; under 82.3 (high bond, transverse bars not counted) the art. 81 straight-anchorage rule applies instead (`art81OK`). -/
def meshAnchorLengthOK (l asCal asEf : Nat) (transverseCounted : Bool) (art81OK : Bool) : Bool :=
  if transverseCounted then 350 * asCal < l * asEf && 100 ≤ l else art81OK

/-- Source: DL 349-C/1983 [decreto] art. 82 n.º 2 (vigor 1900-01-01). With no reduction, fatigue adds exactly one bar. -/
theorem mesh_fatigue_adds_one (d : Bool) (p : Nat) (b : Bond) (a : Nat) (ha : 0 < a) :
    meshAnchorBarsReq d p b a a true = meshAnchorBars d p b + 1 := by
  unfold meshAnchorBarsReq
  have : (meshAnchorBars d p b * a + a - 1) / a = meshAnchorBars d p b := by
    have h1 : meshAnchorBars d p b * a + a - 1 = (a - 1) + a * meshAnchorBars d p b := by
      rw [Nat.mul_comm]; omega
    rw [h1, Nat.add_mul_div_left _ _ ha, Nat.div_eq_of_lt (by omega)]; simp
  simp [this]

/-! ## Art. 84 — splices of ordinary bars -/

/-- Source: DL 349-C/1983 [decreto] art. 84 n.º 2 b) (vigor 1900-01-01). Tension lap: l_b,o = α₂ l_b,net (α₂ in hundredths, Quadro XII missing), not under 200 mm nor the DB-lost floor; compression lap: straight, l_b,o = l_b. -/
def lapLengthOK (l lbNet lb alpha2 docMin : Nat) (tension straight : Bool) : Bool :=
  if tension then alpha2 * lbNet ≤ 100 * l && 200 ≤ l && docMin ≤ l
  else straight && lb ≤ l

/-- Ceiling on the spliced fraction in one section, as (num, den). -/
structure Frac where
  num : Nat
  den : Nat
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 84 n.º 2 c) (vigor 1900-01-01). Fraction of tension bars spliced in one section: high bond φ < 16 → all, φ ≥ 16 → 1/2; normal bond 1/2, 1/4; compression: unrestricted. -/
def maxSplicedFraction (b : Bond) (phiMm : Nat) (tension : Bool) : Frac :=
  if !tension then ⟨1, 1⟩
  else match b with
    | .high => if phiMm < 16 then ⟨1, 1⟩ else ⟨1, 2⟩
    | .normal => if phiMm < 16 then ⟨1, 2⟩ else ⟨1, 4⟩

/-- Source: DL 349-C/1983 [decreto] art. 84 n.º 2 c) (vigor 1900-01-01). Two splices are in different sections only if their midpoints are more than 1,5 l_b,o apart. -/
def differentSections (midDist lbo : Nat) : Bool := 15 * lbo < 10 * midDist

/-- Source: DL 349-C/1983 [decreto] art. 84 n.º 3 (vigor 1900-01-01). Lap splices in ties: forbidden if φ > 16 mm or ratio > 1,5 % (ratio in hundredths of %); at most 1/4 of the section spliced; confinement spacing ≤ 4 φ. -/
def tieLapOK (phiMm ratioHundredths splicedArea totalArea stirrupSpacing : Nat) : Bool :=
  phiMm ≤ 16 && ratioHundredths ≤ 150 && 4 * splicedArea ≤ totalArea && stirrupSpacing ≤ 4 * phiMm

/-- Source: DL 349-C/1983 [decreto] art. 84 n.º 3 a) (vigor 1900-01-01). Tie ceiling as a fraction. -/
def tieFraction : Frac := ⟨1, 4⟩

/-- Source: DL 349-C/1983 [decreto] art. 84 n.º 4 (vigor 1900-01-01). Bundles: splice midpoints at least 1,3 × single-bar lap apart. -/
def bundleSplicesOK (midDist lbo : Nat) : Bool := 13 * lbo ≤ 10 * midDist

/-- Source: DL 349-C/1983 [decreto] art. 84 n.º 5 (vigor 1900-01-01). Loop lap length: inner loop diameter + 7 φ (mm). -/
def loopLap (innerDiam phi : Nat) : Nat := innerDiam + 7 * phi

/-- Source: DL 349-C/1983 [decreto] art. 84 n.º 6 (vigor 1900-01-01). Effective welded section in percent of nominal: 80 % unless careful controlled welding, welded ≤ 1/5 of total, and no frequent large stress variations. Needs weldable steel. -/
def weldedSectionPct (careful : Bool) (welded total : Nat) (fatigue : Bool) : Nat :=
  if careful && 5 * welded ≤ total && !fatigue then 100 else 80

/-- Source: DL 349-C/1983 [decreto] art. 84 n.º 7 (vigor 1900-01-01). Splice methods: lap, welding (weldable bars) or mechanical devices (with justification). -/
def spliceMethodOK (welding mechanical weldable justified : Bool) : Bool :=
  (!welding || weldable) && (!mechanical || justified)

theorem loop_splice_vs_anchor (di phi : Nat) : 2 * loopLap di phi = 2 * loopAnchorHalfMm di phi + 2 * phi := by
  unfold loopLap loopAnchorHalfMm; omega

/-- The tie ceiling 1/4 is never above the general ceiling (fractions compared by cross-multiplication). -/
theorem tie_fraction_never_looser (b : Bond) (phi : Nat) (t : Bool) :
    tieFraction.num * (maxSplicedFraction b phi t).den ≤ (maxSplicedFraction b phi t).num * tieFraction.den := by
  unfold maxSplicedFraction tieFraction
  cases t <;> cases b <;> by_cases h : phi < 16 <;> simp [h]

theorem weld_cliff (total : Nat) :
    weldedSectionPct true total (5 * total) false = 100 ∧
    weldedSectionPct true (total + 1) (5 * total) false = 80 := by
  unfold weldedSectionPct; constructor <;> simp <;> omega

/-! ## Art. 85 — splices of welded meshes -/

/-- Source: DL 349-C/1983 [decreto] art. 85 n.º 1 (vigor 1900-01-01). Splices allowed only where A_s,cal/A_s,ef ≤ 0,7; double meshes with φ > 8,5 mm only if overlapping meshes and not in the most tensioned layer; 85.4: not for normal-bond meshes under frequent large stress variations. -/
def meshSpliceAllowed (asCal asEf : Nat) (double : Bool) (phiTenths : Nat) (overlapping mostTensionedLayer : Bool)
    (b : Bond) (fatigue : Bool) : Bool :=
  10 * asCal ≤ 7 * asEf &&
  (!(double && phiTenths > 85) || (overlapping && !mostTensionedLayer)) &&
  !(fatigue && b == .normal)

/-- Source: DL 349-C/1983 [decreto] art. 85 n.º 2 (vigor 1900-01-01). Lap over 450 mm with ≥ 5 (normal) / 4 (high) transverse bars; under 85.3 or 85.4 (high bond, transverse bars not counted or fatigue) the art. 84 rules decide (`art84OK`). -/
def meshLapOK (l transverseBars : Nat) (b : Bond) (transverseCounted fatigue art84OK : Bool) : Bool :=
  if b == .high && (!transverseCounted || fatigue) then art84OK
  else 450 < l && (match b with | .normal => 5 | .high => 4) ≤ transverseBars

/-- Source: DL 349-C/1983 [decreto] art. 85 n.º 5 (vigor 1900-01-01). Overlapping meshes: splices staggered by at least 1,5 × minimum lap. -/
def meshStaggerOK (dist minLap : Nat) : Bool := 15 * minLap ≤ 10 * dist

/-- Source: DL 349-C/1983 [decreto] art. 85 n.º 6 (vigor 1900-01-01). Distribution (transverse) bar laps: ≥ 200 mm with ≥ 2 (φ ≤ 6,5 mm) or 3 longitudinal bars, plus one in the 85.4 case. -/
def meshTransverseLapOK (l longBars phiTenths : Nat) (fatigue : Bool) : Bool :=
  200 ≤ l && (if phiTenths ≤ 65 then 2 else 3) + (if fatigue then 1 else 0) ≤ longBars

/-- Normal-bond meshes under fatigue can never be spliced. -/
theorem normal_mesh_fatigue_never (a e : Nat) (d : Bool) (p : Nat) (o m : Bool) :
    meshSpliceAllowed a e d p o m .normal true = false := by
  unfold meshSpliceAllowed; simp

/-! ## Art. 87 — theoretical span (values in sixths of mm to keep 1/3 and 1/2 exact) -/

/-- Support condition of a beam span. -/
inductive Support | simple | fixed | continuous | cantileverIsolated | cantileverOfContinuous
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 87 (vigor 1900-01-01). Theoretical span × 6: simply supported min(clear + w₁/3 + w₂/3, clear + d); fixed min(axis distance, clear + d); continuous axis distance; isolated cantilever free overhang + d/2; cantilever of a continuous beam overhang to the support axis (`clear` is the free span or overhang, `w₁ w₂` support widths, axis distance = clear + w₁/2 + w₂/2). -/
def span6 (s : Support) (clear w1 w2 d : Nat) : Nat :=
  match s with
  | .simple => min (6 * clear + 2 * w1 + 2 * w2) (6 * clear + 6 * d)
  | .fixed => min (6 * clear + 3 * w1 + 3 * w2) (6 * clear + 6 * d)
  | .continuous => 6 * clear + 3 * w1 + 3 * w2
  | .cantileverIsolated => 6 * clear + 3 * d
  | .cantileverOfContinuous => 6 * clear + 3 * w1

/-- Source: DL 349-C/1983 [decreto] art. 87 (vigor 1900-01-01). The wide-support alternative (fixed-type spans joined by rigid parts) requires support width ≥ 2 d. -/
def wideSupportAlternativeAllowed (w d : Nat) : Bool := 2 * d ≤ w

theorem span_order (c w1 w2 d : Nat) :
    span6 .simple c w1 w2 d ≤ span6 .fixed c w1 w2 d ∧ span6 .fixed c w1 w2 d ≤ span6 .continuous c w1 w2 d := by
  simp only [span6]; omega

/-! ## Art. 90 — longitudinal reinforcement of beams -/

/-- Source: DL 349-C/1983 [decreto] art. 90 n.º 1 (vigor 1900-01-01). Minimum tension reinforcement ratio, hundredths of %: A235 0,25; A400 0,15; A500 0,12. -/
def minLongRatio : Steel → Nat
  | .A235 => 25 | .A400 => 15 | .A500 => 12

/-- Source: DL 349-C/1983 [decreto] art. 90 n.º 2 (vigor 1900-01-01). Tension or compression area ≤ 4 % of the gross section. -/
def maxLongOK (area gross : Nat) : Bool := 100 * area ≤ 4 * gross

/-- Source: DL 349-C/1983 [decreto] art. 90 n.º 1 (vigor 1900-01-01). Ratio check with ρ given in hundredths of %. -/
def longRatioOK (st : Steel) (rhoHundredths : Nat) : Bool := minLongRatio st ≤ rhoHundredths && rhoHundredths ≤ 400

theorem min_ratio_below_max (st : Steel) : minLongRatio st < 400 := by cases st <;> decide

/-! ## Art. 92 — curtailment of beam reinforcement (shift a_l in quarters of d) -/

/-- Shear reinforcement layout for the shift rule. -/
inductive ShearLayout | verticalStirrups | verticalPlusBent45 | inclinedStirrups45
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 92 n.º 1 (vigor 1900-01-01). a_l in quarters of d: d, 0,75 d, 0,5 d; reduced by 0,25 d where V_Sd > 2/3 τ₂ b_w d (`vRef` = τ₂ b_w d). -/
def shiftQuarters (l : ShearLayout) (vSd vRef : Nat) : Nat :=
  let base := match l with | .verticalStirrups => 4 | .verticalPlusBent45 => 3 | .inclinedStirrups45 => 2
  if 3 * vSd > 2 * vRef then base - 1 else base

/-- Source: DL 349-C/1983 [decreto] art. 92 n.º 3 (vigor 1900-01-01). Anchorage of a curtailed bar reused as bent-up bar: art. 81 length +30 % in tension zone, −30 % in compression zone (×10). -/
def bentUpAnchor10 (lbNet : Nat) (tensionZone : Bool) : Nat := if tensionZone then 13 * lbNet else 7 * lbNet

theorem shift_le_d (l : ShearLayout) (v r : Nat) : 1 ≤ shiftQuarters l v r ∧ shiftQuarters l v r ≤ 4 := by
  cases l <;> simp only [shiftQuarters] <;> split <;> omega

/-! ## Art. 93 — longitudinal reinforcement at supports -/

/-- Source: DL 349-C/1983 [decreto] art. 93 n.º 1 (vigor 1900-01-01). At fixed/continuity supports anchorage counts from min(support width, 2 d) inside the inner face. -/
def fixedAnchorStart (w d : Nat) : Nat := min w (2 * d)

/-- Source: DL 349-C/1983 [decreto] art. 93 n.º 2 (vigor 1900-01-01). At least 1/4 of the maximum span tension steel continued to the supports. -/
def beamSupportSteelOK (atSupport maxSpan : Nat) : Bool := maxSpan ≤ 4 * atSupport

/-- Source: DL 349-C/1983 [decreto] art. 93 n.º 2 a) (vigor 1900-01-01). Anchorage force F_s = V_Sd a_l / d, with a_l in quarters of d (×4). -/
def supportForce4 (vSd shiftQ : Nat) : Nat := vSd * shiftQ

/-- Source: DL 349-C/1983 [decreto] art. 93 n.º 2 a) (vigor 1900-01-01). Anchorage start (×3): inner face for direct supports, 1/3 of the width in for indirect ones. -/
def pinnedAnchorStart3 (w : Nat) (direct : Bool) : Nat := if direct then 0 else w

/-- Source: DL 349-C/1983 [decreto] art. 93 n.º 2 a) (vigor 1900-01-01). Direct supports (and, by 93.2 b), fixed/continuity ones): computed length may be cut by 1/3, keeping the floor `floorMin` (art. 82 minima for meshes, the DB-lost 81.4 floor for bars). Returns ×3. -/
def supportAnchorLen3 (computed floorMin : Nat) (direct : Bool) : Nat :=
  if direct then max (2 * computed) (3 * floorMin) else 3 * computed

/-! ## Art. 94 — shear reinforcement of beams -/

/-- Shear zone relative to `vRef` = τ₂ b_w d. -/
def shearZone (vSd vRef : Nat) : Nat :=
  if 6 * vSd ≤ vRef then 0 else if 3 * vSd ≤ 2 * vRef then 1 else 2

/-- Source: DL 349-C/1983 [decreto] art. 94 n.º 3 (vigor 1900-01-01). Spacing ceiling for normal stirrups (mm, rounded down): zone 0 min(0,9 d, 300); zone 1 min(0,5 d, 250); zone 2 min(0,3 d, 200). -/
def stirrupMaxSpacing (zone d : Nat) : Nat :=
  match zone with
  | 0 => min (9 * d / 10) 300
  | 1 => min (5 * d / 10) 250
  | _ => min (3 * d / 10) 200

/-- Source: DL 349-C/1983 [decreto] art. 94 n.º 3 (vigor 1900-01-01). Inclined stirrups: ceiling × (1 + cotg α) (factor in thousandths), never above 300 mm. -/
def inclinedStirrupMaxSpacing (zone d factorMilli : Nat) : Nat :=
  min (stirrupMaxSpacing zone d * factorMilli / 1000) 300

/-- Source: DL 349-C/1983 [decreto] art. 94 n.º 1 (vigor 1900-01-01). Distance between consecutive legs ≤ d and ≤ 600 mm; stirrups over full height enclosing tension steel. -/
def stirrupLegsOK (legDist d : Nat) : Bool := legDist ≤ d && legDist ≤ 600

/-- Source: DL 349-C/1983 [decreto] art. 94 n.º 2 (vigor 1900-01-01). Minimum stirrup ratio, hundredths of %: A235 0,16; A400 0,10; A500 0,08. -/
def minStirrupRatio : Steel → Nat
  | .A235 => 16 | .A400 => 10 | .A500 => 8

/-- Source: DL 349-C/1983 [decreto] art. 94 n.º 2 (vigor 1900-01-01). Ratio check: where V_Sd ≤ τ₁ b_w d (`v1Ref`), the minimum is scaled by V_Sd/(τ₁ b_w d). -/
def stirrupRatioOK (st : Steel) (rhoHundredths vSd v1Ref : Nat) : Bool :=
  if vSd ≤ v1Ref then minStirrupRatio st * vSd ≤ rhoHundredths * v1Ref
  else minStirrupRatio st ≤ rhoHundredths

/-- Source: DL 349-C/1983 [decreto] art. 94 n.º 4 (vigor 1900-01-01). Bent-up bars: spacing ≤ 0,9 d (1 + cotg α), halved where V_Sd > 2/3 τ₂ b_w d (factor in thousandths). -/
def bentBarSpacingOK (s d factorMilli vSd vRef : Nat) : Bool :=
  if 3 * vSd > 2 * vRef then 2 * 10000 * s ≤ 9 * d * factorMilli
  else 10000 * s ≤ 9 * d * factorMilli

theorem stirrup_spacing_monotone (d : Nat) :
    stirrupMaxSpacing 2 d ≤ stirrupMaxSpacing 1 d ∧ stirrupMaxSpacing 1 d ≤ stirrupMaxSpacing 0 d := by
  simp only [stirrupMaxSpacing]; omega

theorem inclination_useless_deep (d f : Nat) (hd : 334 ≤ d) (hf : 1000 ≤ f) :
    inclinedStirrupMaxSpacing 0 d f = stirrupMaxSpacing 0 d := by
  simp only [inclinedStirrupMaxSpacing, stirrupMaxSpacing]
  have h1 : min (9 * d / 10) 300 = 300 := by omega
  rw [h1]
  have : 300 ≤ 300 * f / 1000 := by
    apply (Nat.le_div_iff_mul_le (by decide)).2; omega
  omega

/-! ## Art. 95 — torsion reinforcement -/

/-- Source: DL 349-C/1983 [decreto] art. 95 (vigor 1900-01-01). Closed links spaced ≤ u_ef/8 and ≤ 300 mm; longitudinal bars spaced ≤ 350 mm with at least one bar at each corner. -/
def torsionOK (linkSpacing uef longSpacing corners cornersWithBar : Nat) (linksClosedPer84 : Bool) : Bool :=
  linksClosedPer84 && 8 * linkSpacing ≤ uef && linkSpacing ≤ 300 && longSpacing ≤ 350 && corners ≤ cornersWithBar

/-! ## Art. 96 — web reinforcement -/

/-- Source: DL 349-C/1983 [decreto] art. 96 (vigor 1900-01-01). Beams deeper than 1 m: web bars on each face of the same steel, area per face ≥ 4 % of the tension steel. -/
def webSteelOK (hMm perFace tensionArea : Nat) (sameSteel : Bool) : Bool :=
  hMm ≤ 1000 || (sameSteel && 4 * tensionArea ≤ 100 * perFace)

/-! ## Art. 102 — minimum thickness of solid slabs -/

/-- Slab loading class for 102.1. -/
inductive SlabUse | inaccessibleRoof | distributed | concentrated | heavyConcentrated | onColumns
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 102 n.º 1 (vigor 1900-01-01). Minimum thickness (mm): 50, 70, 100, 120, 150. -/
def minSlabThickness : SlabUse → Nat
  | .inaccessibleRoof => 50 | .distributed => 70 | .concentrated => 100
  | .heavyConcentrated => 120 | .onColumns => 150

/-- Source: DL 349-C/1983 [decreto] art. 102 n.º 2 a) (vigor 1900-01-01). l_i/h ≤ 30 η, with l_i = α l (α, η in thousandths; α from Quadro XV, η from art. 89, both inputs). -/
def slabSlenderA (li h etaMilli : Nat) : Bool := 1000 * li ≤ 30 * etaMilli * h

/-- Source: DL 349-C/1983 [decreto] art. 102 n.º 2 b) (vigor 1900-01-01). Slabs affecting partitions: l_i/h ≤ 180 η / l_i (metres), i.e. l_i² ≤ 180 · ηMilli · h in mm. -/
def slabSlenderB (li h etaMilli : Nat) : Bool := li * li ≤ 180 * etaMilli * h

/-- Source: DL 349-C/1983 [decreto] art. 102 n.º 2 (vigor 1900-01-01). Full thickness check (special justification under arts. 72/73 waives 102.2). -/
def slabThicknessOK (u : SlabUse) (li h etaMilli : Nat) (partitions justified : Bool) : Bool :=
  minSlabThickness u ≤ h && (justified || (slabSlenderA li h etaMilli && (!partitions || slabSlenderB li h etaMilli)))

theorem slab_thickness_monotone :
    minSlabThickness .inaccessibleRoof < minSlabThickness .distributed ∧
    minSlabThickness .distributed < minSlabThickness .concentrated ∧
    minSlabThickness .concentrated < minSlabThickness .heavyConcentrated ∧
    minSlabThickness .heavyConcentrated < minSlabThickness .onColumns := by decide

theorem slab_b_implied_short (li h e : Nat) (hl : li ≤ 6000) (ha : slabSlenderA li h e = true) :
    slabSlenderB li h e = true := by
  simp only [slabSlenderA, slabSlenderB, decide_eq_true_eq] at *
  have h1 : 1000 * (li * li) ≤ 30 * e * h * li := by
    rw [← Nat.mul_assoc]; exact Nat.mul_le_mul_right li ha
  have h2 : 30 * e * h * li ≤ 30 * e * h * 6000 := Nat.mul_le_mul_left _ hl
  have h3 : 30 * e * h * 6000 = 1000 * (180 * e * h) := by
    simp only [Nat.mul_assoc, Nat.mul_comm]
  omega

theorem slab_b_binds_long : slabSlenderA 7000 250 1000 = true ∧ slabSlenderB 7000 250 1000 = false := by decide

/-! ## Arts. 105–111 — solid slab detailing -/

/-- Source: DL 349-C/1983 [decreto] art. 105 n.º 1 (vigor 1900-01-01). Main bar spacing ≤ 1,5 h and ≤ 350 mm; 105.2: also ≤ twice the art. 91 beam value (`beamMax`, input) unless justified under arts. 68/70. -/
def slabMainSpacingOK (s h beamMax : Nat) (justified : Bool) : Bool :=
  2 * s ≤ 3 * h && s ≤ 350 && (justified || s ≤ 2 * beamMax)

/-- Source: DL 349-C/1983 [decreto] art. 106 (vigor 1900-01-01). Slabs: steel prolonged to supports ≥ 1/2 of the maximum span tension steel (any support type). -/
def slabSupportSteelOK (atSupport maxSpan : Nat) : Bool := maxSpan ≤ 2 * atSupport

/-- Source: DL 349-C/1983 [decreto] art. 106 (vigor 1900-01-01). Slab shift a_l in quarters of d: 1,5 d without shear reinforcement, else the beam rule of art. 92. -/
def slabShiftQuarters (hasShearSteel : Bool) (l : ShearLayout) (vSd vRef : Nat) : Nat :=
  if hasShearSteel then shiftQuarters l vSd vRef else 6

theorem slab_shift_exceeds_beam (l : ShearLayout) (v r : Nat) :
    shiftQuarters l v r < slabShiftQuarters false l v r := by
  have := (shift_le_d l v r).2; simp [slabShiftQuarters]; omega

theorem slab_support_stricter (a m : Nat) : slabSupportSteelOK a m = true → beamSupportSteelOK a m = true := by
  simp only [slabSupportSteelOK, beamSupportSteelOK, decide_eq_true_eq]; omega

/-- Source: DL 349-C/1983 [decreto] art. 107 n.º 1 (vigor 1900-01-01). Shear steel only by bent bars allowed where v_Sd ≤ τ₂ d / 3 (`vRef` = τ₂ d); beyond, stirrups must provide at least the 94.2 minimum. -/
def slabBentOnlyAllowed (vSd vRef : Nat) : Bool := 3 * vSd ≤ vRef

/-- Source: DL 349-C/1983 [decreto] art. 107 n.º 1 (vigor 1900-01-01). Slab shear steel ratio and stirrup share (hundredths of %). -/
def slabShearSteelOK (st : Steel) (totalRho stirrupRho vSd vRef : Nat) : Bool :=
  minStirrupRatio st ≤ totalRho && (slabBentOnlyAllowed vSd vRef || minStirrupRatio st ≤ stirrupRho)

/-- Source: DL 349-C/1983 [decreto] art. 107 n.º 2 (vigor 1900-01-01). Spacing: along span 1,2 d (bent 45°) / 0,6 d (vertical stirrups); across ≤ 1,5 d and ≤ 600 mm. -/
def slabShearSpacingOK (along across d : Nat) (bent : Bool) : Bool :=
  (if bent then 10 * along ≤ 12 * d else 10 * along ≤ 6 * d) && 2 * across ≤ 3 * d && across ≤ 600

/-- Source: DL 349-C/1983 [decreto] art. 108 n.º 1 (vigor 1900-01-01). One-way slabs: distribution bars spaced ≤ 350 mm, area ≥ 20 % of main steel (at the root for cantilevers). -/
def distributionOK (spacing distArea mainArea : Nat) : Bool := spacing ≤ 350 && mainArea ≤ 5 * distArea

/-- Source: DL 349-C/1983 [decreto] art. 108 n.º 2 (vigor 1900-01-01). Top steel over parallel fixed/continuity supports extends ≥ 1/4 of the main theoretical span. -/
def parallelSupportSteelOK (extension span : Nat) : Bool := span ≤ 4 * extension

/-- Source: DL 349-C/1983 [decreto] art. 109 (vigor 1900-01-01). Free edges: ≥ 2 edge bars, U-bars extending ≥ 2 h, area per face (thousandths of cm²/m) ≥ 0,05 d (A235) or 0,025 d (A400/A500), d in cm; spacing ≤ 350 mm. -/
def freeEdgeOK (st : Steel) (edgeBars extension hMm areaMilliCm2 dCm spacing : Nat) : Bool :=
  2 ≤ edgeBars && 2 * hMm ≤ extension && spacing ≤ 350 &&
  (if st == .A235 then 50 * dCm else 25 * dCm) ≤ areaMilliCm2

/-- Source: DL 349-C/1983 [decreto] art. 111 (vigor 1900-01-01). Concentrated loads on one-way slabs (×2): main steel in a strip max(0,5 b_m, b_y); distribution steel ≥ 60 % of the main load steel over max(0,5 b_m, b_x). -/
def concentratedStrips2 (bm bx by_ : Nat) : Nat × Nat := (max bm (2 * by_), max bm (2 * bx))

/-- Source: DL 349-C/1983 [decreto] art. 111 (vigor 1900-01-01). Distribution steel area ≥ 60 % of the main steel due to the load. -/
def concentratedDistOK (distArea mainArea : Nat) : Bool := 6 * mainArea ≤ 10 * distArea

/-! ## Arts. 114–117 — ribbed slabs -/

/-- Source: DL 349-C/1983 [decreto] art. 114 (vigor 1900-01-01). Ribs ≥ 50 mm wide, clear distance ≤ 800 mm; one-way slabs: transverse ribs ≥ 50 mm wide, axis spacing ≤ 10 h, height ≥ 0,8 h. -/
def ribsOK (ribWidth clearDist : Nat) (oneWay : Bool) (trWidth trSpacing trHeight h : Nat) : Bool :=
  50 ≤ ribWidth && clearDist ≤ 800 &&
  (!oneWay || (50 ≤ trWidth && trSpacing ≤ 10 * h && 8 * h ≤ 10 * trHeight))

/-- Source: DL 349-C/1983 [decreto] art. 115 (vigor 1900-01-01). Topping thickness (mm): 50 without formwork blocks; with blocks 40 if rib clear distance > 500 mm, else 30. -/
def minTopping (blocks : Bool) (clearDist : Nat) : Nat :=
  if !blocks then 50 else if clearDist > 500 then 40 else 30

theorem topping_monotone (b : Bool) (c c' : Nat) (h : c ≤ c') : minTopping b c ≤ minTopping b c' := by
  cases b <;> simp only [minTopping] <;> by_cases h1 : c > 500 <;> by_cases h2 : c' > 500 <;> simp [h1, h2] <;> omega

/-- Source: DL 349-C/1983 [decreto] art. 116 (vigor 1900-01-01). Rib steel per beam rules (part A); transverse ribs: bottom steel ≥ 10 % of main-rib steel within one transverse-rib spacing, plus stirrups. -/
def transverseRibSteelOK (trArea mainAreaInSpacing : Nat) (beamRulesOK stirrups : Bool) : Bool :=
  beamRulesOK && stirrups && mainAreaInSpacing ≤ 10 * trArea

/-- Source: DL 349-C/1983 [decreto] art. 117 (vigor 1900-01-01). Topping bars in both directions spaced ≤ 250 mm; in one-way slabs bars parallel to main ribs up to 350 mm. -/
def toppingSpacingOK (spacing : Nat) (oneWay parallelToRibs : Bool) : Bool :=
  spacing ≤ (if oneWay && parallelToRibs then 350 else 250)

/-! ## Art. 119 — flat slabs -/

/-- Source: DL 349-C/1983 [decreto] art. 119 n.º 1 a) (vigor 1900-01-01). Slab-beam stiffness in percent of its value: halved for horizontal forces. -/
def frameStiffnessPct (horizontal : Bool) : Nat := if horizontal then 50 else 100

/-- Source: DL 349-C/1983 [decreto] art. 119 n.º 2 (vigor 1900-01-01). Central-strip moment of an edge frame (×4): one quarter of the Quadro XVII value (`tableMoment`, input) if laterally supported by a wall or edge beam of height ≥ 1,5 h. -/
def edgeCentralMoment4 (tableMoment edgeHeight h : Nat) (wallOrBeam : Bool) : Nat :=
  if wallOrBeam && 3 * h ≤ 2 * edgeHeight then tableMoment else 4 * tableMoment

/-! ## Art. 120 — columns -/

/-- Column section shape. -/
inductive ColumnSection | solid | composite | hollow
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 120 n.º 1 (vigor 1900-01-01). Minimum dimensions (mm): solid ≥ 200; composite rectangles: short side ≥ 150, long side ≥ 200; hollow: also walls ≥ 100. -/
def columnDimsOK (s : ColumnSection) (minDim longSide wall : Nat) : Bool :=
  match s with
  | .solid => 200 ≤ minDim
  | .composite => 150 ≤ minDim && 200 ≤ longSide
  | .hollow => 200 ≤ minDim && 100 ≤ wall

/-- Source: DL 349-C/1983 [decreto] art. 120 n.º 2 (vigor 1900-01-01). Slenderness λ ≤ 140. -/
def columnSlendernessOK (lambda : Nat) : Bool := lambda ≤ 140

end Law.Acts.DL_349_C_1983.P033
