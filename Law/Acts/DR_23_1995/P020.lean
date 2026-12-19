import Law.Common

/-!
# DR 23/1995 (Regulamento Geral dos Sistemas Públicos e Prediais de Distribuição de Água e de Drenagem de Águas
Residuais), batch 020: public sewers, manholes, gullies, retention basins, receiving waters and building drainage

## Articles formalized (all of the annex)
* art. 131 n.º 2: "visitável" sewer = interior height ≥ 1,6 m.
* art. 133: velocity window (max 3 / 5 m/s, min 0,6 / 0,9 m/s), headwater fallback (full-section check), fill ratio
  (0,5 up to 500 mm, 0,75 above; full for combined / storm at max velocity), slopes 0,3 %–15 % with the g)/h)
  exceptions.
* art. 134: minimum nominal diameter 200 mm.
* art. 137: cover ≥ 1 m, increase allowed, smaller only exceptionally and with protection.
* art. 148: service connections (ramais de ligação): slope ≥ 1 % (2–4 % advised), anchoring above 15 %, fill limit.
* art. 151: insertion of connections (direct only into sewers > 500 mm and above 2/3 height; Y ≤ 67°30' downstream;
  tee only in domestic sewers with the sewer's liquid level below the connection's).
* art. 155: compulsory manholes (confluence, changes, spacing 60 m / 100 m, n.º 2 increases).
* art. 157 d): removable or fixed ladder only for depths ≤ 1,7 m.
* art. 158 n.º 1: minimum plan dimension 1 m / 1,25 m (depth < 2,5 m / ≥ 2,5 m).
* art. 159: benching 2/3 of the larger diameter, floor slope 10–20 %, watertightness under groundwater, landings every
  ≤ 5 m above 5 m depth, erosion protection above 1 m drop, guided drop above 0,5 m.
* art. 164: gully minima (45 × 10 cm side opening; 35 × 60 cm grid; useful area ≥ 1/3).
* art. 165 n.ºs 3–7: gutter criteria (depth ≤ kerb − 2 cm, velocity ≤ 3 m/s, width ≤ 1 m) for return periods 2–10
  years; reinforcement gullies above 10 years.
* art. 169: Y-junction angle ≤ 67°30' (mandatory); stopper when the connection comes later; n.º 3 alternatives.
* art. 180: dry basins (bottom ≥ 1/20, banks ≤ 1/6 or 1/2), permanent basins (≥ 1,5 m water, urban: ≈ 0,5 m
  variation, lawns ≤ 1/6, 0,75 m walls, 2–4 m berms).
* art. 184: grit chambers (particles ≥ 0,2 mm, velocity 0,15–0,30 m/s).
* art. 191 n.ºs 3, 5–7: treatment level by receiving water (recharge only with potable-quality effluent; secondary
  enough when dry-weather flow / effluent ≥ 10).
* art. 197: admission of industrial wastewater to public sewers by industry.
* art. 210 n.º 2: building storm drainage: return period ≥ 5 years, 5-minute duration.
* art. 214: discharge branches (10–40 mm/m domestic, ≥ 5 mm/m storm; full vs half section).
* art. 215 n.º 2: storm branch minimum 40 mm (50 mm with domed strainers).
* art. 218: connection by Y / inspection chamber; no WC / soapy-water branch in the same horizontal plane with Y > 45°.
* art. 221: vent diameter ≥ 2/3 of the discharge branch.
* art. 222: vent rise ≥ 0,15 m above the highest fixture, slope ≥ 2 %, insertion distance ≥ 2 × diameter and ≤ anexo
  XVI, collective vents every ≤ 3 fixtures.
* art. 231: stack occupancy ≤ 1/3 (with secondary venting) / ≤ 1/7 (without), constant diameter, vent column when
  height > 35 m and flow > 700 l/min.

## Units and modelling choices
* Lengths in mm, velocities in mm/s, flows in l/min, angles in arc-minutes (67°30' = 4050'), concentrations in µg/l.
* A slope or ratio `n/d` is kept exact by cross-multiplication (`ratioLE`): 1/6 has no exact decimal form.
  0,3 % = 3/1000, 10 mm/m = 1/100.
* Values the statute leaves outside the text (anexo XVI distances, anexo XIV diameters, peak flows) are parameters;
  judgments ("rigor do nivelamento", "situações excepcionais", "convenientemente protegidos", "pequena fracção",
  "caso a caso") are `Bool` inputs.
