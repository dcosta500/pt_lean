import Law.Common

/-!
# Portaria 232-A/2008 (PRODER, agro-ambiental measure): sections VIII to XI, arts. 73 to 82-I

## Articles formalized
art. 73, 75 (sect. VIII sub. II: forest support, eligibility and amounts), 77, 78, 79 (sect. IX sub. I: cereal-pousio and
dry permanent pasture), 80, 81, 82 (sect. IX sub. II: forest supports), 82-B, 82-C, 82-D (sect. X sub. I: "estrutura
ecológica de base"), 82-E, 82-F, 82-G (sect. X sub. II: habitats, águia-de-bonelli, lince-ibérico), 82-I (sect. XI sub. I:
eligibility only).

## Modelling choices and readings
* Areas are `CentiHa` (natural numbers, hundredths of a hectare): 0,50 ha = 50, 5 ha = 500, 250 ha = 25000.
  Stocking densities are in milli-CN per hectare of forage area (2,000 CN/ha = 2000, 0,15 = 150). Lengths are metres.
* Money: the per-hectare rates are in cents (200 euros = 20000). Because areas are in hundredths of a hectare,
  `amount` is in hundredths of a cent (`Scaled`); 1 euro = 10000. The statute does not say how to round, so nothing is rounded.
* "Aplicação sucessiva dos escalões" (arts. 75 n.º 3, 79 n.º 4, 82 n.º 3, 82-D n.º 3, 82-G n.º 5) is the marginal
  scheme: each hectare is paid at the rate of the tier it falls in (`amount`). A table without an open last tier
  (art. 75 n.º 1 b), art. 82 n.º 1 b), art. 82-D, art. 82-G n.º 1 d) is not open but d) is) pays nothing above its last
  limit; this is how "sujeita aos limites máximos" is read (n.º 2 of the same articles).
* art. 79 n.º 2: the extra rates apply to the area under the direct-seeding commitment (at most the whole area), on top of
  n.º 1 a).
* art. 82-D n.º 4 and art. 82-G n.º 6: the 200 euro minimum is applied to the total of the supports of the subsection for
  a beneficiary with some eligible area; with no eligible area nothing is paid.
* art. 82-G n.º 2: the net lince area is herbaceous plus refuge area minus fast-growing productive forest, capped at 35 %
  of the candidate area (cap rounded down to a whole CentiHa).
* Commitments (arts. 78, 81, 82-C, 82-F): every qualitative undertaking is a named `Bool` input (the statute leaves
  good practice, "bom estado", ELA indications etc. to the ELA). The numbers (percentages, widths, intervals, dates,
  IQFP thresholds) are decided. "Entre 20 % e 33 %" etc. are tested exactly, with cross-multiplication.
* art. 81 n.º 3 a): "desmatar pelo menos 20 % ... até um limite a indicar pela ELA" is read as: the required clearing is
  the smaller of 20 % of the candidate area and the ELA limit (when there is one).
* art. 81 n.º 3 c): "a partir de 15 de Julho de cada ano" is read literally as 15 July to 31 December of the calendar year.
* art. 82-I: the geographic areas are the letters of art. 82-H (outside this batch); a plot carries the list of letters it
  lies in, and "parcelas de aplicação" are the plots the candidate applies the other support to.
* The effect date of the commitments ("a partir de 1 de Outubro do ano do pedido") is 1 October of the application year.

## Findings
`oneCerealYear_twoYearFallow_violates` (art. 78 n.º 2 a)+b)): the shortest permitted fallow (two years) combined with
one cereal year gives a sown share of exactly one third, 33,33 %, which is above the "33 %" ceiling when the figures
are read literally. It depends on reading "33 %" as exact and on a rotation of one cereal year in three.
No other inconsistency: `rotacao_pastagem_assimetria` records an asymmetry in art. 82-I n.º 1 a)/b) (not claimed as an error).

## Left out
art. 73 n.º 2 b) "confirmar pela ELA" is read as "confirmed by the ELA"; the content of the PIP and PGF, the ELA good
practices, art. 82-E n.º 3 to 5 beyond the "PGF evidence" Booleans, the areas of art. 69, 76, 82-A, 82-H.
-/

namespace Law.Acts.Portaria_232_A_2008.P005

open Law (Date Cents)

/-- Area in hundredths of a hectare. -/
local notation "CentiHa" => Nat
/-- Stocking density in milli-CN per hectare of forage area. -/
local notation "MilliCN" => Nat
/-- Money in hundredths of a cent (cents per hectare times hundredths of a hectare). -/
local notation "Scaled" => Nat

/-! ## Marginal tier tables -/

/-- One tier: the area between `lo` and `hi` (open when `none`) is paid at `centsPerHa`. -/
structure Tier where
  lo : CentiHa
  hi : Option CentiHa
  centsPerHa : Nat

/-- Area of the candidate that falls inside the tier. -/
def Tier.covered (t : Tier) (a : CentiHa) : CentiHa :=
  min a (t.hi.getD a) - t.lo

/-- Successive application of the tiers to the eligible area (exact, in hundredths of a cent). -/
def amount : List Tier → CentiHa → Scaled
  | [], _ => 0
  | t :: ts, a => t.covered a * t.centsPerHa + amount ts a

/-- The three tiers of 200/100/50 euro that every table starts with, up to 5, 25 and 50 ha. -/
def tiers200 : List Tier :=
  [⟨0, some 500, 20000⟩, ⟨500, some 2500, 10000⟩, ⟨2500, some 5000, 5000⟩]

/-- The 200/100/50 table with the open fourth tier of 10 euro above 50 ha. -/
def tiers200Open : List Tier := tiers200 ++ [⟨5000, none, 1000⟩]

theorem Tier.covered_mono (t : Tier) {a b : CentiHa} (h : a ≤ b) : t.covered a ≤ t.covered b := by
  unfold Tier.covered
  cases t.hi <;> simp <;> omega

/-- Every tier table pays at least as much for a larger area. -/
theorem amount_mono (ts : List Tier) {a b : CentiHa} (h : a ≤ b) : amount ts a ≤ amount ts b := by
  induction ts with
  | nil => simp [amount]
  | cons t ts ih =>
    simp only [amount]
    exact Nat.add_le_add (Nat.mul_le_mul_right _ (t.covered_mono h)) ih

/-! ## Rules shared by several articles -/

/-- A plot identified in the SIP is inside the application area, or crosses its boundary and has at most 3 ha. -/
def sipPlotRule (inside crossesBoundary : Bool) (plotArea : CentiHa) : Bool :=
  inside || (crossesBoundary && plotArea ≤ 300)

/-- The candidate declares the whole unit of production and applies for the whole eligible area he holds. -/
def wholeAreaRule (declaredAll : Bool) (appliedArea eligibleHeldArea : CentiHa) : Bool :=
  declaredAll && appliedArea == eligibleHeldArea

/-- The PIP is kept up to date: changes are approved by the ELA and sent with the next payment request. -/
def pipKeptRule (hasChanges approvedByELA sentWithNextPayment : Bool) : Bool :=
  !hasChanges || (approvedByELA && sentWithNextPayment)

/-- The undertakings take effect on 1 October of the year of the application. -/
def effectDate (applicationYear : Nat) : Date := ⟨applicationYear, 10, 1⟩

/-- Plant-protection undertaking: only advised products, unless a listed harmful organism appears and the
official instructions are followed. -/
def pesticideRule (onlyAdvised outbreakListed followsOfficial : Bool) : Bool :=
  onlyAdvised || (outbreakListed && followsOfficial)

/-- Undertakings common to arts. 78, 81, 82-C and 82-F: letters a) to g) of arts. 78 and 81 (the others derived). -/
structure CommonUndertakings where
  keepsEligibility : Bool
  shrubFreeGoodPractice : Bool
  keepsLandscapeNoHerbicide : Bool
  waterPointsAccessible : Bool
  keepsRiparianVegetation : Bool
  onlyAdvisedProducts : Bool
  outbreakListed : Bool
  followsOfficialInstructions : Bool
  noBurning : Bool

