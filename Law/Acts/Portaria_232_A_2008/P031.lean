import Law.Common

/-!
# Portaria 232-A/2008, Regulamento anexo, Capítulo I (arts. 3-4) and Capítulo II, Secção I (arts. 9-11, Douro
# terraces) and Secção II (arts. 13-24, Peneda-Gerês)

## Articles formalized
3 (the definitions that carry a number: «infestante arbustiva», «área de protecção aos ninhos de águia-de-bonelli»,
«área de refúgio do lince-ibérico»), 4 (five-year commitment period), 9, 13, 16, 19, 22 (eligibility),
10, 14, 17, 20, 23 (commitments), 11, 15, 18, 21, 24 (amounts).

## Modelling choices and readings
* Areas are `Nat` hundredths of a hectare (0,10 ha = 10, 3 ha = 300). Livestock is milli-CN (2,000 CN = 2000,
  22,5 CN = 22500). Lengths are metres. Rates are cents per hectare; a total is cents/ha times centiha, i.e. units
  of 10⁻² cent (1 € = 10 000). The statute never says how to round, so nothing is rounded, except the 20 % bonus of
  art. 21 (floor to 10⁻² cent).
* Bracket tables (arts. 15, 18, 21, 24, n.º 3 / n.º 5 "aplicação sucessiva dos respectivos escalões") are marginal
  (`tierTotal`), as in the sibling modules P002/P003/P005. A table with a bounded last bracket ("até 10 ha", "até
  50 ha") pays nothing above it: the reading of "sujeita aos limites máximos" (n.º 2 of arts. 15, 18, 24).
  Art. 15 n.º 1 b) (socalcos, 240 €) is a single open bracket.
* Art. 11 (Douro terraces): the per-hectare amount is (CM/AC) × 1,25 €, capped at 450 €/ha (matos mediterrânicos)
  or 900 €/ha (other occupations). Times AC this gives the annual total min(1,25 € × CM, cap × AC), computed exactly
  as `min (12500 * CM) (capCents * AC)` (`support11`). A holding with both kinds is read as one block per kind,
  each with its own walls and cap (`support11Total`). The DB text runs "(euro) 1,252 - Para efeitos": the trailing
  "2" is the number of n.º 2 glued on (DB artefact), the coefficient is 1,25 €.
* Art. 4 with the "1 de Outubro do ano do pedido de apoio" clauses (arts. 10 n.º 3, 14 n.º 5, 17 n.º 9, 20 n.º 3,
  23 n.º 4): the commitment runs from 1 October of the application year to the day before 1 October five years
  later (`inCommitment`).
* Art. 10 n.º 2 c): the three years to rebuild damaged walls run from the commitment start and end on the same
  calendar day three years later (inclusive).
* "Entre 31 de Outubro e 31 de Março" (art. 10 n.º 2 e) ii), f)) and "entre 15 de Novembro e 15 de Fevereiro"
  (art. 14 n.º 2 a)) are windows across the new year, both ends included (`inWindow`).
* "Caso exista" (art. 13 n.º 1 e), f)) is read as in P002: if a qualifying area exists one is applied for
  (`appliesIfExists`); n.º 2 adds that all of it be applied for (`appliesToAll`).
* Art. 13 n.º 1 b): stocking of grazing animals ≤ 2,000 CN/ha of forage surface, i.e. grazing milli-CN ≤ 20 ×
  forage centiha. n.º 1 c): bovine + equine milli-CN ≤ 8,22 CN/ha × non-baldio forage area, i.e. 10 × CN ≤ 822 × area.
  n.º 1 d): equines ≤ 20 % of the herd when the herd exceeds 3,000 CN.
* Art. 19 n.º 2: when less than 80 % of the forage area lies inside the area of application only the part inside is
  eligible (as P003 reads art. 49 n.º 2); the text only states the ≥ 80 % case.
* Art. 20 n.º 1 g): total stocking between 0,1 and 0,7 CN/ha (inclusive) is `area ≤ milliCN ≤ 7 × area`.
* Art. 21 n.º 3-4: bonus area = CN in pastoreio de percurso / 0,3 CN per ha, at least the area in percurso, at most
  the candidate area; bonus = 20 % of the bracket amount for that area (as P003 reads art. 51).
* Art. 17 n.º 4 a) / art. 23 n.º 3 b) i): cleared area ≥ 20 % of the candidate area or ≥ the ELA limit when one is
  fixed; "um quarto dessa área" = a quarter of the cleared area (P002 reading).
* Judgment duties (ELA indications, good practice, "bom estado", "proteger", "promover") are `Bool` inputs.
  Revoked paragraphs are omitted. The reference to art. 5 (common cross-compliance) is not encoded.

## Findings
None claimed.

Notes (not findings):
* `baldio_only_forage_excludes_cattle`: art. 13 n.º 1 c) excludes baldio areas from the 8,22 factor,
  so a holding whose forage is all baldio may keep no bovines or equines at all. This is not a
  finding: the exclusion is an express condition of the support («não se contabilizando para este
  fim as áreas de baldio»).
* `cattle_cap_redundant_without_baldio`: without baldio and with all bovines/equines grazing, n.º 1
  c) follows from n.º 1 b). This is not a finding: the two limits are met together, and that of n.º
  1 c) has effect when there is baldio or when some bovines or equines do not graze.
* `socalcos13_access_vacuous`: art. 13 n.º 3 gives access to «Manutenção de socalcos» on a) and e)
  only, and e) asks for nothing without terraces. This is not a finding: e) only applies «caso
  exista» such an area, and art. 15 n.º 1 pays «por hectare», so without terraces nothing is paid.
* `irrigated_dominates_dry`: art. 15 n.º 1 d) pays at least c) for every area. This is not a
  finding: c) and d) set an amount per hectare for each situation, dry and irrigated.
* `occupation16_implies_occupation22_strict_at_diversity`: art. 16 n.º 2 a), c) require ELA
  confirmation of the surface, and the same supports in art. 22 n.º 2 a), c) do not. This is not a
  finding: art. 22 n.º 1 c) already requires a management plan of the baldio «aprovado pela
  assembleia de compartes e pela ELA», so the difference in wording has no effect.