* "não deve" / "deve" are treated as requirements; "aconselhável" / "recomendável" as advice (separate predicates).
* Art. 133 f)–h): f) says "em geral", g) admits less than 0,3 % under conditions and h) admits more than 15 % with
  anchoring, so 0,3 %–15 % is not an absolute band (`sewerSlope_any_positive_admissible`).
* Art. 231 n.º 1 b) "devendo descer até um sétimo em sistemas sem ventilação secundária" is read as the cap 1/7
  without secondary venting (the graded table is in anexo XVII, not in this batch).
* Art. 191 n.º 5 "aproximadamente, igual ou superior a 10" is taken at the exact threshold 10; the approximation is
  left to judgment.

## Findings
None.

## Notes (not findings)
* Art. 159 n.º 8: the guided drop and the benching concordance are both triggered by a drop "superior a 0,5 m"
  ("superior a este valor" in both clauses), so the two triggers coincide (`art159_8_triggers_coincide`) and the
  second "sempre que" adds nothing; plausibly a slip (one of them may have been meant for drops ≤ 0,5 m), but read
  literally no rule is lost, and the original could not be checked here.
* Art. 151 n.º 2 (direct insertion above 2/3 of the sewer height) and art. 133 e) (fill up to 0,75 for diameters
  > 500 mm, the only ones that admit direct insertion) are compatible but let the insertion point lie below the
  peak water surface (`directInsertion_can_be_submerged`). No rule forbids that.
* Art. 151 n.º 4 does not say whether a tee is subject to the n.º 2 "> 500 mm" limit; it is modelled as a separate
  route. Art. 151 n.º 3 ("pode") and art. 169 n.º 1 ("obrigatoriamente") give the same 67°30' limit
  (`art151_art169_same_angle`).
* Art. 165 n.º 4: with a kerb of 2 cm or less no water depth satisfies the non-overflow criterion
  (`nonOverflow_unsatisfiable_low_kerb`); kerbs are in practice higher, so this is a note.
* Art. 222 n.º 3 "o dobro do diâmetro deste ramal" does not say whether "este ramal" is the vent or the discharge
  branch; the diameter is a parameter.
* Left out: art. 131 n.º 1, 157 a)–c), e), 158 n.º 2, 159 n.ºs 1–2, 164 n.º 2, 165 n.ºs 1–2, 184 n.ºs 1, 3, 191 n.ºs
  1–2, 4, 8–10, 210 n.º 1, 215 n.º 1, 231 n.ºs 4–5 (descriptive, judgment-only, or pointing to annexes).
-/

namespace Law.Acts.DR_23_1995.P020

/-- `a/b ≤ n/d` for non-negative ratios, exact by cross-multiplication (`b, d > 0` assumed by callers). -/
def ratioLE (a b n d : Nat) : Bool := a * d ≤ n * b

/-- `a/b ≥ n/d`. -/
def ratioGE (a b n d : Nat) : Bool := n * b ≤ a * d

/-! ## Sewers (colectores), art. 131–137 -/

/-- Source: DR 23/1995 [anexo] art. 131 n.º 2 (vigor 1900-01-01). A sewer is "visitável" iff its interior height
is ≥ 1,6 m (heights in mm). -/
def visitavel (interiorHeightMm : Nat) : Bool := 1600 ≤ interiorHeightMm

inductive SewerKind
  | domestic        -- colectores domésticos
  | combinedOrStorm -- colectores unitários e separativos pluviais
  deriving DecidableEq, Repr

/-- Source: DR 23/1995 [anexo] art. 133 n.º 1 a) (vigor 1900-01-01). Maximum velocity at design-horizon peak flow,
mm/s: 3 m/s domestic, 5 m/s combined / storm. -/
def maxVelocity : SewerKind → Nat
  | .domestic => 3000
  | .combinedOrStorm => 5000

/-- Source: DR 23/1995 [anexo] art. 133 n.º 1 b) (vigor 1900-01-01). Minimum velocity at start-of-operation peak
flow, mm/s: 0,6 m/s domestic, 0,9 m/s combined / storm. -/
def minVelocity : SewerKind → Nat
  | .domestic => 600
  | .combinedOrStorm => 900