/-- Common core: a) to g). -/
def CommonUndertakings.ok (u : CommonUndertakings) : Bool :=
  u.keepsEligibility && u.shrubFreeGoodPractice && u.keepsLandscapeNoHerbicide && u.waterPointsAccessible &&
  u.keepsRiparianVegetation && pesticideRule u.onlyAdvisedProducts u.outbreakListed u.followsOfficialInstructions &&
  u.noBurning

/-- Declared plot data for the cereal / pasture supports. -/
structure Surface where
  area : CentiHa
  /-- the surface has the cover or formation the support names -/
  occupation : Bool
  elaConfirmed : Bool
  widthM : Nat := 0
  lengthM : Nat := 0
  enclosingArea : CentiHa := 0
  /-- percentage of the shrub vegetation that is the named species -/
  speciesPct : Nat := 0

/-- Riparian gallery: at least 5 m wide, 100 m long, inside forest of at least 0,50 ha. -/
def galleryOk (s : Surface) : Bool :=
  s.occupation && 5 ≤ s.widthM && 100 ≤ s.lengthM && 50 ≤ s.enclosingArea

/-! ## Art. 73 and 75: forest supports, subsection II of section VIII -/

/-- The four supports of subsection II of section VIII. -/
inductive Apoio73
  | renaturalizacaoMontadoAzinho | macicosBosquetes | galeriasRipicolas | corredoresEcologicos
  deriving DecidableEq, Repr

/-- Application for a forest support: surface in the delimited zone, approved PIP respecting the PGF. -/
structure ForestApplication where
  surfaceInDelimitedZone : Bool
  pipPresentedAndApproved : Bool
  pipRespectsPGF : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 73 n.º 1 (vigor 2010-12-11). Cumulative conditions a) zone and b) approved PIP respecting the PGF. -/
def eligible73 (c : ForestApplication) : Bool :=
  c.surfaceInDelimitedZone && c.pipPresentedAndApproved && c.pipRespectsPGF

/-- Source: Portaria 232-A/2008 [anexo] art. 73 n.º 2 (vigor 2010-12-11). Required occupation and minimum size per support (0,50 ha, 5 ha for the montado; ELA confirmation). -/
def occupation73 : Apoio73 → Surface → Bool
  | .renaturalizacaoMontadoAzinho, s => s.occupation && s.elaConfirmed && 500 ≤ s.area
  | .macicosBosquetes, s => s.occupation && s.elaConfirmed && 50 ≤ s.area
  | .galeriasRipicolas, s => galleryOk s
  | .corredoresEcologicos, s => s.occupation && s.elaConfirmed && 50 ≤ s.area

/-- Source: Portaria 232-A/2008 [anexo] art. 73 n.º 3 (vigor 2010-12-11). SIP plots crossing the boundary are fully eligible up to 3 ha. -/
def sipPlot73 (inside crossesBoundary : Bool) (plotArea : CentiHa) : Bool := sipPlotRule inside crossesBoundary plotArea

/-- Source: Portaria 232-A/2008 [anexo] art. 73 n.º 4 (vigor 2010-12-11). Declare the whole unit and apply for all the eligible area held. -/
def whole73 (declaredAll : Bool) (appliedArea eligibleHeldArea : CentiHa) : Bool :=
  wholeAreaRule declaredAll appliedArea eligibleHeldArea

/-- Source: Portaria 232-A/2008 [anexo] art. 73 n.º 5 (vigor 2010-12-11). The PIP is kept updated; changes approved by the ELA go with the next payment request. -/
def pip73 (hasChanges approvedByELA sentWithNextPayment : Bool) : Bool :=
  pipKeptRule hasChanges approvedByELA sentWithNextPayment

/-- Tier table of each support of art. 75 n.º 1 (b) has no tier above 50 ha). -/
def tiers75 : Apoio73 → List Tier
  | .macicosBosquetes => tiers200
  | _ => tiers200Open

/-- Source: Portaria 232-A/2008 [anexo] art. 75 n.º 1 (vigor 2010-12-11). Yearly amount of each support by successive tiers (200/100/50/10 euro per ha; 200/100/50 and nothing above 50 ha for maciços). -/
def payment75 (a : Apoio73) (area : CentiHa) : Scaled := amount (tiers75 a) area

/-- Source: Portaria 232-A/2008 [anexo] art. 75 n.º 2 e n.º 3 (vigor 2010-12-11). The whole eligible area is paid, up to the limits, by successive application of the tiers. -/
def payment75_whole (a : Apoio73) (eligibleArea : CentiHa) : Scaled := payment75 a eligibleArea

/-- Maciços: nothing is paid for the area above 50 ha (the table has no fourth tier). -/
theorem macicos75_plateau (a : CentiHa) (h : 5000 ≤ a) :
    payment75 .macicosBosquetes a = payment75 .macicosBosquetes 5000 := by
  simp [payment75, tiers75, tiers200, amount, Tier.covered]
  omega

/-- The other three supports keep paying, at 10 euro per ha, above 50 ha. -/
theorem galerias75_marginal (a : CentiHa) (h : 5000 ≤ a) :
    payment75 .galeriasRipicolas a = payment75 .galeriasRipicolas 5000 + (a - 5000) * 1000 := by
  simp [payment75, tiers75, tiers200Open, tiers200, amount, Tier.covered]; omega

/-- Payments of art. 75 are monotone in the area. -/
theorem payment75_mono (s : Apoio73) {a b : CentiHa} (h : a ≤ b) : payment75 s a ≤ payment75 s b :=
  amount_mono _ h

/-! ## Arts. 77 to 79: cereal-pousio and permanent dry pasture -/

/-- Kind of land of a candidate plot. -/
inductive PlotKind | cerealRotation | permanentPasture | other
  deriving DecidableEq, Repr

/-- A candidate plot of art. 77 n.º 1 c). -/
structure Plot77 where
  kind : PlotKind
  area : CentiHa
  iqfp : Nat
  treesPerHa : Nat
  onDunesOrCoastalScrub : Bool

/-- Subparagraph i): dry rotation with a grain cereal, at least 5 ha, IQFP at most 3, at most 60 trees per ha; dunes
and coastal scrub do not count (n.º 2). -/
def Plot77.qualifiesCereal (p : Plot77) : Bool :=
  p.kind == .cerealRotation && !p.onDunesOrCoastalScrub && 500 ≤ p.area && p.iqfp ≤ 3 && p.treesPerHa ≤ 60

/-- Subparagraph ii): dry permanent pasture, at least 0,50 ha, IQFP at most 2; dunes and coastal scrub do not count. -/
def Plot77.qualifiesPasture (p : Plot77) : Bool :=
  p.kind == .permanentPasture && !p.onDunesOrCoastalScrub && 50 ≤ p.area && p.iqfp ≤ 2

/-- A candidate under art. 77. -/
structure Candidate77 where
  farmsSurfaceInArea : Bool
  /-- the only surface is unwooded agro-forestal land used for forage -/
  onlyUnwoodedForageAgroForest : Bool
  /-- stocking in milli-CN per hectare of forage area -/
  stocking : MilliCN
  plots : List Plot77

/-- Source: Portaria 232-A/2008 [anexo] art. 77 n.º 1 (vigor 2010-12-11). Conditions a) and b): surface not exclusively unwooded forage agro-forestal land, and stocking at most 2,000 CN/ha. -/
def basic77 (c : Candidate77) : Bool :=
  c.farmsSurfaceInArea && !c.onlyUnwoodedForageAgroForest && c.stocking ≤ 2000

/-- Source: Portaria 232-A/2008 [anexo] art. 77 n.º 2 e n.º 3 (vigor 2010-12-11). Access to «Manutenção da rotação de sequeiro cereal - Pousio»: conditions a), b) and a plot of subparagraph i). -/
def access77Cereal (c : Candidate77) : Bool := basic77 c && c.plots.any Plot77.qualifiesCereal

/-- Source: Portaria 232-A/2008 [anexo] art. 77 n.º 2 e n.º 4 (vigor 2010-12-11). Access to «Manutenção de pastagens permanentes de sequeiro»: conditions a), b) and a plot of subparagraph ii). -/
def access77Pasture (c : Candidate77) : Bool := basic77 c && c.plots.any Plot77.qualifiesPasture

