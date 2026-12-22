import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 232-A/2008 (PRODER, Intervenções Territoriais Integradas), Regulamento anexo:
# Secção XI (arts. 82-J to 82-O) and Capítulos III to V (arts. 84, 86, 87, 88, 91, 93, 94)

## Articles formalized
82-J (commitments, Secção XI Subsecção I: cereal-pousio, extensive pasture, montado, grazing restriction),
82-L (their amounts), 82-M (eligibility, Subsecção II forest supports), 82-N (their commitments), 82-O (their amounts),
84 (decision deadline), 86 (alteration of the application, repayment), 87 (extinction of commitments, force majeure),
88 (one-year extension), 91 (accumulation of supports and annual ceilings), 93 (ELA composition and designation
deadline), 94 (transitional deadlines).

## Modelling choices and readings
* Areas are `CentiHa` (hundredths of a hectare): 0,50 ha = 50, 50 ha = 5000. Stocking is a total in milli-CN
  (`MilliCN`); "x CN por hectare de superfície forrageira" is tested by cross-multiplication
  (`100 * livestock ≤ x * forage`, with x in milli-CN/ha). Money: per-hectare rates in cents; tier totals are in
  hundredths of a cent (cents/ha times centiha). The statute never says how to round: nothing is rounded except
  where noted (art. 86 n.º 5, `entitled86`, rounds the entitlement down).
* Shares "p %" of an area are tested exactly: `p * total ≤ 100 * part`.
* "Aplicação sucessiva dos escalões" (82-L n.º 3, 82-O n.º 6) is the marginal scheme (`amount`). A table whose last
  bracket is bounded (82-O a), c), d), g): "até 50 ha") pays nothing above it: this is the reading of "sujeita aos
  limites máximos" (82-L n.º 2, 82-O n.º 5), as in the other modules of this act.
* 82-J n.º 2 c): "0,7 CN por hectare de superfície forrageira mais 10 % da área de cereal de pragana para grão" is
  read as 0,7 CN per hectare of (forage area + 10 % of the grain-cereal area).
* 82-J n.º 2 d): the ELA fixes each year a minimum inside each range (cereal 20-50 %, fallow 10-30 %, fallow of two
  years or more 5-10 % of the open field); the beneficiary must reach the ELA minimum. The exception "quando no
  início dos compromissos não exista pousio" is applied to the whole of ii) and read as: compliance is not required in
  the first two commitment years (years 1 and 2), and is required from year 3.
* 82-J n.º 2 m) / n.º 3 g): "1 ha das culturas por cada 50 ha" is proportional (`50 * crops ≥ unit area`);
  n.º 2 n) / n.º 3 h) "um ponto de água em cada 100 ha" counts complete 100 ha blocks (`unit / 10000` points).
* 82-J n.º 5 g): "não proceder a um aumento do encabeçamento" compares the current density with the initial density
  of the holding (cross-multiplied).
* 82-M: the geographic areas are the letters of art. 82-H (read from the DB in this session; g) has sub-areas i)-iii)).
  A plot carries the letters it lies in. "Parcelas de aplicação" of the cereal/pasture supports are flagged per plot.
  82-M n.º 1 b): a plot is excluded only when it is such a parcel AND lies in a) or c).
* 82-N n.º 6 a): the protection radius (100 to 300 m) is fixed by the ELA; within it, disturbing activities are barred
  between 1 December and 31 May. 82-N n.º 4 h): densification is due when natural regeneration is insufficient to raise
  the density by 10 %.
* 82-O n.º 2: the eligible lince area is herbaceous plus refuge area, capped at 35 % of the candidate area (cap
  rounded down to a whole centiha).
* Art. 86 n.º 2: two readings of "não podem ultrapassar o dobro da área candidata até ao limite de 20 ha":
  (A) the increase is at most twice the candidate area and at most 20 ha; (B) the resulting area is at most twice the
  candidate area (increase at most the candidate area) and the increase at most 20 ha. `increase86_readings_differ`.
* Art. 86 n.º 4, 6, 7, read literally: n.º 6 removes n.º 4 (proportional repayment) in cessions where Reg. (CE)
  1974/2006 art. 44 n.º 1 imposes total reimbursement; n.º 7 removes n.º 6 when the reduction is ≤ 10 %, the cessionary
  takes over, or art. 44 n.º 2 b) applies, so n.º 4 applies again (`repayment86`; the other reading
  is under Findings). The content of Reg. 1974/2006 is not in the DB; the "full reimbursement"
  outcome is taken from the words of n.º 6 itself.
* "10 dias úteis" (arts. 86 n.º 3, 87 n.º 4, 94 n.º 2) are counted with `Law.Prazos.addC` over business days of a
  calendar `C` (start day excluded). Art. 93 n.º 2 "cinco dias" is counted as continuous days (no regime is stated).
* Art. 87 n.º 3 b), c): "superior a três meses" compares the end of incapacity with start + 3 months
  (`Law.Prazos.addMonths`).
* Art. 91 n.º 4-5: the payment is max(80 % of the sum, the largest single support), in hundredths of a cent; ITI Douro
  Vinhateiro and action 2.2.2 are paid the full sum. n.º 6 ceilings are per hectare by land use; n.º 7 caps the
  supports of this Regulation on a forest parcel at 200 €/ha.

## Findings
* Art. 86 n.os 4, 6 and 7 (depends on the reading): n.º 6 says that «O disposto no número 4 não é
  aplicável nos casos de cedência da exploração», and n.º 7 that the «número anterior» does not
  apply «quando o compromisso seja retomado pelo cessionário». The article does not say what then
  follows.
  - If n.º 7 only removes n.º 6, n.º 4 applies again, and a cession taken over by the cessionary
    still carries the proportional repayment (`repayment86`, `cession_takenOver_proportional`).
  - If n.º 7 exempts from any repayment when the cessionary takes the commitment over, nothing is
    returned and the defect disappears. No definition encodes that second reading.
* Two writing errors with no effect. In the rules for the lince support, art. 82-O n.º 3 prints
  «comuláveis» for «cumuláveis». In those for the «Renovação de povoamentos de Quercus spp. e
  Castanea sativa», art. 82-M n.º 2 b) refers to «alíneas b) do n.º 1 do artigo 82.º-M», its own
  article, as if it were another.

Observations (not findings):
* `wildlife_sheet_asymmetry`: 82-J n.º 2 m) admits wildlife-crop sheets «de dimensão igual ou
  inferior a 1 ha», n.º 3 g) only «de dimensão inferior a 1 ha»; a sheet of exactly 1 ha is fine for
  cereal-pousio and not for extensive pasture. This is not a finding: they are two different
  supports, and art. 82-J gives each its own rule.
* `lince_galerias_cumulation_absorbed`: 82-O n.º 3 a) declares the lince support cumulable with
  "Manutenção de galerias ripícolas", and on a parcel of up to 5 ha the galerias first bracket alone
  already reaches 200 €/ha. This is not a finding: by art. 91 n.º 7 the supports for one forest
  parcel «não podem ultrapassar o limite anual de (euro) 200 por hectare», an express limit that
  applies to the sum. Above 5 ha the galerias amount per hectare is lower, and the cumulation has
  effect.
* `lince_cap_binds`: the 82-N n.º 7 maxima (25 % herbaceous + 15 % refuge = 40 %) exceed the 35 %
  cap of 82-O n.º 2. This is not a finding: that number sets the cap expressly («no limite de 35% da
  área candidata»), and a cap below the sum of the maxima is arithmetic.
* `shrubZone82N8_sub_1f`: 82-N n.º 8 b) (> 60 trees/ha) is contained in n.º 1 f) (> 30 trees/ha) for
  woodland and thicket parcels. This is not a finding: the two duties are compatible, and whoever
  meets n.º 1 f) in those parcels meets n.º 8 b).
