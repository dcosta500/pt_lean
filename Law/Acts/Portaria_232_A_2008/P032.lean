import Law.Common

/-!
# Portaria 232-A/2008, Regulamento (anexo), Capítulo II: Secção VI (arts. 57-61), Secção VII (arts. 63-68-F),
# Secção VIII, Subsecção I (arts. 70-72)

## Articles formalized
57, 58 (agricultural supports of Secção VI, Subsecção I: commitments, amounts);
59, 60, 61 (forest supports of Secção VI, Subsecção II: eligibility, commitments, amounts);
63, 65 (agricultural supports of Secção VII, Subsecção I: eligibility, amounts);
66, 68 (forest supports of Secção VII, Subsecção II: eligibility, amounts);
68-A, 68-B, 68-C («Gestão do pastoreio em formações arbustivas mediterrâneas» in baldios);
68-D, 68-E, 68-F (forest supports in baldios, Secção VII, Subsecção IV);
70, 71, 72 («Manutenção da rotação de sequeiro cereal - Pousio», Secção VIII, Subsecção I).

## Units
* Areas are `Nat` **centihectares** (0,01 ha): 0,50 ha = 50, 1,50 ha = 150, 3 ha = 300, 750 ha = 75000.
* Livestock is `Nat` **milli-CN** (0,150 CN = 150, 2 CN = 2000).
* Rates are `Nat` cents per hectare (37,50 € = 3750); a support total is cents/ha × centiha, i.e. units of
  10⁻² cent (3 000 € = 30000000). The statute never says how to round, so nothing is rounded.
* Lengths are whole metres; fence heights whole centimetres (1,5 m = 150).

## Modelling choices and readings
* Amounts (58, 61, 65, 68, 68-C, 68-F, 72): "aplicação sucessiva dos respectivos escalões ... à área elegível" is
  read as a marginal schedule (`tierTotal`), as in the modules for the earlier sections of this Regulation. "Sujeita
  aos limites máximos" is read so that area above the last bracket of a closed table earns nothing. Hence the rotation
  support of art. 58 stops at 750 ha («superior a 500 ha e até 750 ha»), while art. 72 has an open last bracket
  (`rotation58_capped`, `rotation72_exceeds_58`); the "maciços" support of arts. 61, 68 and 68-F stops at 50 ha.
* 58 n.º 2 / 72 n.º 2: the additional direct-sowing amount is computed by the same method on the area where the
  commitment of 57 n.º 4 / 71 n.º 3 is honoured, never more than the rotation area; 57 n.º 6 / 71 n.º 5 remove from it,
  in the year, the area on which an exception technique was used (read per area).
* Stocking (63 n.º 1 b) and n.º 2, 68-A n.º 1 e), 70 n.º 1 b)) is given as total milli-CN and forage surface (SF) in
  centiha, so a rate "x CN/ha" becomes a linear inequality. The formula (10 x 2 CN + (SF - 10) x 0,5 CN)/SF is, in
  these units, `cn < 5 * sf + 15000` (art. 63 n.º 2, "inferior") and `cn ≤ 5 * sf + 15000` (art. 68-A, "não pode
  ultrapassar").
* 63 n.º 2 and n.º 4 apply "para efeitos da alínea c)": they are required when a formation area is applied for.
  "Candidatem, caso exista" (63 n.º 1 c)) is: if a qualifying formation of at least 0,50 ha exists, one is applied for
  (`appliesIfExists`); n.º 5 strengthens it to all of them.
* 68-A n.º 1 e): the switch between 2 CN/ha and the formula is on the area applied for (< 10 ha), as written, while the
  formula uses SF; both are inputs.
* 68-A n.º 3: the whole forage surface is eligible when at least 80 % lies inside the area; otherwise only the part
  inside is counted (the text does not say; same reading as art. 49 n.º 2 in module P003).
* 70 n.º 1 b): "0,700 CN/ha de superfície forrageira acrescida com 10 % da área semeada com cereal praganoso" is read
  as at most 0,700 CN per hectare of (SF + 10 % of the cereal area).
* 71 n.º 2 g): one hectare of fauna crops "por cada 50 ha" is read per complete 50 ha of the production unit, and only
  for units over 50 ha; h) one water point "em cada 100 ha" is read as one per started 100 ha.
* 57 n.º 3 f) / 71 n.º 2 e): at most one tillage a year and without sod inversion, unless the ELA authorises.
* 60 n.º 3 a): clearing at least 20 % of the area applied for, or the limit indicated by the ELA if lower; with
  IQFP ≤ 2, a quarter of the cleared area sown. 60 n.º 3 c): grazing only from 15 July of each year.
* Duties that turn on the ELA's indications or on judgment ("boas práticas", "promover", "proteger", "adequado")
  are `Bool` inputs conjoined with the decidable rules. Revoked items are omitted. Commitments bind from 1 October of
  the year of the application (57 n.º 7, 60 n.º 7, 68-B n.º 2, 68-E n.º 8, 71 n.º 6).
* 68-D: n.º 4 (boundary parcels up to 3 ha) is revoked, so for baldio forest supports a parcel must be inside the area.

## Findings
* `art59n3_readings_differ`: art. 59 n.º 3 says «Para efeitos das alíneas b) e d) do n.º 1 é obrigatória a candidatura
  de pelo menos 50 % das superfícies de bosquetes». N.º 1 has only al. a) and b); al. b) is the PIP, required of every
  applicant. Read literally, the 50 % bosquetes duty applies to all four supports (scrub and riparian included) through
  n.º 1 b); the evident intent (parallel art. 46 n.º 3, which cites "alíneas c) e e) do n.º 2") is n.º 2 b) and d)
  ("maciços" and "corredores"). The theorem gives a scrub applicant eligible under the intended reading and not under the
  literal one. Depends on reading the cross-reference literally.

## Notes (not findings)
* `formula63_implies_2CN`: when the formula applies (SF > 10 ha) it is stricter than 2 CN/ha, so n.º 1 b) adds nothing
  there; at SF = 10 ha both give 20 CN in total.
* 63 n.º 6 gives access to the shrub-grazing support on a) and c) only; c) is vacuous for a holding without qualifying
  formations, but then the support has no area to pay.
* 57 n.º 3 g) needs an ELA opinion only for fences above 1,5 m; 71 n.º 2 i) for any fence. Different subsections.
* 65 a) caps the ecological-structure support at 10 ha (1 600 €, `eco65_capped`), 58 a) at 10 ha (3 000 €).

## Left out
Art. 5 (common conditionality, other batch), the content of the DL 124/2006 fire duties (a `Bool`), the geographic
areas of arts. 55, 62 and 69, and the PIP/PGP models.
-/

namespace Law.Acts.Portaria_232_A_2008.P032

open Law

/-! ## Brackets -/

/-- A payment bracket: upper limit of the cumulative area in centiha (`none` = open) and the rate in cents per ha. -/
abbrev Tier := Option Nat × Nat

