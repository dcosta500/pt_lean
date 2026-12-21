import Law.Common

/-!
# DL 349-C/1983 (REBAP) — detailing of columns, walls, deep beams, short corbels, concentrated loads,
# seismic ductility rules and execution tolerances, batch 034

## Articles formalized (all [decreto])
121 (column longitudinal reinforcement: 0,8/0,6 % minimum, reduction via fictitious section with a 0,4/0,3 %
floor, 8 % maximum, bars per corner / 6 for circular, Ø ≥ 12/10 mm, spacing ≤ 30 cm unless face ≤ 40 cm),
122 (column ties: spacing ≤ min(12 Ø, least dimension, 30 cm), Ø ≥ 8 mm when longitudinal Ø ≥ 25 mm,
135° restraint with its two exemptions), 124 (wall thickness ≥ 10 cm, λ ≤ 120), 125 (wall vertical reinforcement
0,4/0,3 % – 4 %, spacing ≤ min(2 t, 30 cm)), 126 (wall horizontal reinforcement, spacing ≤ 30 cm),
127 (ties when vertical steel > 2 %: spacing ≤ min(16 Ø, 2 t, 30 cm)), 129 (deep-beam theoretical span and
thickness), 130 (lever arm table and A_s = M_Sd / (f_syd z)), 131 (shear and support-reaction checks),
132 (main-reinforcement bands), 133 (web mesh and support reinforcement), 134 (suspension and indirect supports),
136 (corbel tie and strut, fictitious corbel d = 2a, indirect support halves), 137 (corbel minimum tie and
supplementary steel), 139 (local pressure: cap 3,3 f_cd, early-age substitution), 140 (bursting forces),
141 (several concentrated forces), 143 (ductile frame beams), 144 (ductile columns), 145 (frame joints),
146 (ductile walls), 150 (prestressing tendon position tolerances), 153 (striking of formwork),
155 (cutting and bending of bars).

## Modelling choices and readings
* Units: lengths in mm, areas in mm², all `Nat`. Reinforcement ratios in basis points (1 bp = 0,01 %), so a
  ratio check `As ≥ ρ·Ac` is `10000·As ≥ bp·Ac`. Forces, moments and stresses are `Nat` in any consistent unit
  system; checks are cross-multiplied so no division is needed. Fractional coefficients are kept exact by
  scaling (e.g. the lever arm of art. 130 is computed as `20·z`).
* Slenderness λ is given in tenths (`λ10`), since it is not an integer in general.
* Values defined outside the batch (τ₂ of art. 53, the art. 90 minimum ratio, the shear produced by the
  resisting moments, the strut-and-tie force read from figure 10, the art. 139 pressure formula) are inputs.
* Steel classes: `A235` vs `A400`/`A500`; every minimum in the batch distinguishes only these two groups.
* Judgment terms ("secção de betão por si só suficiente", "sensivelmente superior", "indispensável",
  "prove que ... não altera") are `Bool` inputs.
* Art. 121.1: the fictitious section is at most the real one (`min Afict Ac`); the reduced minimum still has the
  absolute floor. Art. 121.4: faces ≤ 40 cm need only corner bars, i.e. the 30 cm spacing limit is waived.
* Art. 130: outside the stated l/h ranges the article gives no z (`none`); the text does not define a
  deep beam here (art. 128 is not in the batch).
* Art. 137.1 "distribuída numa altura igual a 0,25 d" and art. 132.2 "deve ser colocada a fracção" are read as
  equalities. Art. 141.1/141.2 turn on judgment and are encoded only as Bool triggers.
* Art. 153.2: Quadro XVIII is an image ("ver documento original"); the table value is an input and only the
  cold-day extension is formalized. Art. 153.3 requires strength > 2 × maximum stress and ≥ 10 MPa
  (stresses in kPa here).
* Art. 150: tolerances in µm (d, b in mm), so ±0,025 d is `25·d`.

## Notes (not findings)
* Art. 129 refers forward to art. 131 for possibly stricter thickness limits; art. 131 contains no thickness
  limit as such (it limits shear via b), so the remark is an indirect one.
* Art. 130's ranges and art. 143.1 (l/h ≥ 4) are disjoint: a ductile frame beam is never a deep beam
  (`frame_beam_not_deep`).
* Art. 132.2: the upper-band fraction 0,5(l/h − 1) reaches 1 at l/h = 3 (all steel in the upper band) and is
  continuous with the l ≤ h single-band rule at l = h (`neg_band_continuous`).
* Art. 144.2 "em caso algum" removes the art. 121.1 reduction for ductile columns (`seismic_min_no_reduction`);
  art. 144.3 (6 %) is stricter than 121.2 (8 %); the 10 cm spacing of 144.6 is always binding against
  122.1 once 121.3 and 144.1 hold (`critical_zone_spacing_binding`). Intended layering, not conflicts.
* Art. 146.1 geometry implies art. 124 (`ductile_wall_meets_general`).
* Art. 140.2: the F(e/a − 1/6) formula is positive exactly when e > a/6, i.e. outside the central core of a
  rectangular section (`surface_force_pos_iff`).

## Findings
* Art. 126.1: depends on which text is the official one. The DB has «0,001 b a, no caso de armaduras
  de A235, e a 0,005 b a, no caso de armaduras de aço A400 ou A500».
  - The official coefficient is 0,005: the higher-strength steels need five times *more* horizontal
    wall reinforcement than A235, the opposite of every other minimum in the batch (121.1, 125.1,
    133.1, 137.1, 143.6, 146.2), where they need less (`horizontal_min_inverted`).
  - The official coefficient is 0,0005, and the DB has a transcription error: A400 and A500 need
    half of what A235 needs, the same proportion as in 133.1 («inferiores a 0,1, no caso de
    armaduras de aço A235, e a 0,05, no caso de armaduras de aço A400 ou A500»). No defect. No
    theorem encodes this text.
  The original in the Diário da República was not checked. DL 95/2019 art. 18 n.º 2 b) revoked the
  regulation «no que diz respeito à aplicação a estruturas de betão para edifícios».