/-- Source: DR 23/1995 [anexo] art. 133 n.º 1 a)-c) (vigor 1900-01-01). Velocity check. If the b) minimum is
unattainable (e.g. headwater sewers), c) moves the minimum check to the full-section flow, fixed by the slope. -/
def velocityOk (k : SewerKind) (vMaxHorizon vPeakStart vFullSection : Nat) (minInfeasible : Bool) : Bool :=
  vMaxHorizon ≤ maxVelocity k &&
    (if minInfeasible then minVelocity k ≤ vFullSection else minVelocity k ≤ vPeakStart)

/-- Source: DR 23/1995 [anexo] art. 133 n.º 1 d)-e) (vigor 1900-01-01). Maximum fill ratio (liquid depth / total
height) as `(num, den)`: combined / storm 1 (full height at max velocity); domestic 1/2 up to 500 mm, 3/4 above. -/
def maxFill : SewerKind → Nat → Nat × Nat
  | .combinedOrStorm, _ => (1, 1)
  | .domestic, dMm => if dMm ≤ 500 then (1, 2) else (3, 4)

/-- Source: DR 23/1995 [anexo] art. 133 n.º 1 e) (vigor 1900-01-01). Fill check, depth and height in mm. -/
def fillOk (k : SewerKind) (dMm depthMm heightMm : Nat) : Bool :=
  ratioLE depthMm heightMm (maxFill k dMm).1 (maxFill k dMm).2

/-- Source: DR 23/1995 [anexo] art. 133 n.º 1 f)-h) (vigor 1900-01-01). Slope `rise/run` admissible: in general
0,3 %–15 %; below 0,3 % if levelling accuracy, bedding stability and transport capacity are guaranteed (g); above
15 % with special anchoring (h). -/
def sewerSlopeOk (rise run : Nat) (levellingStabilityTransport anchoring : Bool) : Bool :=
  (ratioGE rise run 3 1000 || levellingStabilityTransport) &&
    (ratioLE rise run 15 100 || anchoring)

/-- Source: DR 23/1995 [anexo] art. 134 (vigor 1900-01-01). Minimum nominal sewer diameter 200 mm. -/
def sewerDiameterOk (dnMm : Nat) : Bool := 200 ≤ dnMm

/-- Source: DR 23/1995 [anexo] art. 137 n.ºs 1-3 (vigor 1900-01-01). Cover (crown to road surface) ≥ 1 m, unless
exceptional conditions and the sewer is adequately protected against loads (n.º 3). n.º 2 only allows more. -/
def coverOk (coverMm : Nat) (exceptional protectedAgainstLoads : Bool) : Bool :=
  1000 ≤ coverMm || (exceptional && protectedAgainstLoads)

theorem velocity_window_nonempty (k : SewerKind) : minVelocity k < maxVelocity k := by
  cases k <;> decide

/-- Art. 133 e): crossing 500 mm raises the domestic fill cap from 1/2 to 3/4. -/
theorem fill_cliff_500 : fillOk .domestic 500 300 400 = false ∧ fillOk .domestic 501 300 400 = true := by
  decide

/-- Art. 133 f)-h): with the g) and h) conditions met, every positive slope is admissible, so 0,3 %–15 % is a default
band, not an absolute limit. -/
theorem sewerSlope_any_positive_admissible (rise run : Nat) : sewerSlopeOk rise run true true = true := by
  simp [sewerSlopeOk]

/-! ## Service connections (ramais de ligação), art. 148, 151, 169 -/

/-- Source: DR 23/1995 [anexo] art. 148 a)-b) (vigor 1900-01-01). Slope ≥ 1 %; above 15 % only with special
anchoring. -/
def connectionSlopeOk (rise run : Nat) (anchoring : Bool) : Bool :=
  ratioGE rise run 1 100 && (ratioLE rise run 15 100 || anchoring)

/-- Source: DR 23/1995 [anexo] art. 148 a) (vigor 1900-01-01). Advised (not required) band 2 %–4 %. -/
def connectionSlopeAdvised (rise run : Nat) : Bool :=
  ratioGE rise run 2 100 && ratioLE rise run 4 100

/-- Source: DR 23/1995 [anexo] art. 148 c) (vigor 1900-01-01). Flow depth: at most half section (domestic), not
reaching full section (storm, strict). -/
def connectionFillOk (storm : Bool) (depthMm heightMm : Nat) : Bool :=
  if storm then depthMm < heightMm else 2 * depthMm ≤ heightMm