def topOf (a : Nat) : Option Nat → Nat
  | none => a
  | some u => min a u

def nextPrev (prev : Nat) : Option Nat → Nat
  | none => prev
  | some u => u

/-- Successive application of the brackets above cumulative area `prev`. -/
def tierGo (a : Nat) : Nat → List Tier → Nat
  | _, [] => 0
  | prev, (up, r) :: ts => r * (topOf a up - prev) + tierGo a (nextPrev prev up) ts

/-- Total of a bracket schedule on `a` centiha, in units of 10⁻² cent. -/
def tierTotal (ts : List Tier) (a : Nat) : Nat := tierGo a 0 ts

theorem tierGo_mono {a b : Nat} (h : a ≤ b) :
    ∀ (ts : List Tier) (prev : Nat), tierGo a prev ts ≤ tierGo b prev ts
  | [], _ => Nat.le_refl _
  | (up, r) :: ts, prev => by
    simp only [tierGo]
    have h1 : topOf a up - prev ≤ topOf b up - prev := by
      cases up <;> simp only [topOf] <;> omega
    exact Nat.add_le_add (Nat.mul_le_mul_left r h1) (tierGo_mono h ts _)

/-- More eligible area never yields a smaller total. -/
theorem tierTotal_mono (ts : List Tier) {a b : Nat} (h : a ≤ b) : tierTotal ts a ≤ tierTotal ts b :=
  tierGo_mono h ts 0

/-! ## Common pieces -/

/-- First day on which the commitments bind: 1 October of the year of the application. -/
def commitmentStart (applicationYear : Nat) : Date := ⟨applicationYear, 10, 1⟩

/-- Source: Portaria 232-A/2008 [anexo] art. 57 n.º 7 (vigor 2010-12-11). Commitments of 57 bind from 1 October of the application year. -/
def art57n7 (applicationYear : Nat) (d : Date) : Bool := decide (commitmentStart applicationYear ≤ d)

/-- Source: Portaria 232-A/2008 [anexo] art. 60 n.º 7 (vigor 2010-12-11). Commitments of 60 bind from 1 October of the application year. -/
def art60n7 (applicationYear : Nat) (d : Date) : Bool := decide (commitmentStart applicationYear ≤ d)

/-- Source: Portaria 232-A/2008 [anexo] art. 68-B n.º 2 (vigor 2010-12-11). Commitments of 68-B bind from 1 October of the application year. -/
def art68Bn2 (applicationYear : Nat) (d : Date) : Bool := decide (commitmentStart applicationYear ≤ d)

/-- Source: Portaria 232-A/2008 [anexo] art. 68-E n.º 8 (vigor 2010-12-11). Commitments of 68-E bind from 1 October of the application year. -/
def art68En8 (applicationYear : Nat) (d : Date) : Bool := decide (commitmentStart applicationYear ≤ d)

/-- Source: Portaria 232-A/2008 [anexo] art. 71 n.º 6 (vigor 2010-12-11). Commitments of 71 bind from 1 October of the application year. -/
def art71n6 (applicationYear : Nat) (d : Date) : Bool := decide (commitmentStart applicationYear ≤ d)

/-- A parcel for location, declaration and application rules. -/
structure GeoParcel where
  area : Nat
  inside : Bool                 -- wholly inside the geographic area of application
  crosses : Bool                -- SIP parcel intercepted by the boundary of that area
  declared : Bool
  candidated : Bool
  titledForCommitment : Bool    -- title secured for the commitment period
  forageUnwoodedOnly : Bool     -- exclusively non-wooded agro-forestry space with forage use

/-- A SIP parcel counts as in the area if inside, or crossing the boundary with at most 3 ha. -/
def GeoParcel.inArea (p : GeoParcel) : Bool := p.inside || (p.crosses && decide (p.area ≤ 300))

/-- Declare every parcel and apply for every eligible parcel whose title is secured (`elig` selects the eligible ones). -/
def declareAndApplyAll (elig : GeoParcel → Bool) (ps : List GeoParcel) : Bool :=
  ps.all (·.declared) && ps.all (fun p => !(p.titledForCommitment && elig p) || p.candidated)

/-- "Candidatem, caso exista": if some qualifying item exists, one is applied for. -/
def appliesIfExists {α : Type} (qual cand : α → Bool) (xs : List α) : Bool :=
  !(xs.any qual) || xs.any (fun x => qual x && cand x)

/-- Every qualifying item is applied for. -/
def appliesToAll {α : Type} (qual cand : α → Bool) (xs : List α) : Bool :=
  xs.all (fun x => !qual x || cand x)

/-- A change to a management plan (PIP, plano de gestão específico, PGP). -/
structure PlanChange where
  approvedByELA : Bool
  presentedWithNextPaymentRequest : Bool

def plansKept (cs : List PlanChange) : Bool := cs.all fun c => c.approvedByELA && c.presentedWithNextPaymentRequest

/-- The common duties a)-g) of art. 57 n.º 1, art. 60 n.º 1 and art. 71 n.º 1 (h, i revoked where listed). -/
structure CommonDuties where
  keepsEligibility : Bool
  keepsLandFreeOfShrubsAndGoodPractice : Bool
  keepsLandscapeElementsWithoutHerbicide : Bool
  keepsWaterPointsAccessible : Bool
  keepsRiparianVegetation : Bool
  usesOnlyAdvisedProducts : Bool
  listedPestOutbreak : Bool
  otherProductsPerOfficialInstructions : Bool
  noBurning : Bool

/-- a)-g); f) allows other products only on an outbreak of a listed harmful organism, following official instructions. -/
def CommonDuties.compliant (c : CommonDuties) : Bool :=
  c.keepsEligibility && c.keepsLandFreeOfShrubsAndGoodPractice && c.keepsLandscapeElementsWithoutHerbicide &&
  c.keepsWaterPointsAccessible && c.keepsRiparianVegetation &&
  (c.usesOnlyAdvisedProducts || (c.listedPestOutbreak && c.otherProductsPerOfficialInstructions)) && c.noBurning

/-! ## Rotation commitments (art. 57 n.º 3-6, art. 71 n.º 2-5) -/

/-- One rotation parcel in a year. -/
structure RotationPlot where
  iqfp : Nat
  area : Nat
  annualCrop : Bool
  contourTillage : Bool
  tillages : Nat
  invertedSod : Bool
  tillageAuthorisedByELA : Bool
  stripWidthM : Nat             -- width of the untilled contour strips
  stripSpacingM : Nat
  chemicalWeeding : Bool
  unweededStripMaxWidthM : Nat
  unweededArea : Nat

/-- Tillage along contour lines on IQFP 2 or 3. -/
def RotationPlot.contourOk (p : RotationPlot) : Bool := !(p.iqfp == 2 || p.iqfp == 3) || p.contourTillage