/-- Source: Portaria 232-A/2008 [anexo] art. 77 n.º 5 (vigor 2010-12-11). SIP plots crossing the boundary are fully eligible up to 3 ha. -/
def sipPlot77 (inside crossesBoundary : Bool) (plotArea : CentiHa) : Bool := sipPlotRule inside crossesBoundary plotArea

/-- Source: Portaria 232-A/2008 [anexo] art. 77 n.º 6 (vigor 2010-12-11). Declare the whole unit and apply for all the eligible area held. -/
def whole77 (declaredAll : Bool) (appliedArea eligibleHeldArea : CentiHa) : Bool :=
  wholeAreaRule declaredAll appliedArea eligibleHeldArea

/-- A plot on dunes never qualifies, whatever its size. -/
theorem dunes_never_qualify (p : Plot77) (h : p.onDunesOrCoastalScrub = true) :
    p.qualifiesCereal = false ∧ p.qualifiesPasture = false := by
  simp [Plot77.qualifiesCereal, Plot77.qualifiesPasture, h]

/-- A plot is a cereal rotation or a pasture, so it never qualifies for both accesses of art. 77. -/
theorem cereal_and_pasture_exclusive (p : Plot77) :
    ¬ (p.qualifiesCereal = true ∧ p.qualifiesPasture = true) := by
  simp only [Plot77.qualifiesCereal, Plot77.qualifiesPasture]
  cases h : p.kind <;> simp

/-- Source: Portaria 232-A/2008 [anexo] art. 78 n.º 1 (vigor 2010-12-11). Common undertakings a) to g) (h and i revoked). -/
def compliant78_1 (u : CommonUndertakings) : Bool := u.ok

/-- Rotation commitments of art. 78 n.º 2 for the cereal-pousio area. -/
structure Rotation78 where
  fallowYears : Nat
  rotationApprovedByELA : Bool
  rotationArea : CentiHa
  sownCerealArea : CentiHa
  followsCutDatesAndTechniques : Bool
  /-- plots with IQFP 2 or 3 -/
  contourTillageWhereRequired : Bool
  chemicalWeedingStripWidthM : Nat
  /-- percentage-points ×100: strip area as share of the sown area, in hundredths of a percent -/
  stripAreaCenti : CentiHa
  sownArea : CentiHa
  unitArea : CentiHa
  wildlifeCropArea : CentiHa
  wildlifeLeavesAllBelowHalfHa : Bool
  followsELAWildlife : Bool
  usesChemicalWeeding : Bool

/-- Share of the rotation sown with cereal: between 20 % and 33 % of the rotation area. -/
def cerealShareOk (rotationArea sownCerealArea : CentiHa) : Bool :=
  20 * rotationArea ≤ 100 * sownCerealArea && 100 * sownCerealArea ≤ 33 * rotationArea

/-- Wildlife crops: 1 ha per 100 ha of units above 100 ha, in leaves smaller than 0,50 ha. -/
def wildlifeOk (unitArea wildlifeCropArea : CentiHa) (leavesSmall followsELA : Bool) : Bool :=
  unitArea ≤ 10000 || (unitArea ≤ 100 * wildlifeCropArea && leavesSmall && followsELA)

/-- Chemical weeding leaves unweeded strips at most 8 m wide, in total at least 5 % of the sown area. -/
def weedingStripsOk (uses : Bool) (widthM : Nat) (stripArea sownArea : CentiHa) : Bool :=
  !uses || (widthM ≤ 8 && 5 * sownArea ≤ 100 * stripArea)

/-- Source: Portaria 232-A/2008 [anexo] art. 78 n.º 2 a) a f) (vigor 2010-12-11). Cereal-pousio undertakings: fallow 2 to 4 years approved by the ELA, 20-33 % cereal, ELA dates, contour tillage, weeding strips, wildlife crops. -/
def compliant78_2 (r : Rotation78) : Bool :=
  2 ≤ r.fallowYears && r.fallowYears ≤ 4 && r.rotationApprovedByELA &&
  cerealShareOk r.rotationArea r.sownCerealArea && r.followsCutDatesAndTechniques && r.contourTillageWhereRequired &&
  weedingStripsOk r.usesChemicalWeeding r.chemicalWeedingStripWidthM r.stripAreaCenti r.sownArea &&
  wildlifeOk r.unitArea r.wildlifeCropArea r.wildlifeLeavesAllBelowHalfHa r.followsELAWildlife

/-- Source: Portaria 232-A/2008 [anexo] art. 78 n.º 2 g) (vigor 2010-12-11). On annual crops, unploughed contour strips at least 5 m wide, at most 20 m apart, when IQFP is 3 and the plot exceeds 1,50 ha. -/
def contourStripsOk (iqfp : Nat) (plotArea : CentiHa) (stripWidthM spacingM : Nat) (strips : Bool) : Bool :=
  !(iqfp == 3 && 150 < plotArea) || (strips && 5 ≤ stripWidthM && spacingM ≤ 20)

/-- Undertakings of art. 78 n.º 3 for permanent dry pasture. -/
structure Pasture78 where
  tillsOnlyForSowingOrImprovement : Bool
  noInversionUnderCrowns : Bool
  /-- plot lies in a temporary pond identified by ICNB -/
  inTemporaryPond : Bool
  tilledOrSownInPond : Bool
  stockingInPond : MilliCN
  contourTillageOnIQFP2or3 : Bool
  fencesAfterELAApproval : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 78 n.º 3 (vigor 2010-12-11). Pasture undertakings; temporary ponds are never tilled or sown and may be grazed up to 1,4 CN/ha. -/
def compliant78_3 (p : Pasture78) : Bool :=
  p.tillsOnlyForSowingOrImprovement && p.noInversionUnderCrowns &&
  (!p.inTemporaryPond || (!p.tilledOrSownInPond && p.stockingInPond ≤ 1400)) &&
  p.contourTillageOnIQFP2or3 && p.fencesAfterELAApproval

/-- Alternative tillage allowed under art. 78 n.º 5. -/
inductive Alt78
  | subsoilerFirstYear    -- a)
  | otherTechnique        -- b)
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 78 n.º 5 (vigor 2010-12-11). Alternative tillage is allowed when previously communicated to the IFAP, plus: first sowing year with compacted soil (a), or no viable alternative and the ELA's favourable opinion (b). -/
def altAllowed78 (k : Alt78) (communicatedIFAP firstYearAfterStart soilCompacted noViableAlternative elaFavourable : Bool) : Bool :=
  communicatedIFAP &&
  match k with
  | .subsoilerFirstYear => firstYearAfterStart && soilCompacted
  | .otherTechnique => noViableAlternative && elaFavourable

/-- Source: Portaria 232-A/2008 [anexo] art. 78 n.º 4 e n.º 6 (vigor 2010-12-11). The additional direct-seeding support is due in a year only if the commitment was taken and no alternative technique was used that year. -/
def directSeedingBonusDue (tookCommitment usedAlternativeThisYear : Bool) : Bool :=
  tookCommitment && !usedAlternativeThisYear

/-- Source: Portaria 232-A/2008 [anexo] art. 78 n.º 7 (vigor 2010-12-11). The undertakings take effect on 1 October of the application year. -/
def effect78 (applicationYear : Nat) : Date := effectDate applicationYear

/-- Source: Portaria 232-A/2008 [anexo] art. 79 n.º 1 a) (vigor 2010-12-11). «Cereal - pousio»: 120/90/70/20 euro per ha up to 50, 100, 250 ha and above. -/
def tiers79Cereal : List Tier :=
  [⟨0, some 5000, 12000⟩, ⟨5000, some 10000, 9000⟩, ⟨10000, some 25000, 7000⟩, ⟨25000, none, 2000⟩]