* The DB text of 82-M n.º 2 has two alíneas e) (lince): one says «superfície florestal ou
  agro-florestal», with 50 hectares, the other «superfície florestal», with 50 ha. This is not a
  finding but a defect of the DB, which seems to keep the old and the new wording side by side
  (Portaria 49/2013, which may tell them apart, is not in the DB); n.º 1 e) i) says «superfície
  florestal ou agro-florestal», like the first. Both are encoded (`occupationLince82M`, flag
  `agroForestCounts`), and `lince_occupation_versions_differ` shows that they differ only for
  agro-forest surface.

## Left out
Content of the PIP/PGF and the ELA indications (Bool inputs); the hierarchy criteria of anexo II (art. 84 n.º 1),
anexos VI and VII (art. 91 n.º 1-2: which pairs are cumulable is an input); the content of Reg. (CE) 1974/2006
arts. 44 and 46 and of DL 124/2006 (art. 82-N n.º 2 b), an input); art. 5 common commitments; art. 94 n.º 1 d) (revoked).
-/

namespace Law.Acts.Portaria_232_A_2008.P033

open Law (Date)

/-- Area in hundredths of a hectare. -/
local notation "CentiHa" => Nat
/-- Livestock in milli-CN (normal livestock units). -/
local notation "MilliCN" => Nat
/-- Money in hundredths of a cent. -/
local notation "Scaled" => Nat

/-! ## Marginal tier tables -/

/-- One tier: the area between `lo` and `hi` (open when `none`) is paid at `centsPerHa`. -/
structure Tier where
  lo : CentiHa
  hi : Option CentiHa
  centsPerHa : Nat

/-- Area of the eligible area inside the tier. -/
def Tier.covered (t : Tier) (a : CentiHa) : CentiHa := min a (t.hi.getD a) - t.lo

/-- Successive application of the tiers to the eligible area (hundredths of a cent). -/
def amount : List Tier → CentiHa → Scaled
  | [], _ => 0
  | t :: ts, a => t.covered a * t.centsPerHa + amount ts a

theorem Tier.covered_mono (t : Tier) {a b : CentiHa} (h : a ≤ b) : t.covered a ≤ t.covered b := by
  unfold Tier.covered
  cases t.hi <;> simp <;> omega

/-- More eligible area never yields a smaller amount (no cliffs in any table). -/
theorem amount_mono (ts : List Tier) {a b : CentiHa} (h : a ≤ b) : amount ts a ≤ amount ts b := by
  induction ts with
  | nil => simp [amount]
  | cons t ts ih =>
    simp only [amount]
    exact Nat.add_le_add (Nat.mul_le_mul_right _ (t.covered_mono h)) ih

/-! ## Shared rules -/

/-- `p` % of `total` is at most `part`. -/
def atLeastPct (p : Nat) (part total : Nat) : Bool := p * total ≤ 100 * part

/-- Stocking at most `maxPerHa` milli-CN per hectare of `forage` centiha. -/
def stockingAtMost (maxPerHa : Nat) (livestock : MilliCN) (forage : CentiHa) : Bool :=
  100 * livestock ≤ maxPerHa * forage

/-- Stocking at least `minPerHa` milli-CN per hectare of `forage` centiha. -/
def stockingAtLeast (minPerHa : Nat) (livestock : MilliCN) (forage : CentiHa) : Bool :=
  minPerHa * forage ≤ 100 * livestock

/-- Plant-protection rule: only the advised products, unless a listed harmful organism appears and the official
instructions are followed. -/
def pesticideRule (onlyAdvised outbreakListed followsOfficial : Bool) : Bool :=
  onlyAdvised || (outbreakListed && followsOfficial)

/-- Temporary ponds: a buffer of (at least) 20 m with no tillage nor livestock, fenced when necessary. -/
def pondsRule (bufferWidthM : Nat) (noTillageNoLivestock fencedWhenNeeded : Bool) : Bool :=
  20 ≤ bufferWidthM && noTillageNoLivestock && fencedWhenNeeded

/-- Wildlife crops on units above 50 ha: 1 ha per 50 ha, in non-contiguous sheets each within `sheetOk`. -/
def wildlifeRule (sheetOk : CentiHa → Bool) (unitArea : CentiHa) (sheets : List CentiHa)
    (nonContiguous followsELA : Bool) : Bool :=
  unitArea ≤ 5000 ||
    (unitArea ≤ 50 * sheets.foldr (· + ·) 0 && sheets.all sheetOk && nonContiguous && followsELA)

/-- One water point accessible to fauna in each (complete) 100 ha. -/
def waterPointsRule (unitArea : CentiHa) (points : Nat) : Bool := unitArea / 10000 ≤ points

/-- Viable trees of the target species per hectare at the end of the commitment: at least `k`. -/
def densityAtLeast (k : Nat) (trees : Nat) (area : CentiHa) : Bool := k * area ≤ 100 * trees

/-! ## Art. 82-J: commitments of Subsecção I -/

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 1 (vigor 2013-02-05). Commitments for the whole agricultural and agro-forestry surface, letters a) to h). -/
structure Common82J where
  keepsEligibility : Bool
  waterPointsAccessible : Bool
  keepsRiparianVegetation : Bool
  onlyAdvisedProducts : Bool
  outbreakListed : Bool
  followsOfficialInstructions : Bool
  noBurning : Bool
  keepsLandscapeNoHerbicide : Bool
  protectsBatRoosts : Bool
  recordsUnhealthyOaks : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 1 a) a h) (vigor 2013-02-05). All of a) to h), with the exception of d) for listed harmful organisms. -/
def Common82J.ok (u : Common82J) : Bool :=
  u.keepsEligibility && u.waterPointsAccessible && u.keepsRiparianVegetation &&
  pesticideRule u.onlyAdvisedProducts u.outbreakListed u.followsOfficialInstructions &&
  u.noBurning && u.keepsLandscapeNoHerbicide && u.protectsBatRoosts && u.recordsUnhealthyOaks

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 2 c) (vigor 2013-02-05). Stocking at most 0,7 CN per hectare of (forage area + 10 % of the grain-cereal area). -/
def stockingRotation (livestock : MilliCN) (forage cerealGrain : CentiHa) : Bool :=
  10 * livestock ≤ 7 * (10 * forage + cerealGrain)

/-- A plot subject to chemical weeding (82-J n.º 2 l)). -/
structure WeededPlot where
  area : CentiHa
  stripWidthM : Nat
  stripArea : CentiHa

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 2 l) (vigor 2013-02-05). Unweeded strips at most 12 m wide and at least 5 % of the plot. -/
def WeededPlot.ok (p : WeededPlot) : Bool := p.stripWidthM ≤ 12 && atLeastPct 5 p.stripArea p.area

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 2 i) (vigor 2013-02-05). Tillage along contour lines on plots with IQFP 2 or 3. -/
def contourRule (iqfp : Nat) (followsContour : Bool) : Bool := !(iqfp == 2 || iqfp == 3) || followsContour