* `relic18_capped`, `eco15_capped`: the maciços support stops at 50 ha (4 250 €), the
  ecological-structure support at 10 ha (1 040 €). This is not a finding: they are express limits of
  a support, because arts. 15 n.º 2 and 18 n.º 2 grant it for the eligible area «sujeita aos limites
  máximos previstos no número anterior».

## Left out
Pure definitions without a number in art. 3 (and «bosquete» "geralmente ... inferior a 0,50 ha", which is only
indicative); art. 5 duties; the content of PIP/PGP/PGF and ELA manuals; the geographic areas of arts. 8 and 12.
-/

namespace Law.Acts.Portaria_232_A_2008.P031

open Law

/-! ## Brackets -/

/-- A payment bracket: upper limit of the cumulative area (`none` = open) and the rate in cents per ha. -/
abbrev Tier := Option Nat × Nat

def topOf (a : Nat) : Option Nat → Nat
  | none => a
  | some u => min a u

def nextPrev (prev : Nat) : Option Nat → Nat
  | none => prev
  | some u => u

/-- Successive application of brackets starting above cumulative area `prev`. -/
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

/-! ## Art. 3: definitions with a number -/

/-- Source: Portaria 232-A/2008 [anexo] art. 3 p) (vigor 2013-02-05). «Infestante arbustiva»: a spontaneous shrub species taller than 50 cm. -/
def isShrubWeed (spontaneousShrub : Bool) (heightCm : Nat) : Bool := spontaneousShrub && 50 < heightCm

/-- Source: Portaria 232-A/2008 [anexo] art. 3 ae) (vigor 2013-02-05). Bonelli's eagle nest protection area: radius between 100 m and 300 m around the nest. -/
def eagleRadiusOk (radiusM : Nat) : Bool := 100 ≤ radiusM && radiusM ≤ 300

/-- Source: Portaria 232-A/2008 [anexo] art. 3 af) (vigor 2013-02-05). Lynx refuge area: shrub cover over 50 % of the area, shrubs over 1 m high on over 50 % of that cover, and at least 30 trees/ha (all cumulative). Areas in centiha; `tallShrubArea` is the shrub cover higher than 1 m. -/
def isLynxRefuge (area shrubArea tallShrubArea treesPerHa : Nat) : Bool :=
  area < 2 * shrubArea && shrubArea < 2 * tallShrubArea && 30 ≤ treesPerHa

/-! ## Art. 4 and the effect clauses: commitment period -/

/-- Source: Portaria 232-A/2008 [anexo] art. 4 (vigor 1900-01-01). Length of the agri- or silvo-environmental commitment, in years. -/
def commitmentYears : Nat := 5

/-- First day on which the commitments bind: 1 October of the application year. -/
def commitmentStart (applicationYear : Nat) : Date := ⟨applicationYear, 10, 1⟩

/-- Source: Portaria 232-A/2008 [anexo] art. 4 (vigor 1900-01-01). A date is inside the five-year commitment that starts on 1 October of the application year. -/
def inCommitment (applicationYear : Nat) (d : Date) : Bool :=
  commitmentStart applicationYear ≤ d && d < commitmentStart (applicationYear + commitmentYears)

/-- Source: Portaria 232-A/2008 [anexo] art. 10 n.º 3 (vigor 2010-12-11). The terrace commitments bind from 1 October of the application year. -/
def art10n3 (applicationYear : Nat) (d : Date) : Bool := commitmentStart applicationYear ≤ d

/-- Source: Portaria 232-A/2008 [anexo] art. 14 n.º 5 (vigor 2010-12-11). The commitments bind from 1 October of the application year. -/
def art14n5 (applicationYear : Nat) (d : Date) : Bool := commitmentStart applicationYear ≤ d

/-- Source: Portaria 232-A/2008 [anexo] art. 17 n.º 9 (vigor 2010-12-11). The commitments bind from 1 October of the application year. -/
def art17n9 (applicationYear : Nat) (d : Date) : Bool := commitmentStart applicationYear ≤ d

/-- Source: Portaria 232-A/2008 [anexo] art. 20 n.º 3 (vigor 2010-12-11). The commitments bind from 1 October of the application year. -/
def art20n3 (applicationYear : Nat) (d : Date) : Bool := commitmentStart applicationYear ≤ d

/-- Source: Portaria 232-A/2008 [anexo] art. 23 n.º 4 (vigor 2010-12-11). The commitments bind from 1 October of the application year. -/
def art23n4 (applicationYear : Nat) (d : Date) : Bool := commitmentStart applicationYear ≤ d

/-- The last day of a 2008 commitment is 30 September 2013; 1 October 2013 is outside. -/
theorem commitment_2008_ends :
    inCommitment 2008 ⟨2013, 9, 30⟩ = true ∧ inCommitment 2008 ⟨2013, 10, 1⟩ = false ∧
    inCommitment 2008 ⟨2008, 9, 30⟩ = false := by decide

/-- Month-day key of a date (ignores the year). -/
def md (d : Date) : Nat := d.m * 100 + d.d

/-- A window across the new year, both ends included: from month-day `s` to month-day `e` of the next year. -/
def inWindow (s e : Nat) (d : Date) : Bool := s ≤ md d || md d ≤ e

/-! ## Secção I: Douro terraces (arts. 9-11) -/

/-- Occupations of art. 9 n.º 1 a)-e). -/
inductive TerraceUse where
  | vineyard   -- a) vinha tradicional ou pré-filoxérica
  | almondOlive -- b) amendoeiras ou oliveiras de sequeiro
  | citrus     -- c) citrinos
  | matos      -- d) matos mediterrânicos («mortórios»)
  | cherry     -- e) pomares de cerejeiras
  | other
  deriving DecidableEq, Repr

/-- A parcel for the location and declaration rules. -/
structure GeoParcel where
  area : Nat
  inside : Bool                 -- wholly inside the geographic area of application
  crosses : Bool                -- SIP parcel intercepted by the boundary of that area
  declared : Bool
  candidated : Bool
  titledForCommitment : Bool    -- title secured for the commitment period
  eligible : Bool               -- meets the eligibility rule of the support
  deriving Repr

/-- Boundary rule shared by arts. 9 n.º 2, 13 n.º 5 and 16 n.º 3: inside, or crossing with at most 3 ha. -/
def locatedOk (p : GeoParcel) : Bool := p.inside || (p.crosses && p.area ≤ 300)