/-- Source: Portaria 232-A/2008 [anexo] art. 79 n.º 1 b) (vigor 2010-12-11). «Pastagens permanentes»: 120/90/50/15 euro per ha up to 10, 50, 100 ha and above. -/
def tiers79Pasture : List Tier :=
  [⟨0, some 1000, 12000⟩, ⟨1000, some 5000, 9000⟩, ⟨5000, some 10000, 5000⟩, ⟨10000, none, 1500⟩]

/-- Source: Portaria 232-A/2008 [anexo] art. 79 n.º 2 (vigor 2010-12-11). Direct-seeding add-on, cumulative with n.º 1 a): 75/60/37,5/15 euro per ha up to 50, 100, 250 ha and above. -/
def tiers79Direct : List Tier :=
  [⟨0, some 5000, 7500⟩, ⟨5000, some 10000, 6000⟩, ⟨10000, some 25000, 3750⟩, ⟨25000, none, 1500⟩]

/-- Source: Portaria 232-A/2008 [anexo] art. 79 n.º 3 e n.º 4 (vigor 2010-12-11). Total of the cereal-pousio support: tiers applied successively to the eligible area, plus the add-on on the area under the direct-seeding commitment. -/
def payment79Cereal (eligibleArea directSeedingArea : CentiHa) : Scaled :=
  amount tiers79Cereal eligibleArea + amount tiers79Direct (min directSeedingArea eligibleArea)

/-- Source: Portaria 232-A/2008 [anexo] art. 79 n.º 3 e n.º 4 (vigor 2010-12-11). Total of the dry permanent pasture support. -/
def payment79Pasture (eligibleArea : CentiHa) : Scaled := amount tiers79Pasture eligibleArea

/-- With the add-on on the whole area, the first hectares earn 195 euro each. -/
theorem payment79_first_tier (a : CentiHa) (h : a ≤ 5000) : payment79Cereal a a = a * 19500 := by
  unfold payment79Cereal
  simp only [tiers79Cereal, tiers79Direct, amount, Tier.covered, Option.getD_some, Option.getD_none]
  omega

/-- Above 250 ha the marginal payment of the cereal-pousio support with add-on is 35 euro per hectare
(for instance from 250 to 300 ha). -/
theorem payment79_last_tier :
    payment79Cereal 30000 30000 = payment79Cereal 25000 25000 + 5000 * 3500 := by
  decide

/-- Payments of art. 79 are monotone in the eligible area (add-on included). -/
theorem payment79Cereal_mono {a b : CentiHa} (h : a ≤ b) : payment79Cereal a a ≤ payment79Cereal b b := by
  unfold payment79Cereal
  exact Nat.add_le_add (amount_mono _ h) (amount_mono _ ((by omega)))

/-- The pasture table also pays 15 euro per hectare beyond 100 ha, unlike art. 75 b). -/
theorem payment79Pasture_mono {a b : CentiHa} (h : a ≤ b) : payment79Pasture a ≤ payment79Pasture b :=
  amount_mono _ h

/-- The rotation figures are consistent with the fallow years only from three years of fallow: with one cereal year per
rotation, two years of fallow give a sown share of one third, which is above the 33 % of art. 78 n.º 2 b). -/
theorem oneCerealYear_twoYearFallow_violates (unit : CentiHa) (h : 0 < unit) :
    cerealShareOk (3 * unit) unit = false := by
  simp [cerealShareOk]; omega

/-- With three or four years of fallow the one-cereal-year rotation (25 % and 20 %) respects 20 %-33 %. -/
theorem oneCerealYear_longFallow_ok (unit : CentiHa) :
    cerealShareOk (4 * unit) unit = true ∧ cerealShareOk (5 * unit) unit = true := by
  simp [cerealShareOk]; omega

/-! ## Arts. 80 to 82: forest supports, subsection II of section IX -/

/-- The supports of subsection II of section IX. -/
inductive Apoio80
  | matagaisEstremes | macicosBosquetes | galeriasRipicolas | corredoresEcologicos
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 80 n.º 1 (vigor 2010-12-11). Cumulative conditions a) zone and b) approved PIP respecting the PGF. -/
def eligible80 (c : ForestApplication) : Bool :=
  c.surfaceInDelimitedZone && c.pipPresentedAndApproved && c.pipRespectsPGF

/-- Source: Portaria 232-A/2008 [anexo] art. 80 n.º 2 (vigor 2010-12-11). Required occupation and minimum size per support (Cistus above 80 % of the shrubs, 0,50 ha). -/
def occupation80 : Apoio80 → Surface → Bool
  | .matagaisEstremes, s => s.occupation && 80 < s.speciesPct && 50 ≤ s.area
  | .macicosBosquetes, s => s.occupation && 50 ≤ s.area
  | .galeriasRipicolas, s => galleryOk s
  | .corredoresEcologicos, s => s.occupation && s.elaConfirmed && 50 ≤ s.area

/-- Source: Portaria 232-A/2008 [anexo] art. 80 n.º 3 (vigor 2010-12-11). SIP plots crossing the boundary are fully eligible up to 3 ha. -/
def sipPlot80 (inside crossesBoundary : Bool) (plotArea : CentiHa) : Bool := sipPlotRule inside crossesBoundary plotArea

/-- Source: Portaria 232-A/2008 [anexo] art. 80 n.º 4 (vigor 2010-12-11). Declare the whole unit and apply for all the eligible area held. -/
def whole80 (declaredAll : Bool) (appliedArea eligibleHeldArea : CentiHa) : Bool :=
  wholeAreaRule declaredAll appliedArea eligibleHeldArea

/-- Source: Portaria 232-A/2008 [anexo] art. 80 n.º 5 (vigor 2010-12-11). The PIP is kept updated; changes approved by the ELA go with the next payment request. -/
def pip80 (hasChanges approvedByELA sentWithNextPayment : Bool) : Bool :=
  pipKeptRule hasChanges approvedByELA sentWithNextPayment

/-- Source: Portaria 232-A/2008 [anexo] art. 81 n.º 1 (vigor 2010-12-11). Common undertakings a) to g) (h and i revoked). -/
def compliant81_1 (u : CommonUndertakings) : Bool := u.ok

/-- Source: Portaria 232-A/2008 [anexo] art. 81 n.º 2 (vigor 2010-12-11). Follow the PIP and record the operations; respect the forest-fire duties of DL 124/2006. -/
def compliant81_2 (followsPIPAndRecords respectsDL124_2006 : Bool) : Bool :=
  followsPIPAndRecords && respectsDL124_2006

/-- Matagais undertakings of art. 81 n.º 3. -/
structure Matagais81 where
  candidateArea : CentiHa
  elaLimit : Option CentiHa
  clearedArea : CentiHa
  sownArea : CentiHa
  iqfp : Nat
  preservesNativeRegeneration : Bool
  grazingStart : Option Date
  followsELAGrazing : Bool

/-- Minimum area to clear yearly: 20 % of the candidate area, up to the ELA limit. -/
def Matagais81.requiredClearing (m : Matagais81) : CentiHa :=
  match m.elaLimit with
  | none => (m.candidateArea * 20 + 99) / 100
  | some l => min ((m.candidateArea * 20 + 99) / 100) l

/-- Grazing only from 15 July of each year. -/
def grazingDateOk (d : Date) : Bool := 7 < d.m || (d.m == 7 && 15 ≤ d.d)

/-- Source: Portaria 232-A/2008 [anexo] art. 81 n.º 3 (vigor 2010-12-11). Matagais: clear the required area yearly and, if IQFP is at most 2, sow a quarter of it; keep native regeneration; graze only from 15 July. -/
def compliant81_3 (m : Matagais81) : Bool :=
  m.requiredClearing ≤ m.clearedArea &&
  (!(m.iqfp ≤ 2) || m.clearedArea ≤ 4 * m.sownArea) &&
  m.preservesNativeRegeneration &&
  (match m.grazingStart with | none => true | some d => grazingDateOk d) && m.followsELAGrazing