## Left out
Commentary paragraphs without a rule (node detailing advice in 122, stability advice in 130, lintel advice in
146), the art. 139 pressure formula and the figures 10–15 (images), Quadro XVIII.
-/

namespace Law.Acts.DL_349_C_1983.P034

/-- Reinforcing steel classes named in the batch. -/
inductive Steel | A235 | A400 | A500
  deriving DecidableEq, Repr

/-! ## Art. 121 — column longitudinal reinforcement -/

/-- Source: DL 349-C/1983 [decreto] art. 121 n.º 1 (vigor 1900-01-01). Standard minimum ratio (bp): 0,8 % A235, 0,6 % A400/A500. -/
def colMinBp : Steel → Nat
  | .A235 => 80
  | _ => 60

/-- Source: DL 349-C/1983 [decreto] art. 121 n.º 1 (vigor 1900-01-01). Absolute floor on the real section (bp): 0,4 % A235, 0,3 % A400/A500. -/
def colFloorBp : Steel → Nat
  | .A235 => 40
  | _ => 30

/-- Source: DL 349-C/1983 [decreto] art. 121 n.º 1 (vigor 1900-01-01). Minimum longitudinal steel; if the concrete alone suffices the ratio may be applied to the fictitious homothetic section, but never below the floor on the real section. -/
def colLongMinOk (s : Steel) (concreteAloneSuffices : Bool) (Ac Afict As : Nat) : Prop :=
  if concreteAloneSuffices then
    10000 * As ≥ colMinBp s * min Afict Ac ∧ 10000 * As ≥ colFloorBp s * Ac
  else 10000 * As ≥ colMinBp s * Ac

/-- Source: DL 349-C/1983 [decreto] art. 121 n.º 2 (vigor 1900-01-01). Maximum 8 % of the column section, also in lap-splice zones (As counts all bars there). -/
def colLongMaxOk (Ac As : Nat) : Prop := 10000 * As ≤ 800 * Ac

/-- Source: DL 349-C/1983 [decreto] art. 121 n.º 3 (vigor 1900-01-01). Minimum bar diameter (mm): 12 A235, 10 A400/A500. -/
def colMinDiam : Steel → Nat
  | .A235 => 12
  | _ => 10

/-- Source: DL 349-C/1983 [decreto] art. 121 n.º 3 (vigor 1900-01-01). One bar at each (salient or re-entrant) corner, 6 bars for circular sections; minimum diameter. -/
def colBarsOk (s : Steel) (circular : Bool) (corners nBars diam : Nat) : Prop :=
  (if circular then nBars ≥ 6 else nBars ≥ corners) ∧ diam ≥ colMinDiam s

/-- Source: DL 349-C/1983 [decreto] art. 121 n.º 4 (vigor 1900-01-01). Bar spacing ≤ 300 mm, waived on faces ≤ 400 mm wide (corner bars suffice). -/
def colFaceSpacingOk (faceWidth spacing : Nat) : Prop := faceWidth ≤ 400 ∨ spacing ≤ 300

/-- The reduction of 121.1 can at most halve the standard minimum. -/
theorem reduction_at_most_halves (s : Steel) (Ac Afict As : Nat)
    (h : colLongMinOk s true Ac Afict As) : 2 * (10000 * As) ≥ colMinBp s * Ac := by
  simp only [colLongMinOk, if_true] at h
  cases s <;> simp [colMinBp, colFloorBp] at * <;> omega

/-- The standard minimum always implies the reduced one (the reduction only relaxes). -/
theorem standard_implies_reduced (s : Steel) (Ac Afict As : Nat)
    (h : colLongMinOk s false Ac Afict As) : colLongMinOk s true Ac Afict As := by
  simp only [colLongMinOk] at *
  simp only [if_true]
  have hm : min Afict Ac ≤ Ac := Nat.min_le_right _ _
  refine ⟨?_, ?_⟩
  · exact Nat.le_trans (Nat.mul_le_mul_left _ hm) (by simpa using h)
  · cases s <;> simp [colMinBp, colFloorBp] at * <;> omega

/-! ## Art. 122 — column transverse reinforcement -/

/-- Source: DL 349-C/1983 [decreto] art. 122 n.º 1 (vigor 1900-01-01). Maximum tie spacing: least of 12 × smallest longitudinal Ø, least section dimension, 300 mm. -/
def tieSpacingMax (minLongDiam leastDim : Nat) : Nat := min (12 * minLongDiam) (min leastDim 300)

/-- Source: DL 349-C/1983 [decreto] art. 122 n.º 2 (vigor 1900-01-01). Longitudinal bars Ø ≥ 25 mm require ties Ø ≥ 8 mm. -/
def tieDiamOk (maxLongDiam tieDiam : Nat) : Prop := maxLongDiam ≥ 25 → tieDiam ≥ 8

/-- Source: DL 349-C/1983 [decreto] art. 122 n.º 3 (vigor 1900-01-01). Each longitudinal bar embraced by tie legs at an angle ≤ 135°, except non-corner bars < 150 mm from a restrained bar, and circular sections. -/
def barRestraintOk (circular isCorner : Bool) (angleDeg distToRestrained : Nat) : Prop :=
  circular = true ∨ angleDeg ≤ 135 ∨ (isCorner = false ∧ distToRestrained < 150)

/-! ## Art. 124–127 — walls -/