/-- At most one tillage a year, without sod inversion, unless the ELA authorises. -/
def RotationPlot.tillageOk (p : RotationPlot) : Bool :=
  p.tillageAuthorisedByELA || (decide (p.tillages ≤ 1) && !p.invertedSod)

/-- Annual crops, IQFP 3, parcel over 1,50 ha: untilled contour strips at least 5 m wide, at most 20 m apart. -/
def RotationPlot.stripsOk (p : RotationPlot) : Bool :=
  !(p.annualCrop && p.iqfp == 3 && decide (150 < p.area)) || (decide (5 ≤ p.stripWidthM) && decide (p.stripSpacingM ≤ 20))

/-- A year of a rotation commitment. -/
structure RotationYear where
  plots : List RotationPlot
  cerealSown : Nat
  cerealNotHarvested : Nat
  traditionalRotationApproved : Bool
  followsELADatesAndTechniques : Bool
  fenceMaxHeightCm : Option Nat   -- tallest fence built in the year
  smallWoodsInstalled : Bool
  priorELAOpinion : Bool

def RotationYear.area (y : RotationYear) : Nat := (y.plots.map (·.area)).sum

/-- Cereal sown on 20 %-50 % of the rotation area. -/
def RotationYear.cerealShareOk (y : RotationYear) : Bool :=
  decide (20 * y.area ≤ 100 * y.cerealSown) && decide (100 * y.cerealSown ≤ 50 * y.area)

/-- Source: Portaria 232-A/2008 [anexo] art. 57 n.º 3 (vigor 2010-12-11). Rotation duties: approved rotations, cereal 20-50 %, ELA dates, contour tillage on IQFP 2-3, at least 10 % of the cereal not harvested, one tillage without inversion, fences over 1,5 m or small woods only after an ELA opinion, strips. -/
def art57n3 (y : RotationYear) : Bool :=
  y.traditionalRotationApproved && y.cerealShareOk && y.followsELADatesAndTechniques &&
  y.plots.all (fun p => p.contourOk && p.tillageOk && p.stripsOk) &&
  decide (10 * y.cerealSown ≤ 100 * y.cerealNotHarvested) &&
  (y.priorELAOpinion || (!y.smallWoodsInstalled && (match y.fenceMaxHeightCm with | none => true | some h => decide (h ≤ 150))))

/-- Production-unit facts for art. 71 n.º 2 g)-h). -/
structure UnitFacts where
  unitArea : Nat
  faunaCropArea : Nat
  faunaPlotsNonContiguousMax1ha : Bool
  faunaCropsPerELA : Bool
  waterPointsInDrySeason : Nat

/-- One hectare of fauna crops per complete 50 ha, in units over 50 ha. -/
def UnitFacts.faunaOk (u : UnitFacts) : Bool :=
  !(decide (5000 < u.unitArea)) ||
    (decide (100 * (u.unitArea / 5000) ≤ u.faunaCropArea) && u.faunaPlotsNonContiguousMax1ha && u.faunaCropsPerELA)

/-- One accessible water point per started 100 ha. -/
def UnitFacts.waterOk (u : UnitFacts) : Bool := decide ((u.unitArea + 9999) / 10000 ≤ u.waterPointsInDrySeason)

/-- Chemical weeding: unweeded strips at most 12 m wide and covering at least 5 % of the parcel. -/
def RotationPlot.unweededOk (p : RotationPlot) : Bool :=
  !p.chemicalWeeding || (decide (p.unweededStripMaxWidthM ≤ 12) && decide (5 * p.area ≤ 100 * p.unweededArea))

/-- Source: Portaria 232-A/2008 [anexo] art. 71 n.º 2 (vigor 2010-12-11). Rotation duties: approved rotations, cereal 20-50 %, ELA dates and cut limit, contour tillage, one tillage without inversion, unweeded strips, fauna crops, water points, any fence or wood only after an ELA opinion, strips. -/
def art71n2 (y : RotationYear) (u : UnitFacts) (fenceBuilt : Bool) : Bool :=
  y.traditionalRotationApproved && y.cerealShareOk && y.followsELADatesAndTechniques &&
  y.plots.all (fun p => p.contourOk && p.tillageOk && p.unweededOk && p.stripsOk) &&
  u.faunaOk && u.waterOk && (y.priorELAOpinion || (!fenceBuilt && !y.smallWoodsInstalled))

/-- A 150-ha unit needs 3 ha of fauna crops and 2 water points; a 50-ha unit needs no fauna crops. -/
theorem fauna_and_water_example :
    (UnitFacts.faunaOk ⟨15000, 299, true, true, 2⟩ = false) ∧ (UnitFacts.faunaOk ⟨15000, 300, true, true, 2⟩ = true) ∧
    (UnitFacts.waterOk ⟨15000, 300, true, true, 1⟩ = false) ∧ (UnitFacts.faunaOk ⟨5000, 0, false, false, 1⟩ = true) := by
  decide

/-- Source: Portaria 232-A/2008 [anexo] art. 57 n.º 1 (vigor 2010-12-11). Common duties for the whole agricultural and agro-forestry surface. -/
def art57n1 (c : CommonDuties) : Bool := c.compliant

/-- Source: Portaria 232-A/2008 [anexo] art. 57 n.º 2 (vigor 2010-12-11). On the ecological-structure support area: no sod-inverting tillage in installed permanent crops on IQFP > 2, except terraces or valley floors. -/
def art57n2 (permanentCrop invertedSod terracedOrValley : Bool) (iqfp : Nat) : Bool :=
  !(permanentCrop && decide (2 < iqfp) && invertedSod && !terracedOrValley)

/-- Source: Portaria 232-A/2008 [anexo] art. 71 n.º 1 (vigor 2010-12-11). Common duties for the rotation support, whole agricultural and agro-forestry surface. -/
def art71n1 (c : CommonDuties) : Bool := c.compliant

/-- An exception technique used on part of the direct-sowing area. -/
inductive ExceptionKind where
  | compaction     -- a): subsoiler, chisel or scarifier in the first sowing year, if the soil is compacted
  | noAlternative  -- b): another technique, no viable alternative, favourable ELA opinion
  deriving DecidableEq, Repr

structure TillageException where
  kind : ExceptionKind
  area : Nat
  communicatedBeforeToIFAP : Bool
  firstSowingYearAfterStart : Bool
  soilCompacted : Bool
  noViableAlternative : Bool
  elaFavourable : Bool

def TillageException.permitted (e : TillageException) : Bool :=
  e.communicatedBeforeToIFAP &&
  match e.kind with
  | .compaction => e.firstSowingYearAfterStart && e.soilCompacted
  | .noAlternative => e.noViableAlternative && e.elaFavourable

/-- Source: Portaria 232-A/2008 [anexo] art. 57 n.º 4 (vigor 2010-12-11). Optional commitment of continued direct sowing / in-line tillage on the rotation area: committed area, at most the rotation area. -/
def art57n4 (committedArea rotationArea : Nat) : Nat := min committedArea rotationArea