/-- Maciços undertakings of art. 81 n.º 4, all letters in force (a, b, c, d, f, g, h, i, l). -/
structure Macicos81 where
  selectiveCuttingKeepsLargest : Bool
  protectsRegeneration : Bool
  firebreaksInPIP : Bool
  densifiesAsELAIndicates : Bool
  controlsGrazingAccess : Bool
  noWorkInBreedingSeasons : Bool
  prunesForRegeneration : Bool
  noCuttingTargetExceptSanitary : Bool
  eliminatesInvasives : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 81 n.º 4 (vigor 2010-12-11). Undertakings for «Manutenção de maciços, bosquetes ...» (a, b, c, d, f, g, h, i, l; e and j revoked). -/
def compliant81_4 (m : Macicos81) : Bool :=
  m.selectiveCuttingKeepsLargest && m.protectsRegeneration && m.firebreaksInPIP && m.densifiesAsELAIndicates &&
  m.controlsGrazingAccess && m.noWorkInBreedingSeasons && m.prunesForRegeneration &&
  m.noCuttingTargetExceptSanitary && m.eliminatesInvasives

/-- Gallery undertakings of art. 81 n.º 5 (b, c, d, g, h; a, e, f revoked). -/
structure Galleries81 where
  localManualTillageOnly : Bool
  controlsUnderstorey : Bool
  restoresBanksWhereELAIdentifies : Bool
  noCropsOrHerbicideWithin10m : Bool
  eliminatesInvasives : Bool

/-- Width, in metres, from the watercourse inside which crops and herbicide are forbidden. -/
def galleryBufferM : Nat := 10

/-- Source: Portaria 232-A/2008 [anexo] art. 81 n.º 5 (vigor 2010-12-11). Undertakings for «Manutenção de galerias ripícolas»; no crops or herbicide within 10 m of the watercourse. -/
def compliant81_5 (g : Galleries81) : Bool :=
  g.localManualTillageOnly && g.controlsUnderstorey && g.restoresBanksWhereELAIdentifies &&
  g.noCropsOrHerbicideWithin10m && g.eliminatesInvasives

/-- Corridor undertakings of art. 81 n.º 6 (a, b, c, d, f; e and g revoked). -/
structure Corridors81 where
  eliminatesInvasives : Bool
  protectsAdultsAndRegeneration : Bool
  densifies : Bool
  noCuttingTargetExceptSanitary : Bool
  controlsGrazingAccess : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 81 n.º 6 (vigor 2010-12-11). Undertakings for «Conservação da rede de corredores ecológicos». -/
def compliant81_6 (c : Corridors81) : Bool :=
  c.eliminatesInvasives && c.protectsAdultsAndRegeneration && c.densifies &&
  c.noCuttingTargetExceptSanitary && c.controlsGrazingAccess

/-- Source: Portaria 232-A/2008 [anexo] art. 81 n.º 7 (vigor 2010-12-11). The undertakings take effect on 1 October of the application year. -/
def effect81 (applicationYear : Nat) : Date := effectDate applicationYear

/-- Tier table of each support of art. 82 n.º 1 (maciços have no tier above 50 ha). -/
def tiers82 : Apoio80 → List Tier
  | .macicosBosquetes => tiers200
  | _ => tiers200Open

/-- Source: Portaria 232-A/2008 [anexo] art. 82 n.º 1 (vigor 2010-12-11). Yearly amount of each support by successive tiers (200/100/50/10 euro; maciços 200/100/50 and nothing above 50 ha). -/
def payment82 (a : Apoio80) (area : CentiHa) : Scaled := amount (tiers82 a) area

/-- Source: Portaria 232-A/2008 [anexo] art. 82 n.º 2 e n.º 3 (vigor 2010-12-11). The whole eligible area is paid, up to the limits, by successive application of the tiers. -/
def payment82_whole (a : Apoio80) (eligibleArea : CentiHa) : Scaled := payment82 a eligibleArea

/-- Art. 82 and art. 75 have the same tables for the supports they share. -/
theorem tables82_match_75 (a : CentiHa) :
    payment82 .galeriasRipicolas a = payment75 .galeriasRipicolas a ∧
    payment82 .corredoresEcologicos a = payment75 .corredoresEcologicos a ∧
    payment82 .macicosBosquetes a = payment75 .macicosBosquetes a := by
  simp [payment82, payment75, tiers82, tiers75]

/-! ## Arts. 82-B to 82-D: «Ajuda à conservação da estrutura ecológica de base» -/

/-- A holding applying under art. 82-B. -/
structure Holding82B where
  farmsSurfaceInArea : Bool
  /-- permanent pasture or forage agro-forestal land is part of the application -/
  hasPastureOrForageAgroForest : Bool
  stocking : MilliCN
  unitArea : CentiHa
  /-- livestock in CN, small ruminants excluded -/
  herdCNExcludingSmallRuminants : Nat

/-- Source: Portaria 232-A/2008 [anexo] art. 82-B n.º 1 (vigor 2010-12-11). Conditions a) to e): surface in the area; pasture only with stocking of at least 0,15 CN/ha; unit of at least 0,10 ha; stocking at most 2 CN/ha; herd at most 5 CN (small ruminants excepted). -/
def eligible82B (h : Holding82B) : Bool :=
  h.farmsSurfaceInArea &&
  (!h.hasPastureOrForageAgroForest || 150 ≤ h.stocking) &&
  10 ≤ h.unitArea && h.stocking ≤ 2000 && h.herdCNExcludingSmallRuminants ≤ 5

/-- Source: Portaria 232-A/2008 [anexo] art. 82-B n.º 2 (vigor 2010-12-11). SIP plots crossing the boundary are fully eligible up to 3 ha. -/
def sipPlot82B (inside crossesBoundary : Bool) (plotArea : CentiHa) : Bool := sipPlotRule inside crossesBoundary plotArea

/-- Source: Portaria 232-A/2008 [anexo] art. 82-B n.º 3 (vigor 2010-12-11). Declare the whole unit and apply for all the eligible area held. -/
def whole82B (declaredAll : Bool) (appliedArea eligibleHeldArea : CentiHa) : Bool :=
  wholeAreaRule declaredAll appliedArea eligibleHeldArea

/-- Source: Portaria 232-A/2008 [anexo] art. 82-C n.º 1 (vigor 2013-02-05). Common undertakings a) to g) and h) (protect the bat roosts identified by the ICNB); i) revoked. -/
def compliant82C_1 (u : CommonUndertakings) (protectsBatRoosts : Bool) : Bool := u.ok && protectsBatRoosts

/-- Annual crops are barred on plots of IQFP 3 or more unless terraced or in valley or ridge areas. -/
def annualCropAllowed (iqfp : Nat) (terraced valleyOrRidge : Bool) : Bool :=
  iqfp < 3 || terraced || valleyOrRidge

/-- Vegetable gardens and orchards need ground cover from 1 November to 31 March. -/
def coverPeriod (d : Date) : Bool := 11 ≤ d.m || d.m ≤ 3

/-- Pruning at least every three years. -/
def pruningOk (yearsBetween : Nat) : Bool := yearsBetween ≤ 3

/-- Tillage along contour lines is required on plots with IQFP above 1, unless the ELA authorises otherwise. -/
def contourOk (iqfp : Nat) (followsContour elaAuthorisesOtherwise : Bool) : Bool :=
  !(1 < iqfp) || followsContour || elaAuthorisesOtherwise

/-- Source: Portaria 232-A/2008 [anexo] art. 82-C n.º 2 a) (vigor 2013-02-05). No annual crops on plots with IQFP 3 or more, unless terraced or in valley or ridge areas. -/
def annualCrop82C (iqfp : Nat) (terraced valleyOrRidge hasAnnualCrop : Bool) : Bool :=
  !hasAnnualCrop || annualCropAllowed iqfp terraced valleyOrRidge

/-- Source: Portaria 232-A/2008 [anexo] art. 82-C n.º 2 b) (vigor 2013-02-05). Ground cover in gardens and orchards between 1 November and 31 March. -/
def cover82C (d : Date) (gardenOrOrchard soilCovered : Bool) : Bool :=
  !(gardenOrOrchard && coverPeriod d) || soilCovered

/-- Source: Portaria 232-A/2008 [anexo] art. 82-C n.º 2 d) (vigor 2013-02-05). Orchards are pruned regularly, at least every three years. -/
def pruning82C (yearsBetweenPruning : Nat) : Bool := pruningOk yearsBetweenPruning