/-- Source: Portaria 232-A/2008 [anexo] art. 9 n.º 2 (vigor 2010-12-11). A SIP parcel crossing the boundary of the Douro area is wholly eligible if at most 3 ha. -/
def art9n2 (p : GeoParcel) : Bool := locatedOk p

/-- A Douro parcel. -/
structure TerraceParcel extends GeoParcel where
  terracedStoneWalls : Bool     -- armada em socalcos suportados por muros de pedra posta
  use : TerraceUse

/-- Qualifying terrace parcel (art. 9 n.º 1). -/
def TerraceParcel.qualifies (p : TerraceParcel) : Bool :=
  art9n2 p.toGeoParcel && p.terracedStoneWalls && p.use != .other

/-- Source: Portaria 232-A/2008 [anexo] art. 9 n.º 1 (vigor 2010-12-11). At least 0,10 ha of terraced parcels with stone walls in the Douro area under one of the listed occupations. -/
def art9n1 (ps : List TerraceParcel) : Bool :=
  10 ≤ ((ps.filter (·.qualifies)).map (·.area)).sum

/-- Source: Portaria 232-A/2008 [anexo] art. 9 n.º 4 (vigor 2010-12-11). Declare all agricultural and agro-forestry surface and apply for all eligible area whose title is secured for the commitment. -/
def art9n4 (ps : List GeoParcel) : Bool :=
  ps.all (·.declared) && ps.all (fun p => !(p.eligible && p.titledForCommitment) || p.candidated)

/-- Common duties of art. 10 n.º 1 (terraces; no shrub-weed duty). -/
structure Duties10 where
  keepsEligibility : Bool
  keepsLandscapeElementsWithoutHerbicide : Bool
  keepsWaterPointsAccessible : Bool
  keepsRiparianVegetation : Bool
  usesOnlyAdvisedProducts : Bool
  listedPestOutbreak : Bool
  otherProductsPerOfficialInstructions : Bool
  noBurning : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 10 n.º 1 (vigor 2010-12-11). Duties on the whole holding: a)-f); other plant-protection products only on a listed EU pest outbreak and per official instructions. -/
def art10n1 (c : Duties10) : Bool :=
  c.keepsEligibility && c.keepsLandscapeElementsWithoutHerbicide && c.keepsWaterPointsAccessible &&
  c.keepsRiparianVegetation &&
  (c.usesOnlyAdvisedProducts || (c.listedPestOutbreak && c.otherProductsPerOfficialInstructions)) && c.noBurning

/-- A tillage operation on a supported terrace parcel. -/
structure Tillage where
  date : Date
  inverting : Bool              -- com reviramento do solo
  ploughDiscOrRotary : Bool     -- charrua, grade de discos ou alfaias rotativas
  interRow : Bool               -- na entrelinha (vinha)

/-- No-tillage window of art. 10 n.º 2 e) ii) and f): 31 October to 31 March. -/
def winterNoTill (d : Date) : Bool := inWindow 1031 331 d

/-- Is a tillage operation allowed on a parcel with this occupation (art. 10 n.º 2 e), f), g))? -/
def tillageAllowed10 (use : TerraceUse) (t : Tillage) : Bool :=
  match use with
  | .almondOlive => !(t.inverting && t.ploughDiscOrRotary) && (t.inverting || !winterNoTill t.date)
  | .vineyard => !(t.interRow && winterNoTill t.date)
  | .matos => false
  | _ => true

/-- A supported terrace parcel during one year. -/
structure TerraceYear where
  use : TerraceUse
  goodProductionPerELAManual : Bool       -- a)
  wallsAndStairsGood : Bool               -- b)
  damagedWallsRecoveredOn : Option Date   -- c) (`none` = not yet; irrelevant if no damaged walls)
  hasDamagedWalls : Bool
  keepsOliveAlmondCitrus : Bool           -- d)
  tillages : List Tillage                 -- e), f), g)
  mattosCompartmentAccess : Bool          -- h)
  exoticWoodyRemovedPerELA : Bool         -- i)
  weedControl : Bool                      -- j)

/-- Deadline to rebuild damaged walls: three years from the commitment start (same calendar day). -/
def wallDeadline (start : Date) : Date := ⟨start.y + 3, start.m, start.d⟩

/-- Source: Portaria 232-A/2008 [anexo] art. 10 n.º 2 (vigor 2010-12-11). Duties on the supported area: crops in good state, walls kept, damaged walls rebuilt within three years of the commitment start, trees kept, tillage bans (olive/almond: no inverting with plough, discs or rotary tools, no tillage 31 Oct-31 Mar; vineyard: no inter-row tillage 31 Oct-31 Mar; matos: none), matos duties. `today` is the date of control. -/
def art10n2 (start today : Date) (y : TerraceYear) : Bool :=
  y.goodProductionPerELAManual && y.wallsAndStairsGood &&
  (!y.hasDamagedWalls ||
    match y.damagedWallsRecoveredOn with
    | some d => d ≤ wallDeadline start
    | none => today ≤ wallDeadline start) &&
  (!(y.use == .almondOlive || y.use == .citrus) || y.keepsOliveAlmondCitrus) &&
  y.tillages.all (tillageAllowed10 y.use) &&
  (y.use != .matos || (y.mattosCompartmentAccess && y.exoticWoodyRemovedPerELA && y.weedControl))

/-- Non-inverting tillage between olive trees: allowed on 1 April, banned on 31 March and on 31 October. -/
theorem olive_tillage_window :
    tillageAllowed10 .almondOlive ⟨⟨2026, 4, 1⟩, false, false, false⟩ = true ∧
    tillageAllowed10 .almondOlive ⟨⟨2026, 3, 31⟩, false, false, false⟩ = false ∧
    tillageAllowed10 .almondOlive ⟨⟨2026, 10, 31⟩, false, false, false⟩ = false := by decide

/-- Source: Portaria 232-A/2008 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Ceiling in cents per ha: 450 € for matos mediterrânicos, 900 € otherwise. -/
def cap11 (matos : Bool) : Nat := if matos then 45000 else 90000

/-- Source: Portaria 232-A/2008 [anexo] art. 11 n.º 1, 2, 3 (vigor 1900-01-01). Annual terrace support (10⁻² cent): (CM/AC) × 1,25 € per ha, times AC, capped per ha; = min(12 500 × CM, cap × AC) with CM metres of wall in good state or to be rebuilt, AC candidate centiha. -/
def support11 (matos : Bool) (wallM areaCentiHa : Nat) : Nat :=
  min (12500 * wallM) (cap11 matos * areaCentiHa)