/-- Declared data for the «Manutenção da rotação de sequeiro cereal - pousio» commitments (82-J n.º 2). -/
structure Rotation82J where
  keepsRecords : Bool
  openFieldShrubFree : Bool
  livestock : MilliCN
  forage : CentiHa
  openField : CentiHa
  cerealGrain : CentiHa
  fallow : CentiHa
  fallowTwoYearsOrMore : CentiHa
  rotationApprovedByELA : Bool
  elaMinCerealPct : Nat
  elaMinFallowPct : Nat
  elaMinLongFallowPct : Nat
  noFallowAtStart : Bool
  commitmentYear : Nat          -- 1 for the first year
  minCerealCutForForage : Bool  -- part of the ELA minimum cereal area cut for forage
  climateExceptionByELA : Bool
  followsELADates : Bool
  springRestArea : CentiHa      -- fallow neither grazed, cut nor tilled 15 Mar - 30 Jun
  springRestAuthorisedByELA : Bool
  springRestGrazedBefore15Mar : Bool
  elaBareSoilOrdered : Bool
  bareSoilDone : Bool
  plotsIqfpContour : List (Nat × Bool)
  tillagesPerYear : Nat
  soilInversion : Bool
  tillageAuthorisedByELA : Bool
  weeded : List WeededPlot
  unitArea : CentiHa
  wildlifeSheets : List CentiHa
  wildlifeNonContiguous : Bool
  wildlifeFollowsELA : Bool
  waterPoints : Nat
  noFencesWithoutELA : Bool
  noTreeDensificationWithoutELA : Bool
  pondBufferM : Nat
  pondNoTillageNoLivestock : Bool
  pondFenced : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 2 d) (vigor 2013-02-05). The ELA minima must lie within 20-50 % (cereal), 10-30 % (fallow) and 5-10 % (fallow of two years or more). -/
def elaMinimaValid (r : Rotation82J) : Bool :=
  20 ≤ r.elaMinCerealPct && r.elaMinCerealPct ≤ 50 && 10 ≤ r.elaMinFallowPct && r.elaMinFallowPct ≤ 30 &&
  5 ≤ r.elaMinLongFallowPct && r.elaMinLongFallowPct ≤ 10

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 2 d) (vigor 2013-02-05). Approved rotation; cereal and fallow at least the ELA minima of the open field; fallow requirement waived in years 1-2 when there was no fallow at the start. -/
def rotationRule (r : Rotation82J) : Bool :=
  r.rotationApprovedByELA && atLeastPct r.elaMinCerealPct r.cerealGrain r.openField &&
  ((r.noFallowAtStart && r.commitmentYear ≤ 2) ||
    (atLeastPct r.elaMinFallowPct r.fallow r.openField &&
     atLeastPct r.elaMinLongFallowPct r.fallowTwoYearsOrMore r.openField))

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 2 g) (vigor 2013-02-05). At least 20 % of the fallow untouched between 15 March and 30 June unless authorised, and that area grazed or cut before 15 March. -/
def springRestRule (r : Rotation82J) : Bool :=
  r.springRestAuthorisedByELA || (atLeastPct 20 r.springRestArea r.fallow && r.springRestGrazedBefore15Mar)

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 2 h) (vigor 2013-02-05). An ELA order to till part of the fallow by 15 March is valid only for a part below 10 % of the fallow. -/
def bareSoilOrderValid (orderedArea fallow : CentiHa) : Bool := 10 * orderedArea < fallow

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 2 j) (vigor 2013-02-05). At most one tillage a year without soil inversion, unless authorised by the ELA. -/
def tillageRule (tillages : Nat) (inversion authorised : Bool) : Bool := authorised || (tillages ≤ 1 && !inversion)

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 2 m) (vigor 2013-02-05). Cereal-pousio wildlife sheets: "igual ou inferior a 1 ha". -/
def sheetOkRotation (s : CentiHa) : Bool := s ≤ 100

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 2 a) a q) (vigor 2013-02-05). All the cereal-pousio commitments (on top of n.º 1). -/
def compliantRotation (r : Rotation82J) : Bool :=
  r.keepsRecords && r.openFieldShrubFree && stockingRotation r.livestock r.forage r.cerealGrain &&
  rotationRule r && (!r.minCerealCutForForage || r.climateExceptionByELA) && r.followsELADates &&
  springRestRule r && (!r.elaBareSoilOrdered || r.bareSoilDone) &&
  r.plotsIqfpContour.all (fun p => contourRule p.1 p.2) &&
  tillageRule r.tillagesPerYear r.soilInversion r.tillageAuthorisedByELA &&
  r.weeded.all WeededPlot.ok &&
  wildlifeRule sheetOkRotation r.unitArea r.wildlifeSheets r.wildlifeNonContiguous r.wildlifeFollowsELA &&
  waterPointsRule r.unitArea r.waterPoints && r.noFencesWithoutELA && r.noTreeDensificationWithoutELA &&
  pondsRule r.pondBufferM r.pondNoTillageNoLivestock r.pondFenced

/-- Declared data for «Gestão de pastagem permanente extensiva» (82-J n.º 3). -/
structure Pasture82J where
  shrubFree : Bool
  keepsRecords : Bool
  livestock : MilliCN
  forage : CentiHa
  pastureArea : CentiHa
  springRestArea : CentiHa
  elaContrary : Bool
  springRestGrazedBefore15Mar : Bool
  restLocationChanged : Bool
  locationChangeAuthorised : Bool
  followsELADates : Bool
  unitArea : CentiHa
  wildlifeSheets : List CentiHa
  wildlifeNonContiguous : Bool
  wildlifeFollowsELA : Bool
  waterPoints : Nat
  noFencesWithoutELA : Bool
  noTreeDensificationWithoutELA : Bool
  pondBufferM : Nat
  pondNoTillageNoLivestock : Bool
  pondFenced : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 3 g) (vigor 2013-02-05). Extensive-pasture wildlife sheets: "inferior a 1 ha". -/
def sheetOkPasture (s : CentiHa) : Bool := s < 100

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 3 a) a l) (vigor 2013-02-05). Extensive pasture: stocking ≤ 0,7 CN/ha, 20 % of the pasture rested 15 March - 30 June (grazed or cut before) unless the ELA says otherwise, location kept unless authorised, wildlife crops, water points, fences, trees, ponds. -/
def compliantPasture (p : Pasture82J) : Bool :=
  p.shrubFree && p.keepsRecords && stockingAtMost 700 p.livestock p.forage &&
  (p.elaContrary || (atLeastPct 20 p.springRestArea p.pastureArea && p.springRestGrazedBefore15Mar)) &&
  (!p.restLocationChanged || p.locationChangeAuthorised) && p.followsELADates &&
  wildlifeRule sheetOkPasture p.unitArea p.wildlifeSheets p.wildlifeNonContiguous p.wildlifeFollowsELA &&
  waterPointsRule p.unitArea p.waterPoints && p.noFencesWithoutELA && p.noTreeDensificationWithoutELA &&
  pondsRule p.pondBufferM p.pondNoTillageNoLivestock p.pondFenced

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 4 (vigor 2013-02-05). Montado: records; stocking between 0,15 and 0,5 CN/ha; no tillage except for pasture installation with prior ELA opinion; at the end at least 20 viable target trees per ha; protectors and fences maintained. -/
def compliantMontado (records : Bool) (livestock : MilliCN) (forage : CentiHa) (tillageOnlyForPastureWithELA : Bool)
    (atEnd : Bool) (viableTrees : Nat) (area : CentiHa) (protectorsMaintained : Bool) : Bool :=
  records && stockingAtLeast 150 livestock forage && stockingAtMost 500 livestock forage &&
  tillageOnlyForPastureWithELA && (!atEnd || densityAtLeast 20 viableTrees area) && protectorsMaintained

/-- Declared data for «Restrição do pastoreio e manutenção de núcleos de vegetação» (82-J n.º 5). -/
structure Restriction82J where
  keepsRecords : Bool
  tillageOnlyForHerbCoverWithELA : Bool
  noCattleInRestrictionArea : Bool
  atEnd : Bool
  viableTrees : Nat
  restrictionArea : CentiHa
  protectorsMaintained : Bool
  herbCover20cm : CentiHa
  shrubCover : CentiHa
  shrubAbove1m : CentiHa
  livestock : MilliCN
  forage : CentiHa
  initialLivestock : MilliCN
  initialForage : CentiHa
  nucleiKeptOrIncreased : Bool
  nucleiBufferM : Nat
  nucleiBufferNoLivestock : Bool
  pondBufferM : Nat
  pondNoTillageNoLivestock : Bool
  pondFenced : Bool
  corkHolmRenewed : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 5 f) (vigor 2013-02-05). Mosaic: at least 25 % herbaceous cover ≥ 20 cm; at least 50 % shrub cover, half of it above 1 m at the end. -/