/-- Source: Portaria 232-A/2008 [anexo] art. 82-C n.º 2 h) a j) (vigor 2013-02-05). Pasture tillage only for sowing or improvement and never inverting soil under tree crowns; contour tillage on IQFP above 1 unless the ELA authorises. -/
def pastureTillage82C (onlySowingOrImprovement noInversionUnderCrowns : Bool) (iqfp : Nat)
    (followsContour elaAuthorisesOtherwise : Bool) : Bool :=
  onlySowingOrImprovement && noInversionUnderCrowns && contourOk iqfp followsContour elaAuthorisesOtherwise

/-- Source: Portaria 232-A/2008 [anexo] art. 82-C n.º 2 c) e) f) g) (vigor 2013-02-05). Keep border shrubs and walls, the traditional irrigation system, the built heritage and the terraces and retaining walls, where they exist. -/
def maintenance82C (borders irrigation heritage terraces : Bool) : Bool :=
  borders && irrigation && heritage && terraces

/-- Source: Portaria 232-A/2008 [anexo] art. 82-C n.º 3 (vigor 2013-02-05). The undertakings take effect on 1 October of the application year. -/
def effect82C (applicationYear : Nat) : Date := effectDate applicationYear

/-- Source: Portaria 232-A/2008 [anexo] art. 82-D n.º 1 a) (vigor 2010-12-11). Crops, permanent crops and agro-forestal area: 500 euro per ha up to 5 ha, and nothing above. -/
def tiers82DA : List Tier := [⟨0, some 500, 50000⟩]

/-- Source: Portaria 232-A/2008 [anexo] art. 82-D n.º 1 b) (vigor 2010-12-11). Pasture and other land: 350 euro per ha up to 10 ha, 70 euro from 10 to 250 ha, nothing above. -/
def tiers82DB : List Tier := [⟨0, some 1000, 35000⟩, ⟨1000, some 25000, 7000⟩]

/-- The 200 euro minimum, in hundredths of a cent. -/
def minPayment : Scaled := 20000 * 100

/-- Source: Portaria 232-A/2008 [anexo] art. 82-D n.º 2 a 4 (vigor 2010-12-11). Total payment: tiers applied successively to each category, raised to 200 euro when lower (nothing if no eligible area). -/
def payment82D (areaA areaB : CentiHa) : Scaled :=
  if areaA + areaB = 0 then 0 else max (amount tiers82DA areaA + amount tiers82DB areaB) minPayment

/-- Anyone with some area gets at least 200 euro. -/
theorem payment82D_min (a b : CentiHa) (h : 0 < a + b) : minPayment ≤ payment82D a b := by
  unfold payment82D
  rw [if_neg (by omega)]
  exact Nat.le_max_right _ _

/-- The minimum is topped up for a holding of category a) smaller than 0,40 ha and exactly met from there. -/
theorem payment82D_min_binds (a : CentiHa) (h : 0 < a) (h2 : a < 40) : payment82D a 0 = minPayment := by
  unfold payment82D minPayment
  simp only [tiers82DA, tiers82DB, amount, Tier.covered, Option.getD_some]
  split <;> omega

/-- A holding with the minimum unit of art. 82-B n.º 1 c) (0,10 ha) in category a) earns 500 euro/ha * 0,1 ha = 50 euro
by the table but is paid 200 euro, i.e. 2000 euro per hectare. -/
theorem minimum_unit_topped_up : payment82D 10 0 = minPayment ∧ amount tiers82DA 10 = 500000 := by
  decide

/-- Category a) is capped at 5 ha: more area adds nothing. -/
theorem payment82D_a_plateau (a : CentiHa) (h : 500 ≤ a) : payment82D a 0 = 25000000 := by
  unfold payment82D minPayment
  simp only [tiers82DA, tiers82DB, amount, Tier.covered, Option.getD_some]
  split <;> omega

/-- Category b) is capped at 250 ha. -/
theorem payment82D_b_plateau (b : CentiHa) (h : 25000 ≤ b) : payment82D 0 b = 203000000 := by
  unfold payment82D minPayment
  simp only [tiers82DA, tiers82DB, amount, Tier.covered, Option.getD_some]
  split <;> omega

/-! ## Arts. 82-E to 82-G: habitats, águia-de-bonelli, lince-ibérico -/

/-- The supports of subsection II of section X. -/
inductive Apoio82E
  | galeriasRipicolas | habitatsQuercusCastanea | matagais | aguiaBonelli | linceIberico
  deriving DecidableEq, Repr

/-- Application of art. 82-E n.º 1. -/
structure Application82E where
  surfaceInDelimitedZone : Bool
  pipApproved : Bool
  pipRespectsPGF : Bool
  /-- subparagraph i): woods and shrub, water points, riparian vegetation and bat roosts included -/
  pipIncludesWoodsWaterBatRoosts : Bool
  /-- subparagraph ii): structural fire-risk control tied to the shrub parcels -/
  pipIncludesFireRiskControl : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 82-E n.º 1 (vigor 2013-02-05). Cumulative conditions a) zone and b) approved PIP respecting the PGF and including woods/water/bat roosts (i) and fire-risk control (ii). -/
def eligible82E (c : Application82E) : Bool :=
  c.surfaceInDelimitedZone && c.pipApproved && c.pipRespectsPGF && c.pipIncludesWoodsWaterBatRoosts &&
  c.pipIncludesFireRiskControl

/-- Data of a surface for the supports of art. 82-E n.º 2. -/
structure Surface82E where
  area : CentiHa
  occupation : Bool
  widthM : Nat := 0
  lengthM : Nat := 0
  enclosingArea : CentiHa := 0
  /-- águia: distance of the surface to the nest, in metres, when inside the influence circle -/
  withinNestCircle300m : Bool := false
  /-- lince: area under common management in CentiHa -/
  commonManagementArea : CentiHa := 0

/-- Source: Portaria 232-A/2008 [anexo] art. 82-E n.º 2 (vigor 2013-02-05). Occupation and minimum size per support: galleries (5 m, 100 m, 0,50 ha), Quercus/Castanea 0,50 ha, matagais 1 ha, águia 1 ha within 300 m of a nest, lince 50 ha under common management. -/
def occupation82E : Apoio82E → Surface82E → Bool
  | .galeriasRipicolas, s => s.occupation && 5 ≤ s.widthM && 100 ≤ s.lengthM && 50 ≤ s.enclosingArea
  | .habitatsQuercusCastanea, s => s.occupation && 50 ≤ s.area
  | .matagais, s => s.occupation && 100 ≤ s.area
  | .aguiaBonelli, s => s.occupation && s.withinNestCircle300m && 100 ≤ s.area
  | .linceIberico, s => s.occupation && 5000 ≤ s.commonManagementArea

/-- Source: Portaria 232-A/2008 [anexo] art. 82-E n.º 3 a 5 (vigor 2013-02-05). Extra PGF evidence, when a PGF is legally required: regeneration areas tied to fire-risk areas (Quercus/Castanea), vegetation formations tied to fuel-management strips (matagais), cuts limited to nesting needs (águia). -/
def pgfEvidence82E (a : Apoio82E) (pgfRequired evidenceGiven : Bool) : Bool :=
  match a with
  | .galeriasRipicolas | .linceIberico => true
  | _ => !pgfRequired || evidenceGiven

/-- Extra conditions on the lince-ibérico support, art. 82-E n.º 6. -/
structure Lince82E where
  huntingRegimeOrRefuge : Bool
  pgfRequired : Bool
  pgfFireRiskComponent : Bool
  totalStocking : MilliCN
  montanheiraPigStocking : MilliCN
  pipIdentifiesEligibleOtherSupports : Bool
  pipIdentifiesHerbaceous : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 82-E n.º 6 (vigor 2013-02-05). Lince: ordered hunting or refuge regime; fire-risk component in the PGF when required; total stocking at most 0,5 CN/ha; montanheira pigs at most 0,1 CN/ha; PIP identifies the other supports' areas and the herbaceous cover. -/