/-- A block of the terrace application (one per cap class). -/
structure Block11 where
  matos : Bool
  wallM : Nat
  area : Nat

/-- Source: Portaria 232-A/2008 [anexo] art. 11 n.º 1, 3 (vigor 1900-01-01). Total over blocks of different cap class. -/
def support11Total (bs : List Block11) : Nat := (bs.map fun b => support11 b.matos b.wallM b.area).sum

/-- The cap binds from 720 m of wall per ha (360 m for matos): below it each metre is worth 1,25 €. -/
theorem support11_cap_threshold (w a : Nat) :
    (support11 false w a = 12500 * w ↔ 100 * w ≤ 720 * a) ∧
    (support11 true w a = 12500 * w ↔ 100 * w ≤ 360 * a) := by
  simp only [support11, cap11, Bool.false_eq_true, if_true, if_false]
  constructor <;> constructor <;> intro h <;> omega

/-- More wall never lowers the support. -/
theorem support11_mono_wall (m : Bool) (a : Nat) {w w' : Nat} (h : w ≤ w') :
    support11 m w a ≤ support11 m w' a := by
  simp only [support11]; omega

/-! ## Secção II, Subsecção I: agricultural supports in Peneda-Gerês (arts. 13-15) -/

/-- A terrace area or a high-natural-value pasture area (al. e), f)). -/
structure SpecialArea where
  area : Nat
  qualifiesBase : Bool          -- socalcos in an ELA zone / pastagem permanente de alto valor natural
  candidated : Bool

/-- "Candidatem, caso exista": if some qualifying area exists, one is applied for. -/
def appliesIfExists {α : Type} (qual cand : α → Bool) (xs : List α) : Bool :=
  !(xs.any qual) || xs.any (fun x => qual x && cand x)

/-- Every qualifying area is applied for. -/
def appliesToAll {α : Type} (qual cand : α → Bool) (xs : List α) : Bool :=
  xs.all (fun x => !qual x || cand x)

def terraceQual (s : SpecialArea) : Bool := s.qualifiesBase
def pastureQual (s : SpecialArea) : Bool := s.qualifiesBase && 10 ≤ s.area

/-- An agricultural parcel of the Peneda-Gerês holding. -/
structure AgriParcel extends GeoParcel where
  forageUnwoodedOnly : Bool     -- exclusively non-wooded agro-forestry space with forage use

/-- Applicant data for art. 13. Livestock in milli-CN, areas in centiha. -/
structure Applicant13 where
  parcels : List AgriParcel
  forageArea : Nat
  forageAreaNonBaldio : Nat
  grazingMilliCN : Nat
  bovineEquineMilliCN : Nat
  equineMilliCN : Nat
  totalMilliCN : Nat
  terraces : List SpecialArea
  pastures : List SpecialArea

/-- Source: Portaria 232-A/2008 [anexo] art. 13 n.º 5 (vigor 2010-12-11). Boundary-crossing SIP parcels are wholly eligible up to 3 ha. -/
def art13n5 (p : GeoParcel) : Bool := locatedOk p

/-- Source: Portaria 232-A/2008 [anexo] art. 13 n.º 1 a) (vigor 2010-12-11). Farms a surface in the area that is not exclusively non-wooded forage space. -/
def cond13a (ap : Applicant13) : Bool := ap.parcels.any fun p => art13n5 p.toGeoParcel && !p.forageUnwoodedOnly

/-- Source: Portaria 232-A/2008 [anexo] art. 13 n.º 1 b) (vigor 2010-12-11). Grazing stocking at most 2,000 CN/ha of forage surface. -/
def cond13b (ap : Applicant13) : Bool := ap.grazingMilliCN ≤ 20 * ap.forageArea

/-- Source: Portaria 232-A/2008 [anexo] art. 13 n.º 1 c) (vigor 2010-12-11). Bovines and equines at most 8,22 CN per ha of forage surface, baldio not counted. -/
def cond13c (ap : Applicant13) : Bool := 10 * ap.bovineEquineMilliCN ≤ 822 * ap.forageAreaNonBaldio

/-- Source: Portaria 232-A/2008 [anexo] art. 13 n.º 1 d) (vigor 2010-12-11). Equines at most 20 % of the herd when the herd exceeds 3,000 CN. -/
def cond13d (ap : Applicant13) : Bool := ap.totalMilliCN ≤ 3000 || 5 * ap.equineMilliCN ≤ ap.totalMilliCN

/-- Source: Portaria 232-A/2008 [anexo] art. 13 n.º 1 e) (vigor 2010-12-11). Applies, if it exists, for the terrace area in ELA zones. -/
def cond13e (ap : Applicant13) : Bool := appliesIfExists terraceQual (·.candidated) ap.terraces

/-- Source: Portaria 232-A/2008 [anexo] art. 13 n.º 1 f) (vigor 2010-12-11). Applies, if it exists, for the high-natural-value permanent pasture of at least 0,10 ha. -/
def cond13f (ap : Applicant13) : Bool := appliesIfExists pastureQual (·.candidated) ap.pastures

/-- Source: Portaria 232-A/2008 [anexo] art. 13 n.º 2 (vigor 2010-12-11). Access to the ecological-structure support: a)-f) cumulatively and all eligible area of e) and f) applied for. -/
def art13n2 (ap : Applicant13) : Bool :=
  cond13a ap && cond13b ap && cond13c ap && cond13d ap && cond13e ap && cond13f ap &&
  appliesToAll terraceQual (·.candidated) ap.terraces && appliesToAll pastureQual (·.candidated) ap.pastures

/-- Source: Portaria 232-A/2008 [anexo] art. 13 n.º 3 (vigor 2010-12-11). Access to «Manutenção de socalcos»: a) and e). -/
def art13n3 (ap : Applicant13) : Bool := cond13a ap && cond13e ap

/-- Source: Portaria 232-A/2008 [anexo] art. 13 n.º 4 (vigor 2010-12-11). Access to the high-value pasture support: a) and f). -/
def art13n4 (ap : Applicant13) : Bool := cond13a ap && cond13f ap