/-- Source: DL 349-C/1983 [decreto] art. 124 (vigor 1900-01-01). Wall thickness ≥ 100 mm and slenderness λ ≤ 120 (λ in tenths). -/
def wallGeomOk (t lambda10 : Nat) : Prop := t ≥ 100 ∧ lambda10 ≤ 1200

/-- Source: DL 349-C/1983 [decreto] art. 125 n.º 1 (vigor 1900-01-01). Minimum vertical wall ratio (bp): 0,4 % A235, 0,3 % A400/A500. -/
def wallVertMinBp : Steel → Nat
  | .A235 => 40
  | _ => 30

/-- Source: DL 349-C/1983 [decreto] art. 125 n.º 1 (vigor 1900-01-01). Vertical reinforcement checks (minimum, 4 % maximum, two faces, spacing ≤ min(2 t, 300)), n.º 1-3. -/
def wallVertOk (s : Steel) (Aw As t spacing : Nat) (bothFaces : Bool) : Prop :=
  10000 * As ≥ wallVertMinBp s * Aw ∧ 10000 * As ≤ 400 * Aw ∧ bothFaces = true ∧
    spacing ≤ min (2 * t) 300

/-- Source: DL 349-C/1983 [decreto] art. 126 n.º 1 (vigor 1900-01-01). Minimum horizontal steel per face over height a, in bp of b·a, as printed: 0,001 b a (A235), 0,005 b a (A400/A500). -/
def wallHorizMinBp : Steel → Nat
  | .A235 => 10
  | _ => 50

/-- Source: DL 349-C/1983 [decreto] art. 126 n.º 1 (vigor 1900-01-01). Horizontal steel on both faces, outside the vertical steel, per-face minimum, spacing ≤ 300 mm (n.º 2). -/
def wallHorizOk (s : Steel) (b a AsFace spacing : Nat) (outsideVertical : Bool) : Prop :=
  10000 * AsFace ≥ wallHorizMinBp s * (b * a) ∧ outsideVertical = true ∧ spacing ≤ 300

/-- Source: DL 349-C/1983 [decreto] art. 127 (vigor 1900-01-01). Vertical steel above 2 % of the wall section must be tied as in art. 122. -/
def wallNeedsTies (Aw As : Nat) : Prop := 10000 * As > 200 * Aw

/-- Source: DL 349-C/1983 [decreto] art. 127 (vigor 1900-01-01). Tie spacing in such walls: least of 16 × smallest vertical Ø, 2 × thickness, 300 mm. -/
def wallTieSpacingMax (minVertDiam t : Nat) : Nat := min (16 * minVertDiam) (min (2 * t) 300)

/-- Finding that depends on the text of art. 126.1: with 0,005, as the DB prints it, the horizontal
minimum is *higher* for A400/A500 than for A235, while the vertical wall minimum (125.1) and the
column minimum (121.1) are lower. If the official text has 0,0005, there is no defect. -/
theorem horizontal_min_inverted (s : Steel) (hs : s ≠ .A235) :
    wallHorizMinBp s > wallHorizMinBp .A235 ∧ wallVertMinBp s < wallVertMinBp .A235 ∧
      colMinBp s < colMinBp .A235 := by
  cases s <;> simp_all [wallHorizMinBp, wallVertMinBp, colMinBp]

/-- The same finding, with the same text: an A400 wall needs, per face, more horizontal steel
(0,5 %) than its whole vertical minimum (0,3 %). -/
theorem horizontal_exceeds_vertical_A400 : wallHorizMinBp .A400 > wallVertMinBp .A400 := by decide

/-! ## Art. 129–134 — deep beams -/

/-- Source: DL 349-C/1983 [decreto] art. 129 n.º 1 (vigor 1900-01-01). Theoretical span ×100: least of axis distance and clear span + 15 % (same rule for cantilevers with theoretical / free overhang). -/
def deepSpanX100 (axisDist clearSpan : Nat) : Nat := min (100 * axisDist) (115 * clearSpan)

/-- Source: DL 349-C/1983 [decreto] art. 129 n.º 2 (vigor 1900-01-01). Deep-beam thickness ≥ 100 mm. -/
def deepThickOk (b : Nat) : Prop := b ≥ 100

/-- Support conditions distinguished in art. 130. -/
inductive DeepKind | simple | contEnd | contInner | cantilever
  deriving DecidableEq, Repr

/-- Source: DL 349-C/1983 [decreto] art. 130 (vigor 1900-01-01). Lever arm `20·z` from span l and height h; `none` outside the stated l/h ranges. -/
def zX20 : DeepKind → Nat → Nat → Option Nat
  | .simple, l, h => if l ≤ h then some (12 * l) else if l ≤ 2 * h then some (3 * l + 9 * h) else none
  | .contEnd, l, h => if l ≤ h then some (9 * l) else if 2 * l ≤ 5 * h then some (4 * l + 5 * h) else none
  | .contInner, l, h => if l ≤ h then some (9 * l) else if l ≤ 3 * h then some (3 * l + 6 * h) else none
  | .cantilever, l, h =>
      if 2 * l ≤ h then some (24 * l) else if l ≤ h then some (6 * l + 9 * h) else none

/-- Source: DL 349-C/1983 [decreto] art. 130 (vigor 1900-01-01). Main reinforcement A_s ≥ M_Sd / (f_syd z), cross-multiplied with `20·z`. -/
def deepAsOk (k : DeepKind) (l h M fsyd As : Nat) : Prop :=
  match zX20 k l h with
  | some z20 => 20 * M ≤ As * fsyd * z20
  | none => False

/-- The two branches of each lever-arm formula meet at the range boundary (no cliff). -/
theorem z_continuous (l : Nat) :
    3 * l + 9 * l = 12 * l ∧ 4 * l + 5 * l = 9 * l ∧ 3 * l + 6 * l = 9 * l ∧
      6 * l + 9 * (2 * l) = 24 * l := by omega