inductive InsertionRoute
  | manhole   -- câmara de visita
  | direct    -- directly into the sewer
  | wye       -- forquilha simples
  | tee       -- «tê»
  deriving DecidableEq, Repr

/-- 67°30' in arc-minutes. -/
def angle67_30 : Nat := 67 * 60 + 30

/-- Source: DR 23/1995 [anexo] art. 151 n.ºs 1-4 (vigor 1900-01-01). Admissibility of an insertion: direct only
into sewers > 500 mm and above 2/3 of their height (insertion level and height in mm from the invert); wye with
incidence ≤ 67°30' in the flow direction; tee only into domestic sewers whose liquid level is below the
connection's. -/
def insertionOk (r : InsertionRoute) (sewer : SewerKind) (sewerDMm insertLevelMm sewerHeightMm angleMin : Nat)
    (downstream : Bool) (sewerLiquidMm connLiquidMm : Nat) : Bool :=
  match r with
  | .manhole => true
  | .direct => 500 < sewerDMm && 2 * sewerHeightMm < 3 * insertLevelMm
  | .wye => angleMin ≤ angle67_30 && downstream
  | .tee => sewer == .domestic && sewerLiquidMm < connLiquidMm

/-- Source: DR 23/1995 [anexo] art. 169 n.ºs 1-3 (vigor 1900-01-01). Wye installation: angle ≤ 67°30' compulsory;
if the connection comes later the wye must be stoppered; without a wye, a sewer section is replaced by one or the
sewer is drilled with a correct-insertion mechanism. -/
def wyeInstallOk (angleMin : Nat) (connectionLater stoppered wyeExists replacedOrDrilled : Bool) : Bool :=
  angleMin ≤ angle67_30 && (!connectionLater || !wyeExists || stoppered) && (wyeExists || replacedOrDrilled)

theorem art151_art169_same_angle (a : Nat) :
    insertionOk .wye .domestic 0 0 0 a true 0 0 = true ↔ wyeInstallOk a false false true false = true := by
  simp [insertionOk, wyeInstallOk]

/-- Art. 151 n.º 2 with art. 133 e): a sewer of 600 mm filled to 0,75 (allowed) has its water surface above an
admissible direct insertion at 0,7 of the height. -/
theorem directInsertion_can_be_submerged :
    insertionOk .direct .domestic 600 420 600 0 true 0 0 = true ∧ fillOk .domestic 600 450 600 = true ∧
      420 < 450 := by
  decide

/-! ## Manholes (câmaras de visita), art. 155–159 -/

/-- Source: DR 23/1995 [anexo] art. 155 n.º 1 c), n.º 2 (vigor 1900-01-01). Maximum spacing on straight runs (mm):
60 m for non-visitable, 100 m for visitable sewers; may be increased according to cleaning means (non-visitable) or
in exceptional situations (visitable), modelled as an allowed extended limit. -/
def maxManholeSpacing (heightMm : Nat) (increaseJustified : Bool) (extended : Nat) : Nat :=
  let base := if visitavel heightMm then 100000 else 60000
  if increaseJustified then max base extended else base

/-- Source: DR 23/1995 [anexo] art. 155 n.º 1 a)-b) (vigor 1900-01-01). A manhole is compulsory at confluences and
changes of direction, slope or diameter. -/
def manholeRequiredAtPoint (confluence dirChange slopeChange diamChange : Bool) : Bool :=
  confluence || dirChange || slopeChange || diamChange

/-- Source: DR 23/1995 [anexo] art. 157 d) (vigor 1900-01-01). A fixed or removable ladder only for depths
≤ 1,7 m; built-in steps at any depth. -/
def accessOk (ladder : Bool) (depthMm : Nat) : Bool := !ladder || depthMm ≤ 1700

/-- Source: DR 23/1995 [anexo] art. 158 n.º 1 (vigor 1900-01-01). Minimum plan dimension (rectangular) or diameter
(circular): 1 m below 2,5 m depth, 1,25 m from 2,5 m. -/
def minManholeSize (depthMm : Nat) : Nat := if depthMm < 2500 then 1000 else 1250