/-- Source: Portaria 232-A/2008 [anexo] art. 13 n.º 6 (vigor 2010-12-11). Declare the whole agricultural and agro-forestry surface and apply for all eligible area with secured title. -/
def art13n6 (ps : List GeoParcel) : Bool := art9n4 ps

/-- Source: Portaria 232-A/2008 [anexo] art. 13 n.º 7 (vigor 2010-12-11). Eligible area for n.º 2: agricultural and agro-forestry surface except non-wooded forage space. -/
def art13n7 (ps : List AgriParcel) : Nat :=
  ((ps.filter fun p => !p.forageUnwoodedOnly).map (·.area)).sum

/-- A holding whose forage is all baldio meets n.º 1 c) only with no bovines or equines. Not a
finding, because art. 13 n.º 1 c) excludes baldio expressly. -/
theorem baldio_only_forage_excludes_cattle (ap : Applicant13) (h : ap.forageAreaNonBaldio = 0) :
    cond13c ap = true ↔ ap.bovineEquineMilliCN = 0 := by
  simp only [cond13c, h, decide_eq_true_eq]; omega

/-- Without baldio, if all bovines/equines graze, n.º 1 b) implies n.º 1 c). Not a finding, because
n.º 1 c) has effect in the other cases. -/
theorem cattle_cap_redundant_without_baldio (ap : Applicant13)
    (h1 : ap.forageAreaNonBaldio = ap.forageArea) (h2 : ap.bovineEquineMilliCN ≤ ap.grazingMilliCN)
    (hb : cond13b ap = true) : cond13c ap = true := by
  simp only [cond13b, cond13c, decide_eq_true_eq] at *; omega

/-- With no terraces, access to the terrace support needs only a). Not a finding, because art. 15
n.º 1 pays per hectare: without terraces nothing is paid. -/
theorem socalcos13_access_vacuous (ap : Applicant13) (h : ap.terraces = []) : art13n3 ap = cond13a ap := by
  simp [art13n3, cond13e, appliesIfExists, h]

/-- Common duties a)-g) of art. 14 n.º 1, art. 17 n.º 1. -/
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

def CommonDuties.compliant (c : CommonDuties) : Bool :=
  c.keepsEligibility && c.keepsLandFreeOfShrubsAndGoodPractice && c.keepsLandscapeElementsWithoutHerbicide &&
  c.keepsWaterPointsAccessible && c.keepsRiparianVegetation &&
  (c.usesOnlyAdvisedProducts || (c.listedPestOutbreak && c.otherProductsPerOfficialInstructions)) && c.noBurning

/-- Source: Portaria 232-A/2008 [anexo] art. 14 n.º 1 (vigor 2010-12-11). Common duties a)-g) on the whole agricultural and agro-forestry surface. -/
def art14n1 (c : CommonDuties) : Bool := c.compliant

/-- A grazing event in a baldio area. -/
structure GrazingEvent where
  date : Date
  bovineOrEquine : Bool
  nearVillageELAZone : Bool     -- área circundante das aldeias previamente definida pela ELA
  inELAPriorityPeriod : Bool    -- b): priority area during a period set by the ELA
  inOtherELABan : Bool          -- other ban periods set by the ELA

/-- Source: Portaria 232-A/2008 [anexo] art. 14 n.º 2 a), b) (vigor 2010-12-11). Grazing in baldio allowed? No bovines or equines 15 Nov-15 Feb (except near villages), nor in other ELA periods or ELA priority areas. -/
def grazingAllowed14 (g : GrazingEvent) : Bool :=
  !(g.bovineOrEquine && inWindow 1115 215 g.date && !g.nearVillageELAZone) &&
  !g.inOtherELABan && !g.inELAPriorityPeriod

/-- Source: Portaria 232-A/2008 [anexo] art. 14 n.º 2 (vigor 2010-12-11). Extra duties of the ecological-structure support: grazing bans in baldios; in installed permanent crops no sod-inverting tillage on IQFP > 2 unless terraced or in a valley floor. -/
def art14n2 (gs : List GrazingEvent) (permanentCrop invertedSod terracedOrValley : Bool) (iqfp : Nat) : Bool :=
  gs.all grazingAllowed14 && !(permanentCrop && 2 < iqfp && invertedSod && !terracedOrValley)

/-- Source: Portaria 232-A/2008 [anexo] art. 14 n.º 3 (vigor 2010-12-11). Terrace support: retaining walls in good state, traditional irrigation working. -/
def art14n3 (wallsGood irrigationWorking : Bool) : Bool := wallsGood && irrigationWorking

/-- A year of the high-value pasture support. -/
structure PastureYear where
  goodProductionConditions : Bool
  cleaningPerELANorm : Bool
  tilledArea : Nat
  parcelArea : Nat
  tillageAuthorised : Bool
  grazed : Bool
  mownAndCollectedPerELANorm : Bool
  usedPlantProtection : Bool
  plantProtectionAuthorised : Bool
  keepsListedTrees : Bool
  respectsSeasons : Bool
  irrigated : Bool
  irrigationAndDrainageWork : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 14 n.º 4 (vigor 2010-12-11). Pasture duties; tillage only if ELA-authorised and on less than 10 % of the parcel; cut and collect if not grazed; plant protection only if authorised; irrigation upkeep on irrigated pasture. -/
def art14n4 (y : PastureYear) : Bool :=
  y.goodProductionConditions && y.cleaningPerELANorm &&
  (y.tilledArea == 0 || (y.tillageAuthorised && 10 * y.tilledArea < y.parcelArea)) &&
  (y.grazed || y.mownAndCollectedPerELANorm) && (!y.usedPlantProtection || y.plantProtectionAuthorised) &&
  y.keepsListedTrees && y.respectsSeasons && (!y.irrigated || y.irrigationAndDrainageWork)

/-- A cow may graze a baldio (away from villages) on 16 February but not on 15 February or 15 November. -/
theorem baldio_winter_ban :
    grazingAllowed14 ⟨⟨2027, 2, 16⟩, true, false, false, false⟩ = true ∧
    grazingAllowed14 ⟨⟨2027, 2, 15⟩, true, false, false, false⟩ = false ∧
    grazingAllowed14 ⟨⟨2026, 11, 15⟩, true, false, false, false⟩ = false := by decide