/-- In every case the lever arm is at most 0,75 h. -/
theorem z_le_three_quarters_h (k : DeepKind) (l h z : Nat) (hz : zX20 k l h = some z) : z ≤ 15 * h := by
  cases k <;> simp only [zX20] at hz <;> split at hz <;> (try split at hz) <;>
    simp_all <;> omega

/-- Source: DL 349-C/1983 [decreto] art. 131 n.º 1 (vigor 1900-01-01). Shear check V_Sd ≤ τ₂ b h / 3, with h taken as l when h > l. -/
def deepShearOk (V tau2 b h l : Nat) : Prop := 3 * V ≤ tau2 * b * min h l

/-- Source: DL 349-C/1983 [decreto] art. 131 n.º 2 (vigor 1900-01-01). Direct-support reaction ≤ 0,8 (end) or 1,2 (intermediate) f_cd b a, a ≤ 1/5 of the least adjacent span; waived if the support runs full height and is thicker. Cross-multiplied by 50. -/
def deepReactionOk (intermediate : Bool) (R fcd b a minSpan : Nat) (fullHeight : Bool)
    (supportThick : Nat) : Prop :=
  (fullHeight = true ∧ supportThick > b) ∨
    50 * R ≤ (if intermediate then 12 else 8) * fcd * b * min (5 * a) minSpan

/-- Source: DL 349-C/1983 [decreto] art. 132 n.º 1 (vigor 1900-01-01). Band height ×20 for positive-moment steel: 0,25 h − 0,05 l if h ≤ l, 0,2 l if h > l. -/
def posBandX20 (l h : Nat) : Int := if h ≤ l then 5 * (h : Int) - l else 4 * (l : Int)

/-- Source: DL 349-C/1983 [decreto] art. 132 n.º 1 (vigor 1900-01-01). Anchorage force ≥ 80 % of the maximum span tension. -/
def posAnchorOk (Fanch Fmax : Nat) : Prop := 10 * Fanch ≥ 8 * Fmax

/-- Source: DL 349-C/1983 [decreto] art. 132 n.º 2 (vigor 1900-01-01). Upper-band share of negative steel for l > h, as numerator/denominator of 0,5(l/h − 1) = (l − h)/(2h); 0 when l ≤ h (single band). -/
def negUpperShare (l h : Nat) : Nat × Nat := if l > h then (l - h, 2 * h) else (0, 1)

/-- Source: DL 349-C/1983 [decreto] art. 132 n.º 2 (vigor 1900-01-01). Half the support steel may be stopped at the least of 0,4 h and 0,4 l from the support face (×10). -/
def negCurtailX10 (l h : Nat) : Nat := 4 * min h l

/-- Source: DL 349-C/1983 [decreto] art. 132 n.º 3 (vigor 1900-01-01). Cantilever band ×10: bottom at 0,8 l; height h − 0,8 l (0,5 < l/h ≤ 1) or 1,2 l (l/h ≤ 0,5). Returns (bottom, height). -/
def cantBandX10 (l h : Nat) : Option (Nat × Nat) :=
  if 2 * l ≤ h then some (8 * l, 12 * l) else if l ≤ h then some (8 * l, 10 * h - 8 * l) else none

theorem pos_band_continuous (l : Nat) : posBandX20 l l = 4 * (l : Int) := by
  simp [posBandX20]; omega

/-- The upper-band share is ≤ 1 exactly when l ≤ 3h. -/
theorem neg_share_le_one (l h : Nat) (hl : l > h) :
    (negUpperShare l h).1 ≤ (negUpperShare l h).2 ↔ l ≤ 3 * h := by
  simp [negUpperShare, hl]; omega

/-- Continuity with the single-band rule: as l approaches h the upper share vanishes, and at l = h the
lower band (0,2 h – 0,8 h) coincides with the single band (0,2 l – 0,8 l). -/
theorem neg_band_continuous (h : Nat) : negUpperShare h h = (0, 1) := by simp [negUpperShare]

/-- The cantilever band always fits inside the beam height (and reaches the top edge for 0,5 < l/h ≤ 1). -/
theorem cant_band_fits (l h b t : Nat) (hb : cantBandX10 l h = some (b, t)) : b + t ≤ 10 * h := by
  simp only [cantBandX10] at hb
  split at hb
  · simp at hb; omega
  · split at hb <;> simp at hb; omega

/-- Source: DL 349-C/1983 [decreto] art. 133 n.º 1 (vigor 1900-01-01). Web mesh per face: spacing ≤ 300 mm, vertical and horizontal ratios ≥ 0,1 % (A235) / 0,05 % (A400/A500). -/
def webMinBp : Steel → Nat
  | .A235 => 10
  | _ => 5

/-- Source: DL 349-C/1983 [decreto] art. 133 n.º 1 (vigor 1900-01-01). Per-face mesh check. -/
def webMeshOk (s : Steel) (spacing bpVert bpHoriz : Nat) : Prop :=
  spacing ≤ 300 ∧ bpVert ≥ webMinBp s ∧ bpHoriz ≥ webMinBp s

/-- Source: DL 349-C/1983 [decreto] art. 133 n.º 2 (vigor 1900-01-01). Support reinforcement: horizontal bars extend ≥ min(0,3 h, 0,3 l); vertical band ≥ min(0,2 h, 0,2 l) wide; vertical bars extend ≥ min(0,5 h, 0,5 l). -/
def webSupportOk (l h horizExt vertBand vertExt : Nat) : Prop :=
  10 * horizExt ≥ 3 * min h l ∧ 10 * vertBand ≥ 2 * min h l ∧ 10 * vertExt ≥ 5 * min h l

/-- Source: DL 349-C/1983 [decreto] art. 134 n.º 1 (vigor 1900-01-01). Suspension steel sized for all suspended loads / secondary-beam reactions. -/
def suspensionOk (As fsyd load : Nat) : Prop := As * fsyd ≥ load