/-- Source: Portaria 232-A/2008 [anexo] art. 57 n.º 5 (vigor 2010-12-11). Exceptions allowed only if communicated beforehand to IFAP, with their conditions. -/
def art57n5 (es : List TillageException) : Bool := es.all (·.permitted)

/-- Source: Portaria 232-A/2008 [anexo] art. 57 n.º 6 (vigor 2010-12-11). Area still entitled in the year to the additional support: committed area minus the areas with an exception. -/
def art57n6 (committedArea : Nat) (es : List TillageException) : Nat := committedArea - (es.map (·.area)).sum

/-- Source: Portaria 232-A/2008 [anexo] art. 71 n.º 3 (vigor 2010-12-11). Optional direct-sowing commitment on the rotation area. -/
def art71n3 (committedArea rotationArea : Nat) : Nat := min committedArea rotationArea

/-- Source: Portaria 232-A/2008 [anexo] art. 71 n.º 4 (vigor 2010-12-11). Exceptions as in art. 57 n.º 5. -/
def art71n4 (es : List TillageException) : Bool := es.all (·.permitted)

/-- Source: Portaria 232-A/2008 [anexo] art. 71 n.º 5 (vigor 2010-12-11). Area entitled to the additional support in the year, as in art. 57 n.º 6. -/
def art71n5 (committedArea : Nat) (es : List TillageException) : Nat := committedArea - (es.map (·.area)).sum

/-! ## Amounts of the agricultural supports (arts. 58, 65, 68-C, 72) -/

/-- Source: Portaria 232-A/2008 [anexo] art. 58 n.º 1 a) (vigor 2010-12-11). Ecological-structure support: 300 €/ha up to 10 ha. -/
def eco58 : List Tier := [(some 1000, 30000)]

/-- Source: Portaria 232-A/2008 [anexo] art. 58 n.º 1 b) (vigor 2010-12-11). Rotation support: 95 € to 100 ha, 60 € to 250 ha, 25 € to 500 ha, 10 € to 750 ha (closed). -/
def rotation58 : List Tier := [(some 10000, 9500), (some 25000, 6000), (some 50000, 2500), (some 75000, 1000)]

/-- Source: Portaria 232-A/2008 [anexo] art. 58 n.º 2 (vigor 2010-12-11). Direct-sowing supplement: 75 € to 50 ha, 60 € to 100 ha, 37,50 € to 250 ha, 15 € above. -/
def addOn58 : List Tier := [(some 5000, 7500), (some 10000, 6000), (some 25000, 3750), (none, 1500)]

/-- Source: Portaria 232-A/2008 [anexo] art. 58 n.º 3, 4 (vigor 2010-12-11). Rotation support total (10⁻² cent) on the eligible area, plus the supplement on the area entitled to it. -/
def support58Rotation (area entitledDirectSowing : Nat) : Nat :=
  tierTotal rotation58 area + tierTotal addOn58 (min entitledDirectSowing area)

/-- Source: Portaria 232-A/2008 [anexo] art. 72 n.º 1 (vigor 2010-12-11). Rotation support: 95 € to 100 ha, 60 € to 250 ha, 25 € to 500 ha, 10 € above. -/
def rotation72 : List Tier := [(some 10000, 9500), (some 25000, 6000), (some 50000, 2500), (none, 1000)]

/-- Source: Portaria 232-A/2008 [anexo] art. 72 n.º 2 (vigor 2010-12-11). Direct-sowing supplement, same table as art. 58 n.º 2. -/
def addOn72 : List Tier := [(some 5000, 7500), (some 10000, 6000), (some 25000, 3750), (none, 1500)]

/-- Source: Portaria 232-A/2008 [anexo] art. 72 n.º 3, 4 (vigor 2010-12-11). Rotation support total on the eligible area, plus the supplement. -/
def support72 (area entitledDirectSowing : Nat) : Nat :=
  tierTotal rotation72 area + tierTotal addOn72 (min entitledDirectSowing area)

/-- Source: Portaria 232-A/2008 [anexo] art. 65 n.º 1 a) (vigor 2010-12-11). Ecological-structure support: 320 € to 2 ha, 120 € to 10 ha (closed). -/
def eco65 : List Tier := [(some 200, 32000), (some 1000, 12000)]

/-- Source: Portaria 232-A/2008 [anexo] art. 65 n.º 1 b), n.º 2, 3 (vigor 2010-12-11). Shrub-grazing support: 120 € to 20 ha, 70 € to 100 ha, 30 € to 200 ha, 10 € above. -/
def grazing65 : List Tier := [(some 2000, 12000), (some 10000, 7000), (some 20000, 3000), (none, 1000)]

/-- Source: Portaria 232-A/2008 [anexo] art. 68-C (vigor 2010-12-11). Shrub-grazing support in baldios, per ha of forage surface: 120 €, 70 €, 30 €, 10 € at 20/100/200 ha. -/
def grazing68C : List Tier := [(some 2000, 12000), (some 10000, 7000), (some 20000, 3000), (none, 1000)]

theorem grazing68C_eq_grazing65 : grazing68C = grazing65 := rfl
theorem addOn72_eq_addOn58 : addOn72 = addOn58 := rfl

/-- The art. 58 ecological-structure support stops at 10 ha: at most 3 000 €. -/
theorem eco58_capped (a : Nat) (h : 1000 ≤ a) : tierTotal eco58 a = 30000000 := by
  simp only [tierTotal, tierGo, eco58, topOf]; omega

/-- The art. 65 ecological-structure support stops at 10 ha: at most 1 600 €. -/
theorem eco65_capped (a : Nat) (h : 1000 ≤ a) : tierTotal eco65 a = 16000000 := by
  simp only [tierTotal, tierGo, eco65, topOf, nextPrev]; omega

/-- Art. 58 pays nothing for rotation area above 750 ha: at most 27 250 €. -/
theorem rotation58_capped (a : Nat) (h : 75000 ≤ a) : tierTotal rotation58 a = 272500000 := by
  simp only [tierTotal, tierGo, rotation58, topOf, nextPrev]; omega

/-- Up to 750 ha the two rotation tables agree. -/
theorem rotation58_eq_72_upto_750 (a : Nat) (h : a ≤ 75000) : tierTotal rotation58 a = tierTotal rotation72 a := by
  simp only [tierTotal, tierGo, rotation58, rotation72, topOf, nextPrev]; omega

/-- Above 750 ha art. 72 keeps paying 10 €/ha, art. 58 does not. -/
theorem rotation72_exceeds_58 (a : Nat) (h : 75000 < a) : tierTotal rotation58 a < tierTotal rotation72 a := by
  simp only [tierTotal, tierGo, rotation58, rotation72, topOf, nextPrev]; omega