def mosaicRule (area herb shrub tallShrub : CentiHa) (atEnd : Bool) : Bool :=
  atLeastPct 25 herb area && atLeastPct 50 shrub area && (!atEnd || shrub ≤ 2 * tallShrub)

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 5 g) (vigor 2013-02-05). No increase of the stocking density over the initial one (the herd is adjusted when the forage area shrinks). -/
def noStockingIncrease (livestock : MilliCN) (forage : CentiHa) (initialLivestock : MilliCN) (initialForage : CentiHa) :
    Bool :=
  livestock * initialForage ≤ initialLivestock * forage

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 5 a) a l) (vigor 2013-02-05). All the grazing-restriction commitments (density 20/ha at the end, mosaic, no stocking increase, 20 m buffers, stocking ≤ 0,5 CN/ha). -/
def compliantRestriction (r : Restriction82J) : Bool :=
  r.keepsRecords && r.tillageOnlyForHerbCoverWithELA && r.noCattleInRestrictionArea &&
  (!r.atEnd || densityAtLeast 20 r.viableTrees r.restrictionArea) && r.protectorsMaintained &&
  mosaicRule r.restrictionArea r.herbCover20cm r.shrubCover r.shrubAbove1m r.atEnd &&
  noStockingIncrease r.livestock r.forage r.initialLivestock r.initialForage &&
  r.nucleiKeptOrIncreased && 20 ≤ r.nucleiBufferM && r.nucleiBufferNoLivestock &&
  pondsRule r.pondBufferM r.pondNoTillageNoLivestock r.pondFenced && r.corkHolmRenewed &&
  stockingAtMost 500 r.livestock r.forage

/-- Source: Portaria 232-A/2008 [anexo] art. 82-J n.º 6 (vigor 2013-02-05). The commitments take effect on 1 October of the application year. -/
def effect82J (applicationYear : Nat) : Date := ⟨applicationYear, 10, 1⟩

/-- A wildlife sheet of exactly 1 ha passes the cereal-pousio rule and fails the extensive-pasture
rule. Not a finding, because art. 82-J gives each support its own rule. -/
theorem wildlife_sheet_asymmetry :
    wildlifeRule sheetOkRotation 10000 [100, 100] true true = true ∧
    wildlifeRule sheetOkPasture 10000 [100, 100] true true = false := by decide

/-- Under 82-J n.º 2 c), the cereal term only raises the ceiling: 0,7 CN/ha of forage always suffices. -/
theorem stockingRotation_of_forage (l : MilliCN) (f c : CentiHa) (h : stockingAtMost 700 l f = true) :
    stockingRotation l f c = true := by
  simp only [stockingAtMost, stockingRotation, decide_eq_true_eq] at *
  omega

/-! ## Art. 82-L: amounts of Subsecção I -/

/-- The supports of Subsecção I. -/
inductive Aid82L where
  | cerealFallow     -- «Manutenção da rotação de sequeiro cereal - pousio»
  | extensivePasture -- «Gestão de pastagem permanente extensiva»
  | montado          -- «Extensificação do pastoreio e regeneração do montado»
  | restriction      -- «Restrição do pastoreio e manutenção de núcleos de vegetação»
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 82-L n.º 1 (vigor 2010-12-11). Tier tables (cents per ha per year): 100/70/30/15 (50, 100, 250 ha); 40/25/10; 50/30/15; 65/40/15 (50, 100 ha). -/
def tiers82L : Aid82L → List Tier
  | .cerealFallow => [⟨0, some 5000, 10000⟩, ⟨5000, some 10000, 7000⟩, ⟨10000, some 25000, 3000⟩, ⟨25000, none, 1500⟩]
  | .extensivePasture => [⟨0, some 5000, 4000⟩, ⟨5000, some 10000, 2500⟩, ⟨10000, none, 1000⟩]
  | .montado => [⟨0, some 5000, 5000⟩, ⟨5000, some 10000, 3000⟩, ⟨10000, none, 1500⟩]
  | .restriction => [⟨0, some 5000, 6500⟩, ⟨5000, some 10000, 4000⟩, ⟨10000, none, 1500⟩]

/-- Source: Portaria 232-A/2008 [anexo] art. 82-L n.º 2 e n.º 3 (vigor 2010-12-11). Annual support: successive brackets applied to the whole eligible area. -/
def payment82L (a : Aid82L) (eligibleArea : CentiHa) : Scaled := amount (tiers82L a) eligibleArea

theorem payment82L_mono (s : Aid82L) {a b : CentiHa} (h : a ≤ b) : payment82L s a ≤ payment82L s b :=
  amount_mono _ h

/-! ## Art. 82-M: eligibility of Subsecção II -/

/-- Source: Portaria 232-A/2008 [anexo] art. 82-H (vigor 2013-02-05). Letters of the geographic areas of application (g split into its sub-areas i) to iii)). -/
inductive GeoArea where
  | a | b | c | d | e | f | gi | gii | giii | h | i | j
  deriving DecidableEq, Repr

/-- Alínea g) of art. 82-H as a whole. -/
def gAll : List GeoArea := [.gi, .gii, .giii]

/-- The supports of Subsecção II. -/
inductive Aid82M where
  | galerias    -- «Manutenção de galerias ripícolas»
  | renovacao   -- «Renovação de povoamentos de Quercus spp. e Castanea sativa»
  | matagais    -- «Manutenção de matagais»
  | aguias      -- «Habitat de grandes águias»
  | lince       -- «Manutenção e desenvolvimento do habitat do lince-ibérico»
  | saoMamede   -- «Biodiversidade florestal - Serra de São Mamede»
  | autoctone   -- «Manutenção e beneficiação de floresta autóctone»
  deriving DecidableEq, Repr

/-- A plot of the candidate. -/
structure Plot82M where
  areas : List GeoArea
  forest : Bool
  agroForest : Bool
  cerealOrPastureParcel : Bool  -- parcel of application of the cereal-pousio or extensive-pasture support

def Plot82M.inAny (p : Plot82M) (l : List GeoArea) : Bool := p.areas.any (fun x => l.contains x)

/-- Extra conditions of 82-M n.º 1 d) ii), e) ii)-vi), g) ii), h). -/
structure Candidate82M where
  pgfRequired : Bool
  pgfNestEvidence : Bool        -- d) ii)
  orderedHuntingOrRefuge : Bool -- e) ii)
  pgfFireComponent : Bool       -- e) iii)
  livestock : MilliCN           -- e) iv)
  forage : CentiHa
  pipIdentifiesOtherSupports : Bool -- e) v)
  pipIdentifiesHerbaceous : Bool    -- e) vi)
  notBigGameZone : Bool             -- g) ii)
  pipApprovedByELA : Bool           -- h)

/-- Source: Portaria 232-A/2008 [anexo] art. 82-M n.º 1 (vigor 2013-02-05). Eligibility of a plot and candidate for each support: surface type, geographic letters of art. 82-H, exclusions and extra conditions, and an approved PIP. -/
def eligible82M (aid : Aid82M) (p : Plot82M) (c : Candidate82M) : Bool :=
  c.pipApprovedByELA &&
  match aid with
  | .galerias => p.forest && p.inAny ([.a, .b, .c, .e, .f] ++ gAll ++ [.h, .i, .j])
  | .renovacao => p.forest && p.inAny ([.a, .c, .e, .f] ++ gAll ++ [.h, .i, .j]) &&
      !(p.cerealOrPastureParcel && p.inAny [.a, .c])
  | .matagais => p.forest && p.inAny [.e, .gi, .gii, .h, .j]
  | .aguias => (p.forest || p.agroForest) && p.inAny ([.a, .c, .e] ++ gAll ++ [.h, .j]) &&
      (!c.pgfRequired || c.pgfNestEvidence)
  | .lince => (p.forest || p.agroForest) && p.inAny [.a, .c, .e, .h, .j] && !p.cerealOrPastureParcel &&
      c.orderedHuntingOrRefuge && (!c.pgfRequired || c.pgfFireComponent) && stockingAtMost 500 c.livestock c.forage &&
      c.pipIdentifiesOtherSupports && c.pipIdentifiesHerbaceous
  | .saoMamede => p.forest && p.inAny [.gi, .gii, .i]
  | .autoctone => p.forest && p.inAny [.e, .f, .h, .j] && c.notBigGameZone