/-- Supports of art. 15. -/
inductive Aid15 where
  | ecoStructure | socalcos | pastureDry | pastureIrrigated
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 15 n.º 1 (vigor 2010-12-11). Brackets (cents/ha): eco 240 € to 2 ha, 70 € to 10 ha; socalcos 240 €; dry pasture 120/50/10 € (5, 20 ha); irrigated 240/100/50 € (5, 10 ha). -/
def tiers15 : Aid15 → List Tier
  | .ecoStructure => [(some 200, 24000), (some 1000, 7000)]
  | .socalcos => [(none, 24000)]
  | .pastureDry => [(some 500, 12000), (some 2000, 5000), (none, 1000)]
  | .pastureIrrigated => [(some 500, 24000), (some 1000, 10000), (none, 5000)]

/-- Source: Portaria 232-A/2008 [anexo] art. 15 n.º 2, 3 (vigor 2010-12-11). Annual support (10⁻² cent): brackets applied successively to the whole eligible area. -/
def support15 (aid : Aid15) (eligibleArea : Nat) : Nat := tierTotal (tiers15 aid) eligibleArea

/-- The ecological-structure support stops at 10 ha: at most 1 040 €. Not a finding, because art. 15
n.º 2 makes the limits of n.º 1 express maxima. -/
theorem eco15_capped (a : Nat) (h : 1000 ≤ a) : support15 .ecoStructure a = 10400000 := by
  simp [support15, tierTotal, tierGo, tiers15, topOf, nextPrev]
  omega

/-- Irrigated pasture always pays at least dry pasture of the same area. Not a finding, because art.
15 n.º 1 c) and d) set an amount for each. -/
theorem irrigated_dominates_dry (a : Nat) : support15 .pastureDry a ≤ support15 .pastureIrrigated a := by
  simp only [support15, tierTotal, tierGo, tiers15, topOf, nextPrev]
  omega

/-! ## Subsecção II: forest supports (arts. 16-18) and Subsecção IV: forest supports in baldios (arts. 22-24) -/

/-- The six forest supports. -/
inductive ForestAid where
  | renaturalization | diversity | scrub | relicStands | riparian | corridors
  deriving DecidableEq, Repr

/-- The surface proposed for a forest support. -/
structure Surface where
  area : Nat
  matchesDescription : Bool
  confirmedByELA : Bool
  widthM : Nat
  lengthM : Nat
  enclosingForestArea : Nat
  inCorridorNetwork : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 16 n.º 2 (vigor 2010-12-11). Occupation and minimum size per support (0,50 ha; galleries 5 m wide and 100 m long within 0,50 ha of forest; ELA confirmation for a), c), e), f)). -/
def occupation16 (aid : ForestAid) (s : Surface) : Bool :=
  s.matchesDescription &&
  match aid with
  | .diversity => s.confirmedByELA && 50 ≤ s.area
  | .scrub => 50 ≤ s.area
  | .relicStands => s.confirmedByELA && 50 ≤ s.area
  | .riparian => 5 ≤ s.widthM && 100 ≤ s.lengthM && 50 ≤ s.enclosingForestArea
  | .corridors => s.inCorridorNetwork && s.confirmedByELA && 50 ≤ s.area
  | .renaturalization => s.confirmedByELA && 50 ≤ s.area

/-- Source: Portaria 232-A/2008 [anexo] art. 22 n.º 2 (vigor 2010-12-11). Same occupations for baldios, but a) and c) carry no ELA confirmation. -/
def occupation22 (aid : ForestAid) (s : Surface) : Bool :=
  s.matchesDescription &&
  match aid with
  | .diversity => 50 ≤ s.area
  | .scrub => 50 ≤ s.area
  | .relicStands => 50 ≤ s.area
  | .riparian => 5 ≤ s.widthM && 100 ≤ s.lengthM && 50 ≤ s.enclosingForestArea
  | .corridors => s.inCorridorNetwork && s.confirmedByELA && 50 ≤ s.area
  | .renaturalization => s.confirmedByELA && 50 ≤ s.area

/-- Art. 22 n.º 2 is never stricter than art. 16 n.º 2, and is strictly weaker for a) and c). Not a
finding, because art. 22 n.º 1 c) already requires the ELA to approve the plan. -/
theorem occupation16_implies_occupation22_strict_at_diversity :
    (∀ a s, occupation16 a s = true → occupation22 a s = true) ∧
    occupation16 .diversity ⟨50, true, false, 0, 0, 0, false⟩ = false ∧
    occupation22 .diversity ⟨50, true, false, 0, 0, 0, false⟩ = true := by
  refine ⟨?_, by decide, by decide⟩
  intro a s h
  cases a <;> simp_all [occupation16, occupation22]

/-- The forest intervention plan (PIP). -/
structure PipFacts where
  approvedByELA : Bool
  onProderModel : Bool
  pgfApplies : Bool
  respectsPgf : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 16 n.º 3 (vigor 2010-12-11). Boundary-crossing SIP parcels are wholly eligible up to 3 ha. -/
def art16n3 (p : GeoParcel) : Bool := locatedOk p

/-- Source: Portaria 232-A/2008 [anexo] art. 16 n.º 1 (vigor 2010-12-11). Forest surface in the area of art. 12, in an ELA zone for the support, and a PIP approved by the ELA on the model respecting the applicable PGF. -/
def art16n1 (ps : List GeoParcel) (inELAZone : Bool) (pip : PipFacts) : Bool :=
  ps.any art16n3 && inELAZone && pip.approvedByELA && pip.onProderModel && (!pip.pgfApplies || pip.respectsPgf)

/-- Source: Portaria 232-A/2008 [anexo] art. 16 n.º 4 (vigor 2010-12-11). Declare all agricultural, agro-forestry and forest surface and apply for all eligible area with secured title. -/
def art16n4 (ps : List GeoParcel) : Bool := art9n4 ps

/-- A change to a management plan. -/
structure PlanChange where
  approvedByELA : Bool
  presentedWithNextPaymentRequest : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 16 n.º 5 (vigor 2010-12-11). PIP changes approved by the ELA and presented with the next payment request. -/
def art16n5 (cs : List PlanChange) : Bool := cs.all fun c => c.approvedByELA && c.presentedWithNextPaymentRequest