/-- Using an exception technique never increases the rotation support. -/
theorem exception_never_increases (area committed : Nat) (es : List TillageException) :
    support58Rotation area (art57n6 committed es) ≤ support58Rotation area committed := by
  unfold support58Rotation art57n6
  exact Nat.add_le_add_left (tierTotal_mono _ (by omega)) _

/-! ## Forest supports (arts. 59-61, 66, 68, 68-D-68-F) -/

/-- The forest supports of these subsections. -/
inductive ForestAid where
  | scrub             -- «Requalificação de matagais estremes de baixo valor de conservação»
  | relicStands       -- «Manutenção de maciços, bosquetes ou núcleos ... reliquiais ou notáveis»
  | riparian          -- «Manutenção de galerias ripícolas»
  | corridors         -- «Conservação da rede de corredores ecológicos»
  | renaturalization  -- «Renaturalização de manchas florestais»
  | diversity         -- «Conservação e recuperação da diversidade interespecífica nos povoamentos florestais»
  deriving DecidableEq, Repr

/-- The surface proposed for a support. -/
structure Surface where
  area : Nat
  matchesDescription : Bool
  confirmedByELA : Bool
  cistusShareOfShrubsPct : Nat     -- share of Cistus sp. in the shrub vegetation, %
  widthM : Nat
  lengthM : Nat
  enclosingForestArea : Nat
  inCorridorNetwork : Bool
  bioindicatorTrees : Nat
  totalTrees : Nat
  adjacentWithBioindicatorRegeneration : Bool
  attestedByELA : Bool

/-- Riparian gallery: at least 5 m wide from the banks, 100 m long, inside forest of at least 0,50 ha. -/
def Surface.riparianOk (s : Surface) : Bool :=
  decide (5 ≤ s.widthM) && decide (100 ≤ s.lengthM) && decide (50 ≤ s.enclosingForestArea)

/-- Source: Portaria 232-A/2008 [anexo] art. 59 n.º 2 (vigor 2010-12-11). Occupation per support: Cistus over 80 % of the shrubs and 0,50 ha; relic stands confirmed, 0,50 ha; galleries 5 m × 100 m in 0,50 ha of forest; corridors in the network, confirmed, 0,50 ha. -/
def occupation59 : ForestAid → Surface → Bool
  | .scrub, s => s.matchesDescription && decide (80 < s.cistusShareOfShrubsPct) && decide (50 ≤ s.area)
  | .relicStands, s => s.matchesDescription && s.confirmedByELA && decide (50 ≤ s.area)
  | .riparian, s => s.matchesDescription && s.riparianOk
  | .corridors, s => s.matchesDescription && s.inCorridorNetwork && s.confirmedByELA && decide (50 ≤ s.area)
  | _, _ => false

/-- The "maciços" restriction of art. 66 n.º 3 / 68-D n.º 3: bioindicator over 50 % of trees, or adjacent with its regeneration, attested by the ELA. -/
def Surface.bioindicatorOk (s : Surface) : Bool :=
  s.attestedByELA && (decide (s.totalTrees < 2 * s.bioindicatorTrees) || s.adjacentWithBioindicatorRegeneration)

/-- Source: Portaria 232-A/2008 [anexo] art. 66 n.º 2, 3 (vigor 2010-12-11). Occupation per support (renaturalization, diversity, relic stands with the bioindicator rule, galleries, corridors). -/
def occupation66 : ForestAid → Surface → Bool
  | .renaturalization, s => s.matchesDescription && s.confirmedByELA && decide (50 ≤ s.area)
  | .diversity, s => s.matchesDescription && s.confirmedByELA && decide (50 ≤ s.area)
  | .relicStands, s => s.matchesDescription && s.confirmedByELA && decide (50 ≤ s.area) && s.bioindicatorOk
  | .riparian, s => s.matchesDescription && s.riparianOk
  | .corridors, s => s.matchesDescription && s.inCorridorNetwork && s.confirmedByELA && decide (50 ≤ s.area)
  | .scrub, _ => false

/-- Source: Portaria 232-A/2008 [anexo] art. 68-D n.º 2, 3 (vigor 2013-02-05). Occupations for baldios: same text as art. 66 n.º 2-3. -/
def occupation68D (aid : ForestAid) (s : Surface) : Bool := occupation66 aid s

/-- The forest intervention plan (PIP). -/
structure PipFacts where
  approvedByELA : Bool
  onProderModel : Bool
  pgfApplies : Bool
  respectsPgf : Bool

def PipFacts.ok (p : PipFacts) : Bool := p.approvedByELA && p.onProderModel && (!p.pgfApplies || p.respectsPgf)

/-- An applicant for a forest support of arts. 59 / 66. -/
structure ForestApplicant where
  parcels : List GeoParcel
  inELAZoneForSupport : Bool
  pip : PipFacts
  pipChanges : List PlanChange
  bosquetesApplied : Nat        -- area of bosquetes of the unit, inside the eligible area, applied for
  bosquetesTotal : Nat

/-- Source: Portaria 232-A/2008 [anexo] art. 59 n.º 4 (vigor 2010-12-11). Boundary-crossing SIP parcels wholly eligible up to 3 ha. -/
def art59n4 (p : GeoParcel) : Bool := p.inArea

/-- Source: Portaria 232-A/2008 [anexo] art. 59 n.º 1 (vigor 2010-12-11). Forest surface in the area, in an ELA zone for the support, and an approved PIP on the model respecting the PGF. -/
def art59n1 (ap : ForestApplicant) : Bool := ap.parcels.any art59n4 && ap.inELAZoneForSupport && ap.pip.ok

/-- At least 50 % of the bosquetes of the unit applied for. -/
def bosquetesHalf (ap : ForestApplicant) : Bool := decide (ap.bosquetesTotal ≤ 2 * ap.bosquetesApplied)

/-- Source: Portaria 232-A/2008 [anexo] art. 59 n.º 3 (vigor 2010-12-11). Intended reading: the 50 % bosquetes duty for n.º 2 b) and d) (maciços, corridors). -/
def art59n3 (aid : ForestAid) (ap : ForestApplicant) : Bool :=
  match aid with
  | .relicStands | .corridors => bosquetesHalf ap
  | _ => true

/-- Source: Portaria 232-A/2008 [anexo] art. 59 n.º 3 (vigor 2010-12-11). Literal reading: "alíneas b) e d) do n.º 1" — n.º 1 b) (the PIP) binds every applicant, so the duty applies to every support. -/
def art59n3Literal (_aid : ForestAid) (ap : ForestApplicant) : Bool := bosquetesHalf ap

/-- Source: Portaria 232-A/2008 [anexo] art. 59 n.º 5 (vigor 2010-12-11). Declare all agricultural, agro-forestry and forest surface; apply for all eligible area with title secured. -/
def art59n5 (ps : List GeoParcel) : Bool := declareAndApplyAll (fun _ => true) ps

/-- Source: Portaria 232-A/2008 [anexo] art. 59 n.º 6 (vigor 2010-12-11). PIP changes approved by the ELA and presented with the next payment request. -/
def art59n6 (cs : List PlanChange) : Bool := plansKept cs