def lince82E_6 (l : Lince82E) : Bool :=
  l.huntingRegimeOrRefuge && (!l.pgfRequired || l.pgfFireRiskComponent) && l.totalStocking ≤ 500 &&
  l.montanheiraPigStocking ≤ 100 && l.pipIdentifiesEligibleOtherSupports && l.pipIdentifiesHerbaceous

/-- Source: Portaria 232-A/2008 [anexo] art. 82-E n.º 7 (vigor 2013-02-05). SIP plots crossing the boundary are fully eligible up to 3 ha. -/
def sipPlot82E (inside crossesBoundary : Bool) (plotArea : CentiHa) : Bool := sipPlotRule inside crossesBoundary plotArea

/-- Source: Portaria 232-A/2008 [anexo] art. 82-E n.º 8 (vigor 2013-02-05). Declare the whole unit and apply for all the eligible area held. -/
def whole82E (declaredAll : Bool) (appliedArea eligibleHeldArea : CentiHa) : Bool :=
  wholeAreaRule declaredAll appliedArea eligibleHeldArea

/-- Source: Portaria 232-A/2008 [anexo] art. 82-E n.º 9 (vigor 2013-02-05). The PIP is kept updated; changes approved by the ELA go with the next payment request. -/
def pip82E (hasChanges approvedByELA sentWithNextPayment : Bool) : Bool :=
  pipKeptRule hasChanges approvedByELA sentWithNextPayment

/-- Source: Portaria 232-A/2008 [anexo] art. 82-F n.º 1 (vigor 2013-02-05). Common undertakings: a), b), c), e) to h) (via the common core, with d being the shrub-cover rule below), i) bat roosts; j) revoked. -/
def compliant82F_1 (u : CommonUndertakings) (shrubCoverKept protectsBatRoosts : Bool) : Bool :=
  u.ok && shrubCoverKept && protectsBatRoosts

/-- Source: Portaria 232-A/2008 [anexo] art. 82-F n.º 1 d) (vigor 2013-02-05). Shrub cover must be kept in woods and scrub parcels with shrub cover above 50 %, height above 1 m in more than 50 % of it, and more than 30 trees per hectare (all three together). -/
def shrubCoverMustBeKept (coverPct tallPct treesPerHa : Nat) : Bool :=
  50 < coverPct && 50 < tallPct && 30 < treesPerHa

/-- Source: Portaria 232-A/2008 [anexo] art. 82-F n.º 2 (vigor 2013-02-05). Follow the PIP and record the operations; respect the forest-fire duties of DL 124/2006. -/
def compliant82F_2 (followsPIPAndRecords respectsDL124_2006 : Bool) : Bool :=
  followsPIPAndRecords && respectsDL124_2006

/-- Source: Portaria 232-A/2008 [anexo] art. 82-F n.º 3 (vigor 2013-02-05). Galleries: keep in good state, eliminate invasives, localised manual tillage only, control the understorey, restore banks, no crops or herbicide within 10 m of the watercourse. -/
def compliant82F_3 (goodState invasives manualTillage understorey banks noCropsHerbicide10m : Bool) : Bool :=
  goodState && invasives && manualTillage && understorey && banks && noCropsHerbicide10m

/-- Source: Portaria 232-A/2008 [anexo] art. 82-F n.º 4 (vigor 2013-02-05). Quercus/Castanea: protect regeneration with fences or guards, densify where needed to keep Quercus canariensis, eliminate invasives. -/
def compliant82F_4 (protectsRegeneration densifiesCanariensis invasives : Bool) : Bool :=
  protectsRegeneration && densifiesCanariensis && invasives

/-- Source: Portaria 232-A/2008 [anexo] art. 82-F n.º 5 (vigor 2013-02-05). Matagais: extensive grazing, the PGF fire-risk actions, elimination of invasives, and for Centaurea fraylensis no clearing at intervals below five years and no deep or inverting tillage. -/
def compliant82F_5 (extensiveGrazing fireRiskActions invasives : Bool) (yearsBetweenClearing : Nat)
    (deepOrInvertingTillage : Bool) : Bool :=
  extensiveGrazing && fireRiskActions && invasives && 5 ≤ yearsBetweenClearing && !deepOrInvertingTillage

/-- Nesting restriction period of art. 82-F n.º 6 a): 1 December to 31 May. -/
def nestingPeriod (d : Date) : Bool := d.m == 12 || d.m ≤ 5

/-- Source: Portaria 232-A/2008 [anexo] art. 82-F n.º 6 a) (vigor 2013-02-05). Disturbing activities (clearing, pruning, thinning, felling) are barred between 1 December and 31 May within the protection radius of 100 to 300 m around the nest. -/
def disturbingActivityAllowed (radiusM distanceToNestM : Nat) (d : Date) (disturbing : Bool) : Bool :=
  !(100 ≤ radiusM && radiusM ≤ 300 && distanceToNestM ≤ radiusM && nestingPeriod d && disturbing)

/-- Source: Portaria 232-A/2008 [anexo] art. 82-F n.º 6 b) a e) (vigor 2013-02-05). Águia: no roads without ELA authorisation in the protection areas, keep the large trees, carry out the fire-risk actions, enable rabbit-population actions. -/
def compliant82F_6bcde (roadsAuthorised keepsLargeTrees fireRiskActions rabbitActions : Bool) : Bool :=
  roadsAuthorised && keepsLargeTrees && fireRiskActions && rabbitActions

/-- Source: Portaria 232-A/2008 [anexo] art. 82-F n.º 7 a) b) (vigor 2013-02-05). Lince: 20 % to 25 % of the remaining candidate area in herbaceous patches of at most 2 ha (or strips of at most 50 m), and refuge areas in 10 % to 15 % of the areas. -/
def lince82F_7 (remainingArea herbaceousArea refugeArea : CentiHa) (maxPatchArea maxStripWidthM : Nat)
    (patches : Bool) : Bool :=
  20 * remainingArea ≤ 100 * herbaceousArea && 100 * herbaceousArea ≤ 25 * remainingArea &&
  (if patches then maxPatchArea ≤ 200 else maxStripWidthM ≤ 50) &&
  10 * remainingArea ≤ 100 * refugeArea && 100 * refugeArea ≤ 15 * remainingArea

/-- Source: Portaria 232-A/2008 [anexo] art. 82-F n.º 7 c) d) (vigor 2013-02-05). Lince: rabbit actions as in the PIP, and also the galleries, Quercus/Castanea and matagais undertakings on the areas eligible for those supports. -/
def lince82F_7cd (rabbitActions otherSupportsUndertakings : Bool) : Bool := rabbitActions && otherSupportsUndertakings

/-- Source: Portaria 232-A/2008 [anexo] art. 82-F n.º 8 (vigor 2013-02-05). The undertakings take effect on 1 October of the application year. -/
def effect82F (applicationYear : Nat) : Date := effectDate applicationYear

/-- Source: Portaria 232-A/2008 [anexo] art. 82-G n.º 1 a) b) c) d) (vigor 2010-12-11). Tier tables: galleries and Quercus 200/100/50/10 (5, 25, 50 ha); matagais 100/50/10 (25, 50 ha); águia 200/100/50 (25, 50 ha); lince 100/50/10 (50, 200 ha). -/
def tiers82G : Apoio82E → List Tier
  | .galeriasRipicolas => tiers200Open
  | .habitatsQuercusCastanea => tiers200Open
  | .matagais => [⟨0, some 2500, 10000⟩, ⟨2500, some 5000, 5000⟩, ⟨5000, none, 1000⟩]
  | .aguiaBonelli => [⟨0, some 2500, 20000⟩, ⟨2500, some 5000, 10000⟩, ⟨5000, none, 5000⟩]
  | .linceIberico => [⟨0, some 5000, 10000⟩, ⟨5000, some 20000, 5000⟩, ⟨20000, none, 1000⟩]

/-- Source: Portaria 232-A/2008 [anexo] art. 82-G n.º 4 e n.º 5 (vigor 2010-12-11). Amount of one support: successive tiers on the whole eligible area. -/
def payment82G (a : Apoio82E) (eligibleArea : CentiHa) : Scaled := amount (tiers82G a) eligibleArea