/-- Source: DR 23/1995 [anexo] art. 159 n.º 3 (vigor 1900-01-01). Benching channel height = 2/3 of the larger
diameter (exact, in thirds of a mm: returns 3 × height). -/
def benchingHeightTimes3 (d1 d2 : Nat) : Nat := 2 * max d1 d2

/-- Source: DR 23/1995 [anexo] art. 159 n.º 4 (vigor 1900-01-01). Floor slope towards the channels between 10 % and
20 %. -/
def floorSlopeOk (rise run : Nat) : Bool := ratioGE rise run 10 100 && ratioLE rise run 20 100

/-- Source: DR 23/1995 [anexo] art. 159 n.º 5 (vigor 1900-01-01). Walls and floor must be watertight where the
water table is (continuously or seasonally) above the floor. -/
def watertightRequired (waterTableAboveFloor : Bool) : Bool := waterTableAboveFloor

/-- Source: DR 23/1995 [anexo] art. 159 n.º 6 (vigor 1900-01-01). Above 5 m depth, landings spaced at most 5 m:
the minimum number of landings is ⌈depth / 5 m⌉ − 1 (0 up to 5 m). -/
def minLandings (depthMm : Nat) : Nat := if depthMm ≤ 5000 then 0 else (depthMm + 4999) / 5000 - 1

/-- Source: DR 23/1995 [anexo] art. 159 n.º 7 (vigor 1900-01-01). Storm systems: erosion protection of the floor
for drops > 1 m. -/
def erosionProtectionRequired (stormSystem : Bool) (dropMm : Nat) : Bool := stormSystem && 1000 < dropMm

/-- Source: DR 23/1995 [anexo] art. 159 n.º 8 (vigor 1900-01-01). Combined or domestic systems: guided drop when
the drop exceeds 0,5 m. -/
def guidedDropRequired (combinedOrDomestic : Bool) (dropMm : Nat) : Bool := combinedOrDomestic && 500 < dropMm

/-- Source: DR 23/1995 [anexo] art. 159 n.º 8 (vigor 1900-01-01). Channel concordance "sempre que o desnível for
superior a este valor" (0,5 m), read literally. -/
def concordanceRequired (combinedOrDomestic : Bool) (dropMm : Nat) : Bool := combinedOrDomestic && 500 < dropMm

theorem art159_8_triggers_coincide (s : Bool) (d : Nat) :
    guidedDropRequired s d = concordanceRequired s d := rfl

/-- Art. 155: a visitable sewer (≥ 1,6 m) gets the longer spacing; the cliff is at 1600 mm. -/
theorem spacing_cliff : maxManholeSpacing 1599 false 0 = 60000 ∧ maxManholeSpacing 1600 false 0 = 100000 := by
  decide

/-- Art. 158 n.º 1: size cliff at 2,5 m depth; art. 157 d): ladders are excluded before that cliff. -/
theorem size_cliff_and_ladder :
    minManholeSize 2499 = 1000 ∧ minManholeSize 2500 = 1250 ∧ accessOk true 2000 = false := by decide

/-- Art. 159 n.º 6: the landings leave no stretch longer than 5 m (for depths of 5–100 m in whole metres). -/
theorem landings_spacing_ok :
    ∀ m : Fin 96, (5 + m.val) * 1000 ≤ (minLandings ((5 + m.val) * 1000) + 1) * 5000 := by decide

/-! ## Gullies (sarjetas e sumidouros), art. 164–165 -/

/-- Source: DR 23/1995 [anexo] art. 164 n.º 1 a) (vigor 1900-01-01). Kerb inlet minimum: side opening 45 cm wide,
10 cm high (mm). -/
def sarjetaOk (widthMm heightMm : Nat) : Bool := 450 ≤ widthMm && 100 ≤ heightMm

/-- Source: DR 23/1995 [anexo] art. 164 n.º 1 b), n.º 3 (vigor 1900-01-01). Grated gully: grid ≥ 35 cm wide and
60 cm long; useful flow area ≥ 1/3 of the total grid area (mm, mm²). -/
def sumidouroOk (widthMm lengthMm usefulAreaMm2 : Nat) : Bool :=
  350 ≤ widthMm && 600 ≤ lengthMm && widthMm * lengthMm ≤ 3 * usefulAreaMm2

theorem sumidouro_min_useful_area (w l a : Nat) (h : sumidouroOk w l a = true) : 70000 ≤ a := by
  simp [sumidouroOk] at h
  obtain ⟨⟨hw, hl⟩, ha⟩ := h
  have : 350 * 600 ≤ w * l := Nat.mul_le_mul hw hl
  omega