/-- Eligibility for a support of art. 59, with the chosen reading of n.º 3. -/
def eligible59 (n3 : ForestAid → ForestApplicant → Bool) (aid : ForestAid) (ap : ForestApplicant) (s : Surface) : Bool :=
  art59n1 ap && occupation59 aid s && n3 aid ap && art59n5 ap.parcels && art59n6 ap.pipChanges

/-- Finding: the two readings of art. 59 n.º 3 differ for a scrub applicant who applies for none of its bosquetes. -/
theorem art59n3_readings_differ :
    ∃ ap s, eligible59 art59n3 .scrub ap s = true ∧ eligible59 art59n3Literal .scrub ap s = false :=
  ⟨⟨[⟨100, true, false, true, true, true, false⟩], true, ⟨true, true, false, false⟩, [], 0, 100⟩,
   ⟨100, true, false, 90, 0, 0, 0, false, 0, 0, false, false⟩, by decide⟩

/-- Source: Portaria 232-A/2008 [anexo] art. 66 n.º 4 (vigor 2010-12-11). Boundary-crossing SIP parcels wholly eligible up to 3 ha. -/
def art66n4 (p : GeoParcel) : Bool := p.inArea

/-- Source: Portaria 232-A/2008 [anexo] art. 66 n.º 1, 5, 6 (vigor 2010-12-11). Eligibility: forest surface in the area and ELA zone, approved PIP, occupation, declare and apply for all, PIP kept up to date. -/
def eligible66 (aid : ForestAid) (ap : ForestApplicant) (s : Surface) : Bool :=
  ap.parcels.any art66n4 && ap.inELAZoneForSupport && ap.pip.ok && occupation66 aid s &&
  declareAndApplyAll (fun _ => true) ap.parcels && plansKept ap.pipChanges

/-- The baldio management plan (PGP). -/
structure PgpFacts where
  approvedByAssembly : Bool
  approvedByELA : Bool
  onProderModel : Bool

def PgpFacts.ok (p : PgpFacts) : Bool := p.approvedByAssembly && p.approvedByELA && p.onProderModel

/-- Source: Portaria 232-A/2008 [anexo] art. 68-D n.º 1, 5 (vigor 2013-02-05). Baldio forest eligibility: forest surface inside the area (no boundary rule: n.º 4 revoked) in an ELA zone, all forest surface of the baldio declared, PGP approved, occupation, PGP kept up to date. -/
def eligible68D (aid : ForestAid) (parcels : List GeoParcel) (inELAZone allForestDeclared : Bool) (pgp : PgpFacts)
    (changes : List PlanChange) (s : Surface) : Bool :=
  parcels.any (·.inside) && inELAZone && allForestDeclared && pgp.ok && occupation68D aid s && plansKept changes

/-- Without the revoked boundary rule, a 1-ha parcel that only crosses the boundary qualifies under art. 66 but not 68-D. -/
theorem baldio_no_boundary_rule :
    art66n4 ⟨100, false, true, true, true, true, false⟩ = true ∧
    ([⟨100, false, true, true, true, true, false⟩] : List GeoParcel).any (·.inside) = false := by decide

/-! ### Forest commitments (arts. 60, 68-E) -/

/-- A year of a forest support. `otherDutiesMet` stands for the judgment- or ELA-directed duties of that support. -/
structure ForestYear where
  otherDutiesMet : Bool
  candidateArea : Nat
  clearedArea : Nat
  sownArea : Nat
  clearingLimitByELA : Option Nat
  iqfp : Nat
  grazingDates : List Date
  nearestCropOrHerbicideM : Option Nat   -- distance from the water line of the nearest crop or herbicide use

/-- At least 20 % of the candidate area cleared (or the ELA limit, if lower); with IQFP ≤ 2 a quarter of it sown. -/
def ForestYear.clearingOk (y : ForestYear) : Bool :=
  (decide (y.candidateArea ≤ 5 * y.clearedArea) ||
    (match y.clearingLimitByELA with | some l => decide (l ≤ y.clearedArea) | none => false)) &&
  (decide (2 < y.iqfp) || decide (y.clearedArea ≤ 4 * y.sownArea))

/-- Grazing only from 15 July of each year. -/
def ForestYear.grazingOk (y : ForestYear) : Bool := y.grazingDates.all fun d => decide ((⟨d.y, 7, 15⟩ : Date) ≤ d)

/-- No crops or herbicides within 10 m of the water line. -/
def ForestYear.bufferOk (y : ForestYear) : Bool :=
  match y.nearestCropOrHerbicideM with
  | none => true
  | some m => decide (10 ≤ m)

/-- Source: Portaria 232-A/2008 [anexo] art. 60 n.º 3, 4, 5, 6 (vigor 2010-12-11). Support-specific duties: scrub adds clearing/sowing and grazing from 15 July; galleries add the 10 m buffer; the rest are ELA/judgment duties. -/
def art60Aid (aid : ForestAid) (y : ForestYear) : Bool :=
  y.otherDutiesMet &&
  match aid with
  | .scrub => y.clearingOk && y.grazingOk
  | .riparian => y.bufferOk
  | _ => true

/-- Source: Portaria 232-A/2008 [anexo] art. 60 n.º 1 (vigor 2010-12-11). Common duties for the whole agricultural, agro-forestry and forest surface. -/
def art60n1 (c : CommonDuties) : Bool := c.compliant

/-- Source: Portaria 232-A/2008 [anexo] art. 60 n.º 2 (vigor 2010-12-11). Follow the PIP and record operations; comply with the DL 124/2006 fire-protection duties (input). -/
def art60n2 (followsPip recordsOperations meetsFireDuties : Bool) : Bool := followsPip && recordsOperations && meetsFireDuties

/-- Annual baldio duties of art. 68-B n.º 1 a)-e) and 68-E n.º 1. -/
structure BaldioYear where
  keepsEligibility : Bool
  followsPgp : Bool
  recordsOperations : Bool
  listsUpdatedOn : Option Date
  annualReportDone : Bool

/-- Lists of compartes updated within the year, by 31 December. -/
def BaldioYear.ok (year : Nat) (y : BaldioYear) : Bool :=
  y.keepsEligibility && y.followsPgp && y.recordsOperations && y.annualReportDone &&
  match y.listsUpdatedOn with
  | none => false
  | some d => decide ((⟨year, 1, 1⟩ : Date) ≤ d) && decide (d ≤ ⟨year, 12, 31⟩)

/-- Source: Portaria 232-A/2008 [anexo] art. 68-E n.º 1, 2 (vigor 2010-12-11). Baldio forest duties: n.º 1 a)-e) and the DL 124/2006 fire duties (input). -/
def art68En1 (year : Nat) (y : BaldioYear) (meetsFireDuties : Bool) : Bool := y.ok year && meetsFireDuties