/-- Source: Portaria 232-A/2008 [anexo] art. 82-G n.º 2 (vigor 2010-12-11). Eligible lince area: herbaceous plus refuge area, without fast-growing productive forest, capped at 35 % of the candidate area. -/
def linceEligibleArea (herbaceous refuge fastGrowingProductive candidate : CentiHa) : CentiHa :=
  min (herbaceous + refuge - fastGrowingProductive) (candidate * 35 / 100)

/-- Source: Portaria 232-A/2008 [anexo] art. 82-G n.º 3 e n.º 6 (vigor 2010-12-11). Total of the supports (the lince support adds to galleries, Quercus and matagais), raised to 200 euro when lower; nothing without eligible supports. -/
def total82G (items : List (Apoio82E × CentiHa)) : Scaled :=
  if items.isEmpty then 0 else max ((items.map fun p => payment82G p.1 p.2).foldr (· + ·) 0) minPayment

/-- The 35 % cap binds when the herbaceous (25 %) and refuge (15 %) maxima of art. 82-F n.º 7 are both used. -/
theorem lince_cap_binds (cand : CentiHa) (h : 100 ≤ cand) :
    linceEligibleArea (cand * 25 / 100) (cand * 15 / 100) 0 cand = cand * 35 / 100 ∧
    cand * 35 / 100 < cand * 25 / 100 + cand * 15 / 100 + 1 := by
  simp only [linceEligibleArea]
  constructor <;> omega

/-- Any application with some area under art. 82-G is paid at least 200 euro. -/
theorem total82G_min_for_single (a : CentiHa) : minPayment ≤ total82G [(.matagais, a)] := by
  simp [total82G]
  exact Nat.le_max_right _ _

/-- Payments of art. 82-G are monotone in the area. -/
theorem payment82G_mono (s : Apoio82E) {a b : CentiHa} (h : a ≤ b) : payment82G s a ≤ payment82G s b :=
  amount_mono _ h

/-! ## Art. 82-I: section XI, subsection I, eligibility -/

/-- The geographic areas of art. 82-H, by letter (the text is outside this batch). -/
inductive GeoArea | a | b | c | d | e | f | g | h | i | j
  deriving DecidableEq, Repr

/-- A plot of art. 82-I. -/
structure Plot82I where
  areas : List GeoArea
  appliesCerealPousio : Bool
  appliesPastureManagement : Bool

/-- The plot lies in one of the listed geographic areas. -/
def Plot82I.inAny (p : Plot82I) (l : List GeoArea) : Bool := p.areas.any (fun x => l.contains x)

/-- Source: Portaria 232-A/2008 [anexo] art. 82-I n.º 1 a) (vigor 2013-02-05). Cereal-pousio: plot in areas a, b, c, d or j of art. 82-H, not a plot of the pasture-management support. -/
def eligible82I_cereal (p : Plot82I) : Bool :=
  p.inAny [.a, .b, .c, .d, .j] && !p.appliesPastureManagement

/-- Source: Portaria 232-A/2008 [anexo] art. 82-I n.º 1 b) (vigor 2013-02-05). Pasture management: plot in areas a, b, c, d or j, not a cereal-pousio plot when in areas b, c, d or j. -/
def eligible82I_pasture (p : Plot82I) : Bool :=
  p.inAny [.a, .b, .c, .d, .j] && !(p.appliesCerealPousio && p.inAny [.b, .c, .d, .j])

/-- Source: Portaria 232-A/2008 [anexo] art. 82-I n.º 1 c) (vigor 2013-02-05). Extensification and montado regeneration: plot in areas c, g, h, i or j. -/
def eligible82I_montado (p : Plot82I) : Bool := p.inAny [.c, .g, .h, .i, .j]

/-- Source: Portaria 232-A/2008 [anexo] art. 82-I n.º 1 d) (vigor 2013-02-05). Grazing restriction: plot in areas f, g or i and a PIP approved by the ELA (iii revoked). -/
def eligible82I_restriction (p : Plot82I) (hasPIPApprovedByELA : Bool) : Bool :=
  p.inAny [.f, .g, .i] && hasPIPApprovedByELA

/-- A holding of art. 82-I n.º 2. -/
structure Holding82I where
  area : CentiHa
  treesPerHa : Nat
  intensiveIrrigatedRotation : Bool
  permanentDryPastureArea : CentiHa
  isMontado : Bool
  canopyCoverPct : Nat

/-- Source: Portaria 232-A/2008 [anexo] art. 82-I n.º 2 a) (vigor 2013-02-05). Cereal-pousio: open field with fewer than 10 trees per ha, not intensive irrigated rotation, at least 5 ha. -/
def occupation82I_cereal (h : Holding82I) : Bool :=
  h.treesPerHa < 10 && !h.intensiveIrrigatedRotation && 500 ≤ h.area

/-- Source: Portaria 232-A/2008 [anexo] art. 82-I n.º 2 b) (vigor 2013-02-05). Pasture management: open field with fewer than 10 trees per ha, at least 20 ha, more than 70 % in dry permanent pasture. -/
def occupation82I_pasture (h : Holding82I) : Bool :=
  h.treesPerHa < 10 && 2000 ≤ h.area && 70 * h.area < 100 * h.permanentDryPastureArea

/-- Source: Portaria 232-A/2008 [anexo] art. 82-I n.º 2 c) (vigor 2013-02-05). Montado: at least 5 ha with canopy cover above 10 %. -/
def occupation82I_montado (h : Holding82I) : Bool := h.isMontado && 500 ≤ h.area && 10 < h.canopyCoverPct

/-- Source: Portaria 232-A/2008 [anexo] art. 82-I n.º 2 d) (vigor 2013-02-05). Grazing restriction: agricultural or agro-forestal surface of at least 5 ha. -/
def occupation82I_restriction (h : Holding82I) : Bool := 500 ≤ h.area

/-- Source: Portaria 232-A/2008 [anexo] art. 82-I n.º 3 (vigor 2013-02-05). SIP plots crossing the boundary are fully eligible up to 3 ha. -/
def sipPlot82I (inside crossesBoundary : Bool) (plotArea : CentiHa) : Bool := sipPlotRule inside crossesBoundary plotArea

/-- Source: Portaria 232-A/2008 [anexo] art. 82-I n.º 4 (vigor 2013-02-05). Declare the whole unit and apply for all the eligible area held. -/
def whole82I (declaredAll : Bool) (appliedArea eligibleHeldArea : CentiHa) : Bool :=
  wholeAreaRule declaredAll appliedArea eligibleHeldArea

/-- Source: Portaria 232-A/2008 [anexo] art. 82-I n.º 5 (vigor 2013-02-05). The PIP is kept updated; changes approved by the ELA go with the next payment request. -/
def pip82I (hasChanges approvedByELA sentWithNextPayment : Bool) : Bool :=
  pipKeptRule hasChanges approvedByELA sentWithNextPayment

/-- The exclusions of n.º 1 a) and b) are not symmetric. A plot applying for both supports: in area a only, the pasture
support stays eligible and the cereal one does not; in areas b, c, d or j neither is eligible. -/
theorem rotacao_pastagem_assimetria :
    eligible82I_cereal ⟨[.a], true, true⟩ = false ∧ eligible82I_pasture ⟨[.a], true, true⟩ = true ∧
    eligible82I_cereal ⟨[.b], true, true⟩ = false ∧ eligible82I_pasture ⟨[.b], true, true⟩ = false := by
  decide

/-- A plot applying for only one of the two supports is never excluded by the other. -/
theorem single_application_not_excluded (p : Plot82I) (hin : p.inAny [.a, .b, .c, .d, .j] = true) :
    (p.appliesPastureManagement = false → eligible82I_cereal p = true) ∧
    (p.appliesCerealPousio = false → eligible82I_pasture p = true) := by
  constructor <;> intro h <;> simp [eligible82I_cereal, eligible82I_pasture, hin, h]

end Law.Acts.Portaria_232_A_2008.P005