/-- Source: DR 23/1995 [anexo] art. 165 n.ºs 3-6 (vigor 1900-01-01). Gutter flow, for the return periods of 2 to 10
years, must satisfy cumulatively: depth at the kerb ≤ kerb height − 2 cm; velocity ≤ 3 m/s; water width at the kerb
≤ 1 m (mm, mm/s). Outside 2–10 years the criteria are not prescribed (returns `true`). -/
def gutterOk (returnYears kerbMm depthMm velMmS widthMm : Nat) : Bool :=
  if 2 ≤ returnYears ∧ returnYears ≤ 10 then
    depthMm + 20 ≤ kerbMm && velMmS ≤ 3000 && widthMm ≤ 1000
  else true

/-- Source: DR 23/1995 [anexo] art. 165 n.º 7 (vigor 1900-01-01). Reinforcement gullies when sewers are designed for
return periods above 10 years. -/
def reinforcementGulliesRequired (sewerReturnYears : Nat) : Bool := 10 < sewerReturnYears

theorem nonOverflow_unsatisfiable_low_kerb (r k d v w : Nat) (hr : 2 ≤ r ∧ r ≤ 10) (hk : k < 20) :
    gutterOk r k d v w = false := by
  simp [gutterOk, hr]
  omega

/-! ## Retention basins and grit chambers, art. 180, 184 -/

/-- Source: DR 23/1995 [anexo] art. 180 n.º 1 (vigor 1900-01-01). Dry basins: bottom slope ≥ 1/20; bank slopes
≤ 1/6 if trafficable, ≤ 1/2 otherwise. -/
def dryBasinOk (bottomRise bottomRun bankRise bankRun : Nat) (trafficable : Bool) : Bool :=
  ratioGE bottomRise bottomRun 1 20 &&
    (if trafficable then ratioLE bankRise bankRun 1 6 else ratioLE bankRise bankRun 1 2)

/-- Source: DR 23/1995 [anexo] art. 180 n.º 2 (vigor 1900-01-01). Permanent-water basins: dry-weather water depth of
at least 1,5 m advised. -/
def permanentBasinDepthAdvised (depthMm : Nat) : Bool := 1500 ≤ depthMm

/-- Source: DR 23/1995 [anexo] art. 180 n.º 3 (vigor 1900-01-01). Urban permanent basins: lawned slopes ≤ 1/6,
vertical walls 0,75 m high, berms 2–4 m wide (the ≈ 0,5 m level variation is a design target). -/
def urbanBasinBanksOk (slopeRise slopeRun wallMm bermMm : Nat) : Bool :=
  ratioLE slopeRise slopeRun 1 6 && wallMm == 750 && 2000 ≤ bermMm && bermMm ≤ 4000

/-- Source: DR 23/1995 [anexo] art. 184 n.º 2 (vigor 1900-01-01). Grit chambers: remove particles ≥ 0,2 mm (µm);
velocity between 0,15 and 0,30 m/s (mm/s). -/
def gritChamberOk (smallestRemovedUm velMmS : Nat) : Bool :=
  smallestRemovedUm ≤ 200 && 150 ≤ velMmS && velMmS ≤ 300

theorem trafficable_banks_stricter (a b : Nat) (h : ratioLE a b 1 6 = true) : ratioLE a b 1 2 = true := by
  simp [ratioLE] at *
  omega

/-! ## Receiving waters and industrial discharges, art. 191, 197 -/

inductive Treatment
  | preliminary | sedimentation | secondary | tertiary | soil
  deriving DecidableEq, Repr

/-- Source: DR 23/1995 [anexo] art. 191 n.º 3 (vigor 1900-01-01). Deliberate direct aquifer recharge is in principle
acceptable only with an effluent of potable-water quality. -/
def directRechargeAcceptable (potableQuality : Bool) : Bool := potableQuality

/-- Source: DR 23/1995 [anexo] art. 191 n.º 5 (vigor 1900-01-01). Small watercourses: secondary treatment suffices
when dry-weather flow / effluent flow ≥ 10; otherwise tertiary or soil treatment. -/
def smallStreamTreatmentOk (dryFlow effluentFlow : Nat) (t : Treatment) : Bool :=
  if effluentFlow * 10 ≤ dryFlow then t == .secondary || t == .tertiary || t == .soil
  else t == .tertiary || t == .soil