/-- Source: Portaria 232-A/2008 [anexo] art. 68-E n.º 3, 4, 5, 6, 7 (vigor 2010-12-11). Support-specific duties for baldios: galleries add the 10 m buffer; the rest are ELA/judgment duties. -/
def art68EAid (aid : ForestAid) (y : ForestYear) : Bool :=
  y.otherDutiesMet &&
  match aid with
  | .riparian => y.bufferOk
  | _ => true

/-! ### Forest amounts (arts. 61, 68, 68-F) -/

/-- Source: Portaria 232-A/2008 [anexo] art. 61 n.º 1, 2, 3 (vigor 2010-12-11). Scrub, galleries, corridors: 200/100/50/10 € at 5/25/50 ha; maciços stops at 50 ha; `none` for supports not in the subsection. -/
def tiers61 : ForestAid → Option (List Tier)
  | .relicStands => some [(some 500, 20000), (some 2500, 10000), (some 5000, 5000)]
  | .scrub | .riparian | .corridors => some [(some 500, 20000), (some 2500, 10000), (some 5000, 5000), (none, 1000)]
  | _ => none

/-- Source: Portaria 232-A/2008 [anexo] art. 68 n.º 1, 2, 3 (vigor 2010-12-11). Renaturalization, diversity, galleries, corridors: 200/100/50/10 €; maciços stops at 50 ha; no scrub support. -/
def tiers68 : ForestAid → Option (List Tier)
  | .relicStands => some [(some 500, 20000), (some 2500, 10000), (some 5000, 5000)]
  | .scrub => none
  | _ => some [(some 500, 20000), (some 2500, 10000), (some 5000, 5000), (none, 1000)]

/-- Source: Portaria 232-A/2008 [anexo] art. 68-F n.º 1, 2, 3 (vigor 2010-12-11). Baldio forest amounts: same table as art. 68. -/
def tiers68F : ForestAid → Option (List Tier)
  | .relicStands => some [(some 500, 20000), (some 2500, 10000), (some 5000, 5000)]
  | .scrub => none
  | _ => some [(some 500, 20000), (some 2500, 10000), (some 5000, 5000), (none, 1000)]

theorem tiers68F_eq_tiers68 : ∀ a, tiers68F a = tiers68 a := by intro a; cases a <;> rfl

/-- Where a support exists in both arts. 61 and 68 (all but scrub, which art. 68 lacks) the table is the same. -/
theorem tiers61_agrees_68 : ∀ a ts, a ≠ ForestAid.scrub → tiers61 a = some ts → tiers68 a = some ts := by
  intro a ts hs h; cases a <;> simp_all [tiers61, tiers68]

/-- The maciços support stops at 50 ha: at most 4 250 €. -/
theorem relic_capped (a : Nat) (h : 5000 ≤ a) :
    tierTotal [(some 500, 20000), (some 2500, 10000), (some 5000, 5000)] a = 42500000 := by
  simp [tierTotal, tierGo, topOf, nextPrev]; omega

/-! ## Shrub-formation grazing and ecological structure (arts. 63, 68-A, 68-B) -/

/-- An area with one of the formations listed in art. 63 n.º 1 c) i)-viii) / 68-A n.º 1 a) i)-viii). -/
structure Formation where
  area : Nat
  listedFormation : Bool
  mappedByELA : Bool
  candidated : Bool

/-- Qualifying formation for 63 n.º 1 c): listed, identified and mapped by the ELA, at least 0,50 ha. -/
def Formation.qualifies (f : Formation) : Bool := f.listedFormation && f.mappedByELA && decide (50 ≤ f.area)

/-- The specific management plan of art. 63 n.º 4 / the PGP content of art. 68-A n.º 1 d). -/
structure GrazingPlan where
  approved : Bool                 -- by the ELA (and for 68-A by the assembly of compartes)
  sheepGoatMilliCN : Nat          -- sheep or goats grazing
  adequateToCarryingCapacity : Bool
  livestockWithdrawnPerELA : Bool
  cleaningsProvided : Bool

/-- Sheep/goat stocking at least 0,150 CN per ha of forage surface, plus the judgment items. -/
def GrazingPlan.ok (p : GrazingPlan) (sf : Nat) : Bool :=
  p.approved && decide (150 * sf ≤ 100 * p.sheepGoatMilliCN) && p.adequateToCarryingCapacity &&
  p.livestockWithdrawnPerELA && p.cleaningsProvided

/-- Source: Portaria 232-A/2008 [anexo] art. 63 n.º 2, 3 (vigor 2013-02-05). With SF > 10 ha, stocking below (10 × 2 + (SF − 10) × 0,5)/SF CN/ha; in totals, cn < 5·sf + 15000 (milli-CN, centiha). -/
def formulaOk63 (cn sf : Nat) : Bool := !(decide (1000 < sf)) || decide (cn < 5 * sf + 15000)

/-- Source: Portaria 232-A/2008 [anexo] art. 63 n.º 1 b) (vigor 2013-02-05). Stocking at most 2 CN/ha of forage surface (cn ≤ 20·sf). -/
def stocking63b (cn sf : Nat) : Bool := decide (cn ≤ 20 * sf)

/-- An applicant for art. 63. -/
structure Applicant63 where
  parcels : List GeoParcel
  grazingMilliCN : Nat
  forageArea : Nat
  formations : List Formation
  plan : GrazingPlan
  planChanges : List PlanChange

/-- Source: Portaria 232-A/2008 [anexo] art. 63 n.º 7 (vigor 2013-02-05). Boundary-crossing SIP parcels wholly eligible up to 3 ha. -/
def art63n7 (p : GeoParcel) : Bool := p.inArea

/-- Source: Portaria 232-A/2008 [anexo] art. 63 n.º 1 a) (vigor 2013-02-05). An agricultural or agro-forestry surface in the area, not exclusively non-wooded forage space. -/
def cond63a (ap : Applicant63) : Bool := ap.parcels.any fun p => art63n7 p && !p.forageUnwoodedOnly

/-- Source: Portaria 232-A/2008 [anexo] art. 63 n.º 1 c), n.º 2, n.º 4 (vigor 2013-02-05). If a qualifying formation exists one is applied for; when one is applied for, the stocking formula and an approved plan with ≥ 0,150 CN/ha of sheep or goats. -/
def cond63c (ap : Applicant63) : Bool :=
  appliesIfExists Formation.qualifies (·.candidated) ap.formations &&
  (!(ap.formations.any fun f => f.qualifies && f.candidated) ||
    (formulaOk63 ap.grazingMilliCN ap.forageArea && ap.plan.ok ap.forageArea))

/-- Source: Portaria 232-A/2008 [anexo] art. 63 n.º 5 (vigor 2013-02-05). Access to the ecological-structure support: a), b), c), with all qualifying formations applied for. -/
def art63n5 (ap : Applicant63) : Bool :=
  cond63a ap && stocking63b ap.grazingMilliCN ap.forageArea && cond63c ap &&
  appliesToAll Formation.qualifies (·.candidated) ap.formations