/-- Source: DL 349-C/1983 [decreto] art. 134 n.º 2 (vigor 1900-01-01). Secondary-beam web steel ≥ 80 % of the reaction in each direction; horizontal length ≥ min(0,4 h, 0,3 l); stirrup legs ≥ min(0,5 h, 0,5 l). -/
def indirectSupportOk (R capVert capHoriz l h horizLen legLen : Nat) : Prop :=
  10 * capVert ≥ 8 * R ∧ 10 * capHoriz ≥ 8 * R ∧ 10 * horizLen ≥ min (4 * h) (3 * l) ∧
    10 * legLen ≥ 5 * min h l

/-! ## Art. 136–137 — short corbels -/

/-- Source: DL 349-C/1983 [decreto] art. 136 n.º 2 (vigor 1900-01-01). Depth used in the check: corbels with d > 2a are checked as a fictitious corbel with d = 2a. -/
def corbelDEff (d a : Nat) : Nat := min d (2 * a)

/-- Source: DL 349-C/1983 [decreto] art. 136 n.º 1 (vigor 1900-01-01). Tie A_s ≥ (F_sSd + unfavourable horizontal force, n.º 4) / f_syd; strut F_cSd ≤ τ₂ b d_eff / 2. -/
def corbelOk (As fsyd Fs H Fc tau2 b d a : Nat) : Prop :=
  As * fsyd ≥ Fs + H ∧ 2 * Fc ≤ tau2 * b * corbelDEff d a

/-- Source: DL 349-C/1983 [decreto] art. 136 n.º 2 (vigor 1900-01-01). When d > 2a, steel near the top face equal to the fictitious corbel tie. -/
def corbelTopOk (d a AsTop AsTie : Nat) : Prop := d > 2 * a → AsTop ≥ AsTie

/-- Source: DL 349-C/1983 [decreto] art. 136 n.º 3 (vigor 1900-01-01). Indirect support of a beam: half the reaction by vertical suspension stirrups, half by inclined bars; tie designed for half the reaction. -/
def corbelIndirectOk (R capStirrups capInclined tieDesignForce : Nat) : Prop :=
  2 * capStirrups ≥ R ∧ 2 * capInclined ≥ R ∧ 2 * tieDesignForce = R

/-- Source: DL 349-C/1983 [decreto] art. 137 n.º 1 (vigor 1900-01-01). Tie over a height 0,25 d, ratio on b·d ≥ 0,25 % (A235) / 0,15 % (A400/A500). -/
def corbelTieMinBp : Steel → Nat
  | .A235 => 25
  | _ => 15

/-- Source: DL 349-C/1983 [decreto] art. 137 n.º 1 (vigor 1900-01-01). Minimum tie and supplementary horizontal steel ≥ 1/4 of the tie (n.º 2). -/
def corbelMinOk (s : Steel) (b d bandH AsTie AsSupp : Nat) : Prop :=
  4 * bandH = d ∧ 10000 * AsTie ≥ corbelTieMinBp s * (b * d) ∧ 4 * AsSupp ≥ AsTie

/-! ## Art. 139–141 — concentrated forces -/

/-- Source: DL 349-C/1983 [decreto] art. 139 (vigor 1900-01-01). Cap on p_cRd ×10: 3,3 f_cd, or 3,3 f_ck,j/1,5 = 2,2 f_ck,j when the concrete is younger than 28 days. -/
def localPressCapX10 (ageDays fcd fckj : Nat) : Nat := if ageDays < 28 then 22 * fckj else 33 * fcd

/-- Source: DL 349-C/1983 [decreto] art. 139 (vigor 1900-01-01). F_Sd ≤ p_cRd A₀ with p_cRd (from the image formula, input) capped. -/
def localPressOk (F pFormula A0 ageDays fcd fckj : Nat) : Prop :=
  10 * F ≤ min (10 * pFormula) (localPressCapX10 ageDays fcd fckj) * A0

theorem local_press_bound (F p A0 j fcd fckj : Nat) (hj : 28 ≤ j)
    (h : localPressOk F p A0 j fcd fckj) : 10 * F ≤ 33 * fcd * A0 := by
  simp only [localPressOk, localPressCapX10, show ¬ j < 28 by omega, if_false] at h
  exact Nat.le_trans h (Nat.mul_le_mul_right _ (Nat.min_le_right _ _))

/-- Source: DL 349-C/1983 [decreto] art. 140 n.º 1 (vigor 1900-01-01). Bursting force ×(10 a₁): F_t1 = 0,3 F (1 − a₀/a₁). -/
def burstX10a1 (F a0 a1 : Nat) : Nat := 3 * F * (a1 - a0)

/-- Source: DL 349-C/1983 [decreto] art. 140 n.º 1 (vigor 1900-01-01). Steel stress used: f_syd, at most 270 MPa in prestressing anchorage zones (stresses in MPa). -/
def burstFy (anchorageZone : Bool) (fsydMPa : Nat) : Nat := if anchorageZone then min fsydMPa 270 else fsydMPa

/-- Source: DL 349-C/1983 [decreto] art. 140 n.º 1 (vigor 1900-01-01). A_s ≥ F_t1 / f_syd in each direction; steel may be omitted when F_t1 ≤ 25 % f_ctd A₁. -/
def burstOk (F a0 a1 As fsydMPa fctd A1 : Nat) (anchorageZone : Bool) : Prop :=
  (4 * burstX10a1 F a0 a1 ≤ 10 * a1 * (fctd * A1) ∨
    burstX10a1 F a0 a1 ≤ 10 * a1 * (As * burstFy anchorageZone fsydMPa))