/-- The baldio management plan (PGP). -/
structure PgpFacts where
  approvedByAssembly : Bool
  approvedByELA : Bool
  onProderModel : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 22 n.º 1 (vigor 2010-12-11). Forest surface in the area in an ELA zone, the whole forest surface of the baldio declared, a PGP approved by the assembly of comproprietors and the ELA on the model. -/
def art22n1 (ps : List GeoParcel) (inELAZone baldioFullyDeclared : Bool) (pgp : PgpFacts) : Bool :=
  ps.any locatedOk && inELAZone && baldioFullyDeclared && pgp.approvedByAssembly && pgp.approvedByELA &&
  pgp.onProderModel

/-- Source: Portaria 232-A/2008 [anexo] art. 22 n.º 3 (vigor 2010-12-11). PGP changes approved by the ELA and presented with the next payment request. -/
def art22n3 (cs : List PlanChange) : Bool := cs.all fun c => c.approvedByELA && c.presentedWithNextPaymentRequest

/-- A year of a forest support. `otherDutiesMet` stands for the judgment or ELA-directed duties of the support. -/
structure ForestYear where
  otherDutiesMet : Bool
  candidateArea : Nat
  clearedArea : Nat
  sownArea : Nat
  clearingLimitByELA : Option Nat
  iqfp : Nat
  firstGrazing : Option Date
  nearestCropOrHerbicideM : Option Nat

/-- Clearing of at least 20 % of the candidate area (or the ELA limit) and, if IQFP ≤ 2, sowing a quarter of it. -/
def ForestYear.clearingOk (y : ForestYear) : Bool :=
  (y.candidateArea ≤ 5 * y.clearedArea ||
    (match y.clearingLimitByELA with | some l => l ≤ y.clearedArea | none => false)) &&
  (2 < y.iqfp || y.clearedArea ≤ 4 * y.sownArea)

/-- Grazing only from 15 July of each year. -/
def ForestYear.grazingOk (y : ForestYear) : Bool :=
  match y.firstGrazing with
  | none => true
  | some d => (⟨d.y, 7, 15⟩ : Date) ≤ d

/-- No crops or herbicides within 10 m of the water line. -/
def ForestYear.bufferOk (y : ForestYear) : Bool :=
  match y.nearestCropOrHerbicideM with
  | none => true
  | some m => 10 ≤ m

/-- Support-specific decidable duties: scrub (clearing, 15 July), riparian (10 m buffer). -/
def forestDuties (aid : ForestAid) (y : ForestYear) : Bool :=
  y.otherDutiesMet &&
  match aid with
  | .scrub => y.clearingOk && y.grazingOk
  | .riparian => y.bufferOk
  | _ => true

/-- Source: Portaria 232-A/2008 [anexo] art. 17 n.º 1 (vigor 2010-12-11). Common duties a)-g) on the whole agricultural, agro-forestry and forest surface. -/
def art17n1 (c : CommonDuties) : Bool := c.compliant

/-- Source: Portaria 232-A/2008 [anexo] art. 17 n.º 2 (vigor 2010-12-11). Follow the PIP and record operations; DL 124/2006 fire-protection duties. -/
def art17n2 (followsPip recordsOperations meetsFireDuties : Bool) : Bool :=
  followsPip && recordsOperations && meetsFireDuties

/-- Source: Portaria 232-A/2008 [anexo] art. 17 n.º 3, 4, 5, 6, 7, 8 (vigor 2010-12-11). Additional duties per forest support (individual holdings). -/
def art17Aid (aid : ForestAid) (y : ForestYear) : Bool := forestDuties aid y

/-- Duties of art. 20 n.º 1 a)-e) / art. 23 n.º 1 for a baldio in a year. -/
structure BaldioYear where
  keepsEligibility : Bool
  followsPlan : Bool
  recordsOperations : Bool
  listsUpdatedOn : Option Date
  annualReportDone : Bool

/-- Plan duties and the yearly update of the comproprietors' list by 31 December. -/
def BaldioYear.ok (year : Nat) (y : BaldioYear) : Bool :=
  y.keepsEligibility && y.followsPlan && y.recordsOperations && y.annualReportDone &&
  match y.listsUpdatedOn with
  | none => false
  | some d => (⟨year, 1, 1⟩ : Date) ≤ d && d ≤ ⟨year, 12, 31⟩

/-- Source: Portaria 232-A/2008 [anexo] art. 23 n.º 1 (vigor 2010-12-11). Keep eligibility, follow and record the plan, update the comproprietors' list by 31 December, annual report. -/
def art23n1 (year : Nat) (y : BaldioYear) : Bool := y.ok year

/-- Source: Portaria 232-A/2008 [anexo] art. 23 n.º 2 (vigor 2010-12-11). DL 124/2006 fire-protection duties. -/
def art23n2 (meetsFireDuties : Bool) : Bool := meetsFireDuties

/-- Source: Portaria 232-A/2008 [anexo] art. 23 n.º 3 (vigor 2010-12-11). Additional duties per forest support in baldios; same decidable rules as art. 17. -/
def art23Aid (aid : ForestAid) (y : ForestYear) : Bool := forestDuties aid y

/-- Source: Portaria 232-A/2008 [anexo] art. 18 n.º 1, 2, 3 (vigor 2010-12-11). Brackets (cents/ha): 200/100/50 € to 5/25/50 ha, 10 € above 50 ha, except maciços (al. b), no bracket above 50 ha. -/
def tiers18 : ForestAid → List Tier
  | .relicStands => [(some 500, 20000), (some 2500, 10000), (some 5000, 5000)]
  | _ => [(some 500, 20000), (some 2500, 10000), (some 5000, 5000), (none, 1000)]

/-- Source: Portaria 232-A/2008 [anexo] art. 24 n.º 1, 2, 3 (vigor 2010-12-11). Brackets of the baldio forest supports (same text as art. 18). -/
def tiers24 : ForestAid → List Tier
  | .relicStands => [(some 500, 20000), (some 2500, 10000), (some 5000, 5000)]
  | _ => [(some 500, 20000), (some 2500, 10000), (some 5000, 5000), (none, 1000)]

theorem tiers24_eq_tiers18 : ∀ a, tiers24 a = tiers18 a := by intro a; cases a <;> rfl