/-- Source: DR 23/1995 [anexo] art. 191 n.ºs 6-7 (vigor 1900-01-01). Large rivers: sedimentation or preliminary may
suffice (judgment); lakes, reservoirs, rias with eutrophication risk: tertiary treatment or discharge outside. -/
def stillWaterTreatmentOk (eutrophicationRisk dischargeOutside : Bool) (t : Treatment) : Bool :=
  !eutrophicationRisk || dischargeOutside || t == .tertiary

inductive Industry
  | tobaccoWoodForestTextileMotors | pulpPaper | metallurgyPetroleum | chemicalPharma | electroplating
  | pesticides | syntheticResins | rubber | metalworking | extractive | other
  deriving DecidableEq, Repr

/-- Inputs for an industrial discharge into the public sewer. -/
structure Discharge where
  industry : Industry
  pretreatmentNeedAssessed : Bool   -- n.º 1, case-by-case analysis done
  jointTreatmentWithDomestic : Bool -- n.º 2: whether it would be treated together with domestic wastewater
  provenJointTreatable : Bool       -- n.º 4, prior proof
  shareOfTotalVolumePpm : Nat       -- n.º 5, share of the total wastewater volume, parts per million
  adequateTreatmentBefore : Bool    -- n.º 6
  phenolUgL : Nat                   -- n.º 7, phenol in µg/l
  smallFraction : Bool              -- n.º 9, "pequena fracção do efluente doméstico"
  caseExaminedAutomatedTreatment : Bool -- n.º 10

/-- Source: DR 23/1995 [anexo] art. 197 n.ºs 1-10 (vigor 1900-01-01). Whether the discharge may enter the public
sewer: tobacco etc. after case-by-case pretreatment analysis; pulp and paper not with domestic treatment; metallurgy
and petroleum never; chemical/pharma only if proven jointly treatable; electroplating only below 1 % of the total
volume (otherwise treated); pesticides after adequate treatment; synthetic resins with phenol < 100 mg/l; rubber
admitted (nutrients may be added); metalworking if a small fraction; extractive after case examination. -/
def admitted (x : Discharge) : Bool :=
  match x.industry with
  | .tobaccoWoodForestTextileMotors => x.pretreatmentNeedAssessed
  | .pulpPaper => !x.jointTreatmentWithDomestic
  | .metallurgyPetroleum => false
  | .chemicalPharma => x.provenJointTreatable
  | .electroplating => x.shareOfTotalVolumePpm < 10000
  | .pesticides => x.adequateTreatmentBefore
  | .syntheticResins => x.phenolUgL < 100000
  | .rubber => true
  | .metalworking => x.smallFraction
  | .extractive => x.caseExaminedAutomatedTreatment
  | .other => true

theorem metallurgy_never_admitted (x : Discharge) (h : x.industry = .metallurgyPetroleum) :
    admitted x = false := by simp [admitted, h]

theorem phenol_threshold (x : Discharge) (h : x.industry = .syntheticResins) :
    admitted x = true ↔ x.phenolUgL < 100000 := by simp [admitted, h]

/-! ## Building drainage, art. 210–231 -/

/-- Source: DR 23/1995 [anexo] art. 210 n.º 2 (vigor 1900-01-01). Building storm drainage design: return period
≥ 5 years for a 5-minute rainfall duration. -/
def buildingStormDesignOk (returnYears durationMin : Nat) : Bool := 5 ≤ returnYears && durationMin == 5

/-- Source: DR 23/1995 [anexo] art. 214 n.º 1 b), n.º 5 b) (vigor 1900-01-01). Discharge branch slope in mm/m:
domestic 10–40, storm ≥ 5. -/
def branchSlopeOk (storm : Bool) (mmPerM : Nat) : Bool :=
  if storm then 5 ≤ mmPerM else 10 ≤ mmPerM && mmPerM ≤ 40

/-- Source: DR 23/1995 [anexo] art. 214 n.ºs 2-4, 6 (vigor 1900-01-01). Full-section design allowed: storm
branches always; individual domestic branches only within the anexo XVI trap-to-vent distance and with venting;
otherwise half section. -/
def fullSectionAllowed (storm individual hasVentBranch : Bool) (trapToVentMm anexoXVIMaxMm : Nat) : Bool :=
  storm || (individual && hasVentBranch && trapToVentMm ≤ anexoXVIMaxMm)