/-- Occupation data of the candidate surface (82-M n.º 2). -/
structure Surface82M where
  area : CentiHa
  galleryWidthM : Nat
  galleryLengthM : Nat
  surroundingForestArea : CentiHa
  natura2000Habitats : Bool       -- b) habitats of the Plano Sectorial
  matagalHabitat : Option Nat     -- c) 4030, 5210, 5330
  areaInNestCircle300m : CentiHa  -- d) within 300 m of a nest identified by ICNB
  forestSurface : Bool
  agroForestSurface : Bool
  inExpansionArea : Bool          -- f)
  oleaCeratoniaStands : Bool      -- g)

/-- Source: Portaria 232-A/2008 [anexo] art. 82-M n.º 2 e) (vigor 2013-02-05). Lince: at least 50 ha under common management; `agroForestCounts` selects the version "florestal ou agro-florestal" (true) or "florestal" (false), both present in the DB text. -/
def occupationLince82M (agroForestCounts : Bool) (s : Surface82M) : Bool :=
  (s.forestSurface || (agroForestCounts && s.agroForestSurface)) && 5000 ≤ s.area

/-- Source: Portaria 232-A/2008 [anexo] art. 82-M n.º 2 (vigor 2013-02-05). Minimum occupation of the surface for each support (lince with the "florestal ou agro-florestal" version). -/
def occupation82M : Aid82M → Surface82M → Bool
  | .galerias, s => 5 ≤ s.galleryWidthM && 100 ≤ s.galleryLengthM && 50 ≤ s.surroundingForestArea
  | .renovacao, s => s.natura2000Habitats && 50 < s.area
  | .matagais, s => (s.matagalHabitat == some 4030 || s.matagalHabitat == some 5210 ||
      s.matagalHabitat == some 5330) && 100 ≤ s.area
  | .aguias, s => (s.forestSurface || s.agroForestSurface) && 100 ≤ s.areaInNestCircle300m
  | .lince, s => occupationLince82M true s
  | .saoMamede, s => s.inExpansionArea && 1000 ≤ s.area
  | .autoctone, s => s.oleaCeratoniaStands && 50 < s.area

/-- Source: Portaria 232-A/2008 [anexo] art. 82-M n.º 3 (vigor 2013-02-05). A SIP plot crossing the boundary of the geographic area is wholly eligible if it has at most 3 ha. -/
def sipPlot82M (inside crossesBoundary : Bool) (plotArea : CentiHa) : Bool :=
  inside || (crossesBoundary && plotArea ≤ 300)

/-- Source: Portaria 232-A/2008 [anexo] art. 82-M n.º 4 (vigor 2013-02-05). Declare the whole unit and apply for all the eligible area held for the commitment period. -/
def whole82M (declaredAll : Bool) (appliedArea eligibleHeldArea : CentiHa) : Bool :=
  declaredAll && appliedArea == eligibleHeldArea

/-- Source: Portaria 232-A/2008 [anexo] art. 82-M n.º 5 (vigor 2013-02-05). PIP kept up to date: changes approved by the ELA and submitted with the next payment request. -/
def pip82M (hasChanges approvedByELA sentWithNextPayment : Bool) : Bool :=
  !hasChanges || (approvedByELA && sentWithNextPayment)

/-- The two DB versions of 82-M n.º 2 e) differ exactly on agro-forest (non-forest) surface. Not a
finding: the repeated alínea is a defect of the DB. -/
theorem lince_occupation_versions_differ (s : Surface82M) :
    occupationLince82M true s ≠ occupationLince82M false s ↔
      (s.forestSurface = false ∧ s.agroForestSurface = true ∧ 5000 ≤ s.area) := by
  cases hf : s.forestSurface <;> cases ha : s.agroForestSurface <;>
    simp [occupationLince82M, hf, ha]

/-! ## Art. 82-N: commitments of Subsecção II -/

/-- Source: Portaria 232-A/2008 [anexo] art. 82-N n.º 1 f) (vigor 2013-02-05). Shrub cover must be kept in woodland and thicket parcels with shrub cover > 50 %, shrubs > 1 m on > 50 % of it, and > 30 trees/ha. -/
def shrubCoverMustBeKept (coverPct tallPct treesPerHa : Nat) : Bool := 50 < coverPct && 50 < tallPct && 30 < treesPerHa

/-- Source: Portaria 232-A/2008 [anexo] art. 82-N n.º 1 e n.º 2 (vigor 2013-02-05). Common commitments a) to f) and n.º 2 (PIP with records; DL 124/2006 fire-defence duties). -/
def compliant82N_12 (eligibility waterPoints riparian unhealthyOaks bats : Bool)
    (coverPct tallPct treesPerHa : Nat) (shrubKept followsPIP respectsDL124 : Bool) : Bool :=
  eligibility && waterPoints && riparian && unhealthyOaks && bats &&
  (!shrubCoverMustBeKept coverPct tallPct treesPerHa || shrubKept) && followsPIP && respectsDL124

/-- Source: Portaria 232-A/2008 [anexo] art. 82-N n.º 3 (vigor 2013-02-05). Galerias: good state, invasives, manual localised tillage, understorey, bank recovery when required, no crops or herbicides within 10 m of the watercourse. -/
def compliant82N_3 (goodState invasives manualTillage understorey banks : Bool) (cropFreeWidthM : Nat) : Bool :=
  goodState && invasives && manualTillage && understorey && banks && 10 ≤ cropFreeWidthM

/-- Source: Portaria 232-A/2008 [anexo] art. 82-N n.º 4 (vigor 2013-02-05). Renovação: protection, at the end ≥ 20 viable target trees/ha, maintenance, pruning, shrubs, invasives, densification when natural regeneration would raise density by less than 10 %, control of grazing. -/
def compliant82N_4 (protects maintains pruning sanitary shrubs invasives grazingControl : Bool)
    (atEnd : Bool) (viableTrees : Nat) (area : CentiHa) (regenIncreasePct : Nat) (densified : Bool) : Bool :=
  protects && maintains && pruning && sanitary && shrubs && invasives && grazingControl &&
  (!atEnd || densityAtLeast 20 viableTrees area) && (10 ≤ regenIncreasePct || densified)

/-- Source: Portaria 232-A/2008 [anexo] art. 82-N n.º 5 (vigor 2013-02-05). Matagais: keep habitats, invasives, fencing, PIP fire-risk actions. -/
def compliant82N_5 (habitats invasives fenced fireRisk : Bool) : Bool := habitats && invasives && fenced && fireRisk

/-- Nesting restriction period of 82-N n.º 6 a): 1 December to 31 May. -/
def nestingPeriod (d : Date) : Bool := d.m == 12 || d.m ≤ 5

/-- Source: Portaria 232-A/2008 [anexo] art. 82-N n.º 6 a) (vigor 2013-02-05). Within the ELA radius (100 to 300 m) around a nest, disturbing activities are barred between 1 December and 31 May. -/
def disturbingActivityAllowed (radiusM distanceToNestM : Nat) (d : Date) (disturbing : Bool) : Bool :=
  !(100 ≤ radiusM && radiusM ≤ 300 && distanceToNestM ≤ radiusM && nestingPeriod d && disturbing)