/-- The maciços support stops at 50 ha: at most 4 250 €. Not a finding, because art. 18 n.º 2 makes
the limits of n.º 1 express maxima. -/
theorem relic18_capped (a : Nat) (h : 5000 ≤ a) : tierTotal (tiers18 .relicStands) a = 42500000 := by
  simp [tierTotal, tierGo, tiers18, topOf, nextPrev]
  omega

/-! ## Subsecção III: grazing management in baldios (arts. 19-21) -/

/-- Source: Portaria 232-A/2008 [anexo] art. 19 n.º 2 (vigor 2010-12-11). Eligible forage area: all of it if at least 80 % lies inside the area of application, otherwise (reading) only the part inside. -/
def art19n2 (total inside : Nat) : Nat := if 4 * total ≤ 5 * inside then total else inside

/-- Source: Portaria 232-A/2008 [anexo] art. 19 n.º 1 (vigor 2010-12-11). Forage surface in the area of art. 12, the whole forage surface of the baldio declared, PGP approved by the assembly and the ELA on the model. -/
def art19n1 (forageInside : Nat) (allForageDeclared : Bool) (pgp : PgpFacts) : Bool :=
  0 < forageInside && allForageDeclared && pgp.approvedByAssembly && pgp.approvedByELA && pgp.onProderModel

/-- Source: Portaria 232-A/2008 [anexo] art. 19 n.º 3 (vigor 2010-12-11). PGP changes approved by the ELA and presented with the next payment request. -/
def art19n3 (cs : List PlanChange) : Bool := cs.all fun c => c.approvedByELA && c.presentedWithNextPaymentRequest

/-- The 80 % rule is a cliff: 100 ha with 80 ha inside is wholly eligible, with 79,99 ha inside only 79,99 ha. -/
theorem baldio80_cliff : art19n2 10000 8000 = 10000 ∧ art19n2 10000 7999 = 7999 := by decide

/-- Kind of herd for art. 20 n.º 2 b). -/
inductive HerdKind where
  | bovines | smallRuminants
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 20 n.º 2 b) (vigor 2010-12-11). Shepherded herd: 50-100 CN of bovines or 22,5-75 CN of small ruminants. -/
def herdOk : HerdKind → Nat → Bool
  | .bovines, c => 50000 ≤ c && c ≤ 100000
  | .smallRuminants, c => 22500 ≤ c && c ≤ 75000

/-- Data of a baldio for art. 20 n.º 1 f)-h). -/
structure BaldioHerd where
  herdIdentifiedOn : Option Date
  forageArea : Nat
  totalMilliCN : Nat
  equineMilliCN : Nat

/-- Source: Portaria 232-A/2008 [anexo] art. 20 n.º 1 (vigor 2010-12-11). Plan duties and list update (a-e), yearly herd identification by 31 December (f), total stocking between 0,1 and 0,7 CN/ha of forage (g), equines at most 20 % (h). -/
def art20n1 (year : Nat) (y : BaldioYear) (h : BaldioHerd) : Bool :=
  y.ok year &&
  (match h.herdIdentifiedOn with
   | none => false
   | some d => (⟨year, 1, 1⟩ : Date) ≤ d && d ≤ ⟨year, 12, 31⟩) &&
  h.forageArea ≤ h.totalMilliCN && h.totalMilliCN ≤ 7 * h.forageArea &&
  5 * h.equineMilliCN ≤ h.totalMilliCN

/-- Source: Portaria 232-A/2008 [anexo] art. 20 n.º 2 (vigor 2010-12-11). Pastoreio de percurso: follow the route plan and accompany each herd with a shepherd within the CN bounds. -/
def art20n2 (followsRoute : Bool) (herds : List (HerdKind × Nat)) (shepherded : Bool) : Bool :=
  followsRoute && shepherded && herds.all fun (k, c) => herdOk k c

/-- Source: Portaria 232-A/2008 [anexo] art. 21 n.º 1 (vigor 2010-12-11). Per ha of forage and year: 80 € to 100 ha, 50 € to 500 ha, 25 € above. -/
def tiers21 : List Tier := [(some 10000, 8000), (some 50000, 5000), (none, 2500)]

/-- Source: Portaria 232-A/2008 [anexo] art. 21 n.º 1, 5 (vigor 2010-12-11). Base payment (10⁻² cent) on the eligible forage area, brackets applied successively. -/
def baldioBase (forage : Nat) : Nat := tierTotal tiers21 forage

/-- Source: Portaria 232-A/2008 [anexo] art. 21 n.º 3, 4 (vigor 2010-12-11). Bonus area: CN in percurso at 0,3 CN/ha (milli-CN / 3 centiha), at least the area in percurso, at most the candidate area. -/
def bonusArea (candidate percursoArea percursoMilliCN : Nat) : Nat :=
  min candidate (max (percursoMilliCN / 3) percursoArea)

/-- Source: Portaria 232-A/2008 [anexo] art. 21 n.º 2 (vigor 2010-12-11). 20 % bonus on the bracket amount of the bonus area, for beneficiaries who take on the commitments of art. 20 n.º 2. -/
def baldioBonus (percurso : Bool) (candidate percursoArea percursoMilliCN : Nat) : Nat :=
  if percurso then baldioBase (bonusArea candidate percursoArea percursoMilliCN) / 5 else 0

/-- Source: Portaria 232-A/2008 [anexo] art. 21 n.º 1, 2 (vigor 2010-12-11). Total yearly payment for the baldio. -/
def baldioTotal (percurso : Bool) (forage candidate percursoArea percursoMilliCN : Nat) : Nat :=
  baldioBase forage + baldioBonus percurso candidate percursoArea percursoMilliCN

/-- When the candidate area does not exceed the eligible forage area, the bonus is at most 20 % of the base. -/
theorem bonus_at_most_fifth (p : Bool) (forage candidate pa pc : Nat) (h : candidate ≤ forage) :
    5 * baldioBonus p candidate pa pc ≤ baldioBase forage := by
  unfold baldioBonus
  cases p
  · simp
  · simp only [if_true]
    have h1 : bonusArea candidate pa pc ≤ forage := by unfold bonusArea; omega
    have h2 := tierTotal_mono tiers21 h1
    unfold baldioBase at *
    have := Nat.div_mul_le_self (tierTotal tiers21 (bonusArea candidate pa pc)) 5
    omega

end Law.Acts.Portaria_232_A_2008.P031