/-- Source: DL 349-C/1983 [decreto] art. 140 n.º 2 (vigor 1900-01-01). Surface force ×(6a) for a force outside the core: F (e/a − 1/6) = F (6e − a)/(6a). -/
def surfaceForceX6a (F e a : Nat) : Nat := F * (6 * e - a)

/-- Source: DL 349-C/1983 [decreto] art. 140 n.º 2 (vigor 1900-01-01). Surface steel A_s f_syd ≥ F_to,Sd. -/
def surfaceSteelOk (F e a As fsyd : Nat) : Prop := surfaceForceX6a F e a ≤ 6 * a * (As * fsyd)

/-- The bursting force never exceeds 0,3 F. -/
theorem burst_le (F a0 a1 : Nat) : burstX10a1 F a0 a1 ≤ 3 * F * a1 := by
  simp only [burstX10a1]; exact Nat.mul_le_mul_left _ (Nat.sub_le _ _)

/-- The surface force is positive exactly when e > a/6 (outside the core of a rectangular section). -/
theorem surface_force_pos_iff (F e a : Nat) (hF : 0 < F) : 0 < surfaceForceX6a F e a ↔ a < 6 * e := by
  simp only [surfaceForceX6a]
  constructor
  · intro h; rcases Nat.lt_or_ge a (6 * e) with h' | h'
    · exact h'
    · simp [Nat.sub_eq_zero_of_le h'] at h
  · intro h; exact Nat.mul_pos hF (by omega)

/-- Source: DL 349-C/1983 [decreto] art. 141 n.º 3 (vigor 1900-01-01). Two equal forces spaced well beyond the stress-diagram centroids: surface steel for 20 % of one force (besides each prism's own steel); 141.2's envelope prism and 141.1's judicious prisms are left to judgment. -/
def twoForcesSurfaceOk (spacedWellApart : Bool) (F As fsyd : Nat) : Prop :=
  spacedWellApart = true → 5 * (As * fsyd) ≥ F

/-! ## Art. 143–146 — structures of improved ductility -/

/-- Source: DL 349-C/1983 [decreto] art. 143 n.º 1 (vigor 1900-01-01). Width > h/4 and ≥ 200 mm; l/h ≥ 4. -/
def frameBeamGeomOk (b h l : Nat) : Prop := 4 * b > h ∧ b ≥ 200 ∧ l ≥ 4 * h

/-- Source: DL 349-C/1983 [decreto] art. 143 n.º 2 (vigor 1900-01-01). Within 2d of the column face: neutral axis ≤ 0,3 d and each face ≥ 50 % of the opposite face. -/
def frameBeamEndOk (x d Aface Aopp : Nat) : Prop := 10 * x ≤ 3 * d ∧ 2 * Aface ≥ Aopp

/-- Source: DL 349-C/1983 [decreto] art. 143 n.º 3 (vigor 1900-01-01). Each face along the whole beam: ≥ 1/4 of the larger seismic support requirement, ≥ the art. 90 minimum (input), and ≥ 2 bars of Ø 12. -/
def frameBeamRunOk (A reqL reqR art90Min barsAtLeast12 : Nat) : Prop :=
  4 * A ≥ max reqL reqR ∧ A ≥ art90Min ∧ barsAtLeast12 ≥ 2

/-- Source: DL 349-C/1983 [decreto] art. 143 n.º 4 (vigor 1900-01-01). No splices or curtailment within 2d from the column face (distance of the nearest splice). -/
def frameBeamSpliceOk (d spliceDist : Nat) : Prop := spliceDist ≥ 2 * d

/-- Source: DL 349-C/1983 [decreto] art. 143 n.º 5 (vigor 1900-01-01). Design shear = gravity shear in the seismic combination + shear from end moments of 1,25 M_Rd (input); V_cd taken as 0 within 2d. -/
def frameBeamShear (Vg VfromMoments : Nat) : Nat := Vg + VfromMoments

/-- Source: DL 349-C/1983 [decreto] art. 143 n.º 5 (vigor 1900-01-01). Concrete contribution V_cd near nodes is zero. -/
def frameBeamVcd (withinTwoD : Bool) (Vcd : Nat) : Nat := if withinTwoD then 0 else Vcd

/-- Source: DL 349-C/1983 [decreto] art. 143 n.º 6 (vigor 1900-01-01). Node-zone stirrup minimum (hundredths of %): 0,20 A235, 0,10 A400/A500. -/
def frameStirrupMin : Steel → Nat
  | .A235 => 20
  | _ => 10

/-- Source: DL 349-C/1983 [decreto] art. 143 n.º 6 (vigor 1900-01-01). Closed vertical stirrups, ratio ≥ minimum, spacing ≤ min(0,25 d, 150 mm), first ≤ 50 mm from the column face. -/
def frameStirrupOk (s : Steel) (ratio d spacing first : Nat) (closedVertical : Bool) : Prop :=
  ratio ≥ frameStirrupMin s ∧ 4 * spacing ≤ d ∧ spacing ≤ 150 ∧ first ≤ 50 ∧ closedVertical = true

/-- A ductile frame beam (l/h ≥ 4) is never in the deep-beam range of art. 130. -/
theorem frame_beam_not_deep (b h l : Nat) (hh : 0 < h) (g : frameBeamGeomOk b h l) (k : DeepKind) :
    zX20 k l h = none := by
  obtain ⟨_, _, hl⟩ := g
  cases k <;> simp only [zX20] <;> (repeat' split) <;> first | rfl | omega

/-- Source: DL 349-C/1983 [decreto] art. 144 n.º 1 (vigor 1900-01-01). N_Sd ≤ 0,6 f_cd A_c, least dimension ≥ 300 mm, λ ≤ 70 (tenths). -/
def ductileColGeomOk (N fcd Ac leastDim lambda10 : Nat) : Prop :=
  10 * N ≤ 6 * fcd * Ac ∧ leastDim ≥ 300 ∧ lambda10 ≤ 700

/-- Source: DL 349-C/1983 [decreto] art. 144 n.º 2 (vigor 1900-01-01). Longitudinal ratio between the 121.1 minimum, without any reduction, and 6 % (n.º 3). -/
def ductileColLongOk (s : Steel) (Ac As : Nat) : Prop :=
  10000 * As ≥ colMinBp s * Ac ∧ 10000 * As ≤ 600 * Ac

/-- Source: DL 349-C/1983 [decreto] art. 144 n.º 4 (vigor 1900-01-01). Strong column / weak beam: sum of column resisting moments > sum of beam resisting moments at each node. -/
def strongColumnOk (sumMcol sumMbeam : Nat) : Prop := sumMcol > sumMbeam

/-- Source: DL 349-C/1983 [decreto] art. 144 n.º 6 (vigor 1900-01-01). Critical end zones of length ≥ max(largest dimension, clear height / 6): tie spacing ≤ 100 mm, tie Ø ≥ 8 mm; no splices there (n.º 7). -/
def criticalZoneOk (zoneLen maxDim clearH tieSpacing tieDiam : Nat) (spliceInZone : Bool) : Prop :=
  zoneLen ≥ maxDim ∧ 6 * zoneLen ≥ clearH ∧ tieSpacing ≤ 100 ∧ tieDiam ≥ 8 ∧ spliceInZone = false

/-- 144.2 excludes the 121.1 reduction: a column satisfying the reduced minimum can fail 144.2. -/
theorem seismic_min_no_reduction :
    ∃ s Ac Afict As, colLongMinOk s true Ac Afict As ∧ ¬ ductileColLongOk s Ac As := by
  refine ⟨.A400, 10000, 5000, 30, ?_, ?_⟩ <;> simp [colLongMinOk, ductileColLongOk, colMinBp, colFloorBp]

/-- 144.3 is stricter than 121.2. -/
theorem seismic_max_stricter (s : Steel) (Ac As : Nat) (h : ductileColLongOk s Ac As) : colLongMaxOk Ac As := by
  simp only [ductileColLongOk, colLongMaxOk] at *; omega

/-- With 121.3 diameters and the 144.1 least dimension, the general tie spacing of 122.1 is ≥ 120 mm, so the
100 mm of 144.6 always governs in critical zones. -/
theorem critical_zone_spacing_binding (s : Steel) (minLongDiam leastDim : Nat)
    (hd : minLongDiam ≥ colMinDiam s) (hl : leastDim ≥ 300) : tieSpacingMax minLongDiam leastDim > 100 := by
  have : colMinDiam s ≥ 10 := by cases s <;> decide
  simp only [tieSpacingMax]; omega

/-- Source: DL 349-C/1983 [decreto] art. 145 n.º 2 (vigor 1900-01-01). Joint hoop area may be halved when beams frame into all 4 faces, each at least half the matching column dimension wide, none shallower than 3/4 of the deepest. Beams given as (width, column dimension, height). -/
def jointHalvingAllowed (beams : List (Nat × Nat × Nat)) : Prop :=
  beams.length = 4 ∧ (∀ x ∈ beams, 2 * x.1 ≥ x.2.1) ∧
    (∀ x ∈ beams, ∀ y ∈ beams, 4 * x.2.2 ≥ 3 * y.2.2)

/-- Source: DL 349-C/1983 [decreto] art. 145 n.º 1 (vigor 1900-01-01). Joint hoops: spacing ≤ 100 mm, area ≥ that computed from beam forces at 1,25 M_Rd (input), or half of it under n.º 2. -/
def jointHoopsOk (spacing As Areq : Nat) (halving : Prop) : Prop :=
  spacing ≤ 100 ∧ (As ≥ Areq ∨ (halving ∧ 2 * As ≥ Areq))

/-- Source: DL 349-C/1983 [decreto] art. 146 n.º 1 (vigor 1900-01-01). Ductile wall: thickness ≥ 150 mm, λ ≤ 60 in every direction (tenths), height ≥ 2 × width, N_Sd ≤ 0,6 f_cd A_c. -/
def ductileWallOk (t lambda10 H L N fcd Ac : Nat) : Prop :=
  t ≥ 150 ∧ lambda10 ≤ 600 ∧ H ≥ 2 * L ∧ 10 * N ≤ 6 * fcd * Ac

/-- Source: DL 349-C/1983 [decreto] art. 146 n.º 1 (vigor 1900-01-01). Edge ribs needed when N_Sd ≥ 0,2 f_cd A_c, unless continuous with transverse walls; sides ≥ 1/10 of the diaphragm spacing and ≥ max(L/10, 2t). -/
def wallRibsOk (N fcd Ac L t diaphragmDist ribPerp ribInPlane : Nat) (transverseWalls : Bool) : Prop :=
  5 * N ≥ fcd * Ac → transverseWalls = false →
    10 * ribPerp ≥ diaphragmDist ∧ 10 * ribInPlane ≥ max L (20 * t)

/-- Source: DL 349-C/1983 [decreto] art. 146 n.º 2 (vigor 1900-01-01). Fictitious edge columns over max(L/10, 2t), each with ≥ 0,25 % (A235) / 0,15 % (A400/A500) of the whole wall section. -/
def edgeColMinBp : Steel → Nat
  | .A235 => 25
  | _ => 15

/-- Source: DL 349-C/1983 [decreto] art. 146 n.º 2 (vigor 1900-01-01). Edge-zone width and minimum steel per fictitious column; the middle zone takes the art. 125 ratios on its own section. -/
def wallEdgeOk (s : Steel) (L t zone Awall AsCol Amid AsMid : Nat) : Prop :=
  10 * zone = max L (20 * t) ∧ 10000 * AsCol ≥ edgeColMinBp s * Awall ∧
    10000 * AsMid ≥ wallVertMinBp s * Amid

/-- Source: DL 349-C/1983 [decreto] art. 146 n.º 3 (vigor 1900-01-01). Wall shear steel designed for V_Sd × 1,1 M_Rd / M_Sd (cross-multiplied). -/
def wallShearDesignOk (Vdesign VSd MRd MSd : Nat) : Prop := 10 * MSd * Vdesign ≥ 11 * MRd * VSd

/-- A wall meeting 146.1 meets the general wall geometry of art. 124. -/
theorem ductile_wall_meets_general (t l10 H L N fcd Ac : Nat) (h : ductileWallOk t l10 H L N fcd Ac) :
    wallGeomOk t l10 := by
  simp only [ductileWallOk, wallGeomOk] at *; omega

/-- When the section is safe (M_Rd ≥ M_Sd) the amplified design shear is at least 1,1 V_Sd. -/
theorem wall_shear_amplified (Vd VSd MRd MSd : Nat) (hM : MRd ≥ MSd) (hpos : 0 < MSd)
    (h : wallShearDesignOk Vd VSd MRd MSd) : 10 * Vd ≥ 11 * VSd := by
  simp only [wallShearDesignOk] at h
  have h1 : 11 * MSd * VSd ≤ 11 * MRd * VSd := Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ hM)
  have h2 : MSd * (11 * VSd) ≤ MSd * (10 * Vd) := by
    have := Nat.le_trans h1 h
    simpa [Nat.mul_comm, Nat.mul_left_comm, Nat.mul_assoc] using this
  exact Nat.le_of_mul_le_mul_left h2 hpos

/-! ## Art. 150, 153, 155 — execution -/

/-- Source: DL 349-C/1983 [decreto] art. 150 n.º 1 (vigor 1900-01-01). Tolerance on depth (µm, d in mm): ±0,025 d up to 200 mm, ±5 mm below 1000 mm, ±10 mm from 1000 mm. -/
def tolDepth (d : Nat) : Nat := if d ≤ 200 then 25 * d else if d < 1000 then 5000 else 10000

/-- Source: DL 349-C/1983 [decreto] art. 150 n.º 1 (vigor 1900-01-01). Tolerance on width (µm, b in mm): ±5 mm up to 200 mm, ±10 mm below 1000 mm, ±20 mm from 1000 mm. -/
def tolWidth (b : Nat) : Nat := if b ≤ 200 then 5000 else if b < 1000 then 10000 else 20000

/-- Source: DL 349-C/1983 [decreto] art. 150 n.º 2 (vigor 1900-01-01). Multi-component tendons: individual deviation may exceed the table, up to 25 mm, if the resultant respects it. -/
def tendonPosOk (d b devD devB resD resB : Nat) (multiComponent : Bool) : Prop :=
  if multiComponent then
    devD ≤ 25000 ∧ devB ≤ 25000 ∧ resD ≤ tolDepth d ∧ resB ≤ tolWidth b
  else devD ≤ tolDepth d ∧ devB ≤ tolWidth b

/-- Depth tolerances are monotone in d (continuous at 200 mm, a step at 1000 mm). -/
theorem tolDepth_mono (d d' : Nat) (h : d ≤ d') : tolDepth d ≤ tolDepth d' := by
  simp only [tolDepth]; (repeat' split) <;> omega

theorem tolWidth_mono (b b' : Nat) (h : b ≤ b') : tolWidth b ≤ tolWidth b' := by
  simp only [tolWidth]; (repeat' split) <;> omega

/-- The 25 mm ceiling of 150.2 is above every tabulated tolerance, so 150.2 only ever relaxes. -/
theorem tendon_cap_above_table (d b : Nat) : tolDepth d ≤ 25000 ∧ tolWidth b ≤ 25000 := by
  simp only [tolDepth, tolWidth]; constructor <;> (repeat' split) <;> omega

/-- Source: DL 349-C/1983 [decreto] art. 153 n.º 2 (vigor 1900-01-01). Minimum striking period: Quadro XVIII value (image, input) plus the days with air temperature below 5 °C during and after casting. -/
def strikingMinDays (tableDays coldDays : Nat) : Nat := tableDays + coldDays

/-- Source: DL 349-C/1983 [decreto] art. 153 n.º 3 (vigor 1900-01-01). Special cases: soffit forms and props of slabs and beams only once strength > 2 × maximum stress then acting and ≥ 10 MPa (kPa). -/
def strikingStrengthOk (fcKPa sigmaMaxKPa : Nat) : Prop := fcKPa > 2 * sigmaMaxKPa ∧ fcKPa ≥ 10000

/-- Source: DL 349-C/1983 [decreto] art. 155 n.º 2 (vigor 1900-01-01). Bending by mechanical means, constant speed, with mandrels; torch heating only if proven not to alter the steel. -/
def bendingOk (mechanical constantSpeed mandrel torch provenHarmless : Bool) : Prop :=
  mechanical = true ∧ constantSpeed = true ∧ mandrel = true ∧ (torch = true → provenHarmless = true)

/-- Source: DL 349-C/1983 [decreto] art. 155 n.º 3 (vigor 1900-01-01). Special precautions required below about 5 °C (temperature in tenths of °C, may be negative). -/
def coldBendingPrecautions (tempTenths : Int) : Prop := tempTenths < 50

/-- Source: DL 349-C/1983 [decreto] art. 155 n.º 4 (vigor 1900-01-01). Unbending only when indispensable and without damaging the bar; cutting preferably mechanical (n.º 1, a preference). -/
def unbendingAllowed (indispensable damages : Bool) : Prop := indispensable = true ∧ damages = false

end Law.Acts.DL_349_C_1983.P034