/-- Source: Portaria 232-A/2008 [anexo] art. 82-N n.º 6 b) a f) (vigor 2013-02-05). Águias: cork stripping per ELA, no roads without authorisation, keep large trees, fire-risk actions, rabbit actions. -/
def compliant82N_6 (cork roads largeTrees fireRisk rabbits : Bool) : Bool := cork && roads && largeTrees && fireRisk && rabbits

/-- Source: Portaria 232-A/2008 [anexo] art. 82-N n.º 7 (vigor 2013-02-05). Lince: 20-25 % of the remaining area herbaceous, in patches ≤ 2 ha or strips ≤ 50 m; refuge in 10-15 %; rabbit actions; the other supports' commitments on their areas; ponds with 20 m buffer. -/
def compliant82N_7 (remainingArea herbaceous refuge : CentiHa) (patches : Bool) (maxPatch : CentiHa) (maxStripM : Nat)
    (rabbits otherCommitments : Bool) (pondBufferM : Nat) (pondNoUse pondFenced : Bool) : Bool :=
  atLeastPct 20 herbaceous remainingArea && 100 * herbaceous ≤ 25 * remainingArea &&
  (if patches then maxPatch ≤ 200 else maxStripM ≤ 50) &&
  atLeastPct 10 refuge remainingArea && 100 * refuge ≤ 15 * remainingArea &&
  rabbits && otherCommitments && pondsRule pondBufferM pondNoUse pondFenced

/-- Source: Portaria 232-A/2008 [anexo] art. 82-N n.º 8 b) (vigor 2013-02-05). São Mamede: zones with shrub cover > 50 %, shrubs > 1 m and > 60 Quercus/Castanea trees per ha must be kept. -/
def shrubZone82N8 (coverPct tallPct treesPerHa : Nat) : Bool := 50 < coverPct && 50 < tallPct && 60 < treesPerHa

/-- São Mamede area data (82-N n.º 8 c)-e), g)). -/
structure SaoMamede82N where
  pyrenaicaBefore : CentiHa
  pyrenaicaIncrease : CentiHa
  candidateInExpansion : CentiHa
  eucalyptusBefore : CentiHa
  eucalyptusDecrease : CentiHa
  pinasterBefore : CentiHa
  pinasterDecrease : CentiHa
  heathBefore : CentiHa
  heathIncrease : CentiHa

/-- Source: Portaria 232-A/2008 [anexo] art. 82-N n.º 8 c) d) e) g) (vigor 2013-02-05). Q. pyrenaica up by ≥ 15 % of the existing area and ≥ 0,50 ha per 10 ha candidate in its expansion area; Eucalyptus and P. pinaster down by ≥ 5 %; urzais (4020) protected for a ≥ 10 % increase. -/
def SaoMamede82N.ok (s : SaoMamede82N) : Bool :=
  atLeastPct 15 s.pyrenaicaIncrease s.pyrenaicaBefore && s.candidateInExpansion * 50 ≤ s.pyrenaicaIncrease * 1000 &&
  atLeastPct 5 s.eucalyptusDecrease s.eucalyptusBefore && atLeastPct 5 s.pinasterDecrease s.pinasterBefore &&
  atLeastPct 10 s.heathIncrease s.heathBefore

/-- Source: Portaria 232-A/2008 [anexo] art. 82-N n.º 9 d) e) (vigor 2013-02-05). Floresta autóctone: buffer ≥ 20 m without livestock around each stand; shrub cover > 25 % of more than 50 cm. -/
def compliant82N_9de (bufferM : Nat) (bufferNoLivestock : Bool) (shrubOver50cmPct : Nat) : Bool :=
  20 ≤ bufferM && bufferNoLivestock && 25 < shrubOver50cmPct

/-- Source: Portaria 232-A/2008 [anexo] art. 82-N n.º 10 (vigor 2013-02-05). Effect from 1 October of the application year. -/
def effect82N (applicationYear : Nat) : Date := ⟨applicationYear, 10, 1⟩