/-- Source: DR 23/1995 [anexo] art. 215 n.º 2 (vigor 1900-01-01). Storm discharge branch minimum diameter 40 mm,
50 mm with domed strainers ("ralos de pinha"). -/
def stormBranchMinDiameter (domedStrainer : Bool) : Nat := if domedStrainer then 50 else 40

inductive BranchTarget | stack | buildingDrain
  deriving DecidableEq, Repr

/-- Source: DR 23/1995 [anexo] art. 218 n.ºs 1-2 (vigor 1900-01-01). Connection of discharge branches: to stacks by
wye; to building drains by wye or inspection chamber; WC and soapy-water branches in the same horizontal plane of the
stack not with wyes of insertion angle > 45° (arc-minutes). -/
def branchConnectionOk (t : BranchTarget) (wye inspectionChamber wcOrSoapSamePlane : Bool) (angleMin : Nat) :
    Bool :=
  (match t with
   | .stack => wye
   | .buildingDrain => wye || inspectionChamber) &&
  (!(wye && wcOrSoapSamePlane) || angleMin ≤ 45 * 60)

/-- Source: DR 23/1995 [anexo] art. 221 (vigor 1900-01-01). Vent branch diameter ≥ 2/3 of its discharge branch. -/
def ventDiameterOk (ventMm dischargeMm : Nat) : Bool := 2 * dischargeMm ≤ 3 * ventMm

/-- Source: DR 23/1995 [anexo] art. 222 n.ºs 1-4 (vigor 1900-01-01). Vent branch layout: vertical rise to ≥ 0,15 m
above the highest fixture; slope to the vent column ≥ 2 %; insertion between 2 × diameter and the anexo XVI maximum
from the trap; collective vents (fixtures in battery, not WC) connected at most every 3 fixtures. -/
def ventLayoutOk (riseAboveFixtureMm : Nat) (slopeRise slopeRun : Nat) (insertDistMm diamMm anexoXVIMaxMm : Nat)
    (collective : Bool) (fixturesPerConnection : Nat) : Bool :=
  150 ≤ riseAboveFixtureMm && ratioGE slopeRise slopeRun 2 100 &&
    2 * diamMm ≤ insertDistMm && insertDistMm ≤ anexoXVIMaxMm &&
    (!collective || fixturesPerConnection ≤ 3)

/-- Source: DR 23/1995 [anexo] art. 231 n.º 1 b) (vigor 1900-01-01). Stack occupancy rate cap: 1/3 with secondary
venting, 1/7 without, as `(num, den)`. -/
def maxOccupancy (secondaryVent : Bool) : Nat × Nat := if secondaryVent then (1, 3) else (1, 7)

/-- Source: DR 23/1995 [anexo] art. 231 n.ºs 1-2 (vigor 1900-01-01). Stack check: occupancy (water area / pipe area)
within the cap, constant diameter. -/
def stackOk (secondaryVent : Bool) (waterArea pipeArea : Nat) (constantDiameter : Bool) : Bool :=
  ratioLE waterArea pipeArea (maxOccupancy secondaryVent).1 (maxOccupancy secondaryVent).2 && constantDiameter

/-- Source: DR 23/1995 [anexo] art. 231 n.º 3 (vigor 1900-01-01). A vent column is compulsory when the stack is
higher than 35 m and its design flow exceeds 700 l/min. -/
def ventColumnRequired (heightMm flowLMin : Nat) : Bool := 35000 < heightMm && 700 < flowLMin

theorem domestic_branch_vs_connection_slope (s : Nat) (h : branchSlopeOk false s = true) :
    connectionSlopeOk s 1000 false = true := by
  simp [branchSlopeOk, connectionSlopeOk, ratioGE, ratioLE] at *
  omega

theorem occupancy_without_vent_stricter (w p : Nat) (h : stackOk false w p true = true) :
    stackOk true w p true = true := by
  simp [stackOk, maxOccupancy, ratioLE] at *
  omega

theorem ventColumn_needs_both : ventColumnRequired 35000 10000 = false ∧ ventColumnRequired 100000 700 = false ∧
    ventColumnRequired 35001 701 = true := by decide

end Law.Acts.DR_23_1995.P020