/-- Source: Portaria 232-A/2008 [anexo] art. 63 n.º 6 (vigor 2013-02-05). Access to the shrub-grazing support: a) and c). -/
def art63n6 (ap : Applicant63) : Bool := cond63a ap && cond63c ap

/-- Source: Portaria 232-A/2008 [anexo] art. 63 n.º 8 (vigor 2013-02-05). Declare all agricultural and agro-forestry surface, apply for all eligible area with title secured. -/
def art63n8 (ps : List GeoParcel) : Bool := declareAndApplyAll (fun p => !p.forageUnwoodedOnly) ps

/-- Source: Portaria 232-A/2008 [anexo] art. 63 n.º 9 (vigor 2013-02-05). Eligible area of the ecological-structure support: all agricultural and agro-forestry surface except non-wooded forage space. -/
def art63n9 (ps : List GeoParcel) : Nat := ((ps.filter fun p => !p.forageUnwoodedOnly).map (·.area)).sum

/-- Source: Portaria 232-A/2008 [anexo] art. 63 n.º 10 (vigor 2013-02-05). Plan changes approved by the ELA and presented with the next payment request. -/
def art63n10 (cs : List PlanChange) : Bool := plansKept cs

/-- When the formula applies (SF > 10 ha) it implies the 2 CN/ha limit of n.º 1 b). -/
theorem formula63_implies_2CN (cn sf : Nat) (h : 1000 < sf) (hf : formulaOk63 cn sf = true) :
    stocking63b cn sf = true := by
  simp [formulaOk63, stocking63b] at *; omega

/-- The formula never goes below 0,5 CN/ha: any stocking of at most 0,5 CN/ha passes it. -/
theorem formula63_floor (cn sf : Nat) (h : 2 * cn ≤ 10 * sf) : formulaOk63 cn sf = true := by
  simp [formulaOk63]; omega

/-- An applicant for art. 68-A (baldio). -/
structure Applicant68A where
  forageInside : Nat              -- forage surface inside the area, with the listed formations
  forageTotal : Nat
  allForageAndForestDeclared : Bool
  pgpOnModel : Bool
  plan : GrazingPlan              -- `approved` = by the assembly of compartes and the ELA
  candidateArea : Nat
  grazingMilliCN : Nat
  pgpChanges : List PlanChange

/-- Source: Portaria 232-A/2008 [anexo] art. 68-A n.º 1 e), n.º 2 (vigor 2013-02-05). Stocking: if the area applied for is under 10 ha, at most 2 CN/ha; otherwise not above the formula (cn ≤ 5·sf + 15000). -/
def stocking68A (candidateArea cn sf : Nat) : Bool :=
  if candidateArea < 1000 then decide (cn ≤ 20 * sf) else decide (cn ≤ 5 * sf + 15000)

/-- Source: Portaria 232-A/2008 [anexo] art. 68-A n.º 3 (vigor 2013-02-05). Eligible forage surface: all of it if at least 80 % lies in the area; otherwise (reading) the part inside. -/
def art68An3 (inside total : Nat) : Nat := if 80 * total ≤ 100 * inside then total else inside

/-- Source: Portaria 232-A/2008 [anexo] art. 68-A n.º 1, 4 (vigor 2013-02-05). Eligibility: at least 0,50 ha of forage surface with the formations in the area, all declared, PGP approved on the model with its content, stocking rule, PGP kept up to date. -/
def eligible68A (ap : Applicant68A) : Bool :=
  decide (50 ≤ ap.forageInside) && ap.allForageAndForestDeclared && ap.pgpOnModel &&
  ap.plan.ok ap.forageTotal && stocking68A ap.candidateArea ap.grazingMilliCN ap.forageTotal && plansKept ap.pgpChanges

/-- Art. 63 n.º 2 says "inferior" and art. 68-A "não pode ultrapassar": at the exact formula value they differ. -/
theorem formula_strict_vs_weak : formulaOk63 25000 2000 = false ∧ stocking68A 2000 25000 2000 = true := by decide

/-- Source: Portaria 232-A/2008 [anexo] art. 68-B n.º 1 (vigor 2010-12-11). Shrub-grazing duties for baldios: a)-e), do not destroy the listed habitats where they exist, no soil tillage. -/
def art68Bn1 (year : Nat) (y : BaldioYear) (destroyedListedHabitat soilTilled : Bool) : Bool :=
  y.ok year && !destroyedListedHabitat && !soilTilled

/-! ## Rotation eligibility (art. 70) -/

/-- An applicant for the rotation support of art. 70. -/
structure Applicant70 where
  parcels : List GeoParcel
  grazingMilliCN : Nat
  forageArea : Nat
  cerealSownArea : Nat
  rotationArea : Nat              -- rain-fed rotation with a cereal, or temporary ponds
  rotationHasCerealOrPonds : Bool
  maxIqfp : Nat
  maxTreesPerHa : Nat

/-- Source: Portaria 232-A/2008 [anexo] art. 70 n.º 2 (vigor 2010-12-11). Boundary-crossing SIP parcels wholly eligible up to 3 ha. -/
def art70n2 (p : GeoParcel) : Bool := p.inArea

/-- Source: Portaria 232-A/2008 [anexo] art. 70 n.º 1 b) (vigor 2010-12-11). At most 0,700 CN per ha of (forage surface + 10 % of the cereal area): 10·cn ≤ 7·(10·sf + cereal). -/
def stocking70 (cn sf cereal : Nat) : Bool := decide (10 * cn ≤ 7 * (10 * sf + cereal))

/-- Source: Portaria 232-A/2008 [anexo] art. 70 n.º 1 (vigor 2010-12-11). Eligibility: surface in the area, stocking rule, rotation of at least 5 ha with IQFP ≤ 3 and at most 60 trees/ha. -/
def eligible70 (ap : Applicant70) : Bool :=
  ap.parcels.any art70n2 && stocking70 ap.grazingMilliCN ap.forageArea ap.cerealSownArea &&
  ap.rotationHasCerealOrPonds && decide (500 ≤ ap.rotationArea) && decide (ap.maxIqfp ≤ 3) && decide (ap.maxTreesPerHa ≤ 60)

/-- Source: Portaria 232-A/2008 [anexo] art. 70 n.º 3 (vigor 2010-12-11). Declare all agricultural and agro-forestry surface, apply for all eligible area with title secured. -/
def art70n3 (ps : List GeoParcel) : Bool := declareAndApplyAll (fun _ => true) ps

/-- Sowing cereal raises the stocking allowed: 10 ha of cereal adds 0,7 CN on a 100-ha forage surface. -/
theorem stocking70_example : stocking70 70700 10000 1000 = true ∧ stocking70 70701 10000 1000 = false := by decide

end Law.Acts.Portaria_232_A_2008.P032