/-- 82-N n.º 8 b) zones are already covered by n.º 1 f). Not a finding, because the two duties are
compatible. -/
theorem shrubZone82N8_sub_1f (c t n : Nat) (h : shrubZone82N8 c t n = true) : shrubCoverMustBeKept c t n = true := by
  simp only [shrubZone82N8, shrubCoverMustBeKept, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-! ## Art. 82-O: amounts of Subsecção II -/

/-- Source: Portaria 232-A/2008 [anexo] art. 82-O n.º 1 (vigor 2013-02-05). Tier tables (cents per ha): galerias 200/100/50 (5, 25, 50 ha); renovação 85/45/15 (25, 50); matagais 45/30 (25, 50); águias 60/30 (25, 50); lince 60/30/10 (50, 200); São Mamede 80/40/15 (25, 50); autóctone 80/40 (25, 50). -/
def tiers82O : Aid82M → List Tier
  | .galerias => [⟨0, some 500, 20000⟩, ⟨500, some 2500, 10000⟩, ⟨2500, some 5000, 5000⟩]
  | .renovacao => [⟨0, some 2500, 8500⟩, ⟨2500, some 5000, 4500⟩, ⟨5000, none, 1500⟩]
  | .matagais => [⟨0, some 2500, 4500⟩, ⟨2500, some 5000, 3000⟩]
  | .aguias => [⟨0, some 2500, 6000⟩, ⟨2500, some 5000, 3000⟩]
  | .lince => [⟨0, some 5000, 6000⟩, ⟨5000, some 20000, 3000⟩, ⟨20000, none, 1000⟩]
  | .saoMamede => [⟨0, some 2500, 8000⟩, ⟨2500, some 5000, 4000⟩, ⟨5000, none, 1500⟩]
  | .autoctone => [⟨0, some 2500, 8000⟩, ⟨2500, some 5000, 4000⟩]

/-- Source: Portaria 232-A/2008 [anexo] art. 82-O n.º 2 (vigor 2013-02-05). Eligible lince area: herbaceous plus refuge area, at most 35 % of the candidate area. -/
def linceEligible82O (herbaceous refuge candidate : CentiHa) : CentiHa := min (herbaceous + refuge) (candidate * 35 / 100)

/-- Source: Portaria 232-A/2008 [anexo] art. 82-O n.º 3 e n.º 4 (vigor 2013-02-05). Supports cumulable with lince (galerias, renovação, matagais, águias) and with São Mamede (galerias, renovação). -/
def cumulable82O : Aid82M → Aid82M → Bool
  | .lince, .galerias | .lince, .renovacao | .lince, .matagais | .lince, .aguias => true
  | .saoMamede, .galerias | .saoMamede, .renovacao => true
  | _, _ => false

/-- Source: Portaria 232-A/2008 [anexo] art. 82-O n.º 5 e n.º 6 (vigor 2013-02-05). Amount of one support: successive brackets on the whole eligible area. -/
def payment82O (a : Aid82M) (eligibleArea : CentiHa) : Scaled := amount (tiers82O a) eligibleArea

/-- Galerias pays nothing above 50 ha: 4 250 € per year at most. -/
theorem galerias_plateau (a : CentiHa) (h : 5000 ≤ a) : payment82O .galerias a = 42500000 := by
  simp [payment82O, tiers82O, amount, Tier.covered]
  omega

/-- With the 82-N n.º 7 maxima (25 % + 15 %) the 35 % cap binds. Not a finding, because art. 82-O
n.º 2 sets the cap expressly. -/
theorem lince_cap_binds (cand : CentiHa) (h : 100 ≤ cand) :
    linceEligible82O (cand * 25 / 100) (cand * 15 / 100) cand = cand * 35 / 100 ∧
    cand * 35 / 100 < cand * 25 / 100 + cand * 15 / 100 := by
  simp only [linceEligible82O]
  constructor <;> omega

/-! ## Art. 84: decision -/

/-- Source: Portaria 232-A/2008 [anexo] art. 84 n.º 2 e n.º 4 (vigor 1900-01-01). Granted when eligible, ranked within the budget, and formalised by signature of the acceptance term. -/
def granted84 (eligible rankedWithinBudget signedAcceptance : Bool) : Bool :=
  eligible && rankedWithinBudget && signedAcceptance

/-- Source: Portaria 232-A/2008 [anexo] art. 84 n.º 3 (vigor 1900-01-01). The IFAP communicates the decision by 15 September of the application year. -/
def decisionInTime (applicationYear : Nat) (communicated : Date) : Bool :=
  decide (communicated ≤ (⟨applicationYear, 9, 15⟩ : Date))

/-! ## Art. 86: alteration of the application -/

/-- Source: Portaria 232-A/2008 [anexo] art. 86 n.º 1 e n.º 2 (vigor 2013-04-02). Reading A: the increase (at the annual payment request) is at most twice the candidate area and at most 20 ha. -/
def increaseOkA (candidate increase : CentiHa) : Bool := increase ≤ 2 * candidate && increase ≤ 2000

/-- Source: Portaria 232-A/2008 [anexo] art. 86 n.º 2 (vigor 2013-04-02). Reading B: the resulting area is at most twice the candidate area, and the increase at most 20 ha. -/
def increaseOkB (candidate increase : CentiHa) : Bool := candidate + increase ≤ 2 * candidate && increase ≤ 2000

theorem increase86_readings_differ :
    increaseOkA 500 800 = true ∧ increaseOkB 500 800 = false ∧
    ∀ c i, increaseOkB c i = true → increaseOkA c i = true := by
  refine ⟨by decide, by decide, ?_⟩
  intro c i h
  simp only [increaseOkA, increaseOkB, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-- Source: Portaria 232-A/2008 [anexo] art. 86 n.º 3 (vigor 2013-04-02). Alteration without repayment for the listed events, within 10 business days after the occurrence (start day excluded). -/
def alteration86_3 (C : Law.Prazos.Cal) (listedEvent : Bool) (occurrence request : Date) : Bool :=
  listedEvent && decide (request.toDays ≤ Law.Prazos.addC C.biz occurrence.toDays 10)

/-- Repayment regime after an area reduction at the payment request. -/
inductive Repay86 where
  | none | proportional | full
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 86 n.º 4, n.º 6 e n.º 7 (vigor 2013-04-02). Reduction → proportional repayment (n.º 4), except cessions under art. 44 n.º 1 Reg. 1974/2006 → full (n.º 6), unless the reduction is ≤ 10 %, the cessionary takes over, or art. 44 n.º 2 b) applies (n.º 7). -/
def repayment86 (before after : CentiHa) (cession takenOver art44_2b : Bool) : Repay86 :=
  let small := 10 * (before - after) ≤ before
  if cession && !(small || takenOver || art44_2b) then .full
  else if after < before then .proportional else .none

/-- Source: Portaria 232-A/2008 [anexo] art. 86 n.º 5 (vigor 2013-04-02). Entitlement on one earlier annuity: the paid amount times the quotient of the area determined now and that year's area (rounded down). -/
def entitled86 (paid : Nat) (areaThatYear areaNow : CentiHa) : Nat :=
  if areaThatYear = 0 then paid else paid * areaNow / areaThatYear

/-- Source: Portaria 232-A/2008 [anexo] art. 86 n.º 5 (vigor 2013-04-02). Amount to return: the difference between what was paid and the entitlement, over all earlier annuities `(paid, area)`. -/
def repay86 (annuities : List (Nat × CentiHa)) (areaNow : CentiHa) : Nat :=
  (annuities.map fun p => p.1 - entitled86 p.1 p.2 areaNow).foldr (· + ·) 0

theorem repay86_le_paid (annuities : List (Nat × CentiHa)) (areaNow : CentiHa) :
    repay86 annuities areaNow ≤ (annuities.map (·.1)).foldr (· + ·) 0 := by
  induction annuities with
  | nil => simp [repay86]
  | cons p ps ih => simp only [repay86, List.map, List.foldr] at *; omega

theorem repay86_unchanged (annuities : List (Nat × CentiHa)) (a : CentiHa)
    (h : ∀ p ∈ annuities, p.2 = a) : repay86 annuities a = 0 := by
  induction annuities with
  | nil => rfl
  | cons p ps ih =>
    simp only [repay86, List.map, List.foldr] at *
    have hp := h p (List.mem_cons_self ..)
    have ih' := ih (fun q hq => h q (List.mem_cons_of_mem _ hq))
    have : entitled86 p.1 p.2 a = p.1 := by
      unfold entitled86
      split
      · rfl
      · rw [hp]; exact Nat.mul_div_cancel _ (by omega)
    omega

/-- Finding (depends on the reading): if n.º 7 only removes n.º 6, a cession taken over by the
cessionary with a large reduction falls back to the proportional repayment of n.º 4. If n.º 7
exempts from any repayment, the defect disappears. -/
theorem cession_takenOver_proportional : repayment86 1000 500 true true false = .proportional ∧
    repayment86 1000 500 true false false = .full := by decide

/-! ## Art. 87: extinction of commitments -/

/-- Source: Portaria 232-A/2008 [anexo] art. 87 n.º 1 (vigor 2010-12-11). Consolidation of the unit extinguishes the commitments without repayment when an alteration under art. 86 n.º 3 a) is not possible. -/
def extinguished87_1 (consolidation alterationPossible : Bool) : Bool := consolidation && !alterationPossible

/-- Source: Portaria 232-A/2008 [anexo] art. 87 n.º 2 (vigor 2010-12-11). On a change of mandatory rules the beneficiary may refuse the adaptation; repayment is not due for the period complied with. -/
def ceases87_2 (rulesChanged refusesAdaptation : Bool) : Bool := rulesChanged && refusesAdaptation

/-- Force-majeure cases of 87 n.º 3. -/
inductive ForceMajeure where
  | death
  | incapacity (start finish : Date)
  | familyMember (start finish : Date) (died familyHolding significantWork : Bool)
  | expropriation (importantPart unforeseeable : Bool)
  | catastrophe (significantPart : Bool)
  | livestockBuildings (notImputable : Bool)
  | epizooty (notNegligence : Bool)
  | other (recognised : Bool)   -- "nomeadamente": the list is not closed

/-- More than three months between `s` and `e`. -/
def moreThan3Months (s e : Date) : Bool := decide ((Law.Prazos.addMonths s 3) < e)

/-- Source: Portaria 232-A/2008 [anexo] art. 87 n.º 3 (vigor 2010-12-11). Force majeure releasing from the commitments without repayment. -/
def releases87 : ForceMajeure → Bool
  | .death => true
  | .incapacity s e => moreThan3Months s e
  | .familyMember s e died fam work => fam && work && (died || moreThan3Months s e)
  | .expropriation imp unf => imp && unf
  | .catastrophe sig => sig
  | .livestockBuildings ni => ni
  | .epizooty nn => nn
  | .other r => r

/-- Source: Portaria 232-A/2008 [anexo] art. 87 n.º 4 (vigor 2010-12-11). Written communication to IFAP within 10 business days of the occurrence, or later if justified and accepted. -/
def communicated87 (C : Law.Prazos.Cal) (occurrence communicated : Date) (written justifiedAndAccepted : Bool) : Bool :=
  written && (decide (communicated.toDays ≤ Law.Prazos.addC C.biz occurrence.toDays 10) || justifiedAndAccepted)

/-- Source: Portaria 232-A/2008 [anexo] art. 87 n.º 5 (vigor 2010-12-11). Full payment of the year of the event is kept if a payment request was submitted. -/
def keepsYearPayment87 (forceMajeure paymentRequested : Bool) : Bool := forceMajeure && paymentRequested

/-! ## Art. 88: extension -/

/-- Source: Portaria 232-A/2008 [anexo] art. 88 n.º 1 (vigor 2014-01-30). 2007 applicants may opt, at the fifth payment request, for one more year. -/
def extension88_1 (applicationYear paymentRequestNo : Nat) (opts : Bool) : Bool :=
  applicationYear == 2007 && paymentRequestNo == 5 && opts

/-- Source: Portaria 232-A/2008 [anexo] art. 88 n.º 2 e n.º 3 (vigor 2014-01-30). In the 2014 single application: commitments ended on 30 September 2013 and kept since 1 October 2013; subject to the PRODER manager's decision. -/
def extension88_2 (requestYear : Nat) (ended : Date) (keptSince : Option Date) (managerAgrees : Bool) : Bool :=
  requestYear == 2014 && ended == ⟨2013, 9, 30⟩ &&
  (match keptSince with | some d => decide (d ≤ (⟨2013, 10, 1⟩ : Date)) | none => false) && managerAgrees

/-! ## Art. 91: accumulation -/

/-- Source: Portaria 232-A/2008 [anexo] art. 91 n.º 3 (vigor 2013-02-05). Supports of this Regulation on the same parcel (cumulable per anexo VI): the sum. -/
def total91_3 (amounts : List Nat) : Nat := amounts.foldr (· + ·) 0

/-- Source: Portaria 232-A/2008 [anexo] art. 91 n.º 4 e n.º 5 (vigor 2013-02-05). With the actions of anexo VII: 80 % of the sum, but at least the largest single support; the full sum for ITI Douro Vinhateiro and action 2.2.2 (hundredths of the amount unit). -/
def total91_4 (exempt : Bool) (amounts : List Nat) : Nat :=
  if exempt then 100 * total91_3 amounts
  else max (80 * total91_3 amounts) (100 * amounts.foldr max 0)

/-- Land use for the annual ceilings of art. 91 n.º 6. -/
inductive LandUse91 where
  | permanentCrops | temporaryCrops | pastureOrForest
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 91 n.º 6 (vigor 2013-02-05). Annual ceilings of accumulations, cents per ha: 900 €, 600 €, 450 €. -/
def ceiling91 : LandUse91 → Nat
  | .permanentCrops => 90000
  | .temporaryCrops => 60000
  | .pastureOrForest => 45000

/-- Source: Portaria 232-A/2008 [anexo] art. 91 n.º 7 (vigor 2013-02-05). Supports of this Regulation on one forest parcel: at most 200 € per ha per year (amount in hundredths of a cent for `area` centiha). -/
def forestCap91 (total : Scaled) (area : CentiHa) : Scaled := min total (20000 * area)

theorem total91_4_ge_each (amounts : List Nat) (x : Nat) (hx : x ∈ amounts) (e : Bool) :
    100 * x ≤ total91_4 e amounts := by
  have hmax : ∀ l : List Nat, x ∈ l → x ≤ l.foldr max 0 := by
    intro l hl
    induction l with
    | nil => cases hl
    | cons y ys ih =>
      simp only [List.foldr]
      cases hl with
      | head => exact Nat.le_max_left _ _
      | tail _ h => exact Nat.le_trans (ih h) (Nat.le_max_right _ _)
  have hsum : ∀ l : List Nat, x ∈ l → x ≤ total91_3 l := by
    intro l hl
    induction l with
    | nil => cases hl
    | cons y ys ih =>
      simp only [total91_3, List.foldr] at *
      cases hl with
      | head => omega
      | tail _ h => have := ih h; omega
  unfold total91_4
  cases e
  · have := hmax amounts hx
    simp only [Bool.false_eq_true, ↓reduceIte]
    exact Nat.le_trans (Nat.mul_le_mul_left 100 this) (Nat.le_max_right _ _)
  · have := hsum amounts hx
    simp only [↓reduceIte]
    exact Nat.mul_le_mul_left 100 this

/-- 82-O n.º 3 a) cumulation of lince with galerias adds nothing on a forest parcel of up to 5 ha:
the galerias first bracket already reaches the 200 €/ha of art. 91 n.º 7. Not a finding, because
that number is an express limit on the sum of the supports. -/
theorem lince_galerias_cumulation_absorbed (a : CentiHa) (h : a ≤ 500) :
    forestCap91 (payment82O .galerias a + payment82O .lince a) a = payment82O .galerias a := by
  simp only [forestCap91, payment82O, tiers82O, amount, Tier.covered, Option.getD]
  have h1 : min a 500 = a := Nat.min_eq_left h
  have h2 : min a 2500 = a := Nat.min_eq_left (by omega)
  have h3 : min a 5000 = a := Nat.min_eq_left (by omega)
  have h4 : min a 20000 = a := Nat.min_eq_left (by omega)
  rw [h1, h2, h3, h4]
  have h5 : a - 500 = 0 := by omega
  have h6 : a - 2500 = 0 := by omega
  have h7 : a - 5000 = 0 := by omega
  have h8 : a - 20000 = 0 := by omega
  rw [h5, h6, h7, Nat.min_self, h8, Nat.sub_zero]
  simp only [Nat.zero_mul, Nat.add_zero]
  rw [Nat.min_eq_right (by omega)]
  omega

/-! ## Art. 93: ELA -/

/-- Entities represented in an ELA. -/
inductive ElaMember where
  | drap | afn | icnb | producerOrganisations | onga
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 93 n.º 1 (vigor 2010-12-11). Composition of each ELA; the DRAP presides. -/
def elaMembers : List ElaMember := [.drap, .afn, .icnb, .producerOrganisations, .onga]

/-- Source: Portaria 232-A/2008 [anexo] art. 93 n.º 1 a) (vigor 2010-12-11). The DRAP presides. -/
def elaChair : ElaMember := .drap

/-- Source: Portaria 232-A/2008 [anexo] art. 93 n.º 2 (vigor 2010-12-11). Representatives designated within five days of the entry into force (DRAP, AFN, ICNB by their heads; the others by the PRODER manager on proposal of the DRAP and CPADA). -/
def designatedByHeads (m : ElaMember) : Bool := m == .drap || m == .afn || m == .icnb

/-- Source: Portaria 232-A/2008 [anexo] art. 93 n.º 2 (vigor 2010-12-11). Designation deadline: five (continuous) days after the entry into force. -/
def designationInTime (entryIntoForce designation : Date) : Bool :=
  decide (designation.toDays ≤ entryIntoForce.toDays + 5)

/-! ## Art. 94: transitional rules -/

/-- Source: Portaria 232-A/2008 [anexo] art. 94 n.º 1 a) b) c) (vigor 2010-12-11). For 2007 and 2008 applications, the PIP, PGP and specific management plan are submitted by 1 September 2008. -/
def transitionalPlanInTime (applicationYear : Nat) (submitted : Date) : Bool :=
  !(applicationYear == 2007 || applicationYear == 2008) || decide (submitted ≤ (⟨2008, 9, 1⟩ : Date))

/-- Source: Portaria 232-A/2008 [anexo] art. 94 n.º 2 (vigor 2010-12-11). 2007-2010 applicants may withdraw within 10 business days from the publication of the Regulation. -/
def withdrawal94 (C : Law.Prazos.Cal) (applicationYear : Nat) (publication withdrawal : Date) : Bool :=
  2007 ≤ applicationYear && applicationYear ≤ 2010 &&
  decide (withdrawal.toDays ≤ Law.Prazos.addC C.biz publication.toDays 10)

end Law.Acts.Portaria_232_A_2008.P033
